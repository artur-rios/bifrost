import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:material_ui/material_ui.dart';

import 'common.dart';

/// Width of the column of fields (the form width of the design system).
const double _formWidth = BifrostSizes.formMax;

class InputsPage extends StatefulWidget {
  const InputsPage({super.key, this.focusNode});

  /// Focuses the "Focused" field, to show its focused border.
  final FocusNode? focusNode;

  @override
  State<InputsPage> createState() => _InputsPageState();
}

class _InputsPageState extends State<InputsPage> {
  bool _checked = true;
  bool _switched = true;
  bool _off = false;
  String _radio = 'monthly';
  String? _plan = 'team';
  double _resting = 0;
  double _mid = 0.5;
  double _full = 1;
  double _stepped = 0.6;
  double _played = 0.3;

  @override
  Widget build(BuildContext context) {
    return GalleryPage(
      title: 'Inputs',
      subtitle: 'Fields, selection controls and search.',
      children: <Widget>[
        GallerySection(
          title: 'Text fields',
          child: _Fields(
            children: <Widget>[
              const TextField(decoration: InputDecoration(labelText: 'Empty')),
              TextField(
                controller: TextEditingController(text: 'Ada Lovelace'),
                decoration: const InputDecoration(labelText: 'Filled'),
              ),
              TextField(
                focusNode: widget.focusNode,
                decoration: const InputDecoration(
                  labelText: 'Focused',
                  helperText: 'Shown with the focus ring',
                ),
              ),
              const TextField(
                decoration: InputDecoration(
                  labelText: 'Error',
                  errorText: 'This field is required',
                ),
              ),
              const TextField(
                enabled: false,
                decoration: InputDecoration(labelText: 'Disabled'),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'Select',
          child: _Fields(
            children: <Widget>[
              DropdownButtonFormField<String>(
                initialValue: _plan,
                decoration: const InputDecoration(labelText: 'Plan'),
                items: const <DropdownMenuItem<String>>[
                  DropdownMenuItem<String>(value: 'solo', child: Text('Solo')),
                  DropdownMenuItem<String>(value: 'team', child: Text('Team')),
                ],
                onChanged: (value) => setState(() => _plan = value),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'Selection',
          child: Wrap(
            spacing: BifrostSpace.s40,
            runSpacing: BifrostSpace.s12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: <Widget>[
              _Labelled(
                'Checked',
                Checkbox(
                  value: _checked,
                  onChanged: (v) => setState(() => _checked = v ?? false),
                ),
              ),
              const _Labelled(
                'Disabled',
                Checkbox(value: false, onChanged: null),
              ),
              const _Labelled(
                'Disabled, on',
                Checkbox(value: true, onChanged: null),
              ),
              RadioGroup<String>(
                groupValue: _radio,
                onChanged: (v) => setState(() => _radio = v ?? _radio),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Radio<String>(value: 'monthly'),
                    Text('Monthly'),
                    SizedBox(width: BifrostSpace.s16),
                    Radio<String>(value: 'yearly'),
                    Text('Yearly'),
                  ],
                ),
              ),
              _Labelled(
                'On',
                Switch(
                  value: _switched,
                  onChanged: (v) => setState(() => _switched = v),
                ),
              ),
              _Labelled(
                'Off',
                Switch(value: _off, onChanged: (v) => setState(() => _off = v)),
              ),
              const _Labelled(
                'Disabled, off',
                Switch(value: false, onChanged: null),
              ),
              const _Labelled(
                'Disabled, on',
                Switch(value: true, onChanged: null),
              ),
            ],
          ),
        ),
        GallerySection(
          title: 'Search',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: _formWidth),
            child: const SearchBar(
              hintText: 'Search items',
              leading: Icon(Icons.search),
            ),
          ),
        ),
        GallerySection(
          title: 'Sliders',
          child: _Fields(
            children: <Widget>[
              _Slider(
                'Resting',
                Slider(
                  value: _resting,
                  onChanged: (v) => setState(() => _resting = v),
                ),
              ),
              _Slider(
                'Halfway',
                Slider(value: _mid, onChanged: (v) => setState(() => _mid = v)),
              ),
              _Slider(
                'Full',
                Slider(
                  value: _full,
                  onChanged: (v) => setState(() => _full = v),
                ),
              ),
              const _Slider('Disabled', Slider(value: 0.4, onChanged: null)),
              _Slider(
                'In five steps',
                Slider(
                  value: _stepped,
                  divisions: 5,
                  label: '${(_stepped * 5).round()}',
                  onChanged: (v) => setState(() => _stepped = v),
                ),
              ),
              _Slider(
                'Played and buffered',
                Slider(
                  value: _played,
                  secondaryTrackValue: 0.7,
                  onChanged: (v) => setState(() => _played = v),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Fields in a column no wider than a form.
class _Fields extends StatelessWidget {
  const _Fields({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: _formWidth),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: BifrostSpace.s20),
            children[i],
          ],
        ],
      ),
    );
  }
}

/// A slider under its label, as wide as the column.
class _Slider extends StatelessWidget {
  const _Slider(this.label, this.slider);

  final String label;
  final Widget slider;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[Text(label), slider],
    );
  }
}

/// A control with its label to the right.
class _Labelled extends StatelessWidget {
  const _Labelled(this.label, this.control);

  final String label;
  final Widget control;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        control,
        const SizedBox(width: BifrostSpace.s8),
        Text(label),
      ],
    );
  }
}
