import 'pdf_downloader_stub.dart'
    if (dart.library.js) 'pdf_downloader_web.dart' as helper;

void triggerPdfDownload(String url) {
  helper.openWebDownload(url);
}
