import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart' as shelf_io;
import 'package:shelf_multipart/shelf_multipart.dart';
import 'package:shelf_router/shelf_router.dart';

class ServerManager {
  HttpServer? _server;

  bool get isRunning => _server != null;

  Future<void> start(String directory, int port) async {
    var router = Router()
      ..post('/upload', (Request request) async {
        var form = request.formData();
        if (form == null) {
          return Response(400, body: 'Expected multipart/form-data request');
        }

        await for (var field in form.formData) {
          if (field.filename case var filename?) {
            var bytes = await field.part.readBytes();
            var file = File(p.join(directory, filename));
            await file.writeAsBytes(bytes);
          }
        }

        return Response.ok('Upload successful');
      });

    _server = await shelf_io.serve(
      router.call,
      InternetAddress.anyIPv4,
      port,
    );
  }

  Future<void> stop() async {
    await _server?.close(force: true);
    _server = null;
  }
}
