import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:oronbox/src/core/javascript/python_runtime_assets.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';

typedef PluginRuntimeDownloadState = ({
  bool running,
  bool preparing,
  int received,
  Object? error,
});
final pluginRuntimeDownloadProvider =
    NotifierProvider<PluginRuntimeDownload, PluginRuntimeDownloadState>(
      PluginRuntimeDownload.new,
    );

class PluginRuntimeDownload extends Notifier<PluginRuntimeDownloadState> {
  CancelToken? _cancel;
  @override
  PluginRuntimeDownloadState build() {
    ref.onDispose(cancel);
    return (running: false, preparing: false, received: 0, error: null);
  }

  void reset() {
    if (!state.running) {
      state = (running: false, preparing: false, received: 0, error: null);
    }
  }

  void cancel() {
    _cancel?.cancel();
  }

  Future<bool> download() async {
    if (state.running) return false;
    final token = CancelToken();
    _cancel = token;
    state = (running: true, preparing: false, received: 0, error: null);
    try {
      await PythonRuntimeAssets.install(
        cancel: token,
        cdn: ref.read(appSettingsProvider).effectiveCdn,
        onProgress: (received, preparing) {
          if (!token.isCancelled) {
            state = (
              running: true,
              preparing: preparing,
              received: received,
              error: null,
            );
          }
        },
      );
      return !token.isCancelled;
    } catch (error) {
      if (!token.isCancelled) {
        state = (
          running: false,
          preparing: false,
          received: state.received,
          error: error,
        );
      }
      return false;
    } finally {
      if (identical(_cancel, token)) {
        _cancel = null;
        state = (
          running: false,
          preparing: state.preparing,
          received: state.received,
          error: state.error,
        );
      }
    }
  }
}
