import 'package:oronbox/src/app/webview/app_webview_page.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';
import 'package:oronbox/src/core/models/bt_models.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/devices/pages/tools/device_settings_page.dart';
import 'package:oronbox/src/features/devices/pages/switch/xiaomi_pairing_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_more_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_files_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/miwear_engineering_operation_page.dart';
import 'package:oronbox/src/features/settings/pages/app_permissions_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/xiaomi_app_arrangement_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:oronbox/src/app/layout/app_navigation_bar.dart';
import 'package:oronbox/src/app/layout/app_scaffold.dart';
import 'package:oronbox/src/app/widgets/app_scaffold_messenger.dart';
import 'package:oronbox/src/app/widgets/dialog_helper.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';
import 'package:oronbox/src/data/community/community_source.dart';
import 'package:oronbox/src/features/resources/application/resource_catalog_providers.dart';
import 'package:oronbox/src/features/resources/domain/community_resource.dart';
import 'package:oronbox/src/features/devices/pages/apps/device_apps_page.dart';
import 'package:oronbox/src/features/devices/pages/devices_page.dart';
import 'package:oronbox/src/features/devices/pages/firmware/device_firmware_page.dart';
import 'package:oronbox/src/features/devices/pages/info/device_info_page.dart';
import 'package:oronbox/src/features/devices/pages/install/install_local_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/zeppos_more_features_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/voice_assistant_page.dart';
import 'package:oronbox/src/features/settings/pages/labs/feature_lab_page.dart';
import 'package:oronbox/src/features/ai/pages/global_ai_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/zeppos_app_side_debug_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/zeppos_app_settings_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/zeppos_setting_viewer_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/device_music_upload_page.dart';
import 'package:oronbox/src/features/devices/pages/tools/device_recordings_page.dart';
import 'package:oronbox/src/features/devices/health/pages/xiaomi_health_page.dart';
import 'package:oronbox/src/features/devices/health/pages/xiaomi_health_detail_page.dart';
import 'package:oronbox/src/features/devices/health/pages/xiaomi_health_debug_page.dart';
import 'package:oronbox/src/features/devices/health/pages/xiaomi_health_workout_page.dart';
import 'package:oronbox/src/features/devices/health/health_models.dart';
import 'package:oronbox/src/features/devices/pages/tools/xiaomi_device_feature_pages.dart';
import 'package:oronbox/src/features/devices/pages/tools/zeppos_voice_memos_page.dart';
import 'package:oronbox/src/features/devices/pages/switch/device_switch_page.dart';
import 'package:oronbox/src/features/debug/pages/debug_window_app.dart';
import 'package:oronbox/src/features/oobe/oobe_state.dart';
import 'package:oronbox/src/features/oobe/pages/oobe_page.dart';
import 'package:oronbox/src/features/devices/pages/watchfaces/device_watchfaces_page.dart';
import 'package:oronbox/src/features/devices/pages/modules/device_modules_page.dart';
import 'package:oronbox/src/features/devices/providers/pending_shared_device_provider.dart';
import 'package:oronbox/src/features/devices/services/device_share_link.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_center_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_resource_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_review_status_page.dart';
import 'package:oronbox/src/features/resources/pages/huami_publisher_page.dart';
import 'package:oronbox/src/features/resources/pages/queue_page.dart';
import 'package:oronbox/src/features/resources/pages/resource_detail_page.dart';
import 'package:oronbox/src/features/resources/pages/creator/creator_create_wizard.dart';
import 'package:oronbox/src/features/resources/pages/resources_page.dart';
import 'package:oronbox/src/features/settings/pages/acknowledgements_page.dart';
import 'package:oronbox/src/features/settings/pages/about_software_page.dart';
import 'package:oronbox/src/features/settings/pages/settings_page.dart';
import 'package:oronbox/src/features/settings/pages/clean_mode_page.dart';
import 'package:oronbox/src/features/settings/pages/app_data_page.dart';
import 'package:oronbox/src/features/settings/pages/bandbbs_account_page.dart';
import 'package:oronbox/src/features/settings/pages/legal_documents_page.dart';
import 'package:oronbox/src/features/settings/pages/local_server_page.dart';
import 'package:oronbox/src/features/plugins/pages/plugin_detail_page.dart';
import 'package:oronbox/src/features/plugins/pages/plugin_management_page.dart';
import 'package:oronbox/src/features/plugins/pages/plugins_page.dart';
import 'package:oronbox/src/features/plugins/widgets/plugin_browser_sessions.dart';
import 'package:oronbox/src/features/accounts/pages/mi_account_two_factor_page.dart';
import 'package:oronbox/src/features/messages/pages/inbox_page.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/resources',
    observers: [OronBoxDialog.observer],
    redirect: (context, state) {
      final uri = state.uri;
      final onOobe = uri.path == '/oobe';
      final onXiaomiVerification = uri.path == '/accounts/xiaomi/verify';
      if (!isOobeCompleted()) {
        // Until the agreements are accepted and the wizard is finished,
        // everything lands on the OOBE. OAuth callbacks are consumed by
        // DeviceDeepLinkHandler independently of the route.
        return onOobe || onXiaomiVerification ? null : '/oobe';
      }
      if (onOobe && uri.queryParameters['replay'] != '1') {
        return '/resources';
      }
      final clean = ref.read(appSettingsProvider).clean;
      if (uri.path == '/inbox' && !clean.inboxEnabled) {
        return clean.exploreEnabled ? '/resources' : '/devices';
      }
      if (uri.path.startsWith('/plugins') && !clean.pluginsEnabled) {
        return clean.exploreEnabled ? '/resources' : '/devices';
      }
      if (uri.path.startsWith('/resources')) {
        if (!clean.exploreEnabled) return '/devices';
        if (uri.path == '/resources' &&
            !clean.resourceLibraryEnabled &&
            clean.creatorEnabled) {
          return '/resources/creator';
        }
        if (uri.path.startsWith('/resources/creator') &&
            !clean.creatorEnabled) {
          return '/resources';
        }
        if (uri.path.startsWith('/resources/detail') &&
            !clean.resourceLibraryEnabled) {
          return '/resources';
        }
      }
      final device = DeviceShareLink.parse(uri.toString());
      if (device != null) {
        ref.read(pendingSharedDeviceProvider.notifier).set(device);
        return '/devices/switch';
      }
      return null;
    },
    routes: [
      pluginBrowserRoute(),
      GoRoute(
        path: '/accounts/xiaomi/verify',
        redirect: (context, state) =>
            state.extra is Uri ? null : '/settings/accounts',
        builder: (context, state) =>
            MiAccountTwoFactorPage(initialUrl: state.extra as Uri),
      ),
      GoRoute(path: '/home', redirect: (context, state) => '/resources'),
      GoRoute(path: '/oobe', builder: (context, state) => const OobePage()),
      GoRoute(
        path: '/debug',
        builder: (context, state) => const DebugWindowPage(embedded: true),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppScaffold(navigationShell: navigationShell);
        },
        branches: [
          StatefulShellBranch(
            observers: [resourceRouteObserver],
            routes: [
              GoRoute(
                path: '/resources',
                builder: (context, state) =>
                    const PrimaryBranchScaffold(child: ResourcesPage()),
                routes: [
                  GoRoute(
                    path: 'detail/:id',
                    builder: (context, state) {
                      final resource = state.extra as CommunityResource?;
                      late final Widget child;
                      if (resource != null) {
                        child = ResourceDetailPage(resource: resource);
                      } else {
                        child = ResourceDetailPage(
                          resource: CommunityResource(
                            ref: ResourceRef(
                              source:
                                  communitySourceIdByName(
                                    state.uri.queryParameters['source'] ?? '',
                                  ) ??
                                  ref.read(selectedCommunitySourceProvider),
                              id: state.pathParameters['id']!,
                            ),
                            name: '',
                            type: CommunityResourceType.quickApp,
                            paidType: CommunityPaidType.free,
                            authors: const [],
                            supportedDevices: const {},
                          ),
                        );
                      }
                      return OronBoxScaffoldMessenger(child: child);
                    },
                  ),

                  GoRoute(
                    path: 'huami-publisher',
                    builder: (context, state) => HuamiPublisherPage(
                      publisherName: state.uri.queryParameters['name'] ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'creator',
                    builder: (context, state) => const CreatorCenterPage(),
                    routes: [
                      GoRoute(
                        path: 'inbox',
                        builder: (context, state) =>
                            const InboxPage(creator: true),
                      ),
                      GoRoute(
                        path: 'resources',
                        builder: (context, state) =>
                            const CreatorCenterPage(initialTab: 1),
                        routes: [
                          GoRoute(
                            path: 'create',
                            builder: (context, state) =>
                                const CreatorCreateWizard(),
                          ),
                          GoRoute(
                            path: ':resourceId',
                            builder: (context, state) => CreatorResourcePage(
                              resourceId: state.pathParameters['resourceId'],
                            ),
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'reviews',
                        builder: (context, state) => CreatorCenterPage(
                          initialTab: 2,
                          initialReviewFilter:
                              state.uri.queryParameters['filter'],
                        ),
                        routes: [
                          GoRoute(
                            path: ':reviewId',
                            builder: (context, state) =>
                                CreatorReviewStatusPage(
                                  reviewId: state.pathParameters['reviewId']!,
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: '/accounts/authorize',
                builder: (context, state) =>
                    AppWebViewPage(session: state.extra! as AppWebViewSession),
              ),
              GoRoute(
                path: '/inbox',
                builder: (context, state) => const InboxPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/devices',
                builder: (context, state) =>
                    const PrimaryBranchScaffold(child: DevicesPage()),
                routes: [
                  GoRoute(
                    path: 'switch',
                    builder: (context, state) => const DeviceSwitchPage(),
                  ),
                  GoRoute(
                    path: 'pair',
                    redirect: (_, state) =>
                        state.extra is DeviceRecord ? null : '/devices/switch',
                    builder: (context, state) =>
                        XiaomiPairingPage(device: state.extra! as DeviceRecord),
                  ),
                  GoRoute(
                    path: 'info',
                    builder: (context, state) => const DeviceInfoPage(),
                  ),
                  GoRoute(
                    path: 'firmware',
                    builder: (context, state) => const OronBoxScaffoldMessenger(
                      child: DeviceFirmwarePage(),
                    ),
                  ),
                  GoRoute(
                    path: 'settings',
                    redirect: (_, state) =>
                        ref.read(deviceManagerProvider).currentDevice == null
                        ? '/devices'
                        : null,
                    builder: (context, state) => DeviceSettingsPage(
                      deviceId: ref
                          .read(deviceManagerProvider)
                          .currentDevice!
                          .addr,
                    ),
                    routes: [
                      GoRoute(
                        path: 'apps',
                        redirect: (_, state) =>
                            state.uri.queryParameters['device']?.isNotEmpty ==
                                true
                            ? null
                            : '/devices/settings',
                        builder: (context, state) => DeviceNotificationAppsPage(
                          deviceId: state.uri.queryParameters['device']!,
                        ),
                      ),
                      GoRoute(
                        path: 'app-arrangement',
                        builder: (context, state) =>
                            const XiaomiAppArrangementPage(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'install/:type',
                    builder: (context, state) {
                      final typeName = state.pathParameters['type']!;
                      final type = InstallType.values.firstWhere(
                        (e) => e.name == typeName,
                        orElse: () => InstallType.app,
                      );
                      return InstallLocalPage(type: type);
                    },
                  ),
                  GoRoute(
                    path: 'apps',
                    builder: (context, state) => const DeviceAppsPage(),
                    routes: [
                      GoRoute(
                        path: 'settings/:appId',
                        redirect: (context, state) =>
                            int.tryParse(state.pathParameters['appId'] ?? '') ==
                                null
                            ? '/devices/apps'
                            : null,
                        builder: (context, state) {
                          final appId = int.parse(
                            state.pathParameters['appId']!,
                          );
                          final title =
                              state.uri.queryParameters['title'] ??
                              '0x${appId.toRadixString(16).padLeft(8, '0')}';
                          return ZeppOsSettingViewerPage(
                            appId: appId,
                            title: title,
                          );
                        },
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'watchfaces',
                    builder: (context, state) => const DeviceWatchfacesPage(),
                  ),
                  GoRoute(
                    path: 'modules',
                    builder: (context, state) => const DeviceModulesPage(),
                  ),
                  GoRoute(
                    path: 'velaos-music',
                    builder: (context, state) =>
                        const DeviceMusicUploadPage(manageLibrary: true),
                  ),
                  GoRoute(
                    path: 'velaos-recordings',
                    builder: (context, state) => const DeviceRecordingsPage(),
                  ),
                  GoRoute(
                    path: 'velaos-health',
                    redirect: (_, state) => state.uri
                        .toString()
                        .replaceFirst('velaos-health', 'health')
                        .replaceFirst('/debug', '/files'),
                    routes: [
                      GoRoute(
                        path: ':tail(.*)',
                        redirect: (_, state) => state.uri
                            .toString()
                            .replaceFirst('velaos-health', 'health')
                            .replaceFirst('/debug', '/files'),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'health',
                    builder: (context, state) => const HealthPage(),
                    routes: [
                      GoRoute(
                        path: 'detail',
                        builder: (context, state) {
                          final args = state.extra;
                          final detailArgs = switch (args) {
                            XiaomiHealthDetailArgs value => value,
                            XiaomiHealthWorkoutRouteArgs value => value.health,
                            _ => null,
                          };
                          final child = detailArgs == null
                              ? const HealthPage()
                              : HealthDetailPage(args: detailArgs);
                          return OronBoxScaffoldMessenger(child: child);
                        },
                        routes: [
                          GoRoute(
                            path: 'workout/:id',
                            builder: (context, state) {
                              final extra = state.extra;
                              final preview = switch (extra) {
                                XiaomiHealthWorkoutRouteArgs value =>
                                  value.workout,
                                HealthWorkoutSummary value => value,
                                _ => null,
                              };
                              return OronBoxScaffoldMessenger(
                                child: HealthWorkoutPage(
                                  workoutId: state.pathParameters['id']!,
                                  preview: preview,
                                  deviceId:
                                      extra is XiaomiHealthWorkoutRouteArgs
                                      ? extra.health.deviceId
                                      : null,
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'files',
                        builder: (context, state) =>
                            const OronBoxScaffoldMessenger(
                              child: HealthActivityFilesPage(),
                            ),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'velaos-app-arrangement',
                    redirect: (_, _) => '/devices/settings/app-arrangement',
                  ),
                  GoRoute(
                    path: 'velaos-app-layout',
                    redirect: (context, state) =>
                        '/devices/velaos-app-arrangement',
                  ),
                  GoRoute(
                    path: 'velaos-app-order',
                    redirect: (context, state) =>
                        '/devices/velaos-app-arrangement',
                  ),
                  GoRoute(
                    path: 'velaos-alarms',
                    builder: (context, state) => const XiaomiAlarmsPage(),
                  ),
                  GoRoute(
                    path: 'velaos-phone-location',
                    redirect: (context, state) => '/settings/permissions',
                  ),
                  GoRoute(
                    path: 'velaos-weather',
                    builder: (context, state) => const DeviceWeatherPage(),
                  ),
                  GoRoute(
                    path: 'zeppos-more',
                    builder: (context, state) => const ZeppOsMoreFeaturesPage(),
                    routes: [
                      GoRoute(
                        path: 'xiao-ai',
                        redirect: (context, state) =>
                            '/settings/labs/voice-assistant',
                      ),
                      GoRoute(
                        path: 'voice-memos',
                        builder: (context, state) =>
                            const ZeppOsVoiceMemosPage(),
                      ),
                      GoRoute(
                        path: 'music',
                        builder: (context, state) =>
                            const DeviceMusicUploadPage(),
                      ),
                      GoRoute(
                        path: 'app-side',
                        builder: (context, state) =>
                            const ZeppOsAppSideDebugPage(),
                      ),
                      GoRoute(
                        path: 'settings',
                        builder: (context, state) =>
                            const ZeppOsAppSettingsPage(),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/queue',
                builder: (context, state) =>
                    const PrimaryBranchScaffold(child: QueuePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/plugins',
                builder: (context, state) => PrimaryBranchScaffold(
                  child: PluginsPage(
                    key: ValueKey(state.uri.queryParameters['plugin'] ?? ''),
                    targetPluginId: state.uri.queryParameters['plugin'] ?? '',
                  ),
                ),
                routes: [
                  GoRoute(
                    path: ':id',
                    builder: (context, state) =>
                        PluginDetailPage(pluginId: state.pathParameters['id']!),
                    routes: [
                      GoRoute(
                        path: 'manage',
                        builder: (context, state) => PluginManagementPage(
                          pluginId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'page',
                        builder: (context, state) {
                          final extra = state.extra;
                          final args = extra is PluginUiRouteArgs
                              ? extra
                              : null;
                          return OronBoxScaffoldMessenger(
                            child: PluginUiPage(
                              pluginId: state.pathParameters['id']!,
                              preview: args?.nodes,
                              title: args?.title ?? '',
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/settings',
                builder: (context, state) =>
                    const PrimaryBranchScaffold(child: SettingsPage()),
                routes: [
                  for (final category in SettingsCategory.values)
                    GoRoute(
                      path: category.name,
                      builder: (context, state) =>
                          SettingsPage(category: category),
                    ),
                  GoRoute(
                    path: 'data',
                    builder: (context, state) => const AppDataPage(),
                  ),
                  GoRoute(
                    path: 'clean-mode',
                    builder: (context, state) => const CleanModePage(),
                  ),
                  GoRoute(
                    path: 'about',
                    builder: (context, state) => const AboutSoftwarePage(),
                  ),
                  GoRoute(
                    path: 'permissions',
                    builder: (context, state) => const AppPermissionsPage(),
                  ),
                  GoRoute(
                    path: 'legal/:id',
                    builder: (context, state) => LegalDocumentPage(
                      id: state.pathParameters['id']!,
                      title: state.extra?.toString() ?? '',
                    ),
                  ),
                  GoRoute(
                    path: 'logs',
                    builder: (context, state) => const RuntimeLogsPage(),
                  ),
                  GoRoute(
                    path: 'labs',
                    builder: (context, state) => const FeatureLabPage(),
                    routes: [
                      GoRoute(
                        path: 'global-ai',
                        builder: (context, state) => const GlobalAiPage(),
                      ),
                      GoRoute(
                        path: 'miwear-engineering',
                        builder: (context, state) =>
                            const MiWearEngineeringPage(),
                        routes: [
                          GoRoute(
                            path: 'more',
                            builder: (context, state) =>
                                const MiWearEngineeringMorePage(),
                            routes: [
                              GoRoute(
                                path: 'operations/:id',
                                builder: (context, state) =>
                                    MiWearEngineeringOperationPage(
                                      operationId: state.pathParameters['id']!,
                                    ),
                              ),
                              GoRoute(
                                path: 'files',
                                builder: (context, state) =>
                                    MiWearEngineeringFilesPage(
                                      initialPath:
                                          state.uri.queryParameters['path'] ??
                                          '/data',
                                    ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      GoRoute(
                        path: 'voice-assistant',
                        builder: (context, state) => const VoiceAssistantPage(),
                      ),
                    ],
                  ),
                  GoRoute(
                    path: 'local-server',
                    builder: (context, state) => const LocalServerPage(),
                  ),
                  GoRoute(
                    path: 'bandbbs',
                    builder: (context, state) => const BandBbsAccountPage(),
                  ),
                  GoRoute(
                    path: 'team',
                    redirect: (context, state) => '/settings/about',
                  ),
                  GoRoute(
                    path: 'acknowledgements',
                    builder: (context, state) => const AcknowledgementsPage(),
                  ),
                  GoRoute(
                    path: 'licenses',
                    builder: (context, state) =>
                        const LicensePage(applicationName: 'OronBox'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
