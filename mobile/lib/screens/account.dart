// Akun: who is signed in, links to the website, and Keluar. A tab of the home screen.
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../auth.dart';
import '../browser.dart';
import '../theme.dart';
import '../widgets/load_states.dart';
import '../widgets/press_button.dart';

class AccountTab extends StatelessWidget {
  const AccountTab({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<AuthState, Map<String, dynamic>?>((auth) => auth.user);
    final name = user?['name'] as String? ?? '';
    final email = user?['email'] as String? ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: ListView(
        padding: const EdgeInsets.all(Space.screen),
        children: [
          Container(
            padding: const EdgeInsets.all(Space.screen),
            decoration: BoxDecoration(color: tint(AppColors.purple), borderRadius: BorderRadius.circular(Radii.card)),
            child: Row(
              children: [
                ExcludeSemantics(
                  child: Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.purple,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.ink, width: Lift.edgeWidth),
                    ),
                    child: Text(
                      name.isEmpty ? '?' : name.characters.first.toUpperCase(),
                      style: AppText.title.copyWith(fontSize: 26),
                    ),
                  ),
                ),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name, style: AppText.cardTitle),
                      const SizedBox(height: Space.xs),
                      Text(email, style: AppText.muted.copyWith(color: AppColors.ink)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: Space.lg),
          const Text('Tentang BUMILOGI', style: AppText.cardTitle),
          const SizedBox(height: Space.sm),
          _LinkRow(icon: Icons.public, label: 'Situs BUMILOGI', onTap: () => openWebPage(context, '/')),
          const Divider(height: 1),
          _LinkRow(icon: Icons.lock_outline, label: 'Kebijakan privasi', onTap: () => openWebPage(context, '/privasi')),
          const Divider(height: 1),
          _LinkRow(
            icon: Icons.description_outlined,
            label: 'Ketentuan layanan',
            onTap: () => openWebPage(context, '/ketentuan'),
          ),
          const SizedBox(height: Space.xl),
          // main.dart goes back to Masuk once the token is gone.
          Center(
            child: PressButton(
              label: 'Keluar',
              icon: Icons.logout,
              color: AppColors.white,
              onPressed: () => context.read<AuthState>().signOut(),
            ),
          ),
          const SizedBox(height: Space.xl),
          const LooseTiles(size: 28),
        ],
      ),
    );
  }
}

class _LinkRow extends StatelessWidget {
  const _LinkRow({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      minTileHeight: 56,
      leading: Icon(icon, color: AppColors.ink),
      title: Text(label, style: AppText.body),
      trailing: const Icon(Icons.open_in_new, size: 20, color: AppColors.inkMuted),
      onTap: onTap,
    );
  }
}
