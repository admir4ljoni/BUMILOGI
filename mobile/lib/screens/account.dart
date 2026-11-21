import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth.dart';
import '../theme.dart';
import '../widgets/press_button.dart';

class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthState, Map<String, dynamic>?>((auth) => auth.user);

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.all(Space.screen),
          children: [
            Text(user?['name'] as String? ?? '', style: AppText.cardTitle),
            const SizedBox(height: Space.xs),
            Text(user?['email'] as String? ?? '', style: AppText.muted),
            const SizedBox(height: Space.xl),
            // main.dart goes back to Masuk once the token is gone.
            PressButton(
              label: 'Keluar',
              icon: Icons.logout,
              color: AppColors.white,
              onPressed: () => context.read<AuthState>().signOut(),
            ),
          ],
        ),
      ),
    );
  }
}
