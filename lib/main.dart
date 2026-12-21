import 'package:material_ui/material_ui.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'screens/account_screen.dart';
import 'screens/chat_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/explore_screen.dart';
import 'screens/saved_screen.dart';
import 'services/plan_service.dart';
import 'services/study_controller.dart';
import 'services/weather_service.dart';
import 'widgets/study_widgets.dart';
import 'theme/study_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = PlanService();
  await store.initialize();
  final controller = StudyController(WeatherService(http.Client()), store);
  runApp(
    ChangeNotifierProvider.value(value: controller, child: StudyWindowApp()),
  );
  await controller.start();
}

class StudyWindowApp extends StatefulWidget {
  const StudyWindowApp({super.key});

  @override
  State<StudyWindowApp> createState() => _StudyWindowAppState();
}

class _StudyWindowAppState extends State<StudyWindowApp> {
  ThemeMode mode = ThemeMode.dark;

  void toggleTheme() => setState(() {
    mode = mode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  });

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Study Window',
    debugShowCheckedModeBanner: false,
    theme: buildStudyTheme(Brightness.light),
    darkTheme: buildStudyTheme(Brightness.dark),
    themeMode: mode,
    home: StudyShell(onToggleTheme: toggleTheme),
  );
}

class StudyShell extends StatefulWidget {
  const StudyShell({super.key, this.onToggleTheme});
  final VoidCallback? onToggleTheme;
  @override
  State<StudyShell> createState() => _StudyShellState();
}

class _StudyShellState extends State<StudyShell> {
  int index = 0;
  void go(int next) => setState(() => index = next);
  Widget fade(int page, Widget child) => AnimatedOpacity(
    opacity: index == page ? 1 : 0,
    duration: Duration(milliseconds: 220),
    child: child,
  );
  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 760),
          child: Column(
            children: [
              _BrandHeader(onToggleTheme: widget.onToggleTheme),
              Expanded(
                child: IndexedStack(
                  index: index,
                  children: [
                    fade(0, DashboardScreen(openExplore: () => go(1))),
                    fade(
                      1,
                      ExploreScreen(
                        onSelect: (city) {
                          context.read<StudyController>().refresh(city);
                          go(0);
                        },
                      ),
                    ),
                    fade(2, SavedScreen(openDashboard: () => go(0))),
                    fade(3, AccountScreen()),
                    fade(
                      4,
                      ChatScreen(
                        active: index == 4,
                        onOpenAccount: () => go(3),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: index,
      onDestinationSelected: go,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard_rounded),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.travel_explore_rounded),
          label: 'Explore',
        ),
        NavigationDestination(
          icon: Icon(Icons.bookmark_border_rounded),
          selectedIcon: Icon(Icons.bookmark_rounded),
          label: 'Saved',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Account',
        ),
        NavigationDestination(
          icon: Icon(Icons.forum_outlined),
          selectedIcon: Icon(Icons.forum_rounded),
          label: 'Chat',
        ),
      ],
    ),
  );
}

class _BrandHeader extends StatelessWidget {
  const _BrandHeader({this.onToggleTheme});
  final VoidCallback? onToggleTheme;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
    child: Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: context.studyTeal,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            Icons.wb_twilight_rounded,
            color: Theme.of(context).colorScheme.onPrimary,
            size: 25,
          ),
        ),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Study Window',
            style: TextStyle(
              color: context.studyInk,
              fontWeight: FontWeight.w800,
              fontSize: 20,
              letterSpacing: -.7,
            ),
          ),
        ),
        if (MediaQuery.sizeOf(context).width >= 460)
          Container(
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'CAMPUS PLANNER',
              style: TextStyle(
                color: context.studyTeal,
                fontSize: 9,
                fontWeight: FontWeight.w800,
                letterSpacing: .8,
              ),
            ),
          ),
        if (onToggleTheme != null)
          IconButton(
            tooltip: Theme.of(context).brightness == Brightness.dark
                ? 'Switch to light theme'
                : 'Switch to dark theme',
            onPressed: onToggleTheme,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
          ),
      ],
    ),
  );
}
