import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:uuid/uuid.dart';
import 'package:oronbox/src/app/webview/app_webview_session.dart';
import 'package:oronbox/src/commands/command_protocol.dart';

/// One official Web SDK session, independent of the plugin's backend lifetime.
class PluginWebSession extends ChangeNotifier {
  PluginWebSession({required this.id, required this.host});
  final String id;
  final OronBoxCommandBus host;
  String token = const Uuid().v4();
  AppWebViewSession? view;
  Object? error;
  String title = '';
  bool canGoBack = false;
  bool _closed = false;
  int? _generation;
  Map<String, Object?>? _frontend;
  Map<String, double> _insets = const {
    'top': 0,
    'right': 0,
    'bottom': 0,
    'left': 0,
  };
  StreamSubscription<Map<String, Object?>>? _viewEvents;
  StreamSubscription<CommandEvent>? _hostEvents;

  Future<Object?> _execute(String method, Map<String, Object?> params) async {
    final result = await host.execute(
      OronBoxCommand(method: method, params: {'id': id, ...params}),
    );
    if (!result.ok) throw result.error!;
    return result.value;
  }

  Future<void> open() async {
    try {
      final frontend = (await _execute('plugin.web.frontend', const {}) as Map)
          .cast<String, Object?>();
      if (_closed) return;
      _frontend = frontend;
      _generation = (frontend['generation'] as num).toInt();
      final script = await rootBundle.loadString(
        'assets/scripts/runtimes/web-host.js',
      );
      if (_closed) return;
      final session = AppWebViewSession({
        'storage-scope': 'plugin:$id',
        'html':
            '<!doctype html><meta name="viewport" content="width=device-width,initial-scale=1"><style>html,body{margin:0;width:100%;height:100%;overflow:hidden}</style><script>$script</script>',
        'controlled-html': true,
        'channels': ['OronBoxPluginWeb'],
      });
      view = session;
      _viewEvents = session.events.listen((event) {
        if (event['type'] == 'error') {
          error = event['message'];
          notifyListeners();
        }
        if (event['type'] == 'loaded') {
          unawaited(_startFrame());
        }
        if (event['type'] == 'message' &&
            event['channel'] == 'OronBoxPluginWeb') {
          unawaited(_receive(event['message'] as String));
        }
      });
      unawaited(
        session.done.then((_) {
          if (!_closed) {
            error = StateError('Plugin browser session closed');
            notifyListeners();
          }
        }),
      );
      _hostEvents = host.events.listen((event) {
        if (event.event == 'plugin.web' &&
            event.data['id'] == id &&
            event.data['generation'] == _generation) {
          unawaited(
            _send({
              'type': 'event',
              'topic': event.data['topic'],
              'payload': event.data['payload'],
            }),
          );
        }
      });
      await session.initialize();
      if (_closed) {
        await session.close();
        return;
      }
      notifyListeners();
    } catch (failure) {
      if (!_closed) {
        error = failure;
        notifyListeners();
      }
    }
  }

  Future<void> _startFrame() async {
    if (_closed || _frontend == null) return;
    token = const Uuid().v4();
    error = null;
    try {
      await view?.invoke(
        'script',
        'window.__obPluginStart(${jsonEncode({'session': token, 'html': _frontend!['html'], 'insets': _insets})})',
      );
    } catch (failure) {
      if (!_closed) {
        error = failure;
        notifyListeners();
      }
    }
  }

  Future<void> _receive(String raw) async {
    if (_closed) return;
    Map<String, Object?> message;
    try {
      message = (jsonDecode(raw) as Map).cast<String, Object?>();
    } catch (_) {
      return;
    }
    if (message['session'] != token || message['astroboxWeb'] != 5) return;
    if (message['type'] == 'navigation-state') {
      title = message['title']?.toString() ?? '';
      canGoBack = message['canGoBack'] == true;
      notifyListeners();
    } else if (message['type'] == 'request') {
      final requestToken = token;
      try {
        final payload = await _execute('plugin.web.request', {
          'generation': _generation,
          'method': message['method'],
          'payload': message['payload'],
        });
        if (requestToken != token) return;
        await _send({
          'type': 'response',
          'id': message['id'],
          'ok': true,
          'payload': payload,
        });
      } catch (failure) {
        if (requestToken != token) return;
        await _send({
          'type': 'response',
          'id': message['id'],
          'ok': false,
          'payload': failure.toString(),
        });
      }
    }
  }

  Future<void> _send(Map<String, Object?> message) async {
    if (_closed) return;
    try {
      await view?.invoke(
        'script',
        'window.__obPluginMessage(${jsonEncode(message)})',
      );
    } catch (failure) {
      if (!_closed) {
        error = failure;
        notifyListeners();
      }
    }
  }

  void back() {
    if (canGoBack) unawaited(_send({'type': 'navigate-back'}));
  }

  void previewBack(double progress, {bool cancelled = false}) {
    if (!canGoBack || progress.isNaN || progress < 0 || progress > 1) return;
    unawaited(
      _send({'type': 'back-progress', 'progress': cancelled ? 0 : progress}),
    );
  }

  void cancelBackPreview() {
    unawaited(_send({'type': 'back-progress', 'progress': 0}));
  }

  void setInsets(Map<String, double> insets) {
    if (mapEquals(_insets, insets)) return;
    _insets = insets;
    unawaited(_send({'type': 'safe-area', 'insets': insets}));
  }

  @override
  void dispose() {
    _closed = true;
    unawaited(_viewEvents?.cancel());
    unawaited(_hostEvents?.cancel());
    unawaited(view?.close());
    super.dispose();
  }
}
