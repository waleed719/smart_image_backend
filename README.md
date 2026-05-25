# Smart Image Backend

Smart Image Backend is a lightweight Dart backend for image uploads, caching, compression, and load-balanced upload servers.

## Overview

Smart Image Backend provides a set of small Dart services and libraries to accept image uploads, perform optional compression, cache results, and distribute work across upload servers. It is suitable as a minimal backend for image-processing microservices and demos.

## Features

- Upload handling with simple servers in `bin/`.
- Image compression utilities in `lib/compress_image.dart`.
- In-memory caching in `lib/cache.dart` and `lib/cache_instance.dart`.
- Simple load-balancer and upload server implementations in `lib/load_balancer.dart` and `lib/upload_server.dart`.
- Example client/app in the `example/` folder.

## Requirements

- Dart SDK (stable). For the `example/` Flutter app, install Flutter and platform toolchains.

## Quick start

1. Install dependencies:

```bash
dart pub get
```

2. Run a server (from repo root):

```bash
dart run bin/server1.dart
```

Run `server2.dart` and `server3.dart` similarly to spin up additional upload endpoints.

## Example (Flutter)

The `example/` folder contains a Flutter example app demonstrating upload usage. To run the example:

```bash
cd example
flutter pub get
flutter run
```

## Project layout

- `bin/` — example servers: `server1.dart`, `server2.dart`, `server3.dart`
- `lib/` — core libraries (`cache.dart`, `compress_image.dart`, `load_balancer.dart`, `upload_server.dart`, `cache_instance.dart`)
- `example/` — Flutter example client app
- `test/` — unit tests (run with `dart test`)

## Testing

Run the test suite:

```bash
dart test
```

## Contributing

Contributions are welcome. Open issues for bugs or feature requests, and send pull requests for improvements.

## License

This project does not include a license file. Add a `LICENSE` if you wish to open-source this code.

