import 'package:flutter/material.dart';

import 'progress.dart';
import 'scenarios.dart';

class PrivateNotesScreen extends StatelessWidget {
  const PrivateNotesScreen({super.key, required this.progress});

  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mes confidences')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 820),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, child) {
              final items = <Widget>[];
              for (final domain in domains) {
                for (final module in domain.modules) {
                  final themeId = 'theme:${module.id}';
                  if (progress.noteFor(themeId) != null) {
                    items.add(
                      Card(
                        child: ListTile(
                          title: Text('Bilan du thème : ${module.title}'),
                          subtitle: Text(domain.title),
                          trailing: const Icon(Icons.edit_outlined),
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
                  for (final scenario in module.scenarios) {
                    final noteId = 'scenario:${scenario.id}';
                    if (progress.noteFor(noteId) != null) {
                      items.add(
                        Card(
                          child: ListTile(
                            title: Text(scenario.situation),
                            subtitle: Text('${domain.title} · ${module.title}'),
                            trailing: const Icon(Icons.edit_outlined),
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
                }
              }
              return ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  const Text(
                    'Vos confidences restent sur cet appareil ou dans ce '
                    'navigateur. Elles ne sont pas chiffrées : toute personne '
                    'qui y a accès peut les lire. Évitez les détails que vous '
                    'ne souhaitez pas conserver ici. Effacer les données du '
                    'site ou de l’application peut les supprimer.',
                  ),
                  const SizedBox(height: 16),
                  if (items.isEmpty)
                    const Text(
                      'Aucune confidence enregistrée. Après avoir validé '
                      'un scénario, vous pouvez écrire si vous le souhaitez.',
                    )
                  else
                    ...items,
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
  });

  final ProgressController progress;
  final String noteId;
  final String subject;

  @override
  State<PrivateNoteEditor> createState() => _PrivateNoteEditorState();
}

class _PrivateNoteEditorState extends State<PrivateNoteEditor> {
  late final TextEditingController textController;
  late String savedText;
  bool allowLeave = false;
  bool confirming = false;

  @override
  void initState() {
    super.initState();
    savedText = widget.progress.noteFor(widget.noteId) ?? '';
    textController = TextEditingController(text: savedText);
    textController.addListener(_onChanged);
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    textController.removeListener(_onChanged);
    textController.dispose();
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
    try {
      await widget.progress.saveNote(widget.noteId, text);
      if (!mounted) return;
      setState(() => savedText = text);
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Confidence enregistrée sur cet appareil.')),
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
      await widget.progress.deleteNote(widget.noteId);
      if (!mounted) return;
      savedText = '';
      textController.clear();
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Confidence supprimée.')),
      );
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
    final dirty = textController.text != savedText;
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
                  Text(widget.subject),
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
                    onPressed: !widget.progress.busy &&
                            dirty &&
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
