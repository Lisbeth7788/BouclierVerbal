import 'package:flutter/material.dart';

import 'domain_section.dart';
import 'game_widgets.dart';
import 'progress.dart';
import 'scenarios.dart';

String _formatDate(DateTime? date) {
  if (date == null) return 'Date inconnue';
  final local = date.toLocal();
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  return '${twoDigits(local.day)}/${twoDigits(local.month)}/${local.year} '
      'à ${twoDigits(local.hour)}:${twoDigits(local.minute)}';
}

Future<void> _confirmDelete(
  BuildContext context,
  Future<void> Function() delete,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Supprimer cette confidence ?'),
      content: const Text('Le texte enregistré sur cet appareil sera effacé.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Annuler'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Supprimer'),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await delete();
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(content: Text('Confidence supprimée.')),
    );
  } catch (error) {
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Impossible de supprimer la confidence. Réessayez.'),
      ),
    );
  }
}

Widget _deleteButton(BuildContext context, Future<void> Function() delete) {
  return IconButton(
    tooltip: 'Supprimer la confidence',
    icon: const Icon(Icons.delete_outline_rounded),
    onPressed: () => _confirmDelete(context, delete),
  );
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 240),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFB9A2FF), size: 24),
            const SizedBox(height: 6),
            Text(
              text,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class PrivateNotesScreen extends StatelessWidget {
  const PrivateNotesScreen({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes confidences')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, child) {
              final items = <Widget>[];
              for (final (domainIndex, domain) in domains.indexed) {
                final themes = <Widget>[];
                var domainCount = 0;
                for (final module in domain.modules) {
                  final notes = <Widget>[];
                  final themeId = 'theme:${module.id}';
                  if (progress.noteFor(themeId) != null) {
                    notes.add(
                      Card(
                        child: ListTile(
                          title: Text('Bilan du thème : ${module.title}'),
                          subtitle: Text(
                            progress.noteDateFor(themeId) == null
                                ? 'Date inconnue'
                                : 'Enregistrée le ${_formatDate(progress.noteDateFor(themeId))}',
                          ),
                          trailing: _deleteButton(
                            context,
                            () => progress.deleteNote(themeId),
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => PrivateNoteEditor(
                                progress: progress,
                                noteId: themeId,
                                subject: 'Bilan du thème : ${module.title}',
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  for (
                    var index = 0;
                    index < module.scenarios.length;
                    index++
                  ) {
                    final scenario = module.scenarios[index];
                    final noteId = 'scenario:${scenario.id}';
                    if (progress.noteFor(noteId) != null) {
                      notes.add(
                        Card(
                          child: ListTile(
                            title: Text(scenario.situation),
                            subtitle: Text(
                              'Scénario ${index + 1} · '
                              '${progress.noteDateFor(noteId) == null ? 'Date inconnue' : 'Enregistrée le ${_formatDate(progress.noteDateFor(noteId))}'}',
                            ),
                            trailing: _deleteButton(
                              context,
                              () => progress.deleteNote(noteId),
                            ),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => PrivateNoteEditor(
                                  progress: progress,
                                  noteId: noteId,
                                  subject: scenario.situation,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }
                  }
                  for (final entry in progress.journalFor(module.id).reversed) {
                    notes.add(
                      Card(
                        child: ListTile(
                          title: Text(entry.subject),
                          subtitle: Text(
                            'Créée le ${_formatDate(entry.createdAt)}'
                            '${entry.updatedAt != entry.createdAt ? '\nModifiée le ${_formatDate(entry.updatedAt)}' : ''}',
                          ),
                          trailing: _deleteButton(
                            context,
                            () => progress.deleteJournalEntry(entry.id),
                          ),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (context) => PrivateNoteEditor.journal(
                                progress: progress,
                                module: module,
                                entry: entry,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }
                  domainCount += notes.length;
                  themes.add(
                    ExpansionTile(
                      key: PageStorageKey('notes-theme:${module.id}'),
                      initiallyExpanded: notes.isNotEmpty,
                      title: Text(module.title),
                      subtitle: Text(
                        '${notes.length} confidence${notes.length == 1 ? '' : 's'}',
                      ),
                      childrenPadding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                      children: [
                        ...notes,
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            onPressed: progress.busy
                                ? null
                                : () => Navigator.of(context).push(
                                    MaterialPageRoute<void>(
                                      builder: (context) =>
                                          PrivateNoteEditor.journal(
                                            progress: progress,
                                            module: module,
                                          ),
                                    ),
                                  ),
                            icon: const Icon(Icons.add),
                            label: const Text('Nouvelle confidence'),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                items.add(
                  DomainSectionCard(
                    color: domainColors[domainIndex % domainColors.length],
                    icon: domain.icon,
                    title: domain.title,
                    countLabel:
                        '$domainCount confidence${domainCount == 1 ? '' : 's'}',
                    children: themes,
                  ),
                );
              }
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF3A2F6B), Color(0xFF241C4A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: const Color(0xFF7B3FE4).withValues(alpha: 0.6),
                      ),
                    ),
                    child: Column(
                      children: [
                        const GradientBadge(
                          icon: Icons.lock_outline_rounded,
                          color: Color(0xFF7B3FE4),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Vos confidences sur cet appareil',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 16),
                        const Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            _PrivacyPoint(
                              icon: Icons.phone_android_rounded,
                              text:
                                  'Elles restent sur cet appareil ou dans ce '
                                  'navigateur.',
                            ),
                            _PrivacyPoint(
                              icon: Icons.lock_open_rounded,
                              text:
                                  'Elles ne sont pas chiffrées : toute personne '
                                  'qui y a accès peut les lire.',
                            ),
                            _PrivacyPoint(
                              icon: Icons.edit_note_rounded,
                              text:
                                  'Évitez les détails que vous ne souhaitez pas '
                                  'conserver ici. Les sujets sont visibles dans '
                                  'la liste.',
                            ),
                            _PrivacyPoint(
                              icon: Icons.delete_sweep_outlined,
                              text:
                                  'Effacer les données du site ou de '
                                  'l’application peut les supprimer.',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Choisissez un domaine, puis un thème pour écrire ou '
                    'retrouver vos confidences.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  DomainSectionGrid(children: items),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class PrivateNoteEditor extends StatefulWidget {
  const PrivateNoteEditor({
    super.key,
    required this.progress,
    required this.noteId,
    required this.subject,
  }) : module = null,
       entry = null;

  const PrivateNoteEditor.journal({
    super.key,
    required this.progress,
    required this.module,
    this.entry,
  }) : noteId = null,
       subject = null;

  final ProgressController progress;
  final String? noteId;
  final String? subject;
  final TrainingModule? module;
  final JournalEntry? entry;

  @override
  State<PrivateNoteEditor> createState() => _PrivateNoteEditorState();
}

class _PrivateNoteEditorState extends State<PrivateNoteEditor> {
  late final TextEditingController textController;
  TextEditingController? subjectController;
  late String savedText;
  late String savedSubject;
  JournalEntry? currentEntry;
  bool allowLeave = false;
  bool confirming = false;

  @override
  void initState() {
    super.initState();
    currentEntry = widget.entry;
    savedText =
        currentEntry?.text ??
        (widget.noteId == null
            ? ''
            : widget.progress.noteFor(widget.noteId!) ?? '');
    savedSubject = currentEntry?.subject ?? '';
    textController = TextEditingController(text: savedText);
    textController.addListener(_onChanged);
    if (widget.module != null) {
      subjectController = TextEditingController(text: savedSubject);
      subjectController!.addListener(_onChanged);
    }
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    textController.removeListener(_onChanged);
    textController.dispose();
    subjectController?.removeListener(_onChanged);
    subjectController?.dispose();
    super.dispose();
  }

  Future<bool> _confirm(String title, String message, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result == true;
  }

  Future<void> _save() async {
    final text = textController.text;
    final subject = subjectController?.text.trim();
    try {
      if (widget.module != null) {
        if (currentEntry == null) {
          currentEntry = await widget.progress.createJournalEntry(
            moduleId: widget.module!.id,
            subject: subject!,
            text: text,
          );
        } else {
          await widget.progress.updateJournalEntry(
            id: currentEntry!.id,
            subject: subject!,
            text: text,
          );
        }
      } else {
        await widget.progress.saveNote(widget.noteId!, text);
      }
      if (!mounted) return;
      setState(() {
        savedText = text;
        savedSubject = subject ?? '';
      });
      if (subjectController != null &&
          subjectController!.text != savedSubject) {
        subjectController!.text = savedSubject;
      }
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Confidence enregistrée sur cet appareil.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible d’enregistrer la confidence. Réessayez.'),
        ),
      );
    }
  }

  Future<void> _delete() async {
    if (!await _confirm(
      'Supprimer cette confidence ?',
      'Le texte enregistré sur cet appareil sera effacé.',
      'Supprimer',
    )) {
      return;
    }
    if (!mounted) return;
    try {
      if (widget.module != null) {
        await widget.progress.deleteJournalEntry(currentEntry!.id);
      } else {
        await widget.progress.deleteNote(widget.noteId!);
      }
      if (!mounted) return;
      savedText = '';
      savedSubject = '';
      currentEntry = null;
      textController.clear();
      subjectController?.clear();
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Confidence supprimée.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Impossible de supprimer la confidence. Réessayez.'),
        ),
      );
    }
  }

  Future<void> _leave() async {
    if (confirming || widget.progress.busy) return;
    confirming = true;
    final confirmed = await _confirm(
      'Quitter sans enregistrer ?',
      'Vos modifications non enregistrées seront perdues.',
      'Quitter',
    );
    confirming = false;
    if (!confirmed || !mounted) return;
    setState(() => allowLeave = true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dirty =
        textController.text != savedText ||
        (subjectController != null && subjectController!.text != savedSubject);
    return AnimatedBuilder(
      animation: widget.progress,
      builder: (context, child) => PopScope(
        canPop: allowLeave || (!dirty && !widget.progress.busy),
        onPopInvokedWithResult: (didPop, result) {
          if (!didPop && dirty) _leave();
        },
        child: Scaffold(
          appBar: AppBar(title: const Text('Ma confidence')),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(widget.subject ?? 'Thème : ${widget.module!.title}'),
                  const SizedBox(height: 16),
                  const Text(
                    'Cet espace est facultatif. Votre texte reste local, '
                    'n’est pas envoyé et n’est pas chiffré. Une personne '
                    'ayant accès à cet appareil peut le lire.',
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Effacer les données du site ou de l’application peut '
                    'supprimer ce texte. En cas de danger, contactez une '
                    'personne de confiance ou les secours.',
                  ),
                  const SizedBox(height: 20),
                  if (subjectController != null) ...[
                    TextField(
                      controller: subjectController,
                      maxLength: 120,
                      autocorrect: false,
                      enableSuggestions: false,
                      enabled: !widget.progress.busy,
                      decoration: const InputDecoration(
                        labelText: 'Sujet de la confidence',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                  TextField(
                    controller: textController,
                    minLines: 5,
                    maxLines: 12,
                    maxLength: 10000,
                    autocorrect: false,
                    enableSuggestions: false,
                    enabled: !widget.progress.busy,
                    decoration: const InputDecoration(
                      labelText: 'Ce que je souhaite écrire',
                      alignLabelWithHint: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed:
                        !widget.progress.busy &&
                            dirty &&
                            (subjectController == null ||
                                subjectController!.text.trim().isNotEmpty) &&
                            textController.text.trim().isNotEmpty
                        ? _save
                        : null,
                    child: const Text('Enregistrer sur cet appareil'),
                  ),
                  if (savedText.isNotEmpty)
                    TextButton(
                      onPressed: widget.progress.busy ? null : _delete,
                      child: const Text('Supprimer cette confidence'),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
