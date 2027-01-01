import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:oronbox/src/app/generated/app_localizations.dart';
import 'package:oronbox/src/core/errors/coded_error.dart';
import 'package:oronbox/src/core/services/build_capabilities.dart';
import 'package:oronbox/src/features/devices/controllers/device_manager.dart';
import 'package:oronbox/src/features/plugins/domain/plugin_execution_models.dart';

/// Error codes understood by the OronBox client.
///
/// Keep this list in sync with the server's `errorBody` codes. It is also
/// used when a code is embedded in a plain exception string.
const oronBoxKnownErrorCodes = <String>{
  'canopus_incompatible',
  'canopus_manager_unresponsive',
  'canopus_target_mismatch',
  'canopus_invalid_package',
  'canopus_module_mismatch',
  'canopus_timeout',
  'canopus_command_rejected',
  'canopus_invalid_response',
  'canopus_module_list_incomplete',
  'canopus_target_missing',
  'canopus_transport_unavailable',

  'no_device',
  'device_not_connected',
  'resource_archive_invalid',
  'resource_archive_too_large',
  'mass_transfer_too_many_parts',
  'astrobox_access_check_failed',
  'astrobox_creator_login_required',
  'astrobox_decryption_failed',
  'astrobox_purchase_required',
  'wasm_compatibility_required',
  UnofficialBuildException.errorCode,
  'plugin_python_runtime_missing',
  'plugin_runtime_checksum_failed',
  'plugin_runtime_storage_full',
  'private_state_read_failed',
  'private_state_write_failed',
  'already_exists',
  'announcement_read_failed',
  'announcements_read_failed',
  'attributes_failed',
  'auth_required',
  'bandbbs_grant_invalid',
  'bandbbs_refresh_failed',
  'bandbbs_reauthorization_required',
  'bandbbs_refresh_unavailable',
  'session_unavailable',
  'refresh_unavailable',
  'revoke_unavailable',
  'bandbbs_scope_forbidden',
  'banned',
  'blob_failed',
  'blob_not_found',
  'blog_failed',
  'cancelled',
  'collaborations_failed',
  'conflict',
  'connection_error',
  'creator_failed',
  'creator_frozen',
  'creator_invalid',
  'daemon_disconnected',
  'database_failed',
  'devices_failed',
  'document_not_found',
  'document_read_failed',
  'file_too_large',
  'forbidden',
  'grants_failed',
  'home_failed',
  'host_unavailable',
  'import_failed',
  'internal',
  'invalid_app',
  'invalid_argument',
  'invalid_before',
  'invalid_blob',
  'invalid_flow',
  'invalid_kind',
  'invalid_operation',
  'invalid_refresh_token',
  'invalid_reply',
  'invalid_request',
  'invalid_response',
  'invalid_target',
  'invalid_ticket',
  'invalid_upload',
  'invalid_url',
  'list_failed',
  'legal_document_unavailable',
  'moderation_settings_failed',
  'network_error',
  'request_timeout',
  'not_found',
  'not_installed',
  'oauth_start_failed',
  'payload_too_large',
  'plugin_delete_failed',
  'plugin_hook_failed',
  'plugin_invalid',
  'plugin_error',
  'plugin_not_found',
  'plugin_provider_unavailable',
  'plugin_not_owned',
  'plugin_save_failed',
  'plugins_failed',
  'post_not_found',
  'publish_failed',
  'quota_exceeded',
  'r2_unavailable',
  'rate_limited',
  'release_not_found',
  'release_read_failed',
  'resource_not_found',
  'service_unavailable',
  'session_expired',
  'xiaomi_account_session_expired',
  'oplus_account_session_expired',
  'oplus_account_authorization_failed',
  'oplus_account_network_failed',
  'oplus_account_response_invalid',
  'oplus_credentials_invalid',
  'oplus_device_info_failed',
  'oplus_binding_failed',
  'oplus_credentials_missing',
  'oplus_link_failed',
  'oplus_authentication_failed',
  'oplus_app_manager_failed',
  'oplus_uninstall_unconfirmed',
  'oplus_package_signature_required',
  'oplus_mode_failed',
  'oplus_protocol_negotiation_failed',
  'oplus_service_negotiation_failed',
  'oplus_pairing_failed',
  'target_lookup_failed',
  'token_create_failed',
  'token_decrypt_failed',
  'unauthenticated',
  'unauthorized',
  'upload_failed',
  'usage',
  'unsupported',
  'validation',
  'watchface_install_blocked',
  'watchface_downgrade',
  'device_busy',
  'file_already_exists',
  'file_transfer_failed',
  'install_low_storage',
  'install_low_battery',
  'install_quantity_limit',
  'certificate_error',
  'engineering_busy',
  'engineering_checksum',
  'engineering_device',
  'engineering_disconnected',
  'engineering_firmware',
  'engineering_mtu',
  'engineering_psn',
  'engineering_response',
  'engineering_timeout',
};

const _browserErrorCodes = <String>{
  'platform_capability_unavailable',
  'oauth_popup_blocked',
  'oauth_callback_failed',
};

/// Host tasks carry the code apart from an untranslated message. The code wins
/// when its translation names a cause; catch-all codes defer to the message.
String? taskErrorText(AppLocalizations l10n, String? code, String? message) {
  if (message == null || message.isEmpty) return code;
  if (!oronBoxKnownErrorCodes.contains(code) &&
      code?.startsWith('http_') != true) {
    return message;
  }
  final text = localizedErrorMessage(l10n, code);
  return text == l10n.errorOperationFailed || text == l10n.errorInvalidRequest
      ? message
      : code;
}

String localizedErrorMessage(AppLocalizations l10n, Object? error) {
  if (error case PluginExecutionException(
    code: 'plugin_error',
    :final message,
  )) {
    return localizedErrorMessage(l10n, message);
  }
  if (error is String) {
    final prefix = l10n
        .errorUnknownWithDetail('')
        .replaceAll('{detail}', '')
        .trim();
    if (prefix.isNotEmpty && error.startsWith(prefix)) {
      return error;
    }
  }
  final raw = _flattenError(error);
  final normalized = raw.toLowerCase();
  final code = _errorCode(error, normalized);
  if (code == 'platform_capability_unavailable') {
    return l10n.errorPlatformCapabilityUnavailable;
  }
  if (code == 'oauth_popup_blocked') return l10n.oauthPopupBlocked;
  if (code == 'oauth_callback_failed') {
    return l10n.settingsAccountBandBbsLoginFailed;
  }
  if (code == 'plugin_runtime_checksum_failed') {
    return l10n.pluginRuntimeChecksumFailed;
  }
  if (code == 'plugin_runtime_storage_full') {
    return l10n.pluginRuntimeStorageFull;
  }
  if (code == 'plugin_python_runtime_missing') {
    return l10n.pluginPythonRuntimeMissing;
  }
  if (code == UnofficialBuildException.errorCode) {
    return l10n.errorUnofficialBuild;
  }
  if (code == 'wasm_compatibility_required') {
    return l10n.wasmCompatibilityRequired;
  }
  switch (code) {
    case 'canopus_incompatible':
      return l10n.canopusIncompatible;
    case 'canopus_manager_unresponsive':
      return l10n.canopusManagerMessage;
    case 'canopus_target_mismatch':
      return l10n.canopusTargetMismatch;
    case 'canopus_invalid_package':
      return l10n.canopusInvalidPackage;
    case 'canopus_module_mismatch':
      return l10n.canopusModuleMismatch;
    case 'canopus_timeout':
      return l10n.canopusTransferTimeout;
    case 'canopus_command_rejected':
      return l10n.canopusRejected;
    case 'canopus_invalid_response':
    case 'canopus_module_list_incomplete':
    case 'canopus_target_missing':
      return l10n.canopusResponseInvalid;
    case 'canopus_transport_unavailable':
      return l10n.errorDeviceFeatureUnsupported;

    case 'device_not_connected':
      return l10n.errorDeviceNotReady;
    case 'resource_archive_invalid':
      return l10n.resourceArchiveInvalid;
    case 'resource_archive_too_large':
      return l10n.resourceArchiveTooLarge;
    case 'mass_transfer_too_many_parts':
      return l10n.massTransferTooManyParts;
    case 'engineering_firmware':
      return l10n.engineeringFirmwareError;
    case 'engineering_psn':
      return l10n.engineeringPsnError;
    case 'engineering_checksum':
      return l10n.engineeringChecksumError;
    case 'engineering_response':
      return l10n.engineeringResponseError;
    case 'engineering_timeout':
      return l10n.engineeringTimeout;
    case 'engineering_mtu':
      return l10n.engineeringMtuError;
    case 'engineering_busy':
      return l10n.engineeringBusyError;
    case 'engineering_device':
    case 'engineering_disconnected':
      return l10n.engineeringConnectionError;
    case 'astrobox_access_check_failed':
      return l10n.resourceAstroBoxAccessCheckFailed;
    case 'astrobox_decryption_failed':
      return l10n.resourceAstroBoxDecryptionFailed;
    case 'astrobox_creator_login_required':
      return l10n.creatorAstroBoxLoginRequired;
    case 'astrobox_purchase_required':
      return l10n.resourceAstroBoxPurchaseMessage;
    case 'watchface_downgrade':
      return l10n.watchfaceDowngradeMessage;
    case 'install_low_storage':
      return l10n.installLowStorageMessage;
    case 'install_low_battery':
      return l10n.installLowBatteryMessage;
    case 'install_quantity_limit':
      return l10n.installQuantityLimitMessage;
    case 'certificate_error':
      return l10n.errorCertificateVerificationFailed;
  }
  final backendMessage = _backendMessage(error);
  if (backendMessage != null) return backendMessage;
  switch (code) {
    case 'plugin_error':
      return l10n.pluginRunFailed;
    case 'plugin_disabled':
      return l10n.pluginDisabled;
    case 'plugin_stopped':
      return l10n.pluginStopped;
    case 'plugin_invalid':
      return l10n.pluginPackageCorruptedMessage;
    case 'plugin_format_retired':
      return l10n.pluginRetiredInstallNotice;
    case 'permission_denied':
    case 'permission_changed':
    case 'permission_not_declared':
      return l10n.pluginPermissionDenied;
  }
  if (error is CodedError) {
    final message = _firstErrorLine(error.message);
    if (message != error.code &&
        message.isNotEmpty &&
        !_isGenericAuthOrSessionMessage(message) &&
        taskErrorText(l10n, error.code, message) == message) {
      return localizedErrorMessage(l10n, message);
    }
  }

  switch (code) {
    case 'no_device':
      return l10n.errorDeviceNotReady;
    case 'device_busy':
      return l10n.errorDeviceBusy;
    case 'file_already_exists':
      return l10n.errorFileAlreadyExists;
    case 'file_transfer_failed':
      return l10n.errorFileTransferFailed;
    case 'private_state_read_failed':
      return l10n.privateStateLoadFailed;
    case 'private_state_write_failed':
      return l10n.privateStateSaveFailed;
    case 'legal_document_unavailable':
      return l10n.legalDocumentUnavailable;
    case 'request_timeout':
      return l10n.errorRequestTimeout;
    case 'watchface_install_blocked':
      return l10n.watchfaceRestrictedMessage;
    case 'invalid_refresh_token':
    case 'session_expired':
      return l10n.errorOronBoxSessionExpired;
    case 'xiaomi_account_session_expired':
      return l10n.errorXiaomiAccountSessionExpired;
    case 'oplus_account_session_expired':
      return l10n.errorOPlusAccountSessionExpired;
    case 'oplus_account_authorization_failed':
      return l10n.errorOPlusAccountAuthorizationFailed;
    case 'oplus_account_network_failed':
      return l10n.errorOPlusAccountNetworkFailed;
    case 'oplus_device_info_failed':
      return l10n.errorOPlusDeviceInfoFailed;
    case 'oplus_binding_failed':
      return l10n.errorOPlusBindingFailed;
    case 'oplus_credentials_invalid':
      return l10n.errorOPlusCredentialsInvalid;
    case 'oplus_credentials_missing':
      return l10n.errorOPlusCredentialsMissing;
    case 'oplus_link_failed':
      return l10n.errorOPlusLinkFailed;
    case 'oplus_authentication_failed':
      return l10n.errorOPlusAuthenticationFailed;
    case 'oplus_protocol_negotiation_failed':
      return l10n.errorOPlusProtocolNegotiationFailed;
    case 'oplus_service_negotiation_failed':
      return l10n.errorOPlusServiceNegotiationFailed;
    case 'oplus_app_manager_failed':
      return l10n.errorOPlusAppManagerFailed;
    case 'oplus_uninstall_unconfirmed':
      return l10n.errorOPlusUninstallUnconfirmed;
    case 'oplus_package_signature_required':
      return l10n.errorOPlusPackageSignatureRequired;
    case 'oplus_mode_failed':
      return l10n.errorOPlusModeFailed;
    case 'oplus_pairing_failed':
      return l10n.errorOPlusPairingFailed;
    case 'oplus_account_response_invalid':
      return l10n.errorOPlusAccountResponseInvalid;
    case 'auth_required':
    case 'unauthenticated':
    case 'bandbbs_grant_invalid':
    case 'bandbbs_reauthorization_required':
      return l10n.settingsBandBbsAccountRequired;
    case 'unauthorized':
    case 'http_401':
    case 'forbidden':
    case 'banned':
    case 'creator_frozen':
    case 'bandbbs_scope_forbidden':
    case 'plugin_not_owned':
    case 'http_403':
      return l10n.errorPermissionDenied;
    case 'plugin_provider_unavailable':
      return l10n.pluginProviderUnavailable;
    case 'not_found':
    case 'resource_not_found':
    case 'document_not_found':
    case 'blob_not_found':
    case 'post_not_found':
    case 'plugin_not_found':
    case 'release_not_found':
    case 'http_404':
      return l10n.errorContentNotFound;
    case 'conflict':
    case 'already_exists':
    case 'http_409':
      return l10n.errorRequestConflict;
    case 'rate_limited':
    case 'http_429':
      return l10n.errorRateLimited;
    case 'quota_exceeded':
      return l10n.errorDownloadQuotaExceeded;
    case 'payload_too_large':
    case 'file_too_large':
    case 'http_413':
      return l10n.errorFileTooLarge;
    case 'invalid_argument':
    case 'invalid_request':
    case 'creator_invalid':
    case 'invalid_before':
    case 'invalid_blob':
    case 'invalid_flow':
    case 'invalid_kind':
    case 'invalid_reply':
    case 'invalid_target':
    case 'invalid_ticket':
    case 'invalid_upload':
    case 'invalid_response':
    case 'invalid_app':
    case 'invalid_url':
    case 'validation':
    case 'usage':
    case 'http_400':
    case 'http_422':
      return l10n.errorInvalidRequest;
    case 'invalid_operation':
      return l10n.errorInvalidOperation;
    case 'not_installed':
      return l10n.errorNotInstalled;
    case 'unsupported':
      if (normalized.contains('music')) {
        return l10n.errorDeviceMusicUnsupported;
      }
      if (normalized.contains('record')) {
        return l10n.errorDeviceRecordingUnsupported;
      }
      if (normalized.contains('mirror')) {
        return l10n.errorDeviceScreenMirrorUnsupported;
      }
      return l10n.errorDeviceFeatureUnsupported;
    case 'network_error':
    case 'connection_error':
    case 'host_unavailable':
    case 'daemon_disconnected':
      return l10n.errorNetworkUnavailable;
    case 'service_unavailable':
    case 'database_failed':
    case 'home_failed':
    case 'blog_failed':
    case 'list_failed':
    case 'attributes_failed':
    case 'devices_failed':
    case 'announcements_read_failed':
    case 'announcement_read_failed':
    case 'document_read_failed':
    case 'plugins_failed':
    case 'release_read_failed':
    case 'grants_failed':
    case 'r2_unavailable':
    case 'bandbbs_refresh_unavailable':
    case 'session_unavailable':
    case 'refresh_unavailable':
    case 'revoke_unavailable':
    case 'http_500':
    case 'http_502':
    case 'http_503':
    case 'http_504':
      return l10n.errorServiceUnavailable;
    case 'cancelled':
      return l10n.errorOperationCancelled;
    case 'moderation_settings_failed':
    case 'bandbbs_refresh_failed':
    case 'blob_failed':
    case 'collaborations_failed':
    case 'oauth_start_failed':
    case 'plugin_delete_failed':
    case 'plugin_hook_failed':
    case 'plugin_save_failed':
    case 'target_lookup_failed':
    case 'token_create_failed':
    case 'token_decrypt_failed':
    case 'upload_failed':
    case 'creator_failed':
    case 'import_failed':
    case 'publish_failed':
    case 'internal':
      return l10n.errorOperationFailed;
  }

  // Raw Dio calls (resource catalogs, home feed, update checks, and similar
  // APIs) do not all have a feature-specific exception wrapper. Keep their
  // transport and HTTP failures on the same localized path as command errors.
  if (error is DioException) {
    final data = error.response?.data;
    if (data is Map && data['code']?.toString().trim().isNotEmpty == true) {
      // A coded response without message or details has nothing useful to
      // expose, so retain a localized fallback.
      return l10n.errorUnknown;
    }
    final status = error.response?.statusCode;
    if (status != null) {
      if (status >= 500) return l10n.errorServiceUnavailable;
      if (status >= 400) return l10n.errorInvalidRequest;
    }
    return switch (error.type) {
      DioExceptionType.cancel => l10n.errorOperationCancelled,
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout => l10n.errorOperationTimeout,
      DioExceptionType.connectionError => l10n.errorNetworkUnavailable,
      DioExceptionType.badCertificate =>
        l10n.errorCertificateVerificationFailed,
      _ => l10n.errorUnknown,
    };
  }

  // Only a code without a translation or a useful message gets here.
  if (error is CodedError) {
    return l10n.errorUnknown;
  }

  if (raw == DeviceManager.errorBluetoothUnavailable ||
      normalized.contains('bluetooth is not available') ||
      normalized.contains('bluetooth not available') ||
      normalized.contains('availabilitystate.unsupported')) {
    return l10n.errorBluetoothUnavailable;
  }

  if (normalized.contains('web serial api is not available')) {
    return l10n.errorWebSerialUnavailable;
  }

  if (normalized.contains('spp bond removal failed')) {
    return l10n.errorSppBondRemovalFailed;
  }

  if (normalized.contains('no rfcomm channel available')) {
    return l10n.errorUnknownWithDetail(_trimPlatformNoise(raw));
  }

  if (normalized.contains('certificate_verify_failed') ||
      normalized.contains('self signed certificate') ||
      normalized.contains('handshakeexception') ||
      normalized.contains('certificate verify failed')) {
    return l10n.errorCertificateVerificationFailed;
  }

  if (normalized.contains('ble connect failed: timeout') ||
      normalized.contains('ble connect failed: service discovery timed out') ||
      normalized.contains('ble notification subscription timed out')) {
    // All connection-failure causes (timeout or refused) share one message:
    // permissions, radio off, device occupied, or wrong device mode.
    return l10n.errorBluetoothConnectFailed;
  }

  // The BLE and SPP drivers normalize native failures into these stable
  // shapes at the Dart boundary; match the shape, not native wording.
  if (normalized.contains('ble connect failed') ||
      normalized.contains('spp connect failed') ||
      normalized.contains('ble device was not discovered') ||
      normalized.contains('unknown deviceid')) {
    return l10n.errorBluetoothConnectFailed;
  }

  if (normalized.contains('ble write timed out')) {
    return l10n.errorBluetoothDisconnected;
  }

  if (normalized.contains('bluetooth permission is required')) {
    return l10n.errorBluetoothUnavailable;
  }

  if (normalized.contains('timeout') ||
      normalized.contains('timed out') ||
      normalized.contains('future not completed') ||
      normalized.contains('操作超时')) {
    final detail = _trimPlatformNoise(raw);
    if (error is TimeoutException ||
        detail.startsWith('TimeoutException') ||
        detail.contains('Future not completed')) {
      return l10n.errorOperationTimeout;
    }
    return detail.isEmpty
        ? l10n.errorOperationTimeout
        : l10n.errorUnknownWithDetail(detail);
  }

  if (normalized.contains('device not ready')) {
    return l10n.errorDeviceNotReady;
  }

  if (normalized.contains('unsupported or unrecognized file type') ||
      normalized.contains('unsupported file type') ||
      normalized.contains('unsupported file')) {
    return l10n.errorUnsupportedFileType;
  }

  if (normalized.contains('music') &&
      (normalized.contains('unsupported') ||
          normalized.contains('not support') ||
          normalized.contains('unavailable'))) {
    return l10n.errorDeviceMusicUnsupported;
  }

  if ((normalized.contains('record') || normalized.contains('recording')) &&
      (normalized.contains('unsupported') ||
          normalized.contains('not support') ||
          normalized.contains('unavailable'))) {
    return l10n.errorDeviceRecordingUnsupported;
  }

  if (normalized.contains('mirror') &&
      (normalized.contains('unsupported') ||
          normalized.contains('not support') ||
          normalized.contains('unavailable'))) {
    return l10n.errorDeviceScreenMirrorUnsupported;
  }

  if (error is UnsupportedError ||
      normalized.contains('unsupportederror') ||
      normalized.contains('unsupported operation') ||
      normalized.contains('operation not supported') ||
      normalized.contains('feature not supported') ||
      normalized.contains('does not advertise') ||
      normalized.contains('does not support') ||
      normalized.contains('is not supported') ||
      normalized.contains('not supported')) {
    return l10n.errorDeviceFeatureUnsupported;
  }

  if (normalized.contains('required ble characteristics not found') ||
      normalized.contains('characteristic') &&
          normalized.contains('not found')) {
    final detail = _trimPlatformNoise(raw);
    return normalized.contains('discovered:')
        ? l10n.errorUnknownWithDetail(detail)
        : l10n.errorBleCharacteristicsMissing;
  }

  if (normalized.contains('send_failed') ||
      normalized.contains('disconnected') ||
      normalized.contains('not connected') ||
      normalized.contains('传输端点尚未连接') ||
      normalized.contains('socket is not connected')) {
    return l10n.errorBluetoothDisconnected;
  }

  if (normalized.contains('connect_failed') ||
      normalized.contains('connect failed on channel') ||
      normalized.contains('universalble.connect failed') ||
      normalized.contains('连接被拒绝') ||
      normalized.contains('设备或资源忙') ||
      normalized.contains('无法分配内存')) {
    return l10n.errorBluetoothConnectFailed;
  }

  if (normalized.contains('username or password is incorrect')) {
    return l10n.errorAccountPasswordIncorrect;
  }

  if (normalized.contains('bandbbs account is not signed in')) {
    return l10n.settingsBandBbsAccountRequired;
  }

  if (normalized.contains('huami account is not signed in')) {
    return l10n.settingsHuamiAccountRequired;
  }

  if (normalized.contains('xiaomi_account_session_expired') ||
      normalized.contains('xiaomi account session expired')) {
    return l10n.errorXiaomiAccountSessionExpired;
  }

  if (normalized.contains('2fa') ||
      normalized.contains('two-factor') ||
      normalized.contains('did not return account cookies')) {
    return l10n.errorAccountTwoFactorIncomplete;
  }

  if (raw.trim().isEmpty) {
    return l10n.error;
  }

  return l10n.errorUnknownWithDetail(_trimPlatformNoise(raw));
}

String _errorCode(Object? error, String normalized) {
  if (error is CodedError) return error.code.trim().toLowerCase();
  if (normalized.contains('wasm_compatibility_required')) {
    return 'wasm_compatibility_required';
  }
  if (error is DioException) {
    if (error.error is UnofficialBuildException) {
      return UnofficialBuildException.errorCode;
    }
    final data = error.response?.data;
    if (data is Map) {
      final nested = data['error'];
      final responseCode =
          (nested is Map ? nested['code'] : nested ?? data['code'])
              ?.toString()
              .trim()
              .toLowerCase();
      if (responseCode != null && responseCode.isNotEmpty) {
        return responseCode;
      }
    }
    final status = error.response?.statusCode;
    if (status != null) return 'http_$status';
  }
  if (normalized.contains('oronbox session expired')) return 'session_expired';
  if (normalized.contains('bandbbs account is not signed in')) {
    return 'auth_required';
  }
  var text = normalized.trim();
  for (final prefix in const ['exception: ', 'bad state: ']) {
    if (text.startsWith(prefix)) text = text.substring(prefix.length);
  }
  final tokenMatch = RegExp(r'^[a-z0-9_]+').firstMatch(text);
  if (tokenMatch != null &&
      (oronBoxKnownErrorCodes.contains(tokenMatch.group(0)) ||
          _browserErrorCodes.contains(tokenMatch.group(0)))) {
    return tokenMatch.group(0)!;
  }
  for (final known in [..._browserErrorCodes, ...oronBoxKnownErrorCodes]) {
    if (text.startsWith(known)) return known;
  }
  final http = RegExp(
    r'\bhttp[_ ](400|401|403|404|409|413|422|429|500|502|503|504)\b',
  ).firstMatch(text);
  return http == null ? '' : 'http_${http.group(1)}';
}

String _flattenError(Object? error) {
  if (error == null) {
    return '';
  }
  if (error is PlatformException) {
    return [
      error.code,
      if (error.message != null) error.message!,
      if (error.details != null) error.details.toString(),
    ].join(' ');
  }
  return error.toString();
}

bool _isGenericAuthOrSessionMessage(String message) {
  final lower = message.trim().toLowerCase();
  return lower == 'the server could not complete the request' ||
      lower == 'http request failed' ||
      lower == 'the selected file is too large' ||
      lower == 'the server rejected the selected file' ||
      lower == 'the request to the oronbox server failed' ||
      lower.startsWith('the oronbox server returned http ') ||
      lower == 'moderation service is unavailable' ||
      lower == 'the server did not respond in time' ||
      lower == 'unable to connect to the oronbox server' ||
      lower == 'oronbox session expired' ||
      lower == 'bandbbs account is not signed in' ||
      lower == 'bad state: bandbbs account is not signed in' ||
      lower == 'xiaomi account session expired' ||
      lower == 'xiaomi_account_session_expired' ||
      lower == 'auth_required' ||
      lower == 'invalid_refresh_token' ||
      lower == 'session_expired' ||
      lower == 'unauthenticated' ||
      lower == 'watchface_install_blocked' ||
      lower == 'watchface file is corrupted and cannot be installed' ||
      lower.contains('无法安装疑似来自官方表盘商城的表盘') ||
      lower.contains('禁止安装疑似来自官方表盘商城的表盘') ||
      lower.contains('suspected of being from the official watchface store');
}

String? _backendMessage(Object? error) {
  String? message;
  if (error is CodedError) {
    if (!isServerAuthored(error)) return null;
    message = error.message;
  } else if (error is DioException) {
    final data = error.response?.data;
    if (data is Map) {
      for (final key in const ['message', 'error', 'detail']) {
        final value = data[key];
        if (value is String && value.trim().isNotEmpty) {
          message = value;
          break;
        }
      }
    }
  }
  if (message == null) return null;
  final visibleMessage = _firstErrorLine(message);
  if (visibleMessage.isEmpty ||
      _isGenericAuthOrSessionMessage(visibleMessage)) {
    return null;
  }
  return visibleMessage;
}

String _trimPlatformNoise(String raw) {
  var text = _firstErrorLine(raw);
  if (text.startsWith('Exception: ')) {
    text = text.substring('Exception: '.length);
  }
  if (text.startsWith('Bad state: ')) {
    text = text.substring('Bad state: '.length);
  }
  return text;
}

String _firstErrorLine(String text) =>
    text.replaceAll('\r\n', '\n').split('\n').first.trim();
