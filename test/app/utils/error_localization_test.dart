import 'package:oronbox/src/device/oplus/oplus_credentials.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/app/generated/app_localizations_en.dart';
import 'package:oronbox/src/app/generated/app_localizations_ja.dart';
import 'package:oronbox/src/app/generated/app_localizations_ru.dart';
import 'package:oronbox/src/app/generated/app_localizations_zh.dart';
import 'package:oronbox/src/app/utils/error_localization.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/wasm/wasm_compatibility.dart';
import 'package:oronbox/src/core/errors/platform_capability_error.dart';
import 'package:oronbox/src/features/accounts/services/bandbbs_auth_service.dart';
import 'package:oronbox/src/device/core/device_state.dart';
import 'package:oronbox/src/features/plugins/domain/plugin_execution_models.dart';

void main() {
  final en = AppLocalizationsEn();
  final zh = AppLocalizationsZh();

  test('install queue localizes file transfer failures by code', () {
    for (final code in [
      'device_busy',
      'file_already_exists',
      'file_transfer_failed',
      'unsupported',
      'network_error',
    ]) {
      expect(
        localizedErrorMessage(zh, _TestCodedError(code, code)),
        localizedErrorMessage(zh, code),
      );
    }
    expect(localizedErrorMessage(zh, 'device_busy'), '设备正忙，请稍后重试');
    expect(localizedErrorMessage(zh, 'file_already_exists'), '设备上已有此文件');
    expect(
      localizedErrorMessage(zh, 'install_low_storage'),
      zh.installLowStorageMessage,
    );
    expect(
      localizedErrorMessage(en, 'file_transfer_failed'),
      'File transfer failed',
    );
  });

  test(
    'OPlus stage errors remain specific after crossing the host boundary',
    () {
      for (final entry in {
        'oplus_credentials_invalid': zh.errorOPlusCredentialsInvalid,
        'oplus_link_failed': zh.errorOPlusLinkFailed,
        'oplus_authentication_failed': zh.errorOPlusAuthenticationFailed,
        'oplus_mode_failed': zh.errorOPlusModeFailed,
        'oplus_app_manager_failed': zh.errorOPlusAppManagerFailed,
        'oplus_uninstall_unconfirmed': zh.errorOPlusUninstallUnconfirmed,
        'oplus_package_signature_required':
            zh.errorOPlusPackageSignatureRequired,
      }.entries) {
        expect(
          localizedErrorMessage(zh, OPlusConnectionException(entry.key)),
          entry.value,
        );
        expect(localizedErrorMessage(zh, entry.key), entry.value);
      }
    },
  );
  group('localizedErrorMessage', () {
    test(
      'device session errors remain localized through plugin boundaries',
      () {
        const disconnected = DeviceNotConnectedException('watch');
        for (final error in [
          disconnected,
          disconnected.toString(),
          PluginExecutionException('plugin', 'Plugin', disconnected.toString()),
          const PluginRuntimeException(
            'Device is not connected',
            code: 'device_not_connected',
          ),
        ]) {
          expect(localizedErrorMessage(zh, error), zh.errorDeviceNotReady);
          expect(localizedErrorMessage(en, error), en.errorDeviceNotReady);
        }
      },
    );

    test(
      'installation failures explain the cause in every supported language',
      () {
        for (final l10n in [
          en,
          zh,
          AppLocalizationsZhTw(),
          AppLocalizationsJa(),
          AppLocalizationsRu(),
        ]) {
          final messages = {
            'watchface_downgrade': l10n.watchfaceDowngradeMessage,
            'install_low_storage': l10n.installLowStorageMessage,
            'install_low_battery': l10n.installLowBatteryMessage,
            'install_quantity_limit': l10n.installQuantityLimitMessage,
            'resource_archive_invalid': l10n.resourceArchiveInvalid,
            'resource_archive_too_large': l10n.resourceArchiveTooLarge,
            'mass_transfer_too_many_parts': l10n.massTransferTooManyParts,
          };
          for (final entry in messages.entries) {
            expect(entry.value, isNot(entry.key));
            expect(localizedErrorMessage(l10n, entry.key), entry.value);
            expect(
              localizedErrorMessage(
                l10n,
                _TestCodedError(entry.key, 'Raw device diagnostic'),
              ),
              entry.value,
            );
          }
        }
        expect(
          localizedErrorMessage(en, 'install_low_storage'),
          'The device has insufficient reserved storage or has reached its item limit',
        );
        expect(
          localizedErrorMessage(en, 'install_low_battery'),
          'The device battery is too low',
        );
      },
    );
    test('compatibility protection remains localized across plugin errors', () {
      for (final error in [
        const WasmCompatibilityRequired(),
        'PluginExecutionException(test): wasm_compatibility_required',
      ]) {
        expect(localizedErrorMessage(zh, error), zh.wasmCompatibilityRequired);
      }
    });
    test('browser capability and popup errors describe the platform', () {
      expect(
        localizedErrorMessage(
          zh,
          const PlatformCapabilityError('Web cookies unavailable'),
        ),
        zh.errorPlatformCapabilityUnavailable,
      );
      expect(
        localizedErrorMessage(
          zh,
          'platform_capability_unavailable: Cross-origin scripts unavailable',
        ),
        zh.errorPlatformCapabilityUnavailable,
      );
      expect(
        localizedErrorMessage(
          zh,
          const _TestCodedError('oauth_popup_blocked', 'oauth_popup_blocked'),
        ),
        zh.oauthPopupBlocked,
      );
    });
    test('plugin provider placeholder has a localized user message', () {
      expect(
        localizedErrorMessage(zh, StateError('plugin_provider_unavailable')),
        zh.pluginProviderUnavailable,
      );
    });
    test('maps every connection failure shape to one unified message', () {
      const shapes = [
        // BLE link-establishment timeout (daemon wrapper included).
        'Bad state: connection: Failed to connect '
            '66F65DDF-EA1A-DE29-7CBC-509EB8DE2E2D: TimeoutException after '
            '0:00:12.000000: BLE connect failed: timeout (Xiaomi Smart Band 7); '
            'the device may be occupied by another host or tool, or out of range',
        // BLE post-connect stage timeouts.
        'TimeoutException after 0:00:10.000000: '
            'BLE connect failed: service discovery timed out',
        'TimeoutException after 0:00:08.000000: '
            'BLE notification subscription timed out for 00000002-0000-3512-2118-0009af100700',
        // BLE native failure, normalized at the driver boundary.
        'Bad state: BLE connect failed: connect_failed: gatt 133',
        // SPP native failures, normalized at the driver boundary.
        'Bad state: SPP connect failed: CONNECT_FAILED: '
            'connect failed: channel 5: -536870186, channel 1: -536870186',
        'Bad state: SPP connect failed: CONNECT_FAILED: '
            'read failed, socket might closed or timeout',
      ];

      for (final raw in shapes) {
        expect(
          localizedErrorMessage(en, raw),
          en.errorBluetoothConnectFailed,
          reason: raw,
        );
        expect(
          localizedErrorMessage(zh, raw),
          zh.errorBluetoothConnectFailed,
          reason: raw,
        );
      }
    });

    test('maps BLE write timeout to the disconnected message', () {
      const raw =
          'TimeoutException after 0:00:05.000000: '
          'BLE write timed out for 00000001-0000-3512-2118-0009af100700';

      expect(localizedErrorMessage(en, raw), en.errorBluetoothDisconnected);
    });

    test('maps missing bluetooth permission to the unavailable message', () {
      const raw =
          'PlatformException(MISSING_PERMISSION, '
          'Bluetooth permission is required, null, null)';

      expect(localizedErrorMessage(en, raw), en.errorBluetoothUnavailable);
    });

    test('maps SPP bond removal failures to actionable guidance', () {
      const raw =
          'SPP bond removal failed: removeBond() was rejected; bondState=12';

      expect(localizedErrorMessage(en, raw), en.errorSppBondRemovalFailed);
      expect(localizedErrorMessage(zh, raw), zh.errorSppBondRemovalFailed);
    });

    test('does not swallow generic timeouts', () {
      const raw = 'TimeoutException after 0:00:05.000000: Future not completed';

      expect(
        localizedErrorMessage(en, raw),
        isNot(en.errorBluetoothConnectFailed),
      );
      expect(localizedErrorMessage(zh, raw), zh.errorOperationTimeout);
    });

    test('is idempotent when string already starts with failure prefix', () {
      final msg = zh.errorUnknownWithDetail('Something went wrong');
      expect(localizedErrorMessage(zh, msg), msg);
    });

    test('preserves structured backend session messages', () {
      expect(
        localizedErrorMessage(
          en,
          const _ServerError(
            'invalid_refresh_token',
            'refresh token is invalid or expired',
          ),
        ),
        'refresh token is invalid or expired',
      );
      expect(
        localizedErrorMessage(
          zh,
          const _ServerError(
            'unauthorized',
            'OronBox access token is invalid or expired',
          ),
        ),
        'OronBox access token is invalid or expired',
      );
      expect(
        localizedErrorMessage(en, 'OronBox session expired'),
        en.errorOronBoxSessionExpired,
      );
    });

    test('localizes client auth and session errors for zh and en', () {
      expect(
        localizedErrorMessage(zh, const OronBoxAuthRequiredException()),
        zh.settingsBandBbsAccountRequired,
      );
      expect(
        localizedErrorMessage(en, const OronBoxAuthRequiredException()),
        en.settingsBandBbsAccountRequired,
      );
      expect(
        localizedErrorMessage(zh, const BandBbsSessionExpiredException()),
        zh.errorOronBoxSessionExpired,
      );
      expect(
        localizedErrorMessage(en, const BandBbsSessionExpiredException()),
        en.errorOronBoxSessionExpired,
      );
      expect(
        localizedErrorMessage(
          zh,
          StateError('BandBBS account is not signed in'),
        ),
        zh.settingsBandBbsAccountRequired,
      );
      expect(
        localizedErrorMessage(
          en,
          StateError('BandBBS account is not signed in'),
        ),
        en.settingsBandBbsAccountRequired,
      );
      expect(
        localizedErrorMessage(zh, 'invalid_refresh_token: application state'),
        zh.errorOronBoxSessionExpired,
      );
      expect(
        localizedErrorMessage(en, 'invalid_refresh_token: application state'),
        en.errorOronBoxSessionExpired,
      );
      expect(
        localizedErrorMessage(zh, 'watchface_install_blocked'),
        zh.watchfaceRestrictedMessage,
      );
      expect(
        localizedErrorMessage(en, 'watchface_install_blocked'),
        en.watchfaceRestrictedMessage,
      );
    });

    test('plugin errors use the reported code, even with opaque details', () {
      const failure = PluginExecutionException(
        'id',
        'Plugin',
        'detail',
        code: 'permission_denied',
      );
      expect(localizedErrorMessage(zh, failure), zh.pluginPermissionDenied);
      expect(
        localizedErrorMessage(en, const CommandError('plugin_error', 'detail')),
        en.pluginRunFailed,
      );
    });

    test('explains requests blocked by an unofficial build', () {
      expect(
        localizedErrorMessage(
          en,
          DioException(
            requestOptions: RequestOptions(path: '/resources'),
            error: const UnofficialBuildException(),
          ),
        ),
        en.errorUnofficialBuild,
      );
    });

    test('preserves structured backend messages', () {
      for (final code in oronBoxKnownErrorCodes) {
        expect(
          localizedErrorMessage(
            en,
            _ServerError(code, 'actual backend message'),
          ),
          switch (code) {
            'unofficial_build' => en.errorUnofficialBuild,
            'canopus_incompatible' => en.canopusIncompatible,
            'canopus_manager_unresponsive' => en.canopusManagerMessage,
            'canopus_target_mismatch' => en.canopusTargetMismatch,
            'canopus_invalid_package' => en.canopusInvalidPackage,
            'canopus_module_mismatch' => en.canopusModuleMismatch,
            'canopus_timeout' => en.canopusTransferTimeout,
            'canopus_command_rejected' => en.canopusRejected,
            'canopus_invalid_response' ||
            'canopus_module_list_incomplete' ||
            'canopus_target_missing' => en.canopusResponseInvalid,
            'canopus_transport_unavailable' => en.errorDeviceFeatureUnsupported,
            'astrobox_creator_login_required' =>
              en.creatorAstroBoxLoginRequired,
            'engineering_busy' => en.engineeringBusyError,
            'engineering_checksum' => en.engineeringChecksumError,
            'engineering_device' ||
            'engineering_disconnected' => en.engineeringConnectionError,
            'engineering_firmware' => en.engineeringFirmwareError,
            'engineering_mtu' => en.engineeringMtuError,
            'engineering_psn' => en.engineeringPsnError,
            'engineering_response' => en.engineeringResponseError,
            'engineering_timeout' => en.engineeringTimeout,
            'device_not_connected' => en.errorDeviceNotReady,
            'resource_archive_invalid' => en.resourceArchiveInvalid,
            'resource_archive_too_large' => en.resourceArchiveTooLarge,
            'mass_transfer_too_many_parts' => en.massTransferTooManyParts,
            'astrobox_access_check_failed' =>
              en.resourceAstroBoxAccessCheckFailed,
            'astrobox_decryption_failed' => en.resourceAstroBoxDecryptionFailed,
            'astrobox_purchase_required' => en.resourceAstroBoxPurchaseMessage,
            'wasm_compatibility_required' => en.wasmCompatibilityRequired,
            'plugin_python_runtime_missing' => en.pluginPythonRuntimeMissing,
            'plugin_runtime_checksum_failed' => en.pluginRuntimeChecksumFailed,
            'plugin_runtime_storage_full' => en.pluginRuntimeStorageFull,
            'watchface_downgrade' => en.watchfaceDowngradeMessage,
            'install_low_storage' => en.installLowStorageMessage,
            'install_low_battery' => en.installLowBatteryMessage,
            'install_quantity_limit' => en.installQuantityLimitMessage,
            'certificate_error' => en.errorCertificateVerificationFailed,
            _ => 'actual backend message',
          },
          reason: code,
        );
      }
    });

    test('app-authored errors read the same as objects and as stored text', () {
      for (final (code, message, expected) in [
        ('cancelled', 'Operation was cancelled', zh.errorOperationCancelled),
        ('not_found', 'App not found: demo', zh.errorContentNotFound),
        ('forbidden', 'Device is not authorized', zh.errorPermissionDenied),
        ('no_device', 'No paired devices found', zh.errorDeviceNotReady),
        (
          'xiaomi_account_session_expired',
          'Xiaomi account session expired; sign in again',
          zh.errorXiaomiAccountSessionExpired,
        ),
      ]) {
        final error = CommandError(code, message);
        expect(localizedErrorMessage(zh, error), expected, reason: code);
        expect(localizedErrorMessage(zh, '$error'), expected, reason: code);
      }
      expect(localizedErrorMessage(zh, 'banned'), zh.errorPermissionDenied);
    });

    test('catch-all codes explain the cause carried by the message', () {
      expect(
        localizedErrorMessage(
          zh,
          const CommandError('internal', 'BLE write timed out for x'),
        ),
        zh.errorBluetoothDisconnected,
      );
    });

    test('server messages survive the host boundary', () {
      final error = CommandError.fromJson(
        const CommandError(
          'conflict',
          'Release 2 is under review',
          serverAuthored: true,
        ).toJson(),
      );
      expect(localizedErrorMessage(zh, error), 'Release 2 is under review');
    });

    test('shows only the first line of backend messages', () {
      expect(
        localizedErrorMessage(
          en,
          const _ServerError('new_server_code', 'actual backend message'),
        ),
        'actual backend message',
      );
      expect(
        localizedErrorMessage(
          en,
          const _ServerError(
            'internal',
            'actual backend message',
            '#0 LocalCommandBus._execute (package:oronbox/command_bus.dart:1:1)\n'
                '#1 LocalCommandBus.execute (package:oronbox/command_bus.dart:2:2)',
          ),
        ),
        'actual backend message',
      );
      expect(
        localizedErrorMessage(
          en,
          const _ServerError('internal', 'actual backend message', {
            'stage': 'publish',
            'stackTrace': '#0 ignored',
          }),
        ),
        'actual backend message',
      );
    });

    test('localizes raw Dio transport and response failures safely', () {
      expect(
        localizedErrorMessage(
          en,
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/resources'),
            type: DioExceptionType.connectionError,
          ),
        ),
        en.errorNetworkUnavailable,
      );
      expect(
        localizedErrorMessage(
          en,
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/resources'),
            response: Response<Object?>(
              requestOptions: RequestOptions(path: '/api/v1/resources'),
              statusCode: 429,
            ),
            type: DioExceptionType.badResponse,
          ),
        ),
        en.errorRateLimited,
      );
      expect(
        localizedErrorMessage(
          en,
          DioException(
            requestOptions: RequestOptions(path: '/api/v1/resources'),
            response: Response<Object?>(
              requestOptions: RequestOptions(path: '/api/v1/resources'),
              statusCode: 400,
              data: {'code': 'future_server_code', 'detail': 'secret'},
            ),
            type: DioExceptionType.badResponse,
          ),
        ),
        'secret',
      );
    });

    test('localizes unsupported device capabilities and operations without blaming user input', () {
      final musicError = UnsupportedError(
        'This wearable does not support music transfer',
      );
      expect(
        localizedErrorMessage(zh, musicError),
        zh.errorDeviceMusicUnsupported,
      );
      expect(
        localizedErrorMessage(en, musicError),
        en.errorDeviceMusicUnsupported,
      );

      final musicServiceError = UnsupportedError(
        'Music management service is unavailable',
      );
      expect(
        localizedErrorMessage(zh, musicServiceError),
        zh.errorDeviceMusicUnsupported,
      );
      expect(
        localizedErrorMessage(en, musicServiceError),
        en.errorDeviceMusicUnsupported,
      );

      final recordingError = UnsupportedError(
        'Recording export is not supported on this device',
      );
      expect(
        localizedErrorMessage(zh, recordingError),
        zh.errorDeviceRecordingUnsupported,
      );
      expect(
        localizedErrorMessage(en, recordingError),
        en.errorDeviceRecordingUnsupported,
      );

      final mirrorError = UnsupportedError(
        'Screen mirroring is not supported on this device',
      );
      expect(
        localizedErrorMessage(zh, mirrorError),
        zh.errorDeviceScreenMirrorUnsupported,
      );
      expect(
        localizedErrorMessage(en, mirrorError),
        en.errorDeviceScreenMirrorUnsupported,
      );

      final genericUnsupported = UnsupportedError(
        'This wearable does not support this operation',
      );
      expect(
        localizedErrorMessage(zh, genericUnsupported),
        zh.errorDeviceFeatureUnsupported,
      );
      expect(
        localizedErrorMessage(en, genericUnsupported),
        en.errorDeviceFeatureUnsupported,
      );

      expect(
        localizedErrorMessage(zh, const _TestCodedError('unsupported', '')),
        zh.errorDeviceFeatureUnsupported,
      );
      expect(
        localizedErrorMessage(zh, const _TestCodedError('not_installed', '')),
        zh.errorNotInstalled,
      );
      expect(
        localizedErrorMessage(
          zh,
          const _TestCodedError('invalid_operation', ''),
        ),
        zh.errorInvalidOperation,
      );
    });
  });
}

class _ServerError extends _TestCodedError implements ServerAuthoredError {
  const _ServerError(super.code, super.message, [super.details]);

  @override
  bool get serverAuthored => true;
}

class _TestCodedError implements CodedError {
  const _TestCodedError(this.code, this.message, [this.details]);

  @override
  final String code;
  @override
  final String message;
  @override
  final Object? details;

  @override
  String toString() => message;
}
