import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

class ResourceFilterRow extends StatelessWidget {
  const ResourceFilterRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: StyleConstants.cardSpace,
        children: children,
      ),
    ),
  );
}
