import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets/error_text.dart';
import '../widgets/press_button.dart';
import 'forgot_password.dart';
import 'sign_up.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // On success the app switches to Kelas saya by itself (see main.dart).
      await context.read<AuthState>().signIn(_email.text.trim(), _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reason = context.select<AuthState, String?>((auth) => auth.signedOutReason);

    return Scaffold(
      body: SafeArea(
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.all(Space.screen),
              children: [
                const SizedBox(height: Space.lg),
                Text('BUMILOGI Guru', style: AppText.label.copyWith(color: AppColors.orangeDeep)),
                const SizedBox(height: Space.sm),
                const Text('Masuk', style: AppText.title),
                const SizedBox(height: Space.sm),
                const Text('Catat jawaban anak dan lihat kemajuan kelas Anda.', style: AppText.muted),
                if (reason != null) ...[
                  const SizedBox(height: Space.md),
                  ErrorText(reason),
                ],
                const SizedBox(height: Space.lg),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: validateEmail,
                ),
                const SizedBox(height: Space.md),
                TextFormField(
                  controller: _password,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi',
                    suffixIcon: IconButton(
                      icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _hidePassword ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                      onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  obscureText: _hidePassword,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: validatePassword,
                ),
                if (_error != null) ...[
                  const SizedBox(height: Space.md),
                  ErrorText(_error!),
                ],
                const SizedBox(height: Space.lg),
                PressButton(label: _busy ? 'Memeriksa…' : 'Masuk', busy: _busy, onPressed: _submit),
                const SizedBox(height: Space.sm),
                Align(
                  child: TextButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => ForgotPasswordScreen(email: _email.text.trim())),
                    ),
                    child: const Text('Lupa kata sandi?'),
                  ),
                ),
                const Divider(height: Space.xl),
                const Text('Belum punya akun?', style: AppText.muted, textAlign: TextAlign.center),
                const SizedBox(height: Space.sm),
                PressButton(
                  label: 'Daftar sebagai guru',
                  color: AppColors.white,
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SignUpScreen())),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
