import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Pull to refresh drawn with the expressive loading indicator, which morphs
/// along with the pull. Drag handling stays with [RefreshIndicator].
class AppRefreshIndicator extends StatefulWidget {
  const AppRefreshIndicator({
    super.key,
    this.refreshKey,
    required this.onRefresh,
    required this.child,
  });

  final GlobalKey<RefreshIndicatorState>? refreshKey;
  final RefreshCallback onRefresh;
  final Widget child;

  @override
  State<AppRefreshIndicator> createState() => _AppRefreshIndicatorState();
}

class _AppRefreshIndicatorState extends State<AppRefreshIndicator> {
  /// Share of the viewport that has to be pulled before [RefreshIndicator]
  /// arms itself.
  static const _armedFraction = 0.25 / 1.5;

  final _pull = ValueNotifier<double>(0);
  RefreshIndicatorStatus? _status;

  bool get _pulling =>
      _status == RefreshIndicatorStatus.drag ||
      _status == RefreshIndicatorStatus.armed;

  bool get _refreshing =>
      _status == RefreshIndicatorStatus.snap ||
      _status == RefreshIndicatorStatus.refresh;

  @override
  void dispose() {
    _pull.dispose();
    super.dispose();
  }

  void _handleStatus(RefreshIndicatorStatus? status) {
    if (!mounted) return;
    setState(() {
      final started = status == RefreshIndicatorStatus.drag && !_pulling;
      if (started) _pull.value = 0;
      _status = status;
    });
  }

  bool _handleScroll(ScrollNotification notification) {
    if (!_pulling || notification.depth != 0) return false;
    final delta = switch (notification) {
      ScrollUpdateNotification(:final scrollDelta) => scrollDelta ?? 0,
      OverscrollNotification(:final overscroll) => overscroll,
      _ => 0.0,
    };
    final distance = notification.metrics.viewportDimension * _armedFraction;
    if (delta != 0 && distance > 0) {
      _pull.value = math.max(0, _pull.value - delta / distance);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final semanticsLabel = MaterialLocalizations.of(context)
        .refreshIndicatorSemanticLabel;
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        NotificationListener<ScrollNotification>(
          onNotification: _handleScroll,
          child: RefreshIndicator.noSpinner(
            key: widget.refreshKey,
            onRefresh: widget.onRefresh,
            onStatusChange: _handleStatus,
            child: widget.child,
          ),
        ),
        IgnorePointer(
          child: ValueListenableBuilder<double>(
            valueListenable: _pull,
            builder: (context, pull, _) {
              final visible = _refreshing || (_pulling && pull > 0);
              final progress = _refreshing ? 1.0 : math.min(pull, 1.0);
              return AnimatedSwitcher(
                duration: Durations.short3,
                child: visible
                    ? Transform.translate(
                        offset: Offset(0, 8 + 16 * progress),
                        child: Transform.scale(
                          scale: .5 + .5 * progress,
                          child: LoadingIndicator.contained(
                            value: _refreshing ? null : progress,
                            semanticsLabel: semanticsLabel,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              );
            },
          ),
        ),
      ],
    );
  }
}
