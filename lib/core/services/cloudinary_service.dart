import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

/// Cloudinary par image upload karne ki service (unsigned upload).
///
/// Setup:
/// 1. cloudinary.com par account banayein -> Dashboard se "Cloud name" copy karein.
/// 2. Settings > Upload > Upload presets > Add upload preset
///    - Signing Mode: **Unsigned**
///    - Preset name copy karein (e.g. crop_shield_farms)
/// 3. Neeche dono values bhar dein.
class CloudinaryService {
  CloudinaryService._();

  static const String _cloudName = 'YOUR_CLOUD_NAME';
  static const String _uploadPreset = 'YOUR_UNSIGNED_PRESET';

  static final Uri _uploadUrl =
  Uri.parse('https://api.cloudinary.com/v1_1/$_cloudName/image/upload');

  /// Image upload karke secure URL return karta hai.
  /// Fail hone par exception throw karta hai.
  static Future<String> uploadImage(File file, {String folder = 'farms'}) async {
    final request = http.MultipartRequest('POST', _uploadUrl)
      ..fields['upload_preset'] = _uploadPreset
      ..fields['folder'] = folder
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed = await request.send().timeout(const Duration(seconds: 60));
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode != 200) {
      throw Exception('Cloudinary upload fail (${streamed.statusCode}): $body');
    }

    final data = jsonDecode(body) as Map<String, dynamic>;
    return data['secure_url'] as String;
  }
}