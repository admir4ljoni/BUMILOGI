import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets/error_text.dart';
import '../widgets/press_button.dart';

// MainActivity.kt answers this: it opens a link in the phone's browser.
const _browser = MethodChannel('bumilogi/browser');

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _hidePassword = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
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
      // Signed in right away (no email check); main.dart then shows Kelas saya.
      await context.read<AuthState>().signUp(_name.text.trim(), _email.text.trim(), _password.text);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _openPage(String path) {
    final baseUrl = context.read<AuthState>().api.baseUrl;
    _browser.invokeMethod<bool>('open', '$baseUrl$path');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.all(Space.screen),
              children: [
                const Text('Daftar', style: AppText.title),
                const SizedBox(height: Space.sm),
                const Text('Akun untuk guru. Data anak hanya dipakai untuk penelitian.', style: AppText.muted),
                const SizedBox(height: Space.lg),
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Nama Anda'),
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  textInputAction: TextInputAction.next,
                  validator: (value) => (value ?? '').trim().isEmpty ? 'Isi nama Anda.' : null,
                ),
                const SizedBox(height: Space.md),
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
                    helperText: 'Minimal 8 karakter.',
                    suffixIcon: IconButton(
                      icon: Icon(_hidePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      tooltip: _hidePassword ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                      onPressed: () => setState(() => _hidePassword = !_hidePassword),
                    ),
                  ),
                  obscureText: _hidePassword,
                  autofillHints: const [AutofillHints.newPassword],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: validateNewPassword,
                ),
                if (_error != null) ...[
                  const SizedBox(height: Space.md),
                  ErrorText(_error!),
                ],
                const SizedBox(height: Space.lg),
                PressButton(label: _busy ? 'Mendaftar…' : 'Daftar', busy: _busy, onPressed: _submit),
                const SizedBox(height: Space.md),
                const Text('Dengan mendaftar, Anda menyetujui:', style: AppText.muted),
                Wrap(
                  children: [
                    TextButton(onPressed: () => _openPage('/ketentuan'), child: const Text('Ketentuan layanan')),
                    TextButton(onPressed: () => _openPage('/privasi'), child: const Text('Kebijakan privasi')),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
