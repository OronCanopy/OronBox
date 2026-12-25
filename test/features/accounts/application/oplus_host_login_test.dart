import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/commands/command_protocol.dart';
import 'package:oronbox/src/features/accounts/application/host_accounts.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_session.dart';
import 'package:oronbox/src/features/accounts/models/oplus_account_login_request.dart';
import 'package:oronbox/src/features/accounts/services/oplus_account_sdk_context.dart';
import 'package:oronbox/src/host/application_host_provider.dart';

import '../../../support/oplus_sdk_test_server.dart';

class _Host implements OronBoxCommandBus {
  final began = Completer<void>();
  final cancelled = Completer<void>();
  final bootstrap = Completer<CommandResult>();
  final methods = <String>[];

  @override
  Stream<CommandEvent> get events => const Stream.empty();

  void provideBootstrap() {
    const context = OPlusAccountSdkContext(
      installationId: 'fixture-installation',
      locale: 'zh-CN',
      timeZone: 'GMT+08:00',
      model: '',
    );
    bootstrap.complete(
      CommandResult.success(
        OPlusAccountLoginRequest(
          attemptId: 'fixture-attempt',
          url: OPlusAccountSdkContext.loginUrl,
          apiDomain: OPlusAccountSdkContext.apiDomain,
          origins: OPlusAccountSdkContext.loginOrigins,
          headers: context.headers('fixture-trace'),
          context: context.clientContext,
          environment: context.environment(),
        ).toJson(),
      ),
    );
  }

  @override
  Future<CommandResult> execute(OronBoxCommand command) async {
    methods.add(command.method);
    switch (command.method) {
      case 'account.list':
        return const CommandResult.success([
          {'provider': 'oplus', 'signedIn': false},
        ]);
      case 'account.login':
        if (!began.isCompleted) began.complete();
        return bootstrap.future;
      case 'account.oplus.cancel':
        expect(command.params['attemptId'], 'fixture-attempt');
        if (!cancelled.isCompleted) cancelled.complete();
        return const CommandResult.success();
      default:
        throw StateError('Unexpected account command');
    }
  }

  @override
  Future<void> close() async {}
}

void main() {
  test('closing the frontend during SDK initialization cancels the returned attempt', () async {
    final host = _Host();
    final container = ProviderContainer(
      overrides: [applicationHostProvider.overrideWithValue(host)],
    );
    final operation = container.read(hostAccountsProvider.notifier).loginOPlus((
      _,
    ) async {
      fail('A disposed frontend must not open a browser');
    });
    await host.began.future;
    container.dispose();
    host.provideBootstrap();
    await host.cancelled.future;
    expect((await operation).signedIn, false);
    expect(host.methods, isNot(contains('account.oplus.complete')));
  });

  test(
    'closing the frontend during H5 login cancels and rejects late credentials',
    () async {
      final host = _Host()..provideBootstrap();
      final container = ProviderContainer(
        overrides: [applicationHostProvider.overrideWithValue(host)],
      );
      final opened = Completer<void>();
      final browser = Completer<OPlusAccountSession?>();
      final operation = container
          .read(hostAccountsProvider.notifier)
          .loginOPlus((_) {
            opened.complete();
            return browser.future;
          });
      await opened.future;
      container.dispose();
      await host.cancelled.future;
      browser.complete(OPlusAccountSession.fromLoginResponse(oplusTestLogin()));
      expect((await operation).signedIn, false);
      expect(host.methods, isNot(contains('account.oplus.complete')));
    },
  );
}
