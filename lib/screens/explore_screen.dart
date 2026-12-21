import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/study_models.dart';
import '../services/study_controller.dart';
import '../services/weather_service.dart';
import '../widgets/study_widgets.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key, required this.onSelect});
  final ValueChanged<StudyCity> onSelect;
  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final input = TextEditingController();
  List<StudyCity> results = [];
  bool busy = false;
  bool searched = false;
  String? error;
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  Future<void> search() async {
    final query = input.text.trim();
    if (query.length < 2) {
      setState(() {
        error = 'Enter at least two characters.';
        searched = false;
        results = [];
      });
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      final found = await context.read<StudyController>().weather.search(query);
      if (mounted) {
        setState(() {
          results = found;
          searched = true;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e is WeatherException
              ? e.message
              : 'City search failed. Please retry.';
          searched = false;
        });
      }
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: EdgeInsets.all(20),
    children: [
      SectionTitle(
        'Explore cities',
        subtitle: 'Find a city to view its next 24 hours of weather.',
      ),
      Surface(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: input,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => busy ? null : search(),
              decoration: InputDecoration(
                labelText: 'City name',
                hintText: 'e.g. Cairo',
                prefixIcon: Icon(Icons.search),
              ),
            ),
            SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: busy ? null : search,
                icon: Icon(Icons.search),
                label: Text(busy ? 'Searching…' : 'Search cities'),
              ),
            ),
          ],
        ),
      ),
      SizedBox(height: 24),
      if (error != null) ...[
        Text(
          error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
        ),
        TextButton(onPressed: busy ? null : search, child: Text('Retry')),
      ],
      if (busy) Center(child: CircularProgressIndicator()),
      if (!busy && searched) ...[
        SectionTitle('Search results'),
        if (results.isEmpty) Text('No cities found. Try a different spelling.'),
        for (final city in results)
          _CityRow(city: city, onTap: () => widget.onSelect(city)),
      ],
      if (!searched && !busy) ...[
        SectionTitle('Quick selection'),
        for (final city in const [
          StudyCity.alexandria,
          StudyCity('Cairo', 'Egypt', 30.0444, 31.2357),
          StudyCity('London', 'United Kingdom', 51.5072, -.1276),
        ])
          _CityRow(city: city, onTap: () => widget.onSelect(city)),
      ],
    ],
  );
}

class _CityRow extends StatelessWidget {
  const _CityRow({required this.city, required this.onTap});
  final StudyCity city;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Surface(
      padding: EdgeInsets.zero,
      child: ListTile(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        onTap: onTap,
        leading: Icon(Icons.location_city_rounded, color: context.studyTeal),
        title: Text(
          city.name,
          style: TextStyle(
            color: context.studyInk,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(city.region),
        trailing: Icon(Icons.chevron_right_rounded, color: context.studyTeal),
      ),
    ),
  );
}
