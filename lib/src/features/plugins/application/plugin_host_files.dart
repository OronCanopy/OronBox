part of 'plugin_manager.dart';

extension _PluginFiles on PluginManager {
  Future<T> _withSessionFiles<T>(
    String id,
    _PluginSession session,
    Future<T> Function() action,
  ) {
    final operation = session.fileOperations.then((_) {
      if (!identical(_sessions[id], session)) {
        throw StateError('Plugin session ended');
      }
      return action();
    });
    session.fileOperations = operation.then<void>((_) {}, onError: (_, _) {});
    return operation;
  }

}
