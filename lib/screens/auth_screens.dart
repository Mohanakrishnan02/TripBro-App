import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Welcome: logo + three intro cards, then Continue.
class WelcomeScreen extends StatefulWidget {
  final VoidCallback onContinue;
  const WelcomeScreen({super.key, required this.onContinue});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final controller = PageController();
  int page = 0;

  static const cards = [
    ('🇮🇳', 'India + international', 'Budget & solo trips across India and nearby countries — flights, hostels, caps.'),
    ('🏡', 'Stays & Impact', 'Hostel filters, free cancel — or Bro Impact skill-for-stay like Volunteer Yatra.'),
    ('🔗', 'Stranger trips', 'Publish a join URL, post it anywhere, and let new travellers request a seat safely.'),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = page == cards.length - 1;
    return Scaffold(
      backgroundColor: Brand.ink,
      body: SafeArea(
        child: Column(children: [
          const SizedBox(height: 24),
          const BrandMark(size: 96),
          const SizedBox(height: 12),
          const Wordmark(size: 40, tripColor: Colors.white, broColor: Brand.teal, showEyebrow: true),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(Brand.tagline, textAlign: TextAlign.center, style: TextStyle(color: Colors.white70)),
          ),
          Expanded(
            child: PageView.builder(
              controller: controller,
              itemCount: cards.length,
              onPageChanged: (i) => setState(() => page = i),
              itemBuilder: (_, i) {
                final c = cards[i];
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Container(
                    decoration: BoxDecoration(color: Brand.sand, borderRadius: BorderRadius.circular(32)),
                    padding: const EdgeInsets.all(28),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(c.$1, style: const TextStyle(fontSize: 72)),
                      const SizedBox(height: 16),
                      Text(c.$2, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Brand.ink)),
                      const SizedBox(height: 10),
                      Text(c.$3, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, height: 1.4, color: Brand.muted)),
                    ]),
                  ),
                );
              },
            ),
          ),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            for (var i = 0; i < cards.length; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.all(4),
                height: 8,
                width: i == page ? 24 : 8,
                decoration: BoxDecoration(color: i == page ? Brand.coral : Colors.white24, borderRadius: BorderRadius.circular(8)),
              ),
          ]),
          Padding(
            padding: const EdgeInsets.all(24),
            child: FilledButton(
              onPressed: () => last
                  ? widget.onContinue()
                  : controller.nextPage(duration: const Duration(milliseconds: 250), curve: Curves.easeOut),
              child: Text(last ? 'Continue' : 'Next'),
            ),
          ),
        ]),
      ),
    );
  }
}

/// Phone OTP sign-in + profile setup.
///
/// DEMO MODE: real MSG91 OTP / Google sign-in need the TripBro API. Until then
/// any 10-digit number works and the OTP is [demoOtp].
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  static const demoOtp = '123456';

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final phone = TextEditingController();
  final otp = TextEditingController();
  final name = TextEditingController();
  final eName = TextEditingController();
  final ePhone = TextEditingController();
  int stage = 0; // 0 phone, 1 otp, 2 profile
  String? error;

  @override
  void dispose() {
    phone.dispose();
    otp.dispose();
    name.dispose();
    eName.dispose();
    ePhone.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() => error = null);
    if (stage == 0) {
      if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone.text.trim())) {
        setState(() => error = 'Enter a valid 10-digit Indian mobile number');
        return;
      }
      setState(() => stage = 1);
    } else if (stage == 1) {
      if (otp.text.trim() != SignInScreen.demoOtp) {
        setState(() => error = 'Wrong OTP (demo OTP is ${SignInScreen.demoOtp})');
        return;
      }
      setState(() => stage = 2);
    } else {
      if (name.text.trim().isEmpty) {
        setState(() => error = 'Tell us your name');
        return;
      }
      final app = context.read<AppState>();
      await app.saveProfile(app.profile
        ..name = name.text.trim()
        ..phone = phone.text.trim()
        ..emergencyName = eName.text.trim()
        ..emergencyPhone = ePhone.text.trim()
        ..signedIn = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 16),
          const BrandMark(size: 72),
          const SizedBox(height: 12),
          const Wordmark(size: 36, showEyebrow: true),
          const SizedBox(height: 4),
          const Text(Brand.tagline, style: TextStyle(color: Brand.muted)),
          const SizedBox(height: 32),
          if (stage == 0) ...[
            const Text('Sign in with your mobile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
            ),
          ],
          if (stage == 1) ...[
            Text('Enter the OTP sent to +91 ${phone.text}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 12),
            TextField(controller: otp, keyboardType: TextInputType.number, maxLength: 6, decoration: const InputDecoration(labelText: '6-digit OTP')),
          ],
          if (stage == 2) ...[
            const Text('Set up your profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 12),
            TextField(controller: name, decoration: const InputDecoration(labelText: 'Your name')),
            const SizedBox(height: 12),
            TextField(controller: eName, decoration: const InputDecoration(labelText: 'SOS contact name (optional)')),
            const SizedBox(height: 12),
            TextField(controller: ePhone, keyboardType: TextInputType.phone, maxLength: 10, decoration: const InputDecoration(labelText: 'SOS contact mobile (optional)', prefixText: '+91 ')),
          ],
          if (error != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(error!, style: const TextStyle(color: Brand.danger))),
          const SizedBox(height: 8),
          FilledButton(onPressed: submit, child: Text(stage == 0 ? 'Send OTP' : stage == 1 ? 'Verify' : 'Start planning')),
          const SizedBox(height: 24),
          const WarnBox('Demo mode: real SMS OTP, Google sign-in and email login switch on when the TripBro API is connected.',
              icon: Icons.info_outline, color: Brand.teal),
        ]),
      ),
    );
  }
}
