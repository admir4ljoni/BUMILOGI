// The server emails a link; the teacher sets the new password on the website, then signs in here.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../theme.dart';
import '../widgets/error_text.dart';
import '../widgets/press_button.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key, this.email = ''});

  final String email; // carried over from Masuk so it needn't be typed twice

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final _email = TextEditingController(text: widget.email);
  bool _busy = false;
  bool _sent = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await context.read<AuthState>().requestPasswordReset(_email.text.trim());
      if (mounted) setState(() => _sent = true);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        top: false,
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(Space.screen),
            children: [
              const Text('Lupa kata sandi', style: AppText.title),
              const SizedBox(height: Space.lg),
              if (_sent) ...[
                Semantics(
                  liveRegion: true,
                  child: const Text(
                    'Cek email Anda (juga folder spam), lalu buat kata sandi baru di situs. '
                    'Setelah itu, masuk lagi di aplikasi ini.',
                    style: AppText.body,
                  ),
                ),
                const SizedBox(height: Space.lg),
                PressButton(label: 'Kembali ke Masuk', onPressed: () => Navigator.of(context).pop()),
              ] else ...[
                const Text('Tulis email akun Anda. Kami kirim tautan untuk membuat kata sandi baru.', style: AppText.body),
                const SizedBox(height: Space.lg),
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: validateEmail,
                ),
                if (_error != null) ...[
                  const SizedBox(height: Space.md),
                  ErrorText(_error!),
                ],
                const SizedBox(height: Space.lg),
                PressButton(label: _busy ? 'Mengirim…' : 'Kirim tautan', busy: _busy, onPressed: _submit),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
