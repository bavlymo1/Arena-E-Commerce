import 'package:flutter/material.dart';

/// Shared AppBar brand mark paired with an ellipsis-bounded screen title.
class ArenaBrandAppBarTitle extends StatelessWidget {
  const ArenaBrandAppBarTitle({
    required this.title,
    this.spacing = 10,
    super.key,
  });

  final String title;
  final double spacing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        const ArenaBrandMark(),
        SizedBox(width: spacing),
        Expanded(
          child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
  }
}

/// Compact ArenaPass ticket-stub mark matching the prototype app bar badge.
class ArenaBrandMark extends StatelessWidget {
  const ArenaBrandMark({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return ExcludeSemantics(
      child: Container(
        width: 28,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colorScheme.primary,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          'A',
          style: TextStyle(
            color: colorScheme.onPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w700,
            height: 1,
          ),
        ),
      ),
    );
  }
}
