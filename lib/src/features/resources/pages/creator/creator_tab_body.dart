import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/widgets/app_refresh_indicator.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

class CreatorTabBody extends StatelessWidget {
  const CreatorTabBody({
    super.key,
    required this.onRefresh,
    this.header,
    this.status,
    this.sections = const [],
  });

  final Future<void> Function() onRefresh;
  final Widget? header;
  final Widget? status;
  final List<Widget> sections;

  @override
  Widget build(BuildContext context) => PageContainer(
    padding: EdgeInsets.zero,
    child: AppRefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          if (header case final header?)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  StyleConstants.pagePadding,
                  0,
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
                  StyleConstants.pagePadding,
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
                StyleConstants.pagePadding,
              ),
              sliver: SliverList.list(children: sections),
            ),
        ],
      ),
    ),
  );
}
