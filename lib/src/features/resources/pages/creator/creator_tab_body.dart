import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

class CreatorTabBody extends StatelessWidget {
  const CreatorTabBody({
    super.key,
    required this.onRefresh,
    this.refreshKey,
    this.header,
    this.status,
    this.sections = const [],
    this.bottomPadding,
  });

  final Future<void> Function() onRefresh;
  final GlobalKey<RefreshIndicatorState>? refreshKey;
  final Widget? header;
  final Widget? status;
  final List<Widget> sections;
  final double? bottomPadding;

  @override
  Widget build(BuildContext context) => PageContainer(
    padding: EdgeInsets.zero,
    child: RefreshIndicator(
      key: refreshKey,
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (header case final header?)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  StyleConstants.pagePadding,
                  StyleConstants.cardSpace,
                  StyleConstants.pagePadding,
                  StyleConstants.cardSpace,
                ),
                child: header,
              ),
            ),
          if (status case final status?)
            SliverFillRemaining(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  StyleConstants.pagePadding,
                  header == null ? StyleConstants.cardSpace : 0,
                  StyleConstants.pagePadding,
                  bottomPadding ?? StyleConstants.pagePadding,
                ),
                child: status,
              ),
            )
          else
            SliverPadding(
              padding: EdgeInsets.fromLTRB(
                StyleConstants.pagePadding,
                header == null ? StyleConstants.cardSpace : 0,
                StyleConstants.pagePadding,
                bottomPadding ?? StyleConstants.pagePadding,
              ),
              sliver: SliverList.list(children: sections),
            ),
        ],
      ),
    ),
  );
}

class CreatorFilters extends StatelessWidget {
  const CreatorFilters({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(spacing: StyleConstants.cardSpace, children: children),
  );
}
