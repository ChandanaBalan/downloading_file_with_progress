import 'dart:isolate';

class IsolateHelper {
  static Future<dynamic> run(
    void Function(Map<String , dynamic>) entryPoint,
    dynamic message,
  ) async {
    final receivePort = ReceivePort();

    await Isolate.spawn(
      entryPoint,
      {
        "sendPort": receivePort.sendPort,
        "data": message,
      },
    );

    return await receivePort.first;
  }
}