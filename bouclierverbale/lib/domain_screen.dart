import 'package:flutter/material.dart';

import 'module_screen.dart';
import 'progress.dart';
import 'scenarios.dart';

class DomainScreen extends StatefulWidget {
  const DomainScreen({super.key, required this.domain, required this.progress});

  final LifeDomain domain;
  final ProgressController progress;

  @override
  State<DomainScreen> createState() => _DomainScreenState();
}

class _DomainScreenState extends State<DomainScreen> {
  int _moduleIndex = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final domain = widget.domain;
    final module = domain.modules[_moduleIndex];
    return Scaffold(
      appBar: AppBar(title: Text(domain.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
                child: Column(
                  children: [
                    Text(
                      domain.description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 10),
                    AnimatedBuilder(
                      animation: widget.progress,
                      builder: (context, child) => Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final (index, item) in domain.modules.indexed)
                            ChoiceChip(
                              avatar: Icon(item.icon, size: 18),
                              label: Text(item.title),
                              tooltip:
                                  '${widget.progress.scoreFor(item)} / '
                                  '${item.scenarios.length} réussis',
                              selected: index == _moduleIndex,
                              onSelected: (_) =>
                                  setState(() => _moduleIndex = index),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: ModuleScreen(
                  key: ValueKey(module.id),
                  module: module,
                  progress: widget.progress,
                  embedded: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
