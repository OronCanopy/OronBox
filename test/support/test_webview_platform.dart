import 'dart:async';
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/services/webview_storage.dart';
import 'package:oronbox/src/core/storage/app_data_directory.dart';
// ignore: depend_on_referenced_packages
import 'package:webview_platform_interface/webview_platform_interface.dart';

class TestWebViewPlatform extends WebViewPlatform {
  TestWebViewPlatform() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockDecodedMessageHandler<Object?>(
          const BasicMessageChannel<Object?>(
            'com.abandoft.pigeon.webview_all_android.WebView.setWebContentsDebuggingEnabled',
            StandardMessageCodec(),
          ),
          (message) async => <Object?>[null],
        );
    WebViewStorage.directoryForTesting = MemoryWebViewDirectory();
    profiles = TestWebViewProfiles(this);
  }
  final anchors = <TestWebViewController>[];
  bool creatingRelated = false;
  bool profilesSupported = true;
  bool recordsAvailable = true;
  final profileCookies = <String, TestWebViewCookies>{};
  final records = <String?, List<WebViewDataRecord>>{};
  late final TestWebViewProfiles profiles;
  final controllers = <TestWebViewController>[];
  final cookies = TestWebViewCookies(
    const PlatformWebViewCookieManagerCreationParams(),
  );
  final created = Completer<void>();
  Completer<void>? preparation;
  bool failPreparation = false;
  bool failConfiguration = false;
  String? interceptOnLoad;

  @override
  Future<WebViewSessionCapabilities> getSessionCapabilities() async =>
      WebViewSessionCapabilities(
        supportedModes: WebViewSessionMode.values.toSet(),
        canClose: true,
        incognitoSupport: WebViewIncognitoSupport.nativeStore,
        namedProfiles: profilesSupported,
        relatedControllers: profilesSupported,
      );

  void register(
    TestWebViewController controller,
    PlatformWebViewControllerCreationParams params,
  ) {
    if (params.profileName != null && !creatingRelated) {
      anchors.add(controller);
    } else {
      controllers.add(controller);
      if (!created.isCompleted) created.complete();
    }
  }

  @override
  PlatformWebViewProfileManager createPlatformWebViewProfileManager() =>
      profiles;

  @override
  PlatformWebViewDataManager createPlatformWebViewDataManager(
    PlatformWebViewDataManagerCreationParams params,
  ) => TestWebViewData(this, null);

  @override
  PlatformWebViewController createPlatformWebViewController(
    PlatformWebViewControllerCreationParams params,
  ) {
    final controller = TestWebViewController(params, this);
    register(controller, params);
    return controller;
  }

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
    PlatformNavigationDelegateCreationParams params,
  ) => TestWebViewNavigation(params);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
    PlatformWebViewWidgetCreationParams params,
  ) => _TestWebViewWidget(params);
}

class TestWebViewController extends PlatformWebViewController {
  TestWebViewController(super.params, this.owner) : super.implementation();

  final TestWebViewPlatform owner;
  final loads = <Uri>[];
  final loaded = Completer<void>();
  final executions = StreamController<String>.broadcast();
  final scripts = <String>[];
  TestWebViewNavigation? navigation;
  JavaScriptChannelParams? channel;
  VoidCallback? onClose;
  int closes = 0;
  String? agent;
  String? html;
  Uri? url;

  void send(Map<String, Object?> value) =>
      channel!.onMessageReceived(JavaScriptMessage(message: jsonEncode(value)));

  @override
  Future<void> prepareSession() async {
    await owner.preparation?.future;
    if (owner.failPreparation) throw StateError('creation failed');
    createSessionCookieManager();
  }

  @override
  PlatformWebViewCookieManager createSessionCookieManager() {
    final name = params.profileName;
    if (name == null) return owner.cookies;
    return owner.profileCookies.putIfAbsent(
      name,
      () => owner.profileCookies.isEmpty
          ? owner.cookies
          : TestWebViewCookies(
              const PlatformWebViewCookieManagerCreationParams(),
            ),
    );
  }

  @override
  PlatformWebViewDataManager createSessionDataManager() =>
      TestWebViewData(owner, params.profileName);

  @override
  Future<PlatformWebViewController?> createRelatedController() async {
    owner.creatingRelated = true;
    try {
      return owner.createPlatformWebViewController(params);
    } finally {
      owner.creatingRelated = false;
    }
  }

  @override
  Future<void> closeWebViewSession() async {
    closes++;
    onClose?.call();
    await executions.close();
  }

  @override
  Future<void> setJavaScriptMode(JavaScriptMode mode) async {}

  @override
  Future<void> setUserAgent(String? userAgent) async => agent = userAgent;

  @override
  Future<String?> currentUrl() async => url?.toString();

  @override
  Future<Object> runJavaScriptReturningResult(String javaScript) async => 2;

  @override
  Future<void> addJavaScriptChannel(JavaScriptChannelParams params) async {
    if (owner.failConfiguration) throw StateError('configuration failed');
    channel = params;
  }

  @override
  Future<void> setPlatformNavigationDelegate(
    PlatformNavigationDelegate delegate,
  ) async => navigation = delegate as TestWebViewNavigation;

  @override
  Future<void> loadRequest(LoadRequestParams params) async {
    url = params.uri;
    loads.add(params.uri);
    if (owner.interceptOnLoad case final intercepted?) {
      await navigation!.request!(
        NavigationRequest(url: intercepted, isMainFrame: true),
      );
    }
  }

  @override
  Future<void> loadHtmlString(String value, {String? baseUrl}) async {
    html = value;
    loaded.complete();
  }

  @override
  Future<void> runJavaScript(String script) async {
    scripts.add(script);
    executions.add(script);
  }

  @override
  Future<void> reload() async {}
}

class TestWebViewNavigation extends PlatformNavigationDelegate {
  TestWebViewNavigation(super.params) : super.implementation();

  PageEventCallback? finished;
  NavigationRequestCallback? request;

  @override
  Future<void> setOnNavigationRequest(
    NavigationRequestCallback callback,
  ) async => request = callback;

  @override
  Future<void> setOnPageFinished(PageEventCallback callback) async =>
      finished = callback;

  @override
  Future<void> setOnProgress(ProgressCallback callback) async {}

  @override
  Future<void> setOnWebResourceError(WebResourceErrorCallback callback) async {}
}

class TestWebViewCookies extends PlatformWebViewCookieManager {
  TestWebViewCookies(super.params) : super.implementation();

  List<WebViewCookie> values = [];
  Completer<List<WebViewCookie>>? pending;
  int reads = 0;

  @override
  Future<List<WebViewCookie>> getCookies(Uri url) async {
    reads++;
    return pending == null ? values : pending!.future;
  }
}

class _TestWebViewWidget extends PlatformWebViewWidget {
  _TestWebViewWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

class MemoryWebViewDirectory implements AppDataDirectory {
  Uint8List? bytes;
  Future<void>? _tail;
  @override
  Future<T> exclusive<T>(Future<T> Function() action) async {
    final previous = _tail;
    final done = Completer<void>();
    _tail = done.future;
    try {
      if (previous != null) await previous;
      return await action();
    } finally {
      if (identical(_tail, done.future)) _tail = null;
      done.complete();
    }
  }

  @override
  Future<Uint8List?> read(String path) async => bytes;
  @override
  Future<void> write(String path, Uint8List value) async => bytes = value;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class TestWebViewProfiles extends PlatformWebViewProfileManager {
  TestWebViewProfiles(this.owner);
  final TestWebViewPlatform owner;
  final deletions = <String>[];
  WebViewProfileDeletionStatus outcome = WebViewProfileDeletionStatus.deleted;
  @override
  Future<WebViewProfileManagementCapabilities> getCapabilities() async =>
      WebViewProfileManagementCapabilities(
        listing: owner.profilesSupported,
        deletion: owner.profilesSupported,
      );
  @override
  Future<WebViewProfileDeletionResult> requestDeletion(String name) async {
    deletions.add(name);
    if (outcome == WebViewProfileDeletionStatus.deleted) {
      owner.profileCookies.remove(name);
      owner.records.remove(name);
    }
    return WebViewProfileDeletionResult(status: outcome);
  }
}

class TestWebViewData extends PlatformWebViewDataManager {
  TestWebViewData(this.owner, this.name)
    : super.implementation(const PlatformWebViewDataManagerCreationParams());
  final TestWebViewPlatform owner;
  final String? name;
  @override
  Future<List<WebViewDataRecord>?> getWebsiteDataRecords({
    WebViewDataTarget? target,
    Set<WebViewDataType> dataTypes = const {...WebViewDataType.values},
  }) async => owner.recordsAvailable ? owner.records[name] ?? [] : null;
  @override
  Future<WebViewDataClearingResult> clearAllWebsiteData() async {
    owner.records.remove(name);
    return WebViewDataClearingResult(
      clearedDataTypes: WebViewDataType.values.toSet(),
    );
  }
}
