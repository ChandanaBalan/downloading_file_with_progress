import 'dart:isolate';
import 'dart:io';

void fileProcessingWorker(Map<String, dynamic> message) async {
  final SendPort sendPort = message['sendPort'];
  final String filePath = message['data'];

  try {
    final file = File(filePath);

    if (!await file.exists()) {
      sendPort.send({"error": "Corrupted"});
      return;
    }

    final bytes = await file.readAsBytes();

    // Simulate heavy processing
    await Future.delayed(const Duration(seconds: 2));

    final summary = "Processed file of size ${bytes.length} bytes";

    sendPort.send({
      "success": true,
      "filePath": filePath,
      "size": bytes.length,
      "summary": summary,
    });
  } catch (e) {
    sendPort.send({"error": "Processing error"});
  }
}