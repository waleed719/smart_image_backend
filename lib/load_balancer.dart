import 'dart:convert';
import 'dart:io';

final servers = [
  "http://127.0.0.1:8080",
  "http://127.0.0.1:8081",
  "http://127.0.0.1:8082",
];

int current = 0;

String getNextServer() {
  final server = servers[current];
  current = (current + 1) % servers.length;
  return server;
}

Uri _buildTargetUri(String backend, HttpRequest request) {
  final baseUri = Uri.parse(backend);
  return baseUri.replace(
    path: request.uri.path,
    query: request.uri.query,
  );
}

void main() async {
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 9000);

  print('Load Balancer Running on port 9000');

  await for (HttpRequest request in server) {
    final client = HttpClient();
    HttpClientResponse? backendResponse;
    Object? lastError;

    for (var attempt = 0; attempt < servers.length; attempt++) {
      final backend = getNextServer();
      final targetUri = _buildTargetUri(backend, request);

      try {
        print('Forwarding request to: $targetUri');
        final backendRequest = await client.openUrl(request.method, targetUri);

        request.headers.forEach((name, values) {
          if (name.toLowerCase() != 'host' && name.toLowerCase() != 'content-length') {
            backendRequest.headers.set(name, values.join(','));
          }
        });

        await backendRequest.addStream(request);
        backendResponse = await backendRequest.close();
        break;
      } catch (error) {
        lastError = error;
      }
    }

    if (backendResponse == null) {
      request.response
        ..statusCode = HttpStatus.badGateway
        ..headers.contentType = ContentType.json
        ..write(jsonEncode({
          'success': false,
          'message': 'All backend servers are unreachable',
          'error': '$lastError',
        }));
      await request.response.close();
      continue;
    }

    request.response.statusCode = backendResponse.statusCode;
    backendResponse.headers.forEach((name, values) {
      if (name.toLowerCase() != 'transfer-encoding' && name.toLowerCase() != 'connection') {
        request.response.headers.set(name, values.join(','));
      }
    });

    request.response.headers.set('Access-Control-Allow-Origin', '*');
    request.response.headers.set('Access-Control-Allow-Methods', 'GET, POST, OPTIONS');
    request.response.headers.set('Access-Control-Allow-Headers', 'Origin, Content-Type, Accept');

    await backendResponse.pipe(request.response);
  }
}
