import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'core/theme.dart';
import 'screens/auth_screens.dart';
import 'screens/bro_bot_screen.dart';
import 'screens/discover_screen.dart';
import 'screens/me_screen.dart';
import 'screens/plan_screen.dart';
import 'screens/trips_screen.dart';
import 'services/auth_service.dart';
import 'services/deep_links.dart';
import 'state/app_state.dart';
import 'widgets/common.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthService();
  await auth.init();
  final state = AppState();
  await state.init();
  // Restore local signed-in flag if Firebase session is still active.
  if (auth.isSignedIn && !state.profile.signedIn) {
    final u = auth.user!;
    final digits = (u.phoneNumber ?? '').replaceAll(RegExp(r'\D'), '');
    await state.saveProfile(state.profile
      ..uid = u.uid
      ..name = u.displayName ?? state.profile.name
      ..email = u.email ?? state.profile.email
      ..phone = digits.length >= 10 ? digits.substring(digits.length - 10) : state.profile.phone
      ..signedIn = true);
  }
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: auth),
        ChangeNotifierProvider.value(value: state),
      ],
      child: const TripBroApp(),
    ),
  );
}

void _consumeJoinUri(AppState state, Uri? uri) {
  if (uri == null) return;
  final code = DeepLinks.parseJoinCode(uri.toString()) ??
      (uri.host == 'join' && uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null) ??
      (uri.pathSegments.length >= 2 && uri.pathSegments.first == 'join' ? uri.pathSegments[1] : null);
  if (code != null && code.isNotEmpty) state.setPendingJoinCode(code);
}

class TripBroApp extends StatelessWidget {
  const TripBroApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'TripBro',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: const _Gate(),
      );
}

/// Welcome → Sign in → Home (Plan · Discover · Trips · Me).
class _Gate extends StatefulWidget {
  const _Gate();

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  bool welcomed = false;

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    if (!app.ready) {
      return const Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            BrandMark(size: 96),
            SizedBox(height: 12),
            Wordmark(size: 36, showEyebrow: true),
          ]),
        ),
      );
    }
    if (app.profile.signedIn) return const HomeShell();
    if (!welcomed) return WelcomeScreen(onContinue: () => setState(() => welcomed = true));
    return const SignInScreen();
  }
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  StreamSubscription<Uri>? _linkSub;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final app = context.read<AppState>();
      final links = AppLinks();
      links.getInitialLink().then((uri) {
        _consumeJoinUri(app, uri);
        if (app.pendingJoinCode != null && mounted) setState(() => tab = 1);
      });
      _linkSub = links.uriLinkStream.listen((uri) {
        _consumeJoinUri(app, uri);
        if (app.pendingJoinCode != null && mounted) setState(() => tab = 1);
      });
    });
  }

  @override
  void dispose() {
    _linkSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: tab, children: [
        PlanScreen(onConfirmed: () => setState(() => tab = 2)),
        const DiscoverScreen(),
        const TripsScreen(),
        const MeScreen(),
      ]),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BroBotScreen())),
        icon: const Icon(Icons.smart_toy_outlined),
        label: const Text('BroBot'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: 'Plan'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Discover'),
          NavigationDestination(icon: Icon(Icons.luggage_outlined), selectedIcon: Icon(Icons.luggage), label: 'Trips'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Me'),
        ],
      ),
    );
  }
}
