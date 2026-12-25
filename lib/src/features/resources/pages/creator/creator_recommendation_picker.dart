import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/widgets/app_state_view.dart';

class CreatorRecommendationPicker extends StatefulWidget {
  const CreatorRecommendationPicker({super.key, required this.load});
  final Future<List<Map<String, dynamic>>> Function(bool plugins) load;

  @override
  State<CreatorRecommendationPicker> createState() =>
      _CreatorRecommendationPickerState();
}

class _CreatorRecommendationPickerState
    extends State<CreatorRecommendationPicker> {
  final _selected = <String, Map<String, dynamic>>{};
  final _entries = <bool, List<Map<String, dynamic>>>{};
  final _errors = <bool, Object>{};
  final _loading = <bool>{};
  bool _plugins = false, _required = false;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load(false);
  }

  Future<void> _load(bool plugins) async {
    if (_loading.contains(plugins)) return;
    setState(() {
      _loading.add(plugins);
      _errors.remove(plugins);
    });
    try {
      final entries = await widget.load(plugins);
      if (mounted) setState(() => _entries[plugins] = entries);
    } catch (error) {
      if (mounted) setState(() => _errors[plugins] = error);
    } finally {
      if (mounted) setState(() => _loading.remove(plugins));
    }
  }

  String _key(Map row) => '$_plugins:$_required:${row['id']}';

  Widget _results(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    if (_loading.contains(_plugins)) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_errors[_plugins] case final error?) {
      return SizedBox(
        height: 196,
        child: ErrorStateView(
          compact: true,
          retryLabel: l10n.retry,
          message: localizedErrorMessage(l10n, error),
          onRetry: () => _load(_plugins),
        ),
      );
    }
    final rows = (_entries[_plugins] ?? const [])
        .where(
          (row) => '${row['name']} ${row['id']}'.toLowerCase().contains(_query),
        )
        .toList();
    if (rows.isEmpty) {
      return SizedBox(
        height: 112,
        child: EmptyStateView(
          compact: true,
          title: l10n.creatorRecommendationsEmpty,
        ),
      );
    }
    final media = MediaQuery.of(context);
    return SizedBox(
      height: math.min(
        rows.length *
            math.max(72, MediaQuery.textScalerOf(context).scale(32) + 32),
        math.max(
          100,
          math.min(320, (media.size.height - media.viewInsets.bottom) * .45),
        ),
      ),
      child: ListView.builder(
        primary: false,
        shrinkWrap: true,
        itemCount: rows.length,
        itemBuilder: (context, index) {
          final row = rows[index];
          return CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              row['name'].toString(),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            value: _selected.containsKey(_key(row)),
            onChanged: (checked) => setState(() {
              if (checked == true) {
                _selected[_key(row)] = {
                  'type': _plugins ? 'plugin' : 'resource',
                  'name': row['name'],
                  'id': _plugins ? row['name'] : row['id'],
                  'required': _required,
                };
              } else {
                _selected.remove(_key(row));
              }
            }),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(l10n.creatorAddRecommendation),
      scrollable: true,
      content: SizedBox(
        width: 440,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text(l10n.resources)),
                ButtonSegment(value: true, label: Text(l10n.pluginsTab)),
              ],
              selected: {_plugins},
              onSelectionChanged: (value) {
                setState(() => _plugins = value.single);
                if (!_entries.containsKey(_plugins)) _load(_plugins);
              },
            ),
            const SizedBox(height: 12),
            SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  label: Text(l10n.resourceRecommendations),
                ),
                ButtonSegment(
                  value: true,
                  label: Text(l10n.resourceRequiredInstall),
                ),
              ],
              selected: {_required},
              onSelectionChanged: (value) =>
                  setState(() => _required = value.single),
            ),
            const SizedBox(height: 12),
            TextField(
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l10n.search,
              ),
              onChanged: (value) =>
                  setState(() => _query = value.toLowerCase()),
            ),
            const SizedBox(height: 12),
            _results(context),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _selected.isEmpty
              ? null
              : () => Navigator.pop(context, _selected.values.toList()),
          child: Text(l10n.add),
        ),
      ],
    );
  }
}
