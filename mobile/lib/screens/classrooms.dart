// Kelas saya, the home screen. ponytail: an empty placeholder until task 25 lists the classrooms.
import 'package:material_ui/material_ui.dart';

import '../theme.dart';
import 'account.dart';

class ClassroomsScreen extends StatelessWidget {
  const ClassroomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelas saya'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_circle_outlined),
            tooltip: 'Akun',
            onPressed: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const AccountScreen())),
          ),
        ],
      ),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(Space.screen),
          child: Text('Belum ada kelas.', style: AppText.muted, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
