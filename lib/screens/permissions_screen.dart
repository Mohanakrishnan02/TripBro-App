import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/location_service.dart';
import '../services/permissions_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Shown once after profile/SOS — request location, contacts, phone, SMS before home.
class PermissionsScreen extends StatefulWidget {
  const PermissionsScreen({super.key});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> {
  Map<Permission, PermissionStatus> status = {};
  bool busy = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _refresh());
  }

  Future<void> _refresh() async {
    final s = await PermissionsService.current();
    if (mounted) setState(() => status = s);
  }

  Future<void> _allowAll() async {
    setState(() => busy = true);
    final s = await PermissionsService.requestAll();
    // Warm location after grant so Discover opens ready.
    if (s[Permission.locationWhenInUse]?.isGranted == true || s[Permission.location]?.isGranted == true) {
      final city = await LocationService.nearestCity();
      if (mounted && city != null) {
        final app = context.read<AppState>();
        await app.saveProfile(app.profile..homeCity = city.name);
      }
    }
    if (!mounted) return;
    final app = context.read<AppState>();
    await app.saveProfile(app.profile..permissionsAsked = true);
    if (!mounted) return;
    setState(() {
      status = s;
      busy = false;
    });
  }

  Future<void> _pickSos() async {
    final picked = await PermissionsService.pickSosContact();
    if (picked == null || !mounted) return;
    final app = context.read<AppState>();
    final (n, ph) = picked;
    await app.saveProfile(app.profile
      ..emergencyName = n.isNotEmpty ? n : app.profile.emergencyName
      ..emergencyPhone = ph.length == 10 ? ph : app.profile.emergencyPhone);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ph.length == 10 ? 'SOS set to $n · $ph' : 'Picked $n — add a mobile number on Me if missing')),
    );
    await _refresh();
  }

  Future<void> _continue() async {
    setState(() => busy = true);
    final app = context.read<AppState>();
    // Ensure we at least prompted once.
    if (status.isEmpty || status.values.every((v) => v.isDenied)) {
      await _allowAll();
      return;
    }
    await app.saveProfile(app.profile..permissionsAsked = true);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final app = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const BrandMark(size: 88, elevated: true),
            const SizedBox(height: 16),
            const Text('Allow access', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 6),
            const Text(
              'TripBro needs these once so budget places, SOS, and emergency help work as soon as you enter the app.',
              style: TextStyle(color: Brand.muted, height: 1.35),
            ),
            const SizedBox(height: 20),
            for (final p in PermissionsService.needed) ...[
              _PermTile(
                permission: p,
                status: status[p] ?? PermissionStatus.denied,
                onRequest: busy
                    ? null
                    : () async {
                        setState(() => busy = true);
                        await p.request();
                        await _refresh();
                        if (mounted) setState(() => busy = false);
                      },
              ),
              const SizedBox(height: 10),
            ],
            SectionCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('SOS from contacts', style: TextStyle(fontWeight: FontWeight.w900, color: Brand.ink)),
                const SizedBox(height: 4),
                Text(
                  app.profile.emergencyPhone.isEmpty
                      ? 'Pick a trusted contact for emergencies.'
                      : 'Current SOS: ${app.profile.emergencyName} · ${app.profile.emergencyPhone}',
                  style: const TextStyle(color: Brand.muted),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: busy ? null : _pickSos,
                  icon: const Icon(Icons.contacts_outlined),
                  label: const Text('Pick SOS from contacts'),
                ),
              ]),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: busy ? null : _allowAll,
              child: busy
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Allow all & continue'),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: busy ? null : _continue,
              child: const Text('Continue with selected access'),
            ),
            const SizedBox(height: 8),
            const WarnBox(
              'You can change these later in phone Settings. Location unlocks Discover near you; contacts / call / SMS power SOS.',
              icon: Icons.info_outline,
              color: Brand.teal,
            ),
          ],
        ),
      ),
    );
  }
}

class _PermTile extends StatelessWidget {
  final Permission permission;
  final PermissionStatus status;
  final VoidCallback? onRequest;
  const _PermTile({required this.permission, required this.status, this.onRequest});

  @override
  Widget build(BuildContext context) {
    final ok = status.isGranted || status.isLimited;
    final icon = switch (permission) {
      Permission.locationWhenInUse || Permission.location => Icons.my_location,
      Permission.contacts => Icons.contacts_outlined,
      Permission.phone => Icons.call_outlined,
      Permission.sms => Icons.sms_outlined,
      _ => Icons.security,
    };
    return SectionCard(
      padding: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: (ok ? Brand.teal : Brand.coral).withValues(alpha: 0.15),
          child: Icon(icon, color: ok ? Brand.teal : Brand.coral),
        ),
        title: Text(PermissionsService.label(permission), style: const TextStyle(fontWeight: FontWeight.w800)),
        subtitle: Text(PermissionsService.reason(permission)),
        trailing: ok
            ? const Icon(Icons.check_circle, color: Brand.teal)
            : TextButton(onPressed: onRequest, child: const Text('Allow')),
      ),
    );
  }
}
