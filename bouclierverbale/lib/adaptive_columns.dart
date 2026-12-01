import 'package:flutter/material.dart';

class AdaptiveColumns extends StatelessWidget {
  const AdaptiveColumns({
    super.key,
    required this.leading,
    required this.trailing,
    this.breakpoint = 700,
    this.leadingFlex = 1,
    this.trailingFlex = 1,
  });

  final Widget leading;
  final Widget trailing;
  final double breakpoint;
  final int leadingFlex;
  final int trailingFlex;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final largeText = MediaQuery.textScalerOf(context).scale(1) > 1.2;
        if (constraints.maxWidth < breakpoint ||
            (largeText && constraints.maxWidth < 900)) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [leading, const SizedBox(height: 24), trailing],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(flex: leadingFlex, child: leading),
            const SizedBox(width: 24),
            Expanded(flex: trailingFlex, child: trailing),
          ],
        );
      },
    );
  }
}
