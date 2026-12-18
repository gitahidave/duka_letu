import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:duka_letu/core/app_exception.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  CloudinaryService({
    required this.cloudName,
    required this.uploadPreset,
    this.folder = 'duka_letu/products',
    http.Client? client,
  }) : _client = client ?? http.Client(),
       _ownsClient = client == null;

  final String cloudName;
  final String uploadPreset;
  final String folder;
  final http.Client _client;
  final bool _ownsClient;

  void dispose() {
    if (_ownsClient) _client.close();
  }

  Uri get _uploadUri =>
      Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

  Future<String> uploadFile(File file) async {
    final request = http.MultipartRequest('POST', _uploadUri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    return _send(request);
  }

  Future<String> uploadBytes(
    Uint8List bytes, {
    String filename = 'product.jpg',
  }) async {
    final request = http.MultipartRequest('POST', _uploadUri)
      ..fields['upload_preset'] = uploadPreset
      ..fields['folder'] = folder
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: filename),
      );

    return _send(request);
  }

  Future<String> _send(http.MultipartRequest request) async {
    final streamed = await _client.send(request);
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw AppException(
        'Image upload failed (${response.statusCode})',
        code: 'cloudinary-upload-failed',
        detail: response.body,
      );
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final secureUrl = json['secure_url'] as String?;
    if (secureUrl == null || secureUrl.isEmpty) {
      throw AppException('Cloudinary did not return an image URL');
    }

    return secureUrl;
  }
}
