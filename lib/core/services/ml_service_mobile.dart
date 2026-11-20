import 'dart:io';
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';
import 'ml_service.dart';

MlService createMlService() => _MobileMlService();

class _MobileMlService implements MlService {
  Interpreter? _interpreter;
  List<String> _labels = [];
  static const int _size = 224;

  Future<void> _load() async {
    if (_interpreter != null) return;
    _interpreter = await Interpreter.fromAsset('assets/ml/model.tflite');
    final raw = await rootBundle.loadString('assets/ml/labels.txt');
    _labels = raw
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  @override
  Future<DetectionResult> predict(File file) async {
    await _load();

    final decoded = img.decodeImage(await file.readAsBytes());
    if (decoded == null) throw Exception('Invalid image');
    final resized = img.copyResize(decoded, width: _size, height: _size);

    final input = List.generate(
      1,
          (_) => List.generate(
        _size,
            (y) => List.generate(_size, (x) {
          final p = resized.getPixel(x, y);
          return [p.r / 255.0, p.g / 255.0, p.b / 255.0];
        }),
      ),
    );

    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));
    _interpreter!.run(input, output);

    final scores = List<double>.from(output[0]);
    double best = 0;
    int idx = 0;
    for (int i = 0; i < scores.length; i++) {
      if (scores[i] > best) {
        best = scores[i];
        idx = i;
      }
    }
    return DetectionResult(_labels[idx], best * 100);
  }

  @override
  void dispose() => _interpreter?.close();
}