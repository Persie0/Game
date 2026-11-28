import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('all iOS ad formats use non-personalized requests', () {
    final source = File('lib/services/ad_service_io.dart').readAsStringSync();
    expect(source, contains('const AdRequest(nonPersonalizedAds: true)'));
    expect('request: _platformAdRequest()'.allMatches(source), hasLength(3));
    expect(source, contains('ConsentForm.loadAndShowConsentFormIfRequired'));
    expect(source, contains('ConsentInformation.instance.canRequestAds()'));
  });
}
