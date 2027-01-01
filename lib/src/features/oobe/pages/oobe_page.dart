import 'package:oronbox/src/app/widgets/app_checkbox_tile.dart';

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:segmented_list/segmented_list.dart';

import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/app/modal/unofficial_build_dialog.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/app/utils/picked_file.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/markdown_style_sheet.dart';
import 'package:oronbox/src/app/widgets/sys_app_bar.dart';
import 'package:oronbox/src/core/logging/logging_service.dart';
import 'package:oronbox/src/core/network/app_http_transport.dart';
import 'package:oronbox/src/core/network/github_cdn.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';
import 'package:oronbox/src/core/utils/app_exit.dart';
import 'package:oronbox/src/core/utils/layout.dart';
import 'package:oronbox/src/features/accounts/application/host_accounts.dart';
import 'package:oronbox/src/features/accounts/widgets/mi_account_login_dialog.dart';
import 'package:oronbox/src/features/oobe/oobe_state.dart';
import 'package:oronbox/src/features/oobe/widgets/oobe_step_layout.dart';
import 'package:oronbox/src/features/settings/application/app_data_backup.dart';
import 'package:oronbox/src/features/settings/application/app_data_maintenance.dart';
import 'package:oronbox/src/features/settings/application/app_extension_backup.dart';
import 'package:oronbox/src/features/settings/pages/app_data_backup_dialog.dart';
import 'package:oronbox/src/features/settings/pages/legal_documents_page.dart';
import 'package:oronbox/src/features/settings/services/legal_agreements.dart';
import 'package:oronbox/src/host/application_host_provider.dart';
import 'package:oronbox/src/core/constants/style_constants.dart';

/// OronBox 初次使用引导流程
class OobePage extends ConsumerStatefulWidget {
  const OobePage({super.key});

  @override
  ConsumerState<OobePage> createState() => _OobePageState();
}

class _OobePageState extends ConsumerState<OobePage> {
  static const _totalSteps = 5;

  final _pageController = PageController();
  int _currentStep = 0;
  bool _termsAgreed = false;
  bool _privacyAgreed = false;
  bool _preAccepted = false;

  @override
  void initState() {
    super.initState();
    _preAccepted = isLegalAccepted();
    if (_preAccepted) {
      _termsAgreed = true;
      _privacyAgreed = true;
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  bool get _agreementReady {
    if (_preAccepted) return true;
    if (_currentStep == 1) return _termsAgreed;
    if (_currentStep == 2) return _privacyAgreed;
    return true;
  }

  Future<void> _goToPage(int page) async {
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _currentStep = page);
    if (!mounted) return;
    if (MediaQuery.disableAnimationsOf(context)) {
      _pageController.jumpToPage(page);
    } else {
      await _pageController.animateToPage(
        page,
        duration: oobeStepDuration,
        curve: Curves.easeInOutCubicEmphasized,
      );
    }
  }

  Future<void> _next() async {
    if (!_agreementReady) return;
    if (_currentStep == 2 && !_preAccepted) {
      await markLegalAccepted();
    }
    if (!mounted) return;
    if (_currentStep < _totalSteps - 1) {
      await _goToPage(_currentStep + 1);
    }
  }

  Future<void> _back() async {
    if (_currentStep > 0) {
      await _goToPage(_currentStep - 1);
    }
  }

  Future<void> _decline() async {
    if (canExitApp) {
      exitApp();
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    appScaffoldMessengerOf(context)
        .showSnackBar(SnackBar(content: Text(l10n.oobeDeclineWebHint)));
  }

  Future<void> _finish() async {
    await markOobeCompleted();
    if (!mounted) return;
    context.go('/resources');
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final wide =
        useWideLayout(size.width) ||
        (size.width >= LayoutBreakpoint.compact && size.width > size.height);
    return Scaffold(
      appBar: const SysAppBar(secondary: true, fullWindow: true),
      body: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: wide ? 1000 : 640),
            child: Column(
              children: [
                Expanded(
                  child: OobeStepLayout(
                    step: _currentStep,
                    wide: wide,
                    content: PageView(
                      controller: _pageController,
                      physics: const NeverScrollableScrollPhysics(),
                      children: [
                        _WelcomeStep(wide: wide),
                        _AgreementStep(
                          key: const ValueKey('terms'),
                          documentId: 'terms',
                          agreed: _termsAgreed,
                          onAgreed: (v) => setState(() => _termsAgreed = v),
                        ),
                        _AgreementStep(
                          key: const ValueKey('privacy'),
                          documentId: 'privacy',
                          agreed: _privacyAgreed,
                          onAgreed: (v) => setState(() => _privacyAgreed = v),
                        ),
                        _LoginStep(wide: wide),
                        const SizedBox.shrink(),
                      ],
                    ),
                  ),
                ),
                OobeBottomBar(
                  step: _currentStep,
                  totalSteps: _totalSteps,
                  onBack: _currentStep == 0 ? _decline : _back,
                  onNext: _currentStep == _totalSteps - 1
                      ? _finish
                      : _agreementReady
                      ? _next
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Step 0: 欢迎页，展示核心能力
class _WelcomeStep extends StatelessWidget {
  const _WelcomeStep({required this.wide});

  final bool wide;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return OobeStepList(
      wide: wide,
      sections: [
        SegmentedSection(
          tiles: [
            for (final (icon, title, description) in [
              (
                Icons.watch_outlined,
                l10n.oobeFeatureDevicesTitle,
                l10n.oobeFeatureDevicesBody,
              ),
              (
                Icons.storefront_outlined,
                l10n.oobeFeatureResourcesTitle,
                l10n.oobeFeatureResourcesBody,
              ),
              (
                Icons.extension_outlined,
                l10n.oobeFeaturePluginsTitle,
                l10n.oobeFeaturePluginsBody,
              ),
              (
                Icons.devices_outlined,
                l10n.oobeFeaturePlatformsTitle,
                l10n.oobeFeaturePlatformsBody,
              ),
              (
                Icons.code_rounded,
                l10n.oobeOpenSourceTitle,
                l10n.oobeOpenSourceBody,
              ),
            ])
              SegmentedTile(
                leading: Icon(icon),
                title: Text(title),
                description: Text(description),
              ),
          ],
        ),
      ],
    );
  }
}

/// Step 1 & 2: 条款与隐私协议
class _AgreementStep extends StatefulWidget {
  const _AgreementStep({
    super.key,
    required this.documentId,
    required this.agreed,
    required this.onAgreed,
  });

  final String documentId;
  final bool agreed;
  final ValueChanged<bool> onAgreed;

  @override
  State<_AgreementStep> createState() => _AgreementStepState();
}

class _AgreementStepState extends State<_AgreementStep> {
  final _scrollController = ScrollController();
  String? _data;
  String? _loadError;
  bool _bottomReached = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_markBottomReached);
    if (widget.agreed) {
      _bottomReached = true;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _load();
  }

  @override
  void dispose() {
    _scrollController.removeListener(_markBottomReached);
    _scrollController.dispose();
    super.dispose();
  }

  void _markBottomReached() {
    if (_bottomReached || !_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent - position.pixels <= 1) {
      setState(() => _bottomReached = true);
    }
  }

  Future<void> _load() async {
    final language = legalDocumentLanguage(Localizations.localeOf(context));
    setState(() => _loadError = null);
    try {
      final data = await LegalAgreements.read(widget.documentId, language);
      if (!mounted) return;
      setState(() {
        _data = data;
        if (widget.agreed) {
          _bottomReached = true;
        }
      });
    } catch (error) {
      if (mounted) {
        setState(
          () => _loadError = localizedErrorMessage(
            AppLocalizations.of(context)!,
            error,
          ),
        );
      }
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _markBottomReached());
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final data = _data;
    final surface = theme.cardTheme.color;
    const outer = Radius.circular(StyleConstants.cardRadius);
    const inner = Radius.circular(StyleConstants.radiusExtraSmall);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 2,
        children: [
          Expanded(
            child: Material(
              color: surface,
              borderRadius: const BorderRadius.vertical(
                top: outer,
                bottom: inner,
              ),
              clipBehavior: Clip.antiAlias,
              child: data == null
                  ? Center(
                      child: _loadError == null
                          ? const LoadingIndicator()
                          : Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(_loadError!),
                                const SizedBox(height: 8),
                                FilledButton.tonal(
                                  onPressed: _load,
                                  child: Text(l10n.retry),
                                ),
                              ],
                            ),
                    )
                  : Markdown(
                      // The step header already shows the document title.
                      data: data.replaceFirst(RegExp(r'^\s*# .*\n'), ''),
                      controller: _scrollController,
                      padding: const EdgeInsets.all(16),
                      styleSheet: markdownStyleSheetFromTheme(theme).copyWith(
                        p: theme.textTheme.bodyMedium?.copyWith(height: 1.55),
                        pPadding: const EdgeInsets.only(bottom: 12),
                        h2: theme.textTheme.titleMediumEmphasized,
                        h2Padding: const EdgeInsets.only(top: 12, bottom: 6),
                      ),
                    ),
            ),
          ),
          Material(
            color: surface,
            borderRadius: const BorderRadius.vertical(
              top: inner,
              bottom: outer,
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(4, 4, 16, 4),
              child: AppCheckboxRow(
                value: widget.agreed,
                onChanged: _bottomReached
                    ? (v) => widget.onAgreed(v ?? false)
                    : null,
                expanded: true,
                title: Text(
                  _bottomReached
                      ? l10n.oobeAgreeCheckbox
                      : l10n.oobeAgreementHint,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: _bottomReached
                        ? null
                        : theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Step 3: 登录账号与恢复备份
class _LoginStep extends ConsumerStatefulWidget {
  const _LoginStep({required this.wide});

  final bool wide;

  @override
  ConsumerState<_LoginStep> createState() => _LoginStepState();
}

class _LoginStepState extends ConsumerState<_LoginStep> {
  bool _restoring = false;
  final _dio = createAppHttpTransport(
    options: BaseOptions(
      connectTimeout: githubCdnProbeTimeout,
      sendTimeout: githubCdnProbeTimeout,
      receiveTimeout: githubCdnProbeTimeout,
    ),
  );

  @override
  void initState() {
    super.initState();
    _runSilentCdnTest();
  }

  @override
  void dispose() {
    _dio.close();
    super.dispose();
  }

  Future<void> _runSilentCdnTest() async {
    final results = await testGithubCdns(dio: _dio);
    if (!mounted) return;
    final fastest = fastestGithubCdn(results);
    if (fastest != null &&
        ref.read(appSettingsProvider).cdn == GitHubCdn.auto) {
      await ref.read(appSettingsProvider.notifier).setEffectiveCdn(fastest);
    }
  }

  Future<void> _restore() async {
    final l10n = AppLocalizations.of(context)!;
    setState(() => _restoring = true);
    final extStore = AppExtensionBackupStore();
    final backupService = AppDataBackupService(
      extensions: extStore,
      maintenance: <T>(action) => runWithAppDataMaintenance<T>(
        ref.read(applicationHostProvider),
        action,
      ),
    );
    try {
      final picked = await pickFileData(
        type: FileType.custom,
        allowedExtensions: const ['zip'],
        dialogTitle: l10n.appDataRestore,
        maxBytes: 512 * 1024 * 1024,
        loadBytes: true,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (bytes == null) return;
      final backup = await backupService.inspect(bytes);
      if (!mounted) return;
      final selection = await showBackupSelectionDialog(
        context,
        backup: backup,
      );
      if (selection == null || !mounted) return;
      await backupService.restore(
        AppDataBackup(
          settings: selectBackupSettings(
            backup.settings,
            includeSettings: selection.settings,
            includeAccounts: selection.accountCredentials,
          ),
          activityFiles: selection.health ? backup.activityFiles : const {},
          extensions: selection.extensions ? backup.extensions : const {},
          extensionFiles: selection.extensions
              ? backup.extensionFiles
              : const {},
          privateData: {
            if (selection.devices && backup.privateData.containsKey('devices'))
              'devices': backup.privateData['devices'],
            if (selection.accountCredentials) ...{
              if (backup.privateData.containsKey('xiaomi'))
                'xiaomi': backup.privateData['xiaomi'],
              if (backup.privateData.containsKey('huami'))
                'huami': backup.privateData['huami'],
            },
          },
        ),
      );
      if (!mounted) return;
      ref.invalidate(hostAccountsProvider);
      appScaffoldMessengerOf(context)
          .showSnackBar(SnackBar(content: Text(l10n.oobeRestoreSuccess)));
    } catch (error, stack) {
      getLogger('OobeRestore').warning('Restore failed', error, stack);
      if (mounted) {
        appScaffoldMessengerOf(context).showSnackBar(
          SnackBar(
            content: Text(
              error is PickedFileTooLarge
                  ? l10n.appDataArchiveTooLarge
                  : error is ExtensionBackupTargetMissing
                  ? l10n.appDataExtensionMissing
                  : l10n.appDataRestoreFailed,
            ),
          ),
        );
      }
    } finally {
      await extStore.close();
      if (mounted) setState(() => _restoring = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return OobeStepList(
      wide: widget.wide,
      sections: [
        SegmentedSection(
          tiles: [
            _bandBbsTile(context, ref, l10n),
            _xiaomiTile(context, ref, l10n),
            _huamiTile(context, ref, l10n),
          ],
        ),
        SegmentedSection(
          tiles: [
            SegmentedTile.navigation(
              leading: const SizedBox.square(
                dimension: StyleConstants.iconSize,
                child: Icon(Icons.settings_backup_restore_outlined),
              ),
              title: Text(l10n.oobeRestoreAction),
              value: _restoring
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : null,
              onPressed: _restoring ? null : (_) => _restore(),
            ),
          ],
        ),
      ],
    );
  }
}

SegmentedTile _bandBbsTile(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  final account = ref.watch(hostAccountsProvider.select((s) => s.bandbbs));
  return SegmentedTile.navigation(
    onPressed: account.isSignedIn || account.isBusy
        ? null
        : (_) => _startBandBbsLogin(context, ref),
    leading: const _BrandLogo(
      asset: 'assets/images/brands/bandbbs.svg',
      semanticsLabel: 'BandBBS',
    ),
    title: Text(l10n.settingsAccountBandBbsAccount),
    description: Text(
      account.isSignedIn
          ? (account.username?.isNotEmpty == true &&
                    account.userId?.isNotEmpty == true
                ? '${account.username} · ${account.userId}'
                : account.username ?? account.userId ?? l10n.settingsConnected)
          : l10n.oobeLoginBandBbsDesc,
    ),
    value: account.isBusy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(
            account.isSignedIn
                ? l10n.settingsConnected
                : l10n.settingsTapToSignIn,
          ),
  );
}

SegmentedTile _xiaomiTile(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  final account = ref.watch(hostAccountsProvider.select((s) => s.xiaomi));
  return SegmentedTile.navigation(
    onPressed: account.isSignedIn || account.isBusy
        ? null
        : (_) => showMiAccountLoginDialog(context),
    leading: const _MiLogo(),
    title: Text(l10n.settingsMiAccount),
    description: Text(
      account.isSignedIn
          ? (account.userId?.isNotEmpty == true
                ? account.userId!
                : l10n.settingsConnected)
          : l10n.oobeLoginXiaomiDesc,
    ),
    value: account.isBusy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(
            account.isSignedIn
                ? l10n.settingsConnected
                : l10n.settingsTapToSignIn,
          ),
  );
}

SegmentedTile _huamiTile(
  BuildContext context,
  WidgetRef ref,
  AppLocalizations l10n,
) {
  final account = ref.watch(hostAccountsProvider.select((s) => s.amazfit));
  return SegmentedTile.navigation(
    onPressed: account.isSignedIn || account.isBusy
        ? null
        : (_) => _showHuamiAccountLogin(context, ref),
    leading: const SizedBox.square(
      dimension: StyleConstants.iconSize,
      child: Center(child: Icon(Icons.functions)),
    ),
    title: Text(l10n.settingsHuamiAccount),
    description: Text(
      account.isSignedIn
          ? (account.username?.isNotEmpty == true
                ? account.username!
                : l10n.settingsConnected)
          : l10n.oobeLoginHuamiDesc,
    ),
    value: account.isBusy
        ? const SizedBox.square(
            dimension: 18,
            child: CircularProgressIndicator(strokeWidth: 2),
          )
        : Text(
            account.isSignedIn
                ? l10n.settingsConnected
                : l10n.settingsTapToSignIn,
          ),
  );
}

class _MiLogo extends StatelessWidget {
  const _MiLogo();

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: StyleConstants.iconSize,
      child: Center(
        child: SvgPicture.asset(
          'assets/images/brands/xiaomi.svg',
          width: 24,
          height: 24,
          colorFilter: ColorFilter.mode(
            Theme.of(context).colorScheme.onSurface,
            BlendMode.srcIn,
          ),
          semanticsLabel: 'Xiaomi',
        ),
      ),
    );
  }
}

class _BrandLogo extends StatelessWidget {
  const _BrandLogo({required this.asset, required this.semanticsLabel});

  final String asset;
  final String semanticsLabel;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: StyleConstants.iconSize,
      child: Center(
        child: SvgPicture.asset(
          asset,
          width: StyleConstants.iconSize,
          height: StyleConstants.iconSize,
          colorFilter: ColorFilter.mode(
            Theme.of(context).colorScheme.onSurface,
            BlendMode.srcIn,
          ),
          semanticsLabel: semanticsLabel,
        ),
      ),
    );
  }
}

Future<void> _startBandBbsLogin(BuildContext context, WidgetRef ref) async {
  if (!await ensureOfficialFeature(context, OfficialFeature.bandBbsLogin)) {
    return;
  }
  if (!context.mounted) return;
  final l10n = AppLocalizations.of(context)!;
  try {
    await ref.read(hostAccountsProvider.notifier).startBandBbsLogin();
    if (!context.mounted) return;
    appScaffoldMessengerOf(context).showSnackBar(
      SnackBar(content: Text(l10n.settingsAccountBandBbsOpenedBrowser)),
    );
  } catch (e) {
    if (!context.mounted) return;
    appScaffoldMessengerOf(context)
        .showSnackBar(SnackBar(content: Text(localizedErrorMessage(l10n, e))));
  }
}

Future<void> _showHuamiAccountLogin(BuildContext context, WidgetRef ref) async {
  final rootContext = context;
  final l10n = AppLocalizations.of(context)!;
  final accounts = ref.read(hostAccountsProvider.notifier);
  final credentials = await accounts.rememberedCredentials('amazfit');
  final existing = ref.read(hostAccountsProvider).amazfit;
  var rememberCredentials = credentials['remember'] == true;
  var username = rememberCredentials
      ? credentials['username']?.toString() ?? existing.username ?? ''
      : existing.username ?? '';
  var password = rememberCredentials
      ? credentials['password']?.toString() ?? ''
      : '';
  var running = false;
  var obscurePassword = true;
  String? error;
  if (!context.mounted) return;

  await showDialog<void>(
    context: context,
    builder: (dialogContext) {
      return StatefulBuilder(
        builder: (context, setState) {
          Future<void> submit() async {
            final normalizedUsername = username.trim();
            if (normalizedUsername.isEmpty || password.isEmpty) {
              setState(() {
                error = l10n.settingsHuamiAccountMissingCredentials;
              });
              return;
            }
            setState(() {
              running = true;
              error = null;
            });
            try {
              await ref
                  .read(hostAccountsProvider.notifier)
                  .loginAmazfit(
                    username: normalizedUsername,
                    password: password,
                  );
              await accounts.saveCredentials(
                provider: 'amazfit',
                remember: rememberCredentials,
                username: normalizedUsername,
                password: password,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop();
              }
              if (rootContext.mounted) {
                appScaffoldMessengerOf(rootContext).showSnackBar(
                  SnackBar(content: Text(l10n.settingsHuamiAccountSignedIn)),
                );
              }
            } catch (e) {
              setState(() {
                running = false;
                error = localizedErrorMessage(l10n, e);
              });
            }
          }

          return AlertDialog(
            title: Text(l10n.settingsHuamiAccountLoginTitle),
            content: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    initialValue: username,
                    onChanged: (value) => username = value,
                    enabled: !running,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: l10n.settingsHuamiAccountUsername,
                      prefixIcon: const Icon(Icons.account_circle_outlined),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    initialValue: password,
                    onChanged: (value) => password = value,
                    enabled: !running,
                    obscureText: obscurePassword,
                    decoration: InputDecoration(
                      labelText: l10n.settingsHuamiAccountPassword,
                      prefixIcon: const Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        onPressed: running
                            ? null
                            : () {
                                setState(() {
                                  obscurePassword = !obscurePassword;
                                });
                              },
                        icon: Icon(
                          obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                      ),
                    ),
                    onFieldSubmitted: (_) {
                      if (!running) submit();
                    },
                  ),
                  const SizedBox(height: 8),
                  AppCheckboxTile(
                    value: rememberCredentials,
                    onChanged: running
                        ? null
                        : (value) {
                            setState(() {
                              rememberCredentials = value ?? false;
                            });
                          },
                    contentPadding: EdgeInsets.zero,
                    title: Text(
                      l10n.settingsHuamiAccountRememberCredentials,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    controlAffinity: ListTileControlAffinity.leading,
                    dense: true,
                  ),
                  if (running) ...[
                    const SizedBox(height: 20),
                    const LinearProgressIndicator(),
                  ],
                  if (error != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      error!,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: running
                    ? null
                    : () {
                        Navigator.of(dialogContext).pop();
                      },
                child: Text(l10n.settingsCancel),
              ),
              FilledButton(
                onPressed: running ? null : submit,
                child: Text(l10n.settingsHuamiAccountLoginAndSave),
              ),
            ],
          );
        },
      );
    },
  );
}
