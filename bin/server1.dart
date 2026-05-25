import 'dart:convert';
import 'dart:io';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart' as shelf_static;

import 'package:smart_image_backend/cache_instance.dart';
import 'package:smart_image_backend/compress_image.dart';

final uploadDir = Directory('uploads');
const frontendBaseUrl = 'http://127.0.0.1:9000';

Middleware corsHeaders() {
  return (Handler innerHandler) {
    return (Request request) async {
      if (request.method == 'OPTIONS') {
        return Response.ok('', headers: _corsHeaders);
      }

      final response = await innerHandler(request);
      return response.change(headers: {...response.headers, ..._corsHeaders});
    };
  };
}

const _corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
  'Access-Control-Allow-Headers': 'Origin, Content-Type, Accept',
};

void main() async {
  if (!uploadDir.existsSync()) {
    uploadDir.createSync(recursive: true);
  }

  final router = Router();

  // =========================
  // GET ALL IMAGES
  // =========================
  router.get('/all-images', (Request request) {
    final images = <Map<String, dynamic>>[];

    for (final entity in uploadDir.listSync()) {
      if (entity is File) {
        final filename = p.basename(entity.path);

        final cached = cache.get(filename);

        if (cached != null) {
          images.add(cached);
        } else {
          final imageData = {
            'filename': filename,
            'url': '$frontendBaseUrl/uploads/$filename',
          };

          cache.set(filename, imageData);

          images.add(imageData);
        }
      }
    }

    return Response.ok(
      jsonEncode({
        'success': true,
        'cacheHit': cache.cacheHit,
        'cacheMiss': cache.cacheMiss,
        'totalImages': images.length,
        'images': images,
      }),
      headers: {'Content-Type': 'application/json'},
    );
  });

  // =========================
  // UPLOAD IMAGE
  // =========================
  router.post('/upload-image', (Request request) async {
    final contentType = request.headers['content-type'];

    if (contentType == null || !contentType.contains('multipart/form-data')) {
      return Response(
        400,
        body: jsonEncode({
          'success': false,
          'message': 'Request must be multipart/form-data',
        }),
        headers: {'Content-Type': 'application/json'},
      );
    }

    // Extract boundary
    final boundary = contentType.split('boundary=').last;

    // Create multipart transformer
    final transformer = MimeMultipartTransformer(boundary);

    // Parse incoming request stream
    final parts = transformer.bind(request.read());

    String? savedFilename;

    await for (final part in parts) {
      final headers = part.headers;

      final disposition = headers['content-disposition'];

      if (disposition == null) continue;

      // Extract filename
      final filenameRegex = RegExp(r'filename="(.+)"');
      final match = filenameRegex.firstMatch(disposition);

      if (match == null) continue;

      final originalFilename = p.basename(match.group(1)!);

      final timestamp = DateTime.now().millisecondsSinceEpoch;

      final filename = '${timestamp}_$originalFilename';

      final file = File(p.join(uploadDir.path, filename));

      final sink = file.openWrite();

      // Save uploaded file
      await part.pipe(sink);

      await sink.close();

      // Compress image
      compressImage(file.path);

      final imageData = {
        'filename': filename,
        'url': '$frontendBaseUrl/uploads/$filename',
      };

      // Cache image
      cache.set(filename, imageData);

      savedFilename = filename;
    }

    if (savedFilename == null) {
      return Response(
        400,
        body: jsonEncode({'success': false, 'message': 'No image uploaded'}),
        headers: {'Content-Type': 'application/json'},
      );
    }

    return Response.ok(
      jsonEncode({
        'success': true,
        'filename': savedFilename,
        'url': '$frontendBaseUrl/uploads/$savedFilename',
      }),
      headers: {'Content-Type': 'application/json'},
    );
  });

  router.mount(
    '/uploads/',
    shelf_static.createStaticHandler(uploadDir.path, defaultDocument: null),
  );

  final handler = Pipeline()
      .addMiddleware(corsHeaders())
      .addMiddleware(logRequests())
      .addHandler(router.call);

  await serve(handler, InternetAddress.loopbackIPv4, 8080);

  print('Server running on http://127.0.0.1:8080');
}
