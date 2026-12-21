import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../models/study_models.dart';
import '../services/study_controller.dart';
import '../widgets/study_widgets.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key, required this.openDashboard});
  final VoidCallback openDashboard;
  @override
  Widget build(BuildContext context) {
    final state = context.watch<StudyController>();
    final plans = [...state.plans]
      ..sort((a, b) => a.hour.time.compareTo(b.hour.time));
    return ListView(
      padding: EdgeInsets.all(20),
      children: [
        SectionTitle(
          'Saved sessions',
          subtitle: 'Your study windows, ordered by time.',
        ),
        if (state.syncError != null) ...[
          Text(
            state.syncError!,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
          TextButton(
            onPressed: () async {
              await state.store.signOut();
            },
            child: Text('Sign out to reset sync'),
          ),
        ],
        if (plans.isEmpty && state.syncError == null)
          Surface(
            child: Column(
              children: [
                Icon(
                  Icons.bookmark_outline_rounded,
                  color: context.studyTeal,
                  size: 44,
                ),
                SizedBox(height: 12),
                Text(
                  'No sessions saved yet',
                  style: TextStyle(
                    color: context.studyInk,
                    fontWeight: FontWeight.w800,
                    fontSize: 20,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Choose a window from the dashboard to keep it here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: context.studyMuted),
                ),
                SizedBox(height: 16),
                FilledButton(
                  onPressed: openDashboard,
                  child: Text('Open dashboard'),
                ),
              ],
            ),
          ),
        for (final plan in plans)
          Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Surface(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bookmark_rounded, color: context.studyTeal),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          plan.title,
                          style: TextStyle(
                            color: context.studyInk,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Delete session',
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          color: context.studyMuted,
                        ),
                        onPressed: () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialog) => AlertDialog(
                              title: Text('Delete session?'),
                              content: Text('Remove “${plan.title}”?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialog, false),
                                  child: Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () => Navigator.pop(dialog, true),
                                  child: Text('Delete'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true || !context.mounted) return;
                          try {
                            await state.remove(plan);
                          } catch (_) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    'Could not delete. Please retry.',
                                  ),
                                ),
                              );
                            }
                          }
                        },
                      ),
                    ],
                  ),
                  Text(
                    '${dateLabel(plan.hour.time)} · ${plan.hour.label} · ${plan.city.name}',
                    style: TextStyle(color: context.studyMuted),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${plan.hour.temperature.round()}°C  ·  ${plan.hour.rain}% rain  ·  ${plan.hour.comfort}/100 comfort',
                    style: TextStyle(
                      color: context.studyTeal,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
