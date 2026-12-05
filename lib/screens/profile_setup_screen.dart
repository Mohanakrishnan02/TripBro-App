import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/auth_service.dart';
import '../services/permissions_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Forced after Google / phone / email — collect name + SOS before home.
class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final name = TextEditingController();
  final phone = TextEditingController();
  final eName = TextEditingController();
  final ePhone = TextEditingController();
  bool busy = false;
  String? error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prefill());
  }

  void _prefill() {
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    final snap = auth.profileSnapshot;
    final p = app.profile;
    name.text = snap.name.isNotEmpty ? snap.name : p.name;
    phone.text = snap.phone.isNotEmpty ? snap.phone : p.phone;
    eName.text = p.emergencyName;
    ePhone.text = p.emergencyPhone;
    // Persist Google email/photo immediately so Me isn’t empty while SOS is filled.
    if (snap.email.isNotEmpty || snap.photoUrl.isNotEmpty || snap.name.isNotEmpty) {
      app.saveProfile(p
        ..uid = auth.user?.uid ?? p.uid
        ..name = name.text.trim().isNotEmpty ? name.text.trim() : p.name
        ..email = snap.email.isNotEmpty ? snap.email : p.email
        ..photoUrl = snap.photoUrl.isNotEmpty ? snap.photoUrl : p.photoUrl
        ..phone = phone.text.trim().isNotEmpty ? phone.text.trim() : p.phone
        ..signedIn = false);
    }
    setState(() {});
  }

  @override
  void dispose() {
    name.dispose();
    phone.dispose();
    eName.dispose();
    ePhone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final n = name.text.trim();
    final sosName = eName.text.trim();
    final sosPhone = ePhone.text.trim();
    if (n.isEmpty) {
      setState(() => error = 'Your name is required');
      return;
    }
    if (sosName.isEmpty) {
      setState(() => error = 'Add an SOS contact name');
      return;
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(sosPhone)) {
      setState(() => error = 'Enter a valid 10-digit SOS mobile');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    final auth = context.read<AuthService>();
    final app = context.read<AppState>();
    final snap = auth.profileSnapshot;
    final p = app.profile;
    try {
      await auth.updateDisplayName(n);
    } catch (_) {}
    await app.saveProfile(p
      ..uid = auth.user?.uid ?? p.uid
      ..name = n
      ..phone = phone.text.trim().isNotEmpty ? phone.text.trim() : (snap.phone.isNotEmpty ? snap.phone : p.phone)
      ..email = snap.email.isNotEmpty ? snap.email : p.email
      ..photoUrl = snap.photoUrl.isNotEmpty ? snap.photoUrl : p.photoUrl
      ..emergencyName = sosName
      ..emergencyPhone = sosPhone
      ..travelStyle = 'solo'
      ..openToBuddies = true
      ..signedIn = true);
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthService>();
    final snap = auth.profileSnapshot;
    final photo = snap.photoUrl.isNotEmpty ? snap.photoUrl : context.watch<AppState>().profile.photoUrl;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const BrandMark(size: 88, elevated: true),
            const SizedBox(height: 16),
            const Text('Almost there', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 6),
            const Text('We pull your Google details automatically. Add your SOS contact so TripBro can help if something goes wrong.',
                style: TextStyle(color: Brand.muted, height: 1.35)),
            const SizedBox(height: 20),
            if (photo.isNotEmpty || snap.email.isNotEmpty)
              SectionCard(
                child: Row(children: [
                  if (photo.isNotEmpty)
                    CircleAvatar(radius: 28, backgroundImage: NetworkImage(photo))
                  else
                    CircleAvatar(
                      radius: 28,
                      backgroundColor: Brand.ink,
                      child: Text(
                        (name.text.isEmpty ? '?' : name.text[0]).toUpperCase(),
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                      ),
                    ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(name.text.isEmpty ? 'From Google' : name.text, style: const TextStyle(fontWeight: FontWeight.w900)),
                      if (snap.email.isNotEmpty) Text(snap.email, style: const TextStyle(color: Brand.muted)),
                    ]),
                  ),
                ]),
              ),
            const SizedBox(height: 16),
            TextField(
              controller: name,
              enabled: !busy,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Your name *', prefixIcon: Icon(Icons.person_outline)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              enabled: !busy,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(labelText: 'Your mobile (optional)', prefixText: '+91 '),
            ),
            const SizedBox(height: 8),
            const Text('SOS contact (required)', style: TextStyle(fontWeight: FontWeight.w800, color: Brand.ink)),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: busy
                  ? null
                  : () async {
                      final picked = await PermissionsService.pickSosContact();
                      if (picked == null || !mounted) return;
                      final (n, ph) = picked;
                      setState(() {
                        if (n.isNotEmpty) eName.text = n;
                        if (ph.length == 10) ePhone.text = ph;
                        error = ph.length == 10 ? null : 'Contact has no valid 10-digit mobile — type it below';
                      });
                    },
              icon: const Icon(Icons.contacts_outlined),
              label: const Text('Pick SOS from contacts'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: eName,
              enabled: !busy,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'SOS contact name *', prefixIcon: Icon(Icons.shield_outlined)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ePhone,
              enabled: !busy,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(labelText: 'SOS mobile *', prefixText: '+91 '),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(error!, style: const TextStyle(color: Brand.danger, fontWeight: FontWeight.w700)),
              ),
            FilledButton(
              onPressed: busy ? null : _save,
              child: busy
                  ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Text('Save & start TripBro'),
            ),
            const SizedBox(height: 12),
            const WarnBox(
              'Required once: name + SOS. Next you’ll allow location, contacts, call and SMS — then TripBro opens.',
              icon: Icons.info_outline,
              color: Brand.teal,
            ),
          ],
        ),
      ),
    );
  }
}
