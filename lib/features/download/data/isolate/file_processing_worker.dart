import 'dart:isolate';
import 'dart:typed_data';
import 'dart:io';

void fileProcessingWorker(Map<String, dynamic> message) async {
  final SendPort sendPort = message['sendPort'];
  final data = message['data'];

  try {
    int size;

    if (data is String) {
      // Mobile
      final file = File(data);
      final bytes = await file.readAsBytes();
      size = bytes.length;
    } else if (data is Uint8List) {
      // Web
      size = data.length;
    } else {
      sendPort.send({"error": "Invalid data"});
      return;
    }

    await Future.delayed(const Duration(seconds: 2));

    sendPort.send({
      "success": true,
      "filePath": data is String ? data : "web-memory",
      "size": size,
      "summary": "Processed file of size $size bytes",
    });
  } catch (e) {
    sendPort.send({"error": "Processing error"});
  }
}