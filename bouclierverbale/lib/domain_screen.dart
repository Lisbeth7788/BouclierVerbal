import 'package:flutter/material.dart';

import 'adaptive_columns.dart';
import 'module_screen.dart';
import 'progress.dart';
import 'scenarios.dart';

class DomainScreen extends StatelessWidget {
  const DomainScreen({super.key, required this.domain, required this.progress});

  final LifeDomain domain;
  final ProgressController progress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(domain.title)),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: AnimatedBuilder(
            animation: progress,
            builder: (context, child) => ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
              children: [
                AdaptiveColumns(
                  breakpoint: 560,
                  leadingFlex: 2,
                  trailingFlex: 3,
                  leading: Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2158),
                      border: Border.all(
                        color: const Color(0xFF5B49C9),
                        width: 2,
                      ),
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          domain.icon,
                          color: theme.colorScheme.primary,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          domain.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          domain.description,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  trailing: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Choisir un thème',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 8),
                      for (final module in domain.modules)
                        Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF3B2D80),
                              foregroundColor: theme.colorScheme.primary,
                              child: Icon(module.icon),
                            ),
                            title: Text(
                              module.title,
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${module.description}\n'
                              '${progress.scoreFor(module)} / ${module.scenarios.length} réussis',
                            ),
                            isThreeLine: true,
                            trailing: const Icon(Icons.arrow_forward_rounded),
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (context) => ModuleScreen(
                                  module: module,
                                  progress: progress,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
