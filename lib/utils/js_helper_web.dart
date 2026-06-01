import 'dart:js' as js;

void downloadFileWeb(String content, String filename) {
  js.context.callMethod('eval', [
    '''
    var blob = new Blob(["${content.replaceAll('\n', '\\n').replaceAll('"', '\\"').replaceAll('\r', '')}"], {type: "text/plain;charset=utf-8"});
    var url = URL.createObjectURL(blob);
    var a = document.createElement("a");
    a.href = url;
    a.download = "$filename";
    document.body.appendChild(a);
    a.click();
    document.body.removeChild(a);
    URL.revokeObjectURL(url);
    '''
  ]);
}
