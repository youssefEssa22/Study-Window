import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../models/study_models.dart';

extension StudyPalette on BuildContext {
  Color get studyInk => Theme.of(this).colorScheme.onSurface;
  Color get studyMuted => Theme.of(this).colorScheme.onSurfaceVariant;
  Color get studyTeal => Theme.of(this).colorScheme.primary;
  Color get studyPaper => Theme.of(this).scaffoldBackgroundColor;
  Color get studyLine => Theme.of(this).colorScheme.outlineVariant;
  Color get studyTile => Theme.of(this).colorScheme.surfaceContainerHighest;
}

IconData weatherIcon(int code) {
  if (code == 0) return Icons.wb_sunny_rounded;
  if (code <= 2) return Icons.wb_cloudy_rounded;
  if (code <= 48) return Icons.cloud_rounded;
  if (code >= 95) return Icons.thunderstorm_rounded;
  if (code >= 71 && code <= 77) return Icons.ac_unit_rounded;
  return Icons.water_drop_rounded;
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.subtitle});
  final String title;
  final String? subtitle;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 23,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: context.studyInk,
            letterSpacing: -.7,
          ),
        ),
        if (subtitle != null) ...[
          SizedBox(height: 5),
          Text(
            subtitle!,
            style: TextStyle(color: context.studyMuted, height: 1.4),
          ),
        ],
      ],
    ),
  );
}

class Surface extends StatelessWidget {
  const Surface({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(18),
  });
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Material(
    color: Theme.of(context).colorScheme.surface,
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(22),
      side: BorderSide(color: context.studyLine),
    ),
    clipBehavior: Clip.antiAlias,
    child: Padding(padding: padding, child: child),
  );
}

class WindowHero extends StatelessWidget {
  const WindowHero({
    super.key,
    required this.city,
    required this.hour,
    required this.onSave,
    this.recommended = true,
  });
  final StudyCity city;
  final StudyHour hour;
  final VoidCallback onSave;
  final bool recommended;
  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(26),
    child: Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _Landscape())),
        Padding(
          padding: EdgeInsets.all(22),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.auto_awesome_rounded,
                    color: Color(0xffffd88a),
                    size: 19,
                  ),
                  SizedBox(width: 8),
                  Text(
                    recommended ? 'BEST STUDY WINDOW' : 'SELECTED WINDOW',
                    style: TextStyle(
                      color: Color(0xffffe6b3),
                      fontSize: 11,
                      letterSpacing: 1.6,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 22),
              Text(
                hour.label,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 48,
                  height: 1,
                  letterSpacing: -2,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 5),
              Text(
                '${dateLabel(hour.time)} · ${city.name}',
                style: TextStyle(color: Color(0xffd5efeb), fontSize: 15),
              ),
              SizedBox(height: 20),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _HeroChip(
                    Icons.thermostat_rounded,
                    '${hour.temperature.round()}°C',
                  ),
                  _HeroChip(Icons.water_drop_outlined, '${hour.rain}% rain'),
                  _HeroChip(Icons.speed_rounded, '${hour.comfort}/100'),
                ],
              ),
              SizedBox(height: 20),
              FilledButton.icon(
                onPressed: onSave,
                icon: Icon(Icons.bookmark_add_outlined),
                style: FilledButton.styleFrom(
                  backgroundColor: Color(0xffffd88a),
                  foregroundColor: Color(0xff182d3b),
                ),
                label: Text('Save this window'),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _HeroChip extends StatelessWidget {
  const _HeroChip(this.icon, this.label);
  final IconData icon;
  final String label;
  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: .14),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 16),
        SizedBox(width: 5),
        Text(
          label,
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w600,
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}

class _Landscape extends CustomPainter {
  const _Landscape();
  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xff103f50), Color(0xff087e7b), Color(0xff235f6c)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(bounds);
    canvas.drawRect(bounds, paint);
    final sun = Offset(size.width * .86, size.height * .26);
    canvas.drawCircle(
      sun,
      28,
      Paint()..color = const Color(0xffffcf77).withValues(alpha: .92),
    );
    final stroke = Paint()
      ..color = Colors.white.withValues(alpha: .13)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var i = 0; i < 5; i++) {
      canvas.drawCircle(sun, 37.0 + i * 11, stroke);
    }
    for (var j = 0; j < 7; j++) {
      final path = Path()..moveTo(0, size.height * .84 + j * 9);
      for (var x = 0.0; x <= size.width; x += 4) {
        path.lineTo(
          x,
          size.height * .84 + j * 9 + math.sin(x / 75 + j * .23) * 18,
        );
      }
      canvas.drawPath(path, stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _Landscape oldDelegate) => false;
}

class HourTile extends StatelessWidget {
  const HourTile(this.hour, {super.key, required this.onTap});
  final StudyHour hour;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(16),
    child: Container(
      width: 83,
      padding: EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: context.studyTile,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            hour.label,
            style: TextStyle(
              color: context.studyMuted,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 10),
          Icon(weatherIcon(hour.code), color: context.studyTeal, size: 24),
          SizedBox(height: 8),
          Text(
            '${hour.temperature.round()}°',
            style: TextStyle(
              color: context.studyInk,
              fontSize: 19,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${hour.comfort} pts',
            style: TextStyle(color: context.studyMuted, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}
