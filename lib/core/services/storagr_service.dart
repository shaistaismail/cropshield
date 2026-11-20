import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import '../constant/cloudinary.dart';


class StorageService {
  /// Image Cloudinary par upload karta hai, aur https link wapas deta hai.
  /// `folder` aur `fileName` pehle jaise hi hain (profile_images, report_images...).
  Future<String> uploadFile({
    required File file,
    required String folder,
    required String fileName,
  }) async {
    final publicId = fileName.replaceAll(RegExp(r'\.[^./]+$'), ''); // .jpg hatao

    final request =
    http.MultipartRequest('POST', Uri.parse(CloudinaryConfig.uploadUrl))
      ..fields['upload_preset'] = CloudinaryConfig.uploadPreset
      ..fields['folder'] = folder
      ..fields['public_id'] = publicId
      ..files.add(await http.MultipartFile.fromPath('file', file.path));

    final streamed =
    await request.send().timeout(const Duration(seconds: 60));
    final body = await streamed.stream.bytesToString();

    if (streamed.statusCode != 200) {
      String msg = 'Upload fail (${streamed.statusCode})';
      try {
        msg = jsonDecode(body)['error']['message'] ?? msg;
      } catch (_) {}
      throw Exception(msg);
    }

    final url = jsonDecode(body)['secure_url'] as String?;
    if (url == null || url.isEmpty) {
      throw Exception('Cloudinary ne link wapas nahi diya');
    }
    return url;
  }

  /// Cloudinary par app se delete karne ke liye API Secret chahiye hota hai,
  /// jo app mein rakhna mehfooz nahi. Isliye yahan kuch nahi hota.
  /// Purani tasveerein Cloudinary dashboard (Media Library) se hata sakte hain.
  Future<void> deleteByUrl(String url) async {}
}