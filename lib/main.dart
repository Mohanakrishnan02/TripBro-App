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
import 'screens/permissions_screen.dart';
import 'screens/profile_setup_screen.dart';
import 'screens/trips_screen.dart';
import 'services/auth_service.dart';
import 'services/deep_links.dart';
import 'services/location_service.dart';
import 'services/update_service.dart';
import 'state/app_state.dart';
import 'widgets/bro_bot_mark.dart';
import 'widgets/common.dart';
import 'widgets/update_banner.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final auth = AuthService();
  await auth.init();
  final state = AppState();
  await state.init();
  await _syncAuthSession(auth, state);

  final links = AppLinks();
  try {
    _consumeJoinUri(state, await links.getInitialLink());
  } catch (_) {}
  links.uriLinkStream.listen((uri) => _consumeJoinUri(state, uri));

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

/// Merge Firebase/Google fields into Hive. Home only after profile.isComplete.
Future<void> _syncAuthSession(AuthService auth, AppState state) async {
  if (auth.isSignedIn) {
    final snap = auth.profileSnapshot;
    final u = auth.user!;
    final p = state.profile
      ..uid = u.uid
      ..name = snap.name.isNotEmpty ? snap.name : state.profile.name
      ..email = snap.email.isNotEmpty ? snap.email : state.profile.email
      ..photoUrl = snap.photoUrl.isNotEmpty ? snap.photoUrl : state.profile.photoUrl
      ..phone = snap.phone.isNotEmpty ? snap.phone : state.profile.phone;
    // Only mark signed-in for the gate when SOS + name are complete.
    p.signedIn = p.isComplete;
    await state.saveProfile(p);
  } else if (state.profile.signedIn) {
    await state.signOut();
  }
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

/// Welcome → Sign in → Profile (name+SOS) → Home.
class _Gate extends StatefulWidget {
  const _Gate();

  @override
  State<_Gate> createState() => _GateState();
}

class _GateState extends State<_Gate> {
  bool welcomed = false;
  bool _listening = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_listening) return;
    _listening = true;
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    auth.addListener(() {
      if (!auth.isSignedIn && app.profile.signedIn) {
        app.signOut();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    final auth = context.watch<AuthService>();
    if (!app.ready) {
      return const Scaffold(
        body: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            BrandMark(size: 148, elevated: true),
            SizedBox(height: 20),
            Wordmark(size: 40, showEyebrow: true),
          ]),
        ),
      );
    }

    // Firebase session but incomplete profile → collect Google fields + SOS.
    if (auth.isSignedIn && !app.profile.isComplete) {
      return const ProfileSetupScreen();
    }

    // After profile: ask location / contacts / phone / SMS before home.
    if (auth.isSignedIn && app.profile.isComplete && !app.profile.permissionsAsked) {
      return const PermissionsScreen();
    }

    if (auth.isSignedIn && app.profile.isComplete && app.profile.permissionsAsked) {
      return HomeShell(pendingJoin: app.pendingJoinCode != null);
    }

    if (!welcomed) return WelcomeScreen(onContinue: () => setState(() => welcomed = true));
    return const SignInScreen();
  }
}

class HomeShell extends StatefulWidget {
  final bool pendingJoin;
  const HomeShell({super.key, this.pendingJoin = false});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int tab;
  UpdateCheckResult? _update;
  bool _bannerDismissed = false;

  @override
  void initState() {
    super.initState();
    tab = widget.pendingJoin ? 1 : 0;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkUpdateQuietly();
      _bootstrapLocation();
    });
  }

  Future<void> _bootstrapLocation() async {
    final city = await LocationService.nearestCity();
    if (!mounted || city == null) return;
    final app = context.read<AppState>();
    if (app.profile.homeCity != city.name) {
      await app.saveProfile(app.profile..homeCity = city.name);
    }
  }

  Future<void> _checkUpdateQuietly() async {
    final result = await UpdateService.check();
    if (!mounted) return;
    if (result.hasUpdate) {
      setState(() {
        _update = result;
        _bannerDismissed = false;
      });
    }
  }

  @override
  void didUpdateWidget(covariant HomeShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pendingJoin && tab != 1) {
      setState(() => tab = 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    final showBanner = _update != null && _update!.hasUpdate && !_bannerDismissed;
    return Scaffold(
      body: Column(children: [
        if (showBanner)
          UpdateBanner(
            result: _update!,
            onDismiss: () => setState(() => _bannerDismissed = true),
            onUpdate: () => startInAppUpdate(context, _update!),
          ),
        Expanded(
          child: IndexedStack(index: tab, children: [
            PlanScreen(onConfirmed: () => setState(() => tab = 2)),
            const DiscoverScreen(),
            const TripsScreen(),
            const MeScreen(),
          ]),
        ),
      ]),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const BroBotScreen())),
        icon: const BroBotMark(size: 28),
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
