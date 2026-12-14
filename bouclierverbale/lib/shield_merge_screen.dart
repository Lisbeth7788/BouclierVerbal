import 'package:flutter/material.dart';

import 'shield_merge_game.dart';

class ShieldMergeScreen extends StatelessWidget {
  const ShieldMergeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fusion de parades')),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: ShieldMergeGame(),
      ),
    );
  }
}
