import 'dart:async';
import 'dart:io';

import '../../../../core/network/api_client.dart';

class RemoteDataSource {
  final ApiClient client;

  RemoteDataSource(this.client);

  HttpClientRequest? _request;

  Stream<List<int>> downloadStream(String url) async* {
    final httpClient = client.createClient();
    final uri = Uri.parse(url);

    _request = await httpClient
        .getUrl(uri)
        .timeout(const Duration(seconds: 30));

    final response = await _request!.close();

    if (response.statusCode != 200) {
      throw Exception("HTTP Error: ${response.statusCode}");
    }

    await for (var chunk in response) {
      yield chunk;
    }
  }

  Future<int?> getContentLength(String url) async {
    try {
      final httpClient = client.createClient();
      final request = await httpClient.headUrl(Uri.parse(url));
      final response = await request.close();

      return response.contentLength == -1
          ? null
          : response.contentLength;
    } catch (_) {
      return null;
    }
  }

  void cancel() {
    _request?.abort();
  }
}