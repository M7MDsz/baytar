import 'package:flutter/services.dart';

import 'record_pdf.dart';

/// The app's own font (IBM Plex Sans Arabic) and logo, bundled with the app: the PDF is made on the phone, offline.
Future<RecordPdfAssets> loadRecordPdfAssets() async {
  Future<Uint8List> bytes(String path) async => (await rootBundle.load(path)).buffer.asUint8List();
  final all = await Future.wait([
    bytes('assets/fonts/IBMPlexSansArabic-Regular.ttf'),
    bytes('assets/fonts/IBMPlexSansArabic-Medium.ttf'),
    bytes('assets/fonts/IBMPlexSansArabic-Bold.ttf'),
    bytes('assets/logo/baytar-mark.png'),
  ]);
  return RecordPdfAssets(regular: all[0], medium: all[1], bold: all[2], logo: all[3]);
}
