// import 'dart:convert';
// import 'dart:io';

// import 'package:shelf/shelf.dart';
// import 'package:shelf/shelf_io.dart';
// import 'package:shelf_router/shelf_router.dart';
// import 'package:smart_image_backend/cache_instance.dart';

// final uploadDir = Directory('uploads');

// void main() async {
//   if (!uploadDir.existsSync()) {
//     uploadDir.createSync();
//   }

//   final router = Router();

//   router.get('/all-images', (Request request) {
//     final images = <Map<String, dynamic>>[];

//     for (final entity in uploadDir.listSync()) {
//       if (entity is File) {
//         final filename = entity.uri.pathSegments.last;

//         final cached = cache.get(filename);

//         if (cached != null) {
//           images.add(cached);
//         } else {
//           final imageData = {
//             'filename': filename,
//             'url': 'http://127.0.0.1:8080/uploads/$filename',
//           };

//           cache.set(filename, imageData);

//           images.add(imageData);
//         }
//       }
//     }

//     return Response.ok(
//       jsonEncode({
//         'success': true,
//         'cacheHit': cache.cacheHit,
//         'cacheMiss': cache.cacheMiss,
//         'totalImages': images.length,
//         'images': images,
//       }),
//       headers: {'Content-Type': 'application/json'},
//     );
//   });
//   final handler = Pipeline()
//       .addMiddleware((logRequests()))
//       .addHandler(router.call);

//   await serve(handler, 'localhost', 8080);

//   print("Server is running");
// }
