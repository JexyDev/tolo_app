import 'js_helper_stub.dart'
    if (dart.library.js) 'js_helper_web.dart' as helper;

void triggerDownloadWeb(String content, String filename) {
  helper.downloadFileWeb(content, filename);
}
