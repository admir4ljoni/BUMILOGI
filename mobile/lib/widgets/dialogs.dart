// The two questions the app asks: "what's the name?" (a bottom sheet) and "really delete?".
import 'package:material_ui/material_ui.dart';

import '../api.dart';
import '../theme.dart';
import 'error_text.dart';
import 'press_button.dart';

// Asks for a name and saves it with `onSave`; a failed save keeps the sheet open with the error.
// With `addAnother`, a successful save clears the field for the next name instead of closing
// (adding a whole class of children one after another).
Future<void> showNameSheet(
  BuildContext context, {
  required String title,
  required String label,
  required int maxLength,
  required Future<void> Function(String name) onSave,
  String initial = '',
  String? helper,
  bool addAnother = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true, // lets the sheet rise above the keyboard
    builder: (_) => _NameSheet(
      title: title,
      label: label,
      maxLength: maxLength,
      onSave: onSave,
      initial: initial,
      helper: helper,
      addAnother: addAnother,
    ),
  );
}

class _NameSheet extends StatefulWidget {
  const _NameSheet({
    required this.title,
    required this.label,
    required this.maxLength,
    required this.onSave,
    required this.initial,
    required this.helper,
    required this.addAnother,
  });

  final String title;
  final String label;
  final int maxLength;
  final Future<void> Function(String name) onSave;
  final String initial;
  final String? helper;
  final bool addAnother;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _name = TextEditingController(text: widget.initial);
  final _focus = FocusNode();
  final _form = GlobalKey<FormState>();
  bool _busy = false;
  String? _error;
  String? _added; // the last name saved, when adding several

  @override
  void dispose() {
    _name.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final name = _name.text.trim();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.onSave(name);
      if (!mounted) return;
      if (!widget.addAnother) return Navigator.of(context).pop();
      _name.clear();
      _focus.requestFocus(); // keep the keyboard up for the next name
      setState(() => _added = name);
    } on ApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: Form(
          key: _form,
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Space.screen),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(widget.title, style: AppText.cardTitle),
                const SizedBox(height: Space.lg),
                TextFormField(
                  controller: _name,
                  focusNode: _focus,
                  autofocus: true,
                  decoration: InputDecoration(labelText: widget.label, helperText: widget.helper),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _save(),
                  validator: (value) {
                    final name = (value ?? '').trim();
                    if (name.isEmpty) return 'Isi namanya dulu.';
                    if (name.length > widget.maxLength) return 'Maksimal ${widget.maxLength} karakter.';
                    return null;
                  },
                ),
                if (_added != null) ...[
                  const SizedBox(height: Space.md),
                  Row(
                    children: [
                      const Icon(Icons.check_circle_outline, size: 20, color: AppColors.greenDeep),
                      const SizedBox(width: Space.sm),
                      Expanded(child: Text('$_added ditambahkan. Tulis nama berikutnya.', style: AppText.muted)),
                    ],
                  ),
                ],
                if (_error != null) ...[const SizedBox(height: Space.md), ErrorText(_error!)],
                const SizedBox(height: Space.lg),
                PressButton(label: 'Simpan', busy: _busy, onPressed: _save),
                if (widget.addAnother && _added != null)
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Selesai')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// True when the teacher confirms. `message` says exactly what will be lost.
Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String message,
  String action = 'Hapus',
}) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Batal')),
        PressButton(
          label: action,
          icon: Icons.delete_outline,
          color: AppColors.pink,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    ),
  );
  return confirmed ?? false;
}
