import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/data/community/community_source.dart';

/// The monochrome mark of a resource source, tinted by the ambient icon theme.
class CommunitySourceIcon extends StatelessWidget {
  const CommunitySourceIcon(this.source, {super.key});

  final CommunitySourceId source;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final size = theme.size ?? 24;
    final asset = switch (source) {
      CommunitySourceId.astroboxRepo => 'assets/images/brands/astrobox.svg',
      CommunitySourceId.bandbbs => 'assets/images/brands/bandbbs.svg',
      _ => null,
    };
    if (asset != null) {
      return SvgPicture.asset(
        asset,
        width: size,
        height: size,
        colorFilter: ColorFilter.mode(
          theme.color ?? Theme.of(context).colorScheme.onSurface,
          BlendMode.srcIn,
        ),
      );
    }
    return Icon(
      source == CommunitySourceId.huamiAppStore
          ? Icons.functions
          : Icons.extension_outlined,
    );
  }
}
