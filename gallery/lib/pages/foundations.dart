import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

/// Sizes of the demos of this page; the design system has no token for them.
const double _swatchWidth = 104;
const double _swatchHeight = 56;
const double _radiusBlockWidth = 96;
const double _radiusBlockHeight = 48;

/// A font size as a caption: 52, 15.5.
String _size(double? size) =>
    size == null ? '' : size.toStringAsFixed(size % 1 == 0 ? 0 : 1);

class FoundationsPage extends StatelessWidget {
  const FoundationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);
    final text = Theme.of(context).textTheme;

    final neutrals = <(String, Color)>[
      ('ground', colors.ground),
      ('background', colors.background),
      ('surface', colors.surface),
      ('raised', colors.raised),
      ('hover', colors.hover),
      ('border', colors.border),
      ('fieldBorder', colors.fieldBorder),
      ('text', colors.text),
      ('muted', colors.muted),
      ('inverse', colors.inverse),
    ];
    final semantics = <(String, Color)>[
      ('success', colors.success),
      ('warning', colors.warning),
      ('error', colors.error),
      ('info', colors.info),
    ];
    final brightness = Theme.of(context).brightness;
    final accents = <(String, BifrostAccent)>[
      ('heimdall', BifrostAccents.heimdall),
      ('moneta', BifrostAccents.moneta),
      ('fortuna', BifrostAccents.fortuna),
      ('cerberus', BifrostAccents.cerberus),
      ('orpheus', BifrostAccents.orpheus),
      ('alexandria', BifrostAccents.alexandria),
      ('chimera', BifrostAccents.chimera),
      ('maestro', BifrostAccents.maestro),
      ('mosaic', BifrostAccents.mosaic),
    ];
    final styles = <(String, TextStyle?)>[
      ('Display, expanded', text.displayLarge),
      ('Display, medium', text.displayMedium),
      ('Display, compact', text.displaySmall),
      ('Headline', text.headlineSmall),
      ('Title', text.titleMedium),
      ('Body', text.bodyMedium),
      ('Button', text.labelLarge),
      ('Small', text.bodySmall),
      ('LABEL', text.labelSmall),
    ];

    return GalleryPage(
      title: 'Foundations',
      subtitle: 'Colour, type, space and shape.',
      children: <Widget>[
        GallerySection(
          title: 'Neutrals',
          child: GalleryWrap(
            children: <Widget>[
              for (final (name, color) in neutrals) _Swatch(name, color),
            ],
          ),
        ),
        GallerySection(
          title: 'Semantic',
          child: GalleryWrap(
            children: <Widget>[
              for (final (name, color) in semantics) _Swatch(name, color),
            ],
          ),
        ),
        GallerySection(
          title: 'Accents',
          child: GalleryWrap(
            children: <Widget>[
              for (final (name, accent) in accents)
                _Swatch(name, accent.of(brightness)),
            ],
          ),
        ),
        GallerySection(
          title: 'Type scale',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              for (final (name, style) in styles) ...<Widget>[
                Text(
                  '$name ${_size(style?.fontSize)}',
                  style: style,
                  maxLines: 1,
                ),
                const SizedBox(height: BifrostSpace.s8),
              ],
              Text(
                'Mono ${_size(BifrostTypeScale.mono.size)}: 0x1F4A · 2026-12-24',
                style: TextStyle(
                  fontFamily: BifrostFonts.mono,
                  package: BifrostFonts.package,
                  fontSize: BifrostTypeScale.mono.size,
                  color: colors.text,
                ),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'Spacing',
          child: GalleryWrap(
            children: <Widget>[
              for (final step in const <double>[
                BifrostSpace.s4,
                BifrostSpace.s8,
                BifrostSpace.s12,
                BifrostSpace.s16,
                BifrostSpace.s20,
                BifrostSpace.s24,
                BifrostSpace.s32,
                BifrostSpace.s40,
                BifrostSpace.s56,
              ])
                _Block('${step.round()}', width: step, height: step),
            ],
          ),
        ),
        GallerySection(
          title: 'Radius',
          child: GalleryWrap(
            children: <Widget>[
              for (final (name, radius) in const <(String, double)>[
                ('field', BifrostRadius.field),
                ('card', BifrostRadius.card),
                ('dialog', BifrostRadius.dialog),
                ('pill', BifrostRadius.pill),
              ])
                _Block(
                  radius < BifrostRadius.pill
                      ? '$name ${radius.round()}'
                      : name,
                  width: _radiusBlockWidth,
                  height: _radiusBlockHeight,
                  radius: radius,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch(this.name, this.color);

  final String name;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);

    return SizedBox(
      width: _swatchWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          DecoratedBox(
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(BifrostRadius.field),
              border: Border.all(color: colors.border),
            ),
            child: const SizedBox(
              height: _swatchHeight,
              width: double.infinity,
            ),
          ),
          const SizedBox(height: BifrostSpace.s4),
          Text(
            name,
            style: Theme.of(context).textTheme.bodySmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block(
    this.label, {
    required this.width,
    required this.height,
    this.radius = 0,
  });

  final String label;
  final double width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colors = BifrostColors.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.accentTint,
            border: Border.all(color: colors.accent),
            borderRadius: BorderRadius.circular(radius),
          ),
          child: SizedBox(width: width, height: height),
        ),
        const SizedBox(height: BifrostSpace.s4),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}
