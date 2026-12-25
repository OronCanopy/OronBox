import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/widgets/page_container.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/features/resources/application/creator/creator_workspace_controller.dart';
import 'package:oronbox/src/features/resources/domain/creator_workspace.dart';

import 'creator_shared.dart';

class CreatorCreateWizard extends ConsumerStatefulWidget {
  const CreatorCreateWizard({super.key});
  @override
  ConsumerState<CreatorCreateWizard> createState() =>
      _CreatorCreateWizardState();
}

class _CreatorCreateWizardState extends ConsumerState<CreatorCreateWizard> {
  final _name = TextEditingController();
  final _repoName = TextEditingController();
  var _kind = CreatorResourceKind.quickApp;
  var _creating = false;
  var _loadingRepos = false;
  var _createRepository = true;
  List<Map<String, Object?>> _repositories = const [];
  String? _selectedRepository;
  @override
  void dispose() {
    _name.dispose();
    _repoName.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _repoName.addListener(_refreshButton);
  }

  void _refreshButton() {
    if (mounted) setState(() {});
  }

  Future<void> _create() async {
    if (_creating || _name.text.trim().isEmpty) return;
    setState(() => _creating = true);
    final controller = ref.read(creatorWorkspaceProvider.notifier);
    try {
      if ((ref
                  .read(creatorWorkspaceProvider)
                  .grants['github_login']
                  ?.toString() ??
              '')
          .isEmpty) {
        await authorizeCreatorGitHub(context, controller);
      }
      if (!mounted) return;
      if ((ref
                  .read(creatorWorkspaceProvider)
                  .grants['github_login']
                  ?.toString() ??
              '')
          .isEmpty) {
        return;
      }
      if (_createRepository) {
        final repoName = _repoName.text.trim();
        if (repoName.isEmpty) return;
        await controller.create(
          '',
          _name.text.trim(),
          _kind,
          repoName: repoName,
          createRepository: true,
        );
      } else {
        final repoName = _selectedRepository;
        if (repoName == null) return;
        await controller.create(
          '',
          _name.text.trim(),
          _kind,
          repoName: repoName,
          createRepository: false,
        );
      }
      if (!mounted) return;
      final id = controller.currentState.selected?.resource.id;
      if (id != null) context.replace('/resources/creator/resources/$id');
    } catch (error) {
      if (mounted) showCreatorFailure(context, error);
    } finally {
      if (mounted) setState(() => _creating = false);
    }
  }

  Future<void> _loadRepositories() async {
    if (_loadingRepos) return;
    setState(() => _loadingRepos = true);
    try {
      final rows = await ref
          .read(creatorWorkspaceProvider.notifier)
          .githubRepositories();
      if (!mounted) return;
      setState(() {
        _repositories = rows;
        _selectedRepository ??= rows.firstOrNull?['name']?.toString();
      });
    } catch (error) {
      if (mounted) showCreatorFailure(context, error);
    } finally {
      if (mounted) setState(() => _loadingRepos = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: SysAppBar(secondary: true, title: Text(l10n.creatorNewResource)),
      body: PageContainer(
        child: ListView(
          children: [
            const SizedBox(height: 16),
            Center(
              child: SegmentedButton<CreatorResourceKind>(
                showSelectedIcon: false,
                segments: [
                  ButtonSegment(
                    value: CreatorResourceKind.quickApp,
                    label: Text(l10n.quickApp),
                    icon: const Icon(Icons.apps_outlined),
                  ),
                  ButtonSegment(
                    value: CreatorResourceKind.watchface,
                    label: Text(l10n.watchface),
                    icon: const Icon(Icons.watch_outlined),
                  ),
                  ButtonSegment(
                    value: CreatorResourceKind.resPack,
                    label: Text(l10n.resourceTypeResPack),
                    icon: const Icon(Icons.folder_zip_outlined),
                  ),
                  ButtonSegment(
                    value: CreatorResourceKind.canopus,
                    label: Text(l10n.module),
                    icon: const Icon(Icons.memory_outlined),
                  ),
                ],
                selected: {_kind},
                onSelectionChanged: _creating
                    ? null
                    : (value) => setState(() => _kind = value.single),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _name,
              autofocus: true,
              enabled: !_creating,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _create(),
              decoration: InputDecoration(labelText: l10n.creatorResourceName),
            ),
            const SizedBox(height: 16),
            SegmentedButton<bool>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: true,
                  label: Text(l10n.creatorCreateRepository),
                ),
                ButtonSegment(
                  value: false,
                  label: Text(l10n.creatorSelectRepository),
                ),
              ],
              selected: {_createRepository},
              onSelectionChanged: _creating
                  ? null
                  : (value) {
                      setState(() => _createRepository = value.single);
                      if (!value.single && _repositories.isEmpty) {
                        _loadRepositories();
                      }
                    },
            ),
            const SizedBox(height: 12),
            if (_createRepository)
              TextField(
                controller: _repoName,
                enabled: !_creating,
                decoration: InputDecoration(
                  labelText: l10n.creatorRepositoryName,
                  hintText: 'oronbox-resource',
                ),
              )
            else
              DropdownButtonFormField<String>(
                initialValue: _selectedRepository,
                decoration: InputDecoration(
                  labelText: l10n.creatorRepositoryName,
                ),
                items: [
                  for (final repository in _repositories)
                    DropdownMenuItem(
                      value: repository['name']?.toString(),
                      child: Text(repository['name']?.toString() ?? ''),
                    ),
                ],
                onChanged: _creating || _loadingRepos
                    ? null
                    : (value) => setState(() => _selectedRepository = value),
                hint: Text(
                  _loadingRepos
                      ? l10n.creatorOperationRefreshing
                      : l10n.creatorNoRepositories,
                ),
              ),
            const SizedBox(height: 24),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton(
                onPressed:
                    _creating ||
                        _name.text.trim().isEmpty ||
                        (_createRepository
                            ? _repoName.text.trim().isEmpty
                            : _selectedRepository == null || _loadingRepos)
                    ? null
                    : _create,
                child: _creating
                    ? const SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(l10n.oobeNext),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
