import 'package:flutter_test/flutter_test.dart';
import 'package:oronbox/src/core/providers/app_settings_providers.dart';

void main() {
  test(
    'explore parent disables every explore feature without losing choices',
    () {
      const clean = CleanSettings(
        exploreEntry: false,
        explore: true,
        creator: true,
        inbox: true,
      );

      expect(clean.exploreEnabled, isFalse);
      expect(clean.creatorEnabled, isFalse);
      expect(clean.inboxEnabled, isFalse);
      expect(clean.explore, isTrue);
    },
  );

  test('resource features depend on both explore and resource library', () {
    const clean = CleanSettings(
      exploreEntry: true,
      explore: false,
      bandBbs: true,
    );

    expect(clean.exploreEnabled, isTrue);
    expect(clean.bandBbsSourceEnabled, isFalse);
  });

  test('GitHub login is independent from BandBBS', () {
    const clean = CleanSettings(bandBbsLogin: false, githubLogin: true);

    expect(clean.bandBbsLoginEnabled, isFalse);
    expect(clean.githubLoginEnabled, isTrue);
    expect(clean.githubLogin, isTrue);
  });

  test('all resource sources may be disabled', () {
    const clean = CleanSettings(
      bandBbs: false,
      astroBox: false,
      huamiAppStore: false,
    );

    expect(clean.normalized.bandBbs, isFalse);
    expect(clean.normalized.astroBox, isFalse);
    expect(clean.normalized.huamiAppStore, isFalse);
    expect(clean.normalized.hasResourceSource, isFalse);
  });

  test('plugins and Amazfit App Store are enabled by default', () {
    const clean = CleanSettings();

    expect(clean.pluginsEnabled, isTrue);
    expect(clean.huamiAppStoreSourceEnabled, isTrue);
  });
}
