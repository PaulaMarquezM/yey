import 'dart:convert';
import 'dart:typed_data';

import 'package:atelier_app/services/remove_bg_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker/image_picker.dart';

void main() {
  test('requires an API key before uploading', () async {
    final service = RemoveBgService(apiKey: '');
    final image = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      name: 'top.jpg',
    );

    await expectLater(
      service.removeBackground(image),
      throwsA(isA<RemoveBgException>()),
    );
    service.close();
  });

  test('uploads the garment and returns transparent PNG bytes', () async {
    final png = Uint8List.fromList([137, 80, 78, 71]);
    final client = MockClient((request) async {
      expect(request.url.toString(), 'https://api.remove.bg/v1.0/removebg');
      expect(request.method, 'POST');
      expect(request.headers['X-Api-Key'], 'test-key');
      final body = utf8.decode(request.bodyBytes, allowMalformed: true);
      expect(body, contains('name="size"'));
      expect(body, contains('auto'));
      expect(body, contains('name="format"'));
      expect(body, contains('png'));
      expect(body, contains('name="image_file"'));
      return http.Response.bytes(png, 200);
    });
    final service = RemoveBgService(client: client, apiKey: 'test-key');
    final image = XFile.fromData(
      Uint8List.fromList([1, 2, 3]),
      name: 'top.jpg',
    );

    expect(await service.removeBackground(image), png);
    service.close();
  });
}
