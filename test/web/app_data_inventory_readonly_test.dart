@TestOn('browser')
library;

import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:web/web.dart' as web;
import 'package:oronbox/src/core/storage/app_data_directory.dart';
import 'package:oronbox/src/core/storage/app_data_directory_web.dart'
    show readExistingWebFileSizes;
import 'package:oronbox/src/features/settings/application/app_data_inventory.dart';

void main() {
  test('probing a missing database does not create it', () async {
    final name = 'oronbox.audit.${DateTime.now().microsecondsSinceEpoch}';
    expect(await readExistingWebFileSizes(name), isEmpty);
    final databases = (await web.window.indexedDB.databases().toDart).toDart;
    expect(databases.any((db) => db.name == name), isFalse);
  });

  test('legacy plugin index remains untouched while other categories stay available', () async {
    final request = web.window.indexedDB.open('oronbox.plugins', 1);
    request.onupgradeneeded = ((web.Event _) {
      (request.result as web.IDBDatabase).createObjectStore('files');
    }).toJS;
    final opened = Completer<web.IDBDatabase>();
    request.onsuccess = ((web.Event _) => opened.complete(
      request.result as web.IDBDatabase,
    )).toJS;
    final db = await opened.future;
    try {
      final inventory = await collectAppDataDetails();
      expect(
        inventory.usage
            .singleWhere((u) => u.category == AppDataCategory.plugins)
            .bytes,
        isNull,
      );
      expect(
        inventory.usage
            .singleWhere((u) => u.category == AppDataCategory.configuration)
            .bytes,
        isNotNull,
      );
      expect(db.version, 1);
      expect(db.objectStoreNames.contains('sizes'), isFalse);
    } finally {
      db.close();
      final removed = Completer<void>();
      web.window.indexedDB.deleteDatabase('oronbox.plugins').onsuccess = ((
        web.Event _,
      ) => removed.complete()).toJS;
      await removed.future;
    }
  });

  test('inventory reads managed lengths without deleting files or initializing profiles', () async {
    final creator = await openAppDataDirectory('creator');
    final configuration = await openAppDataDirectory('webview');
    final tasks = await openAppDataDirectory('tasks');
    await tasks.write('state.json', Uint8List.fromList([91, 93]));
    await creator.write('fixture', Uint8List(13));
    final registry = Uint8List.fromList([123, 125]);
    await configuration.write('profiles.json', registry);
    try {
      final before = await readExistingWebFileSizes('oronbox.data');
      final inventory = await collectAppDataDetails();
      expect(
        inventory.usage
            .singleWhere((u) => u.category == AppDataCategory.creator)
            .bytes,
        13,
      );
      expect(
        inventory.usage
            .singleWhere((u) => u.category == AppDataCategory.configuration)
            .partial,
        isTrue,
      );
      expect(
        inventory.usage
                .singleWhere((u) => u.category == AppDataCategory.downloads)
                .bytes ??
            0,
        0,
      );
      expect(await tasks.read('state.json'), [91, 93]);
      expect(await configuration.read('profiles.json'), registry);
      expect(await readExistingWebFileSizes('oronbox.data'), before);
    } finally {
      await tasks.remove('state.json');
      await creator.remove('fixture');
      await configuration.remove('profiles.json');
    }
  });
}
