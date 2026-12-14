import 'package:material_ui/material_ui.dart';
import '../../../core/state/app_session_store.dart';

/// Welcome Banner Beranda dengan aksen garis abstrak halus tanpa tombol aksi.
class HomeWelcomeBanner extends StatelessWidget {
  final String studentName;
  final int pendingTasksCount;
  final VoidCallback? onClassesTap;
  final VoidCallback? onScheduleTap;

  const HomeWelcomeBanner({
    super.key,
    required this.studentName,
    this.pendingTasksCount = 0,
    this.onClassesTap,
    this.onScheduleTap,
  });

  String _greetingForHour(int hour) {
    if (hour < 11) return 'Selamat pagi';
    if (hour < 15) return 'Selamat siang';
    if (hour < 18) return 'Selamat sore';
    return 'Selamat malam';
  }

  String _formatIndonesianDate(DateTime dt) {
    const List<String> days = <String>[
      'Senin',
      'Selasa',
      'Rabu',
      'Kamis',
      'Jumat',
      'Sabtu',
      'Minggu',
    ];
    const List<String> months = <String>[
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return '${days[dt.weekday - 1]}, ${dt.day} ${months[dt.month - 1]} ${dt.year}'
        .toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final DateTime now = AppSessionStore.instance.serverNow;
    final String firstName = studentName.trim().isEmpty
        ? 'Siswa'
        : studentName.trim().split(RegExp(r'\s+')).first;
    final String subtitle = pendingTasksCount > 0
        ? 'Kamu memiliki $pendingTasksCount tugas aktif yang perlu diselesaikan.'
        : 'Semua tugas aktif sudah selesai. Gunakan waktumu untuk mengulang materi kelas atau cek jadwal berikutnya.';

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: Colors.white.withValues(alpha: 0.14),
          width: 1,
        ),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: const Color(0xFF134E4A).withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                Color(0xFF2C8C91),
                Color(0xFF206E73),
                Color(0xFF134E4A),
              ],
            ),
          ),
          child: Stack(
            children: <Widget>[
              const Positioned.fill(
                child: IgnorePointer(
                  child: CustomPaint(painter: _AbstractLinesPainter()),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(22, 22, 24, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      _formatIndonesianDate(now),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.9,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_greetingForHour(now.hour)}, $firstName!',
                      style: const TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        height: 1.45,
                        color: Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AbstractLinesPainter extends CustomPainter {
  const _AbstractLinesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double h = size.height;

    final List<double> alphas = <double>[0.12, 0.09, 0.06, 0.04];
    final List<double> widths = <double>[1.6, 1.4, 1.2, 1.0];

    for (int i = 0; i < alphas.length; i++) {
      final double shift = i * 18.0;
      final Paint linePaint = Paint()
        ..color = Colors.white.withValues(alpha: alphas[i])
        ..style = PaintingStyle.stroke
        ..strokeWidth = widths[i]
        ..strokeCap = StrokeCap.round;

      final Path curve = Path()
        ..moveTo(w * 0.48 + shift, -10)
        ..cubicTo(
          w * 0.62 + shift,
          h * 0.36,
          w * 0.72 + shift,
          h * 0.42,
          w * 0.96 + shift,
          h * 1.10,
        );

      canvas.drawPath(curve, linePaint);
    }

    final Path bottomAccent = Path()
      ..moveTo(0, h * 0.88)
      ..quadraticBezierTo(w * 0.38, h * 0.70, w * 0.72, h * 0.94)
      ..quadraticBezierTo(w * 0.88, h * 1.04, w * 1.05, h * 0.76);

    canvas.drawPath(
      bottomAccent,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
