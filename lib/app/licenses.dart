import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// The Sketch package bundles Noto Sans under the SIL Open Font License, which
/// is not covered by Flutter's automatic license collection (a font file, not
/// Dart code). The license text must ship with the app, so it is added to the
/// registry that the license page shows.
const notoSansLicenseAsset =
    'packages/sketch_flutter/assets/fonts/noto_sans/OFL.txt';

void registerExtraLicenses({AssetBundle? bundle}) {
  LicenseRegistry.addLicense(() async* {
    final text = await (bundle ?? rootBundle).loadString(notoSansLicenseAsset);
    yield LicenseEntryWithLineBreaks([
      'Noto Sans (bundled by the sketch_flutter package)',
    ], text);
  });
}
