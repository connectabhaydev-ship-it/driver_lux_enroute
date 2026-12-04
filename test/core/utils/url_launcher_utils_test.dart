import 'package:driver_lux_enroute/core/utils/url_launcher_utils.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('invalid links return false instead of throwing', () async {
    expect(await UrlLauncherUtils.open('not a url'), isFalse);
    expect(await UrlLauncherUtils.open(''), isFalse);
  });
}
