import 'package:flutter/material.dart';

import '../../core/formatting/date_time_formatting.dart';

/// Compact spinner-plus-label row for busy action buttons.
class ArenaBusyButtonLabel extends StatelessWidget {
  const ArenaBusyButtonLabel({
    required this.label,
    this.mainAxisAlignment = MainAxisAlignment.start,
    this.textAlign,
    super.key,
  });

  final String label;
  final MainAxisAlignment mainAxisAlignment;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: mainAxisAlignment,
      children: <Widget>[
        SizedBox(
          width: 18,
          height: 18,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(width: 8),
        Flexible(child: Text(label, textAlign: textAlign)),
      ],
    );
  }
}

/// Wrapping icon-and-label row that avoids horizontal overflow in buttons at high text scales.
class ArenaIconLabel extends StatelessWidget {
  const ArenaIconLabel({required this.icon, required this.label, super.key});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: <Widget>[
        Icon(icon, size: 18),
        const SizedBox(width: 8),
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
  }
}

/// Wrapping show-date display combining formatted calendar date and optional trailing badge.
class ArenaShowDateRow extends StatelessWidget {
  const ArenaShowDateRow({
    required this.showDate,
    this.showIcon = false,
    this.prominent = false,
    this.dateLabelKey,
    this.trailing,
    super.key,
  });

  final String showDate;
  final bool showIcon;
  final bool prominent;
  final Key? dateLabelKey;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final dateLabel = formatShowDateLabel(showDate);

    return Wrap(
      spacing: 8,
      runSpacing: trailing != null ? 6 : 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: <Widget>[
        if (showIcon)
          Icon(
            Icons.calendar_today_outlined,
            size: 15,
            color: colorScheme.primary,
          ),
        Text(
          dateLabel,
          key: dateLabelKey,
          style: (prominent ? textTheme.labelLarge : textTheme.labelMedium)
              ?.copyWith(
                color: colorScheme.onSurfaceVariant,
                fontFeatures: const <FontFeature>[FontFeature.tabularFigures()],
              ),
        ),
        ?trailing,
      ],
    );
  }
}
