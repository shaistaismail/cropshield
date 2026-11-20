import 'dart:io';
import 'ml_service_stub.dart'
if (dart.library.ffi) 'ml_service_mobile.dart';

class DetectionResult {
  final String label;
  final double confidence; // 0-100
  DetectionResult(this.label, this.confidence);
}

abstract class MlService {
  factory MlService() => createMlService();
  Future<DetectionResult> predict(File file);
  void dispose();
}