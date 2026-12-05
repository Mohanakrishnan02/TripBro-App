import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import '../widgets/google_logo.dart';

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
    ('💸', 'Budget-first planning', 'Set your spend first. Hostels, trains, food & local transit stay inside your cap.'),
    ('🎒', 'Built for solo travellers', 'One-person trips by default — safety tips, female-safe stays, and clear Bro Share costs.'),
    ('🤝', 'Find your community', 'Bro Circle buddies, open-to-all stranger trips, and Bro Impact skill-for-stay — connect before you go.'),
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
          const BrandMark(size: 132, elevated: true),
          const SizedBox(height: 16),
          const Wordmark(size: 42, tripColor: Colors.white, broColor: Brand.teal, showEyebrow: true),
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

/// Firebase phone OTP + email/password + Google, then profile setup.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  static const _tabPhone = 0;
  static const _tabEmail = 1;

  final phone = TextEditingController();
  final otp = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final name = TextEditingController();
  final eName = TextEditingController();
  final ePhone = TextEditingController();

  int method = _tabPhone;
  int stage = 0; // phone: 0 number, 1 otp, 2 profile | email: 0 form, 2 profile
  bool creatingAccount = false;
  bool hidePassword = true;
  bool busy = false;
  String? error;

  @override
  void dispose() {
    phone.dispose();
    otp.dispose();
    email.dispose();
    password.dispose();
    name.dispose();
    eName.dispose();
    ePhone.dispose();
    super.dispose();
  }

  AuthService get auth => context.read<AuthService>();

  AuthProfileSnapshot? _pendingGoogle;

  Future<void> _finishProfile() async {
    if (name.text.trim().isEmpty) {
      setState(() => error = 'Tell us your name');
      return;
    }
    if (eName.text.trim().isEmpty) {
      setState(() => error = 'Add your SOS contact name');
      return;
    }
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(ePhone.text.trim())) {
      setState(() => error = 'Enter a valid 10-digit SOS mobile');
      return;
    }
    final u = auth.user;
    final snap = _pendingGoogle ?? auth.profileSnapshot;
    final app = context.read<AppState>();
    final existing = app.profile;
    final digits = (u?.phoneNumber ?? '').replaceAll(RegExp(r'\D'), '');
    final fromAuth = digits.length >= 10 ? digits.substring(digits.length - 10) : '';
    final typedPhone = phone.text.trim();
    final localPhone = fromAuth.isNotEmpty
        ? fromAuth
        : (typedPhone.isNotEmpty ? typedPhone : existing.phone);
    final localEmail = snap.email.isNotEmpty
        ? snap.email
        : ((u?.email?.trim().isNotEmpty == true)
            ? u!.email!.trim()
            : (email.text.trim().isNotEmpty ? email.text.trim() : existing.email));
    try {
      await auth.updateDisplayName(name.text.trim());
    } catch (_) {}
    await app.saveProfile(existing
      ..uid = u?.uid ?? existing.uid
      ..name = name.text.trim()
      ..phone = localPhone
      ..email = localEmail
      ..photoUrl = snap.photoUrl.isNotEmpty ? snap.photoUrl : existing.photoUrl
      ..emergencyName = eName.text.trim()
      ..emergencyPhone = ePhone.text.trim()
      ..travelStyle = 'solo'
      ..signedIn = true);
  }

  Future<void> submit() async {
    setState(() {
      error = null;
      busy = true;
    });
    try {
      if (stage == 2) {
        await _finishProfile();
        return;
      }

      if (method == _tabPhone) {
        if (stage == 0) {
          if (!RegExp(r'^[6-9]\d{9}$').hasMatch(phone.text.trim())) {
            setState(() => error = 'Enter a valid 10-digit Indian mobile number');
            return;
          }
          await auth.sendPhoneOtp('+91${phone.text.trim()}');
          setState(() => stage = 1);
        } else if (stage == 1) {
          if (otp.text.trim().length < 6) {
            setState(() => error = 'Enter the 6-digit OTP from SMS');
            return;
          }
          await auth.verifyPhoneOtp(otp.text.trim());
          await _afterAuthSuccess();
        }
      } else {
        final mail = email.text.trim();
        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
          setState(() => error = 'Enter a valid email address');
          return;
        }
        if (password.text.length < 6) {
          setState(() => error = 'Password must be at least 6 characters');
          return;
        }
        if (creatingAccount) {
          await auth.createAccountWithEmail(email: mail, password: password.text);
        } else {
          await auth.signInWithEmail(email: mail, password: password.text);
        }
        await _afterAuthSuccess();
      }
    } catch (e) {
      setState(() => error = describeAuthError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  void _prefillProfileFields([AuthProfileSnapshot? snap]) {
    final app = context.read<AppState>();
    final p = app.profile;
    final s = snap ?? auth.profileSnapshot;
    if (name.text.isEmpty) {
      name.text = s.name.isNotEmpty ? s.name : p.name;
    }
    if (email.text.isEmpty && s.email.isNotEmpty) email.text = s.email;
    if (eName.text.isEmpty) eName.text = p.emergencyName;
    if (ePhone.text.isEmpty) ePhone.text = p.emergencyPhone;
    if (phone.text.isEmpty) {
      phone.text = s.phone.isNotEmpty ? s.phone : p.phone;
    }
  }

  /// Prefill from Google/Firebase; Gate shows ProfileSetup if SOS still missing.
  Future<void> _afterAuthSuccess([AuthProfileSnapshot? snap]) async {
    _pendingGoogle = snap;
    _prefillProfileFields(snap);
    final app = context.read<AppState>();
    final s = snap ?? auth.profileSnapshot;
    // Stash Google fields immediately (without marking complete).
    await app.saveProfile(app.profile
      ..uid = auth.user?.uid ?? app.profile.uid
      ..name = s.name.isNotEmpty ? s.name : (name.text.trim().isNotEmpty ? name.text.trim() : app.profile.name)
      ..email = s.email.isNotEmpty ? s.email : app.profile.email
      ..photoUrl = s.photoUrl.isNotEmpty ? s.photoUrl : app.profile.photoUrl
      ..phone = s.phone.isNotEmpty ? s.phone : app.profile.phone
      ..signedIn = false);
    // Only finish here if SOS already on file; otherwise Gate → ProfileSetupScreen.
    if (app.profile.isComplete) {
      await app.saveProfile(app.profile..signedIn = true);
      return;
    }
    if (mounted) setState(() => stage = 2);
  }

  Future<void> _google() async {
    setState(() {
      error = null;
      busy = true;
    });
    try {
      final snap = await auth.signInWithGoogle();
      await _afterAuthSuccess(snap);
      // Gate routes to ProfileSetup when auth.isSignedIn && !isComplete.
    } catch (e) {
      setState(() => error = describeAuthError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  Future<void> _forgotPassword() async {
    final mail = email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(mail)) {
      setState(() => error = 'Enter your email first, then tap Forgot password');
      return;
    }
    setState(() {
      busy = true;
      error = null;
    });
    try {
      await auth.sendPasswordReset(mail);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Password reset link sent to $mail')),
      );
    } catch (e) {
      setState(() => error = describeAuthError(e));
    } finally {
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authReady = context.watch<AuthService>().firebaseReady;
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(24), children: [
          const SizedBox(height: 16),
          const BrandMark(size: 112, elevated: true),
          const SizedBox(height: 16),
          const Wordmark(size: 38, showEyebrow: true),
          const SizedBox(height: 4),
          const Text(Brand.tagline, style: TextStyle(color: Brand.muted)),
          const SizedBox(height: 24),
          if (stage != 2) ...[
            SegmentedButton<int>(
              segments: const [
                ButtonSegment(value: _tabPhone, label: Text('Phone OTP'), icon: Icon(Icons.sms_outlined)),
                ButtonSegment(value: _tabEmail, label: Text('Email'), icon: Icon(Icons.email_outlined)),
              ],
              selected: {method},
              onSelectionChanged: busy
                  ? null
                  : (s) => setState(() {
                        method = s.first;
                        stage = 0;
                        error = null;
                      }),
            ),
            const SizedBox(height: 20),
          ],
          if (stage == 0 && method == _tabPhone) ...[
            const Text('Sign in with mobile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 12),
            TextField(
              controller: phone,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              enabled: !busy,
              decoration: const InputDecoration(labelText: 'Mobile number', prefixText: '+91 '),
            ),
          ],
          if (stage == 1 && method == _tabPhone) ...[
            Text('Enter the OTP sent to +91 ${phone.text}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 12),
            TextField(
              controller: otp,
              keyboardType: TextInputType.number,
              maxLength: 6,
              enabled: !busy,
              decoration: const InputDecoration(labelText: '6-digit OTP'),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () async {
                      setState(() {
                        busy = true;
                        error = null;
                      });
                      try {
                        await auth.sendPhoneOtp('+91${phone.text.trim()}');
                      } catch (e) {
                        setState(() => error = describeAuthError(e));
                      } finally {
                        if (mounted) setState(() => busy = false);
                      }
                    },
              child: const Text('Resend OTP'),
            ),
          ],
          if (stage == 0 && method == _tabEmail) ...[
            Text(creatingAccount ? 'Create account' : 'Sign in with email',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 12),
            TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              enabled: !busy,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email_outlined)),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: password,
              obscureText: hidePassword,
              enabled: !busy,
              autofillHints: [creatingAccount ? AutofillHints.newPassword : AutofillHints.password],
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  onPressed: () => setState(() => hidePassword = !hidePassword),
                  icon: Icon(hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: busy ? null : _forgotPassword,
                child: const Text('Forgot password?'),
              ),
            ),
            TextButton(
              onPressed: busy
                  ? null
                  : () => setState(() {
                        creatingAccount = !creatingAccount;
                        error = null;
                      }),
              child: Text(creatingAccount ? 'Already have an account? Sign in' : 'New here? Create account'),
            ),
          ],
          if (stage == 2) ...[
            const Text('Finish your profile', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Brand.ink)),
            const SizedBox(height: 4),
            const Text('Name + SOS are required before you can use TripBro.', style: TextStyle(color: Brand.muted)),
            const SizedBox(height: 12),
            TextField(controller: name, enabled: !busy, decoration: const InputDecoration(labelText: 'Your name *')),
            const SizedBox(height: 12),
            TextField(controller: eName, enabled: !busy, decoration: const InputDecoration(labelText: 'SOS contact name *')),
            const SizedBox(height: 12),
            TextField(
              controller: ePhone,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              enabled: !busy,
              decoration: const InputDecoration(labelText: 'SOS contact mobile *', prefixText: '+91 '),
            ),
          ],
          if (error != null) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(error!, style: const TextStyle(color: Brand.danger))),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: busy ? null : submit,
            child: busy
                ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                : Text(
                    stage == 2
                        ? 'Start planning'
                        : method == _tabPhone
                            ? (stage == 0 ? 'Send OTP' : 'Verify OTP')
                            : (creatingAccount ? 'Create account' : 'Sign in'),
                  ),
          ),
          if (stage != 2) ...[
            const SizedBox(height: 16),
            const Row(children: [
              Expanded(child: Divider()),
              Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('or', style: TextStyle(color: Brand.muted))),
              Expanded(child: Divider()),
            ]),
            const SizedBox(height: 16),
            OutlinedButton(
              onPressed: busy || !authReady ? null : _google,
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Brand.ink,
                side: const BorderSide(color: Brand.border),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GoogleLogo(size: 20),
                  SizedBox(width: 12),
                  Text('Continue with Google', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                ],
              ),
            ),
          ],
          const SizedBox(height: 24),
          WarnBox(
            authReady
                ? 'Secured by Firebase Auth — Phone OTP, Email & Google (project paisaday). SMS quota is limited on the free plan.'
                : 'Firebase is still connecting. Check your network and rebuild if sign-in stays unavailable.',
            icon: Icons.verified_user_outlined,
            color: Brand.teal,
          ),
        ]),
      ),
    );
  }
}
