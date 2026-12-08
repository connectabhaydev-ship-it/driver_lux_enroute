import 'package:material_ui/material_ui.dart';

/// Zero-height [Divider]; colour and thickness default to the theme.
class CommonDivider extends StatelessWidget {
  const CommonDivider({this.thickness, this.color, super.key});

  final double? thickness;
  final Color? color;

  @override
  Widget build(BuildContext context) =>
      Divider(height: 0, thickness: thickness, color: color);
}
