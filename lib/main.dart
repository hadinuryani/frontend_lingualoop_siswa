import 'package:material_ui/material_ui.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'routes/app_routes.dart';
import 'services/local_notification_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalNotificationService.instance.initialize(
    navigatorKey: AppNavigator.key,
  );
  runApp(const LinguaLoopApp());
}

class LinguaLoopApp extends StatelessWidget {
  const LinguaLoopApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppNavigator.key,
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      initialRoute: AppRoutes.initialRoute,
      onGenerateInitialRoutes: AppRoutes.generateInitialRoutes,
      routes: AppRoutes.routes,
    );
  }
}
