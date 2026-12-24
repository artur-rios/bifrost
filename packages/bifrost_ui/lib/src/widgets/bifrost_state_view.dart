import 'package:material_ui/material_ui.dart';

import '../theme/bifrost_colors.dart';
import '../tokens.g.dart';

/// Width the message of a state view wraps at.
const double _messageMax = 360;

/// The centred column the three state views share.
class _StateColumn extends StatelessWidget {
  const _StateColumn({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BifrostSpace.s24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: _messageMax),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: children,
          ),
        ),
      ),
    );
  }
}

List<Widget> _texts(BuildContext context, String? title, String? message) {
  final text = Theme.of(context).textTheme;
  final muted = BifrostColors.of(context).muted;

  return <Widget>[
    if (title != null)
      Semantics(
        header: true,
        child: Text(title, style: text.titleLarge, textAlign: TextAlign.center),
      ),
    if (message != null) ...<Widget>[
      const SizedBox(height: BifrostSpace.s4),
      Text(
        message,
        style: text.bodyMedium?.copyWith(color: muted),
        textAlign: TextAlign.center,
      ),
    ],
  ];
}

/// Nothing to show yet: an [icon] in a disc, a [title], a [message] and an
/// [action] that gets the user going.
class BifrostEmptyState extends StatelessWidget {
  const BifrostEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon,
    this.action,
  });

  final String title;
  final String? message;
  final IconData? icon;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);

    return _StateColumn(
      children: <Widget>[
        if (icon != null) ...<Widget>[
          ExcludeSemantics(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: colors.raised,
                shape: BoxShape.circle,
              ),
              child: SizedBox.square(
                dimension: BifrostSizes.control,
                child: Icon(icon, color: colors.muted),
              ),
            ),
          ),
          const SizedBox(height: BifrostSpace.s12),
        ],
        ..._texts(context, title, message),
        if (action != null) ...<Widget>[
          const SizedBox(height: BifrostSpace.s16),
          action!,
        ],
      ],
    );
  }
}

/// Work in progress: a circular indicator and, when given, a [label] that is
/// announced as a live region.
class BifrostLoadingState extends StatelessWidget {
  const BifrostLoadingState({super.key, this.label});

  final String? label;

  @override
  Widget build(BuildContext context) {
    return _StateColumn(
      children: <Widget>[
        const CircularProgressIndicator(),
        if (label != null) ...<Widget>[
          const SizedBox(height: BifrostSpace.s12),
          Semantics(
            liveRegion: true,
            child: Text(
              label!,
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(color: BifrostColors.of(context).muted),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ],
    );
  }
}

/// Something failed: a [title], a [message] and, with [onRetry], a button that
/// tries again.
class BifrostErrorState extends StatelessWidget {
  const BifrostErrorState({
    super.key,
    required this.title,
    this.message,
    this.onRetry,
    this.retryLabel = 'Try again',
  });

  final String title;
  final String? message;
  final VoidCallback? onRetry;
  final String retryLabel;

  @override
  Widget build(BuildContext context) {
    return _StateColumn(
      children: <Widget>[
        ExcludeSemantics(
          child: Icon(
            Icons.error_outline,
            color: BifrostColors.of(context).error,
          ),
        ),
        const SizedBox(height: BifrostSpace.s12),
        ..._texts(context, title, message),
        if (onRetry != null) ...<Widget>[
          const SizedBox(height: BifrostSpace.s16),
          FilledButton(onPressed: onRetry, child: Text(retryLabel)),
        ],
      ],
    );
  }
}
