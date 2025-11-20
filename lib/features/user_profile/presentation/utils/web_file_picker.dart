import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:universal_html/html.dart' as html;

/// A web-specific file picker implementation that avoids platform channel errors
class WebFilePicker {
  /// Pick a file on web platform
  /// 
  /// Returns a [WebFileResult] containing the file data
  /// Returns null if the user cancels the file picker or if an error occurs
  static Future<WebFileResult?> pickFile({
    List<String> allowedExtensions = const ['pdf', 'doc', 'docx'],
  }) async {
    if (!kIsWeb) {
      throw UnsupportedError('WebFilePicker is only supported on web platform');
    }

    // Create a completer to handle the async file picking
    final completer = Completer<WebFileResult?>();
    
    // Create file input element
    final uploadInput = html.FileUploadInputElement();
    uploadInput.accept = allowedExtensions.map((e) => '.$e').join(',');
    uploadInput.click();

    // Listen for file selection
    uploadInput.onChange.listen((e) {
      if (uploadInput.files == null || uploadInput.files!.isEmpty) {
        completer.complete(null);
        return;
      }
      
      final file = uploadInput.files!.first;
      final reader = html.FileReader();
      
      reader.onLoad.listen((e) {
        final result = reader.result;
        if (result is String) {
          // Handle base64 string
          final bytes = base64Decode(result.split(',').last);
          completer.complete(WebFileResult(
            name: file.name,
            bytes: bytes,
            size: file.size,
            type: file.type,
          ));
        } else if (result is Uint8List) {
          // Handle binary data
          completer.complete(WebFileResult(
            name: file.name,
            bytes: result,
            size: file.size,
            type: file.type,
          ));
        } else {
          completer.complete(null);
        }
      });
      
      reader.onError.listen((error) {
        print('Error reading file: $error');
        completer.complete(null);
      });
      
      // Read the file as array buffer
      reader.readAsArrayBuffer(file);
    });

    // Handle cancel
    uploadInput.onAbort.listen((event) {
      completer.complete(null);
    });

    return completer.future;
  }
}

/// Result class for web file picking
class WebFileResult {
  final String name;
  final Uint8List bytes;
  final int size;
  final String type;

  WebFileResult({
    required this.name,
    required this.bytes,
    required this.size,
    required this.type,
  });
}
