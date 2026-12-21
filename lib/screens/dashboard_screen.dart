import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/study_models.dart';
import '../services/study_controller.dart';
import '../widgets/study_widgets.dart';

Future<void> showSavePlan(BuildContext context, StudyHour hour) async {
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _SaveSheet(hour: hour),
  );
}

class _SaveSheet extends StatefulWidget {
  const _SaveSheet({required this.hour});
  final StudyHour hour;
  @override
  State<_SaveSheet> createState() => _SaveSheetState();
}

class _SaveSheetState extends State<_SaveSheet> {
  final controller = TextEditingController(text: 'Study session');
  bool busy = false;
  String? error;
  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  Future<void> save() async {
    final title = controller.text.trim();
    if (title.isEmpty) {
      setState(() => error = 'Enter a session name.');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await context.read<StudyController>().save(title, widget.hour);
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      Navigator.pop(context);
      messenger.showSnackBar(SnackBar(content: Text('Study window saved')));
    } catch (_) {
      if (mounted) {
        setState(() {
          busy = false;
          error = 'Could not save. Please retry.';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(
      24,
      8,
      24,
      24 + MediaQuery.viewInsetsOf(context).bottom,
    ),
    child: SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionTitle('Save study window'),
          Text(
            '${dateLabel(widget.hour.time)} at ${widget.hour.label}',
            style: TextStyle(color: context.studyMuted),
          ),
          SizedBox(height: 16),
          TextField(
            controller: controller,
            maxLength: 60,
            decoration: InputDecoration(labelText: 'Session name'),
          ),
          if (error != null)
            Text(
              error!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: busy ? null : save,
              child: Text(busy ? 'Saving…' : 'Save session'),
            ),
          ),
        ],
      ),
    ),
  );
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key, required this.openExplore});
  final VoidCallback openExplore;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyController>();
    final forecast = state.forecast;
    return ListView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 28),
      children: [
        Text(
          'Your study dashboard',
          style: TextStyle(
            color: context.studyInk,
            fontSize: 30,
            fontWeight: FontWeight.w800,
            letterSpacing: -1.2,
          ),
        ),
        SizedBox(height: 5),
        Text(
          'Plan a comfortable session around the weather.',
          style: TextStyle(color: context.studyMuted, height: 1.4),
        ),
        SizedBox(height: 20),
        InkWell(
          onTap: openExplore,
          borderRadius: BorderRadius.circular(16),
          child: Surface(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                Icon(Icons.location_on_rounded, color: context.studyTeal),
                SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        state.city.name,
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: context.studyInk,
                          fontSize: 17,
                        ),
                      ),
                      Text(
                        state.city.region.isEmpty
                            ? 'Selected city'
                            : state.city.region,
                        style: TextStyle(
                          color: context.studyMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  'Change',
                  style: TextStyle(
                    color: context.studyTeal,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: context.studyTeal),
              ],
            ),
          ),
        ),
        SizedBox(height: 18),
        if (state.loading)
          Padding(
            padding: EdgeInsets.all(40),
            child: Center(child: CircularProgressIndicator()),
          )
        else if (state.error != null)
          Surface(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.cloud_off_rounded,
                  color: context.studyTeal,
                  size: 32,
                ),
                SizedBox(height: 8),
                Text(state.error!, style: TextStyle(color: context.studyInk)),
                SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () => state.refresh(state.city),
                  icon: Icon(Icons.refresh),
                  label: Text('Retry'),
                ),
              ],
            ),
          )
        else if (forecast != null) ...[
          if (forecast.bestHour != null)
            WindowHero(
              city: state.city,
              hour: forecast.bestHour!,
              onSave: () => showSavePlan(context, forecast.bestHour!),
            ),
          SizedBox(height: 26),
          SectionTitle(
            'Hourly outlook',
            subtitle: 'Tap an hour for details and to save it.',
          ),
          Surface(
            padding: EdgeInsets.all(12),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final hour in forecast.hours) ...[
                    HourTile(
                      hour,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              HourDetailScreen(city: state.city, hour: hour),
                        ),
                      ),
                    ),
                    SizedBox(width: 8),
                  ],
                ],
              ),
            ),
          ),
          SizedBox(height: 18),
          Text(
            'Weather data by Open-Meteo · Local time at selected city',
            style: TextStyle(color: context.studyMuted, fontSize: 12),
          ),
        ],
      ],
    );
  }
}

class HourDetailScreen extends StatelessWidget {
  const HourDetailScreen({super.key, required this.city, required this.hour});
  final StudyCity city;
  final StudyHour hour;
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Window details')),
    body: ListView(
      padding: EdgeInsets.all(20),
      children: [
        SectionTitle('Hourly conditions'),
        WindowHero(
          city: city,
          hour: hour,
          recommended: false,
          onSave: () => showSavePlan(context, hour),
        ),
        SizedBox(height: 20),
        Surface(
          child: Column(
            children: [
              _Metric('Temperature', '${hour.temperature.round()}°C'),
              _Metric('Rain probability', '${hour.rain}%'),
              _Metric('Wind speed', '${hour.wind.round()} km/h'),
              _Metric('Comfort score', '${hour.comfort}/100'),
            ],
          ),
        ),
      ],
    ),
  );
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);
  final String label, value;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: 9),
    child: Row(
      children: [
        Expanded(
          child: Text(label, style: TextStyle(color: context.studyMuted)),
        ),
        Text(
          value,
          style: TextStyle(
            color: context.studyInk,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}
