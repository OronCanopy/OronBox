import 'dart:async';
import 'dart:convert';

import 'package:desktop_multi_window/desktop_multi_window.dart';
import 'package:oronbox/src/commands/command_protocol.dart';

WindowMethodChannel _channel(String key) =>
    WindowMethodChannel('org.oroncanopy.oronbox.host.$key');

class WindowCommandBus implements OronBoxCommandBus {
  WindowCommandBus(String key) : channel = _channel(key) {
    _ready = channel.setMethodCallHandler((call) async {
      if (!_events.isClosed) {
        _events.add(
          CommandEvent(call.method, data: jsonDecode(call.arguments as String)),
        );
      }
    });
  }

  final WindowMethodChannel channel;
  final _events = StreamController<CommandEvent>.broadcast();
  late final Future<void> _ready;

  @override
  Stream<CommandEvent> get events => _events.stream;

  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    try {
      await _ready;
      final result = await channel.invokeMethod<String>(
        command.method,
        jsonEncode(command.params),
      );
      return CommandResult.fromJson(jsonDecode(result!));
    } on WindowChannelException {
      return const CommandResult.failure(
        CommandError('host_unavailable', 'Main window disconnected'),
      );
    }
  }

  @override
  Future<void> close() async {
    await _ready;
    await channel.setMethodCallHandler(null);
    await _events.close();
  }
}

class WindowCommandBridge {
  WindowCommandBridge(this.host, this.pluginId)
    : channel = _channel(pluginId == null ? 'debug' : 'plugin.$pluginId');

  final OronBoxCommandBus host;
  final String? pluginId;
  final WindowMethodChannel channel;
  StreamSubscription<CommandEvent>? _events;
  String? _view;
  String? _owner;

  Future<void> start() => channel.setMethodCallHandler((call) async {
    final params = jsonDecode(call.arguments as String) as Map<String, dynamic>;
    if (!call.method.startsWith(pluginId == null ? 'debug.' : 'plugin.')) {
      throw UnsupportedError(call.method);
    }
    _events ??= host.events.where(_accepts).listen(_send);
    if (call.method == 'plugin.host.claim') _owner = params['owner'] as String;
    if (call.method == 'plugin.view.attach') _view = params['view'] as String;
    if (call.method == 'plugin.view.detach') _view = null;
    final result = await host.execute(
      OronBoxCommand(method: call.method, params: params),
    );
    return jsonEncode(result.toJson());
  });

  bool _accepts(CommandEvent event) {
    if (pluginId == null) return event.event.startsWith('debug.');
    return switch (event.event) {
      'plugin.state' ||
      'plugin.ui' ||
      'plugin.web' => event.data['id'] == pluginId,
      'plugin.hostRequest' || 'plugin.notice' =>
        event.data['pluginId'] == pluginId &&
            event.data['type'] != 'enqueueFile',
      'plugin.safeMode' || 'plugin.hostCancelled' => true,
      _ => false,
    };
  }

  Future<void> _send(CommandEvent event) async {
    try {
      await channel.invokeMethod<void>(event.event, jsonEncode(event.data));
    } on WindowChannelException {
      await _events?.cancel();
    }
  }

  Future<void> close() async {
    await _events?.cancel();
    await channel.setMethodCallHandler(null);
    if (_owner case final owner?) {
      await host.execute(
        OronBoxCommand(method: 'plugin.host.release', params: {'owner': owner}),
      );
    }
    if (_view case final view?) {
      await host.execute(
        OronBoxCommand(
          method: 'plugin.view.detach',
          params: {'id': pluginId, 'view': view},
        ),
      );
    }
  }
}
