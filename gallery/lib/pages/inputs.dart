import 'package:material_ui/material_ui.dart';

import 'common.dart';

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
  String _radio = 'monthly';
  String? _plan = 'team';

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
            spacing: 40,
            runSpacing: 12,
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
              RadioGroup<String>(
                groupValue: _radio,
                onChanged: (v) => setState(() => _radio = v ?? _radio),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Radio<String>(value: 'monthly'),
                    Text('Monthly'),
                    SizedBox(width: 16),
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
              const _Labelled('Off', Switch(value: false, onChanged: null)),
            ],
          ),
        ),
        GallerySection(
          title: 'Search',
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: const SearchBar(
              hintText: 'Search items',
              leading: Icon(Icons.search),
            ),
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
      constraints: const BoxConstraints(maxWidth: 560),
      child: Column(
        children: <Widget>[
          for (var i = 0; i < children.length; i++) ...<Widget>[
            if (i > 0) const SizedBox(height: 20),
            children[i],
          ],
        ],
      ),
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
      children: <Widget>[control, const SizedBox(width: 8), Text(label)],
    );
  }
}
