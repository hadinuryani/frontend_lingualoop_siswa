import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'core/constants/app_constants.dart';
import 'core/network/api_client.dart';
import 'core/state/app_session_store.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/local_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppSessionStore.instance.loadThemeMode();
  await ApiClient.instance.restoreSession();
  await LocalNotificationService.instance.initialize(
    navigatorKey: AppNavigator.key,
  );
  runApp(const LinguaLoopApp());
}

class LinguaLoopApp extends StatefulWidget {
  const LinguaLoopApp({super.key});

  @override
  State<LinguaLoopApp> createState() => _LinguaLoopAppState();
}

class _LinguaLoopAppState extends State<LinguaLoopApp>
    with SingleTickerProviderStateMixin {
  final GlobalKey _boundaryKey = GlobalKey();
  late final AnimationController _revealController;
  late final Animation<double> _revealCurve;

  ui.Image? _previousSnapshot;
  Offset? _revealOrigin;

  @override
  void initState() {
    super.initState();
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..addStatusListener((AnimationStatus status) {
        if (status == AnimationStatus.completed ||
            status == AnimationStatus.dismissed) {
          _clearSnapshot();
        }
      });
    _revealCurve = CurvedAnimation(
      parent: _revealController,
      curve: Curves.easeInOut,
    );
    AppSessionStore.instance.registerThemeRevealHandler(_handleThemeReveal);
  }

  @override
  void dispose() {
    AppSessionStore.instance.registerThemeRevealHandler(null);
    _revealController.dispose();
    _previousSnapshot?.dispose();
    _previousSnapshot = null;
    super.dispose();
  }

  void _clearSnapshot() {
    final ui.Image? old = _previousSnapshot;
    if (mounted) {
      setState(() {
        _previousSnapshot = null;
        _revealOrigin = null;
      });
    } else {
      _previousSnapshot = null;
      _revealOrigin = null;
    }
    old?.dispose();
  }

  Future<void> _handleThemeReveal(bool currentlyDark, Offset? origin) async {
    final RenderRepaintBoundary? boundary =
        _boundaryKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) {
      AppSessionStore.instance.toggleDarkMode(currentlyDark);
      return;
    }

    try {
      final double dpr = View.of(context).devicePixelRatio;
      final ui.Image snapshot = await boundary.toImage(pixelRatio: dpr);
      if (!mounted) {
        snapshot.dispose();
        return;
      }

      _previousSnapshot?.dispose();
      setState(() {
        _previousSnapshot = snapshot;
        _revealOrigin = origin ??
            Offset(
              MediaQuery.sizeOf(context).width - 68,
              kToolbarHeight,
            );
      });
      AppSessionStore.instance.toggleDarkMode(currentlyDark);
      await _revealController.forward(from: 0);
    } catch (_) {
      _clearSnapshot();
      AppSessionStore.instance.toggleDarkMode(currentlyDark);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge(<Listenable>[
        AppSessionStore.instance,
        _revealCurve,
      ]),
      builder: (BuildContext context, Widget? _) {
        final bool isRevealing =
            _previousSnapshot != null && _revealController.isAnimating;

        final Widget app = RepaintBoundary(
          key: _boundaryKey,
          child: MaterialApp(
            navigatorKey: AppNavigator.key,
            title: AppConstants.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            darkTheme: AppTheme.dark,
            themeMode: AppSessionStore.instance.themeMode,
            themeAnimationDuration: Duration.zero,
            initialRoute: AppRoutes.initialRoute,
            onGenerateInitialRoutes: AppRoutes.generateInitialRoutes,
            routes: AppRoutes.routes,
          ),
        );

        return Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              Positioned.fill(
                child: _previousSnapshot == null
                    ? const SizedBox.shrink()
                    : IgnorePointer(
                        child: RawImage(
                          image: _previousSnapshot,
                          fit: BoxFit.fill,
                        ),
                      ),
              ),
              ClipPath(
                clipBehavior: isRevealing ? Clip.antiAlias : Clip.none,
                clipper: isRevealing
                    ? _CircularRevealClipper(
                        center: _revealOrigin ?? Offset.zero,
                        progress: _revealCurve.value,
                      )
                    : null,
                child: app,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _CircularRevealClipper extends CustomClipper<Path> {
  final Offset center;
  final double progress;

  const _CircularRevealClipper({
    required this.center,
    required this.progress,
  });

  @override
  Path getClip(Size size) {
    final double dx = math.max(center.dx, size.width - center.dx);
    final double dy = math.max(center.dy, size.height - center.dy);
    final double endRadius = math.sqrt(dx * dx + dy * dy) + 100;
    final double radius = endRadius * progress.clamp(0.0, 1.0);

    return Path()
      ..addOval(Rect.fromCircle(center: center, radius: radius));
  }

  @override
  bool shouldReclip(covariant _CircularRevealClipper oldClipper) {
    return oldClipper.progress != progress || oldClipper.center != center;
  }
}
