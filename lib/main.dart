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
import 'services/update_service.dart';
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

  // Capture join links even before sign-in (Welcome / Auth screens).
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

Future<void> _syncAuthSession(AuthService auth, AppState state) async {
  if (auth.isSignedIn) {
    final snap = auth.profileSnapshot;
    final u = auth.user!;
    await state.saveProfile(state.profile
      ..uid = u.uid
      ..name = snap.name.isNotEmpty ? snap.name : state.profile.name
      ..email = snap.email.isNotEmpty ? snap.email : state.profile.email
      ..photoUrl = snap.photoUrl.isNotEmpty ? snap.photoUrl : state.profile.photoUrl
      ..phone = snap.phone.isNotEmpty ? snap.phone : state.profile.phone
      ..signedIn = true);
  } else if (state.profile.signedIn) {
    // Firebase session gone — clear local signed-in flag so gate shows Sign in.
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

/// Welcome → Sign in → Home (Plan · Discover · Trips · Me).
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
    final signedIn = auth.isSignedIn || app.profile.signedIn;
    if (signedIn) return HomeShell(pendingJoin: app.pendingJoinCode != null);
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
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkUpdateQuietly());
  }

  Future<void> _checkUpdateQuietly() async {
    final result = await UpdateService.check();
    if (!mounted || !result.hasUpdate) return;
    setState(() {
      _update = result;
      _bannerDismissed = false;
    });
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
            onUpdate: () => UpdateService.openLatest(apkUrl: _update!.apkUrl),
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
