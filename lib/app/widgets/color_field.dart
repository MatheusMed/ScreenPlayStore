import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/color_math.dart';
import '../app.dart';

const _swatches = [
  0xffffffff, 0xff000000, 0xff17171b, 0xff5f6368, 0xffd32f2f, 0xffe91e63, //
  0xff9c27b0, 0xff5e35b1, 0xff3949ab, 0xff1e88e5, 0xff00acc1, 0xff00897b,
  0xff43a047, 0xffc0ca33, 0xfffdd835, 0xfffb8c00, 0xff6d4c41, 0xfff5f0e6,
];

String hexOf(int color) =>
    '#${(color & 0xffffff).toRadixString(16).padLeft(6, '0').toUpperCase()}';

int? parseHex(String s) {
  final m = RegExp(r'^#?([0-9a-fA-F]{6})$').firstMatch(s.trim());
  return m == null ? null : int.parse(m[1]!, radix: 16) | 0xff000000;
}

/// Amostra que abre a escolha de cor.
class ColorButton extends StatelessWidget {
  const ColorButton({
    required this.label,
    required this.color,
    required this.onChanged,
    this.nullable = false,
    this.extra = const [],
    super.key,
  });

  final String label;
  final int? color;
  final ValueChanged<int?> onChanged;

  /// Permite voltar a "sem cor".
  final bool nullable;
  final List<int> extra;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final c = color;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      subtitle: Text(c == null ? t.brandColorNone : hexOf(c)),
      trailing: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: c == null ? null : Color(opaque(c)),
          shape: BoxShape.circle,
          border: Border.all(color: Theme.of(context).colorScheme.outline),
        ),
        child: c == null ? const Icon(Icons.palette_outlined, size: 18) : null,
      ),
      onTap: () async {
        final picked = await showDialog<_Picked>(
          context: context,
          builder: (_) => _ColorDialog(label, c, nullable, extra),
        );
        if (picked != null) onChanged(picked.color);
      },
    );
  }
}

class _Picked {
  const _Picked(this.color);
  final int? color;
}

class _ColorDialog extends StatefulWidget {
  const _ColorDialog(this.title, this.initial, this.nullable, this.extra);
  final String title;
  final int? initial;
  final bool nullable;
  final List<int> extra;

  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  late HSVColor _hsv = HSVColor.fromColor(
    Color(opaque(widget.initial ?? 0xff1e88e5)),
  );
  late final _hex = TextEditingController(text: hexOf(_value));
  bool _invalid = false;

  int get _value => _hsv.toColor().toARGB32();

  @override
  void dispose() {
    _hex.dispose();
    super.dispose();
  }

  void _set(HSVColor c) => setState(() {
    _hsv = c;
    _invalid = false;
    _hex.text = hexOf(_value);
  });

  void _submit() {
    if (!_invalid) Navigator.pop(context, _Picked(_value));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    Widget slider(double value, double max, ValueChanged<double> f) =>
        Slider(value: value, max: max, onChanged: f);
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in {...widget.extra.map(opaque), ..._swatches})
                    Semantics(
                      button: true,
                      label: hexOf(s),
                      selected: s == _value,
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _set(HSVColor.fromColor(Color(s))),
                        child: Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color: Color(s),
                            shape: BoxShape.circle,
                            border: Border.all(
                              width: s == _value ? 3 : 1,
                              color: s == _value
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 12),
              slider(_hsv.hue, 360, (v) => _set(_hsv.withHue(v))),
              slider(_hsv.saturation, 1, (v) => _set(_hsv.withSaturation(v))),
              slider(_hsv.value, 1, (v) => _set(_hsv.withValue(v))),
              Row(
                children: [
                  Container(width: 44, height: 44, color: _hsv.toColor()),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: _hex,
                      maxLength: 7,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp('[#0-9a-fA-F]')),
                      ],
                      decoration: InputDecoration(
                        labelText: t.hexColor,
                        counterText: '',
                        errorText: _invalid ? t.invalidColor : null,
                      ),
                      onChanged: (s) {
                        final c = parseHex(s);
                        setState(() {
                          _invalid = c == null;
                          if (c != null) _hsv = HSVColor.fromColor(Color(c));
                        });
                      },
                      onSubmitted: (_) => _submit(),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        if (widget.nullable)
          TextButton(
            onPressed: () => Navigator.pop(context, const _Picked(null)),
            child: Text(t.brandColorNone),
          ),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(t.cancel),
        ),
        FilledButton(
          onPressed: _invalid ? null : _submit,
          child: Text(t.save),
        ),
      ],
    );
  }
}
