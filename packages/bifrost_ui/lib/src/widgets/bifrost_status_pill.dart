import 'package:material_ui/material_ui.dart';

import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';
import 'bifrost_tone.dart';

/// Minimum height of the pill. It grows with the text scale.
const double _pillHeight = 26;
const double _pillIconSize = 16;

/// A small stadium that states a status: an icon and a label in the colour of
/// the [tone], on a tint of it (neutral: on the container tone).
class BifrostStatusPill extends StatelessWidget {
  const BifrostStatusPill({
    super.key,
    required this.label,
    this.tone = BifrostTone.neutral,
    this.icon,
  });

  final String label;
  final BifrostTone tone;

  /// Replaces the icon of the [tone].
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);
    final color = tone.colorIn(colors);
    final background = tone == BifrostTone.neutral
        ? colors.container
        : colors.tint(color);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: _pillHeight),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: BifrostSpace.s12,
            vertical: BifrostSpace.s4,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              ExcludeSemantics(
                child: Icon(
                  icon ?? tone.icon,
                  size: _pillIconSize,
                  color: color,
                ),
              ),
              const SizedBox(width: BifrostSpace.s4),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: color),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
