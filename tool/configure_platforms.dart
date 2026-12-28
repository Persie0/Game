import 'dart:io';

// Pin only the generated Android runner. Never change app identifiers, SDK
// levels, signing, iOS settings, or Flutter's dependency validation.
void main() {
  const agp = '9.5.3';
  const ndk = '30.0.16248370';
  // AGP 9.5 requires Gradle >=9.6; this wrapper is in the documented
  // Gradle-compatible range for Flutter 3.50's KGP 2.4.20 template.
  const wrapper = '9.7.0';
  const allSha =
      'a9ecb5ac5c2ca40691e6527724d11d0b43b8c0a52825b77c09899f2a72d2d2bf';
  const binSha =
      '84fbba45c7f4c64abc77460e1c00f541e9f960e3c7ed2538f1ede19eacd873ae';

  final settings = File('android/settings.gradle.kts');
  final app = File('android/app/build.gradle.kts');
  final properties = File('android/gradle/wrapper/gradle-wrapper.properties');
  for (final file in [settings, app, properties]) {
    if (!file.existsSync()) {
      throw StateError(
        'Missing ${file.path}; generate with Flutter 3.50+ first.',
      );
    }
  }

  final settingsBefore = settings.readAsStringSync();
  final applicationPin = RegExp(
    r'(id\("com\.android\.application"\)\s+version\s+")[^"]+(")',
  );
  final libraryPin = RegExp(
    r'(id\("com\.android\.library"\)\s+version\s+")[^"]+(")',
  );
  if (applicationPin.allMatches(settingsBefore).length != 1) {
    throw StateError(
      'Unsupported Android plugin declaration in settings.gradle.kts.',
    );
  }
  var settingsAfter = settingsBefore.replaceAllMapped(
    applicationPin,
    (m) => '${m[1]}$agp${m[2]}',
  );
  settingsAfter = settingsAfter.replaceAllMapped(
    libraryPin,
    (m) => '${m[1]}$agp${m[2]}',
  );

  final appBefore = app.readAsStringSync();
  final ndkPin = RegExp(
    r'^([ \t]*ndkVersion\s*=\s*)(?:"[^"]+"|flutter\.ndkVersion)[ \t]*$',
    multiLine: true,
  );
  if (ndkPin.allMatches(appBefore).length != 1) {
    throw StateError(
      'Unsupported ndkVersion declaration in app/build.gradle.kts.',
    );
  }
  final appAfter = appBefore.replaceAllMapped(ndkPin, (m) => '${m[1]}"$ndk"');
  final propsBefore = properties.readAsStringSync();
  final distribution = RegExp(
    r'^(distributionUrl=.*gradle-)[0-9.]+-(all|bin)\.zip[ \t]*$',
    multiLine: true,
  );
  final dist = distribution.allMatches(propsBefore).toList();
  if (dist.length != 1) {
    throw StateError('Unsupported Gradle wrapper distributionUrl.');
  }
  final kind = dist.single[2]!;
  final checksum = kind == 'all' ? allSha : binSha;
  var propsAfter = propsBefore.replaceAllMapped(
    distribution,
    (m) => '${m[1]}$wrapper-$kind.zip',
  );
  final shaPin = RegExp(r'^distributionSha256Sum=.*$', multiLine: true);
  if (shaPin.allMatches(propsAfter).length > 1) {
    throw StateError('Multiple wrapper checksum declarations.');
  }
  propsAfter = shaPin.hasMatch(propsAfter)
      ? propsAfter.replaceFirst(shaPin, 'distributionSha256Sum=$checksum')
      : '${propsAfter.trimRight()}\ndistributionSha256Sum=$checksum\n';

  settings.writeAsStringSync(settingsAfter);
  app.writeAsStringSync(appAfter);
  properties.writeAsStringSync(propsAfter);
  stdout.writeln('Pinned Android AGP $agp, NDK $ndk and Gradle $wrapper.');
}
