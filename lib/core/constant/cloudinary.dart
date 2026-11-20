class CloudinaryConfig {
  // Dashboard se Cloud name
  static const cloudName = 'YOUR_CLOUD_NAME';

  // Unsigned upload preset ka naam
  static const uploadPreset = 'cropshield_unsigned';

  static String get uploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';
}