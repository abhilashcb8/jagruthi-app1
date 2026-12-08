import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class Prediction {
  final String label;
  final double score;
  const Prediction(this.label, this.score);
}

class ClassifyResult {
  final List<Prediction> ranked; // highest first
  final bool lowConfidence;
  const ClassifyResult(this.ranked, this.lowConfidence);
  Prediction get top => ranked.first;
}

/// On-device breed classifier (TensorFlow Lite). Runs fully offline.
class BreedClassifier {
  BreedClassifier._();
  static final BreedClassifier instance = BreedClassifier._();

  Interpreter? _interpreter;
  late List<String> _labels;
  late int _size;
  late List<double> _mean;
  late List<double> _std;
  late double _threshold;

  Future<void> load() async {
    if (_interpreter != null) return;
    final meta = jsonDecode(await rootBundle.loadString('assets/model/model_meta.json'));
    _labels = List<String>.from(meta['labels']);
    _size = meta['input_size'];
    _mean = List<double>.from(meta['mean'].map((e) => (e as num).toDouble()));
    _std = List<double>.from(meta['std'].map((e) => (e as num).toDouble()));
    _threshold = (meta['confidence_threshold'] as num).toDouble();
    final options = InterpreterOptions()..threads = 2;
    _interpreter = await Interpreter.fromAsset('assets/model/${meta['file']}', options: options);
  }

  Future<ClassifyResult> classifyFile(File file) async {
    await load();
    final bytes = await file.readAsBytes();
    final decoded = img.decodeImage(bytes);
    if (decoded == null) throw const FormatException('Unreadable image');
    final oriented = img.bakeOrientation(decoded);

    // Resize shorter side to size*1.143 then centre-crop (same as training eval transform).
    final target = (_size * 1.143).round();
    final scale = target / math.min(oriented.width, oriented.height);
    final resized = img.copyResize(oriented,
        width: (oriented.width * scale).round(),
        height: (oriented.height * scale).round(),
        interpolation: scale < 1 ? img.Interpolation.average : img.Interpolation.linear);
    final x0 = ((resized.width - _size) / 2).floor();
    final y0 = ((resized.height - _size) / 2).floor();
    final crop = img.copyCrop(resized, x: x0, y: y0, width: _size, height: _size);

    // NHWC float32 input, normalised with ImageNet mean/std.
    final input = List.generate(
      1,
      (_) => List.generate(
        _size,
        (y) => List.generate(_size, (x) {
          final p = crop.getPixel(x, y);
          return [
            (p.r / 255.0 - _mean[0]) / _std[0],
            (p.g / 255.0 - _mean[1]) / _std[1],
            (p.b / 255.0 - _mean[2]) / _std[2],
          ];
        }),
      ),
    );
    final output = List.generate(1, (_) => List.filled(_labels.length, 0.0));
    _interpreter!.run(input, output);

    final probs = output.first;
    final ranked = <Prediction>[
      for (var i = 0; i < _labels.length; i++) Prediction(_labels[i], probs[i])
    ]..sort((a, b) => b.score.compareTo(a.score));
    return ClassifyResult(ranked, ranked.first.score < _threshold);
  }
}
