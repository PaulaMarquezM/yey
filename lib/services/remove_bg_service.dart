import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

class RemoveBgException implements Exception {
  const RemoveBgException(this.message);

  final String message;

  @override
  String toString() => message;
}

class RemoveBgService {
  RemoveBgService({http.Client? client, String? apiKey})
    : _client = client ?? http.Client(),
      _apiKey = apiKey ?? const String.fromEnvironment('REMOVE_BG_API_KEY');

  static final Uri _endpoint = Uri.parse('https://api.remove.bg/v1.0/removebg');

  final http.Client _client;
  final String _apiKey;

  bool get isConfigured => _apiKey.trim().isNotEmpty;

  Future<Uint8List> removeBackground(XFile image) async {
    if (!isConfigured) {
      throw const RemoveBgException(
        'Falta configurar REMOVE_BG_API_KEY al iniciar la app.',
      );
    }

    final bytes = await image.readAsBytes();
    if (bytes.isEmpty) {
      throw const RemoveBgException('La foto seleccionada está vacía.');
    }

    final request = http.MultipartRequest('POST', _endpoint)
      ..headers['X-Api-Key'] = _apiKey
      ..fields['size'] = 'auto'
      ..fields['format'] = 'png'
      ..files.add(
        http.MultipartFile.fromBytes(
          'image_file',
          bytes,
          filename: image.name.isEmpty ? 'garment.jpg' : image.name,
        ),
      );

    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 75));
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 200) return response.bodyBytes;

      throw RemoveBgException(_messageFor(response));
    } on TimeoutException {
      throw const RemoveBgException(
        'El recorte tardó demasiado. Revisa tu conexión e inténtalo otra vez.',
      );
    } on http.ClientException {
      throw const RemoveBgException(
        'No pudimos conectar con remove.bg. Revisa tu conexión.',
      );
    }
  }

  String _messageFor(http.Response response) {
    if (response.statusCode == 401 || response.statusCode == 403) {
      return 'La clave de remove.bg no es válida.';
    }
    if (response.statusCode == 402) {
      return 'Tu cuenta de remove.bg no tiene créditos disponibles.';
    }
    if (response.statusCode == 429) {
      return 'remove.bg está recibiendo demasiadas solicitudes. Inténtalo más tarde.';
    }

    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data case {
        'errors': final List<dynamic> errors,
      } when errors.isNotEmpty) {
        final first = errors.first;
        if (first is Map<String, dynamic> && first['title'] is String) {
          return first['title'] as String;
        }
      }
    } on FormatException {
      // Fall through to the stable user-facing message.
    }
    return 'remove.bg no pudo procesar la foto (${response.statusCode}).';
  }

  void close() => _client.close();
}

class GarmentImageStore {
  Future<String> save(Uint8List pngBytes) async {
    final root = await getApplicationDocumentsDirectory();
    final wardrobe = Directory('${root.path}/wardrobe');
    await wardrobe.create(recursive: true);
    final file = File(
      '${wardrobe.path}/garment_${DateTime.now().millisecondsSinceEpoch}.png',
    );
    await file.writeAsBytes(pngBytes, flush: true);
    return file.path;
  }
}
