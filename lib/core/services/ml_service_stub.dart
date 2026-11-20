import 'dart:io';
import 'ml_service.dart';

MlService createMlService() => _StubMlService();

class _StubMlService implements MlService {
  @override
  Future<DetectionResult> predict(File file) async {
    throw Exception('Disease scan sirf Android/iOS par available hai.');
  }

  @override
  void dispose() {}
}