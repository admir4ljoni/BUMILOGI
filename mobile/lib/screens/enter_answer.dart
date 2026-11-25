// Catat jawaban: the teacher copies a child's program from the physical board by tapping arrows,
// then saves it; the server grades it and Hasil shows the verdict. Built for one level and many
// children in a row: after each answer, the next child is one tap away.
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api.dart';
import '../auth.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets/board.dart';
import '../widgets/dialogs.dart';
import '../widgets/error_text.dart';
import '../widgets/press_button.dart';
import '../widgets/tiles.dart';
import 'result.dart';

// The program being entered. Arrow taps change only this, so only the widgets listening to it
// rebuild, not the screen.
class ProgramState extends ValueNotifier<List<String>> {
  ProgramState() : super(const []);

  bool get full => value.length >= maxTiles;

  void add(String command) {
    if (!full) value = [...value, command];
  }

  void undo() {
    if (value.isNotEmpty) value = value.sublist(0, value.length - 1);
  }

  void clear() => value = const [];
}

class EnterAnswerScreen extends StatefulWidget {
  const EnterAnswerScreen({super.key, required this.level, required this.students});

  final Level level;
  final List<Student> students; // not empty

  @override
  State<EnterAnswerScreen> createState() => _EnterAnswerScreenState();
}

class _EnterAnswerScreenState extends State<EnterAnswerScreen> {
  late final Api _api = context.read<AuthState>().api;
  final _program = ProgramState();
  final _selectedChip = GlobalKey();
  int _studentIndex = 0;
  bool _saving = false;
  String? _error;

  Student get _student => widget.students[_studentIndex];

  @override
  void dispose() {
    _program.dispose();
    super.dispose();
  }

  void _pickStudent(int index) {
    // The program stays: picking a child says whose answer it is.
    setState(() => _studentIndex = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final chip = _selectedChip.currentContext;
      if (chip != null && chip.mounted) Scrollable.ensureVisible(chip, alignment: 0.5);
    });
  }

  Future<void> _clear() async {
    if (_program.value.length > 3) {
      final confirmed = await confirmDelete(
        context,
        title: 'Kosongkan program?',
        message: '${_program.value.length} keping akan dihapus dari layar.',
        action: 'Kosongkan',
      );
      if (!confirmed) return;
    }
    _program.clear();
  }

  // Never lose an answer: the program stays on screen until the server confirms it's stored.
  Future<void> _save() async {
    final student = _student;
    setState(() {
      _saving = true;
      _error = null;
    });
    final Attempt attempt;
    try {
      final json = await _api.post('/api/v1/attempts', {
        'student_id': student.id,
        'level_id': widget.level.id,
        'program': _program.value,
      });
      attempt = Attempt.fromJson(json as Map<String, dynamic>);
    } on ApiException catch (e) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = 'Belum tersimpan. ${e.message}';
        });
      }
      return;
    }
    if (!mounted) return;
    // Stored: clear it now, so coming back can't save the same answer twice.
    _program.clear();
    setState(() => _saving = false);

    final hasNext = _studentIndex < widget.students.length - 1;
    final next = await Navigator.of(context).push<AfterResult>(
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          level: widget.level,
          attempt: attempt,
          studentName: student.name,
          nextStudentName: hasNext ? widget.students[_studentIndex + 1].name : null,
        ),
      ),
    );
    if (!mounted) return;
    switch (next) {
      case AfterResult.next:
        _pickStudent(_studentIndex + 1);
      case AfterResult.done:
        Navigator.of(context).pop();
      case AfterResult.again || null:
        break; // same child, empty program
    }
  }

  Future<void> _confirmLeave() async {
    if (_program.value.isEmpty) return Navigator.of(context).pop();
    final leave = await confirmDelete(
      context,
      title: 'Keluar tanpa menyimpan?',
      message: 'Jawaban ${_student.name} (${_program.value.length} keping) belum disimpan.',
      action: 'Keluar',
    );
    if (leave && mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false, // the back gesture asks first when there's an unsaved program
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_saving) _confirmLeave();
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('Catat jawaban')),
        body: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.screen, 0, Space.screen, Space.sm),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _studentChips(),
                const SizedBox(height: Space.sm),
                Expanded(child: _level()),
                const SizedBox(height: Space.sm),
                _strip(),
                _editButtons(),
                ArrowPad(program: _program),
                const SizedBox(height: Space.sm),
                if (_error != null) ...[ErrorText(_error!), const SizedBox(height: Space.sm)],
                ValueListenableBuilder(
                  valueListenable: _program,
                  builder: (_, program, _) => PressButton(
                    label: _error == null ? 'Simpan jawaban' : 'Coba simpan lagi',
                    icon: Icons.check,
                    busy: _saving,
                    onPressed: program.isEmpty ? null : _save,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // All the class's children, the current one selected, so the teacher can switch without leaving.
  Widget _studentChips() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(top: Space.sm),
      child: Row(
        children: [
          for (var i = 0; i < widget.students.length; i++)
            Padding(
              key: i == _studentIndex ? _selectedChip : null,
              padding: const EdgeInsets.only(right: Space.sm),
              child: Semantics(
                selected: i == _studentIndex,
                child: PressSurface(
                  onPressed: () => _pickStudent(i),
                  busy: _saving,
                  color: i == _studentIndex ? AppColors.yellow : AppColors.white,
                  minHeight: 44,
                  padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: 8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (i == _studentIndex) ...[
                        const Icon(Icons.check, size: 18, color: AppColors.ink),
                        const SizedBox(width: Space.xs),
                      ],
                      Text(widget.students[i].name, style: AppText.label),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // The level's name, then the board sized from the space left over, so the screen fits 360×640
  // without scrolling.
  Widget _level() {
    final level = widget.level;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text.rich(
          TextSpan(
            text: level.title,
            style: AppText.cardTitle.copyWith(fontSize: 16),
            children: [TextSpan(text: '  · paling sedikit ${level.optimalTiles} keping', style: AppText.muted)],
          ),
          maxLines: 1, // the board shrinks to ~10 px at 360×640 while a save error shows
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: Space.sm),
        Expanded(
          child: LayoutBuilder(
            builder: (_, constraints) {
              final side = constraints.maxHeight.clamp(0.0, 280.0);
              return Center(
                child: SizedBox.square(dimension: side, child: BoardView(level, framed: false)),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _strip() {
    return ValueListenableBuilder(
      valueListenable: _program,
      builder: (_, program, _) {
        final full = program.length >= maxTiles;
        return Row(
          children: [
            ProgramStrip(program),
            const SizedBox(width: Space.md),
            Expanded(
              child: Semantics(
                liveRegion: full,
                label: full ? 'Penuh: $maxTiles keping' : '${program.length} dari $maxTiles keping',
                excludeSemantics: true,
                child: Column(
                  children: [
                    Text('${program.length}/$maxTiles', style: AppText.cardTitle),
                    Text(
                      full ? 'Penuh' : 'keping',
                      style: full ? AppText.label.copyWith(color: AppColors.pinkDeep) : AppText.muted,
                    ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _editButtons() {
    return ValueListenableBuilder(
      valueListenable: _program,
      builder: (_, program, _) => Row(
        children: [
          Expanded(
            child: TextButton.icon(
              onPressed: program.isEmpty ? null : _program.undo,
              icon: const Icon(Icons.backspace_outlined),
              label: const Text('Hapus satu'),
            ),
          ),
          Expanded(
            child: TextButton.icon(
              onPressed: program.isEmpty ? null : _clear,
              icon: const Icon(Icons.clear_all),
              label: const Text('Kosongkan'),
            ),
          ),
        ],
      ),
    );
  }
}

// Four big tiles in thumb reach, colored like the physical pieces. They disable at 18 tiles.
class ArrowPad extends StatelessWidget {
  const ArrowPad({super.key, required this.program});

  final ProgramState program;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: program,
      builder: (_, _, _) => Row(
        children: [
          for (final command in commands)
            Expanded(
              child: Padding(
                padding: EdgeInsets.only(right: command == commands.last ? 0 : Space.sm),
                child: PressSurface(
                  color: tileColors[command]!,
                  radius: Radii.tile,
                  minHeight: 64,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  onPressed: program.full
                      ? null
                      : () {
                          HapticFeedback.selectionClick();
                          program.add(command);
                        },
                  child: Semantics(
                    label: 'Tambah keping ${tileLabels[command]}',
                    excludeSemantics: true,
                    child: Column(
                      children: [
                        ArrowGlyph(command, size: 30),
                        Text(tileLabels[command]!, style: AppText.label.copyWith(fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
