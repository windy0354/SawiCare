import 'dart:ui';

class Detection {
  const Detection({
    required this.label,
    required this.confidence,
    required this.box,
  });

  final String label;
  final double confidence;

  /// Normalized rectangle using the model input coordinate space.
  final Rect box;

  factory Detection.fromJson(Map<String, dynamic> json) {
    return Detection(
      label: json['label'] as String,
      confidence: (json['confidence'] as num).toDouble(),
      box: Rect.fromLTRB(
        (json['left'] as num).toDouble(),
        (json['top'] as num).toDouble(),
        (json['right'] as num).toDouble(),
        (json['bottom'] as num).toDouble(),
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'confidence': confidence,
      'left': box.left,
      'top': box.top,
      'right': box.right,
      'bottom': box.bottom,
    };
  }

  String get displayName {
    switch (label) {
      case 'bercak daun':
        return 'Bercak Cokelat';
      case 'daun termakan ulat':
        return 'Daun Berlubang';
      case 'daun sehat':
        return 'Sawi Sehat';
      default:
        return label;
    }
  }

  String get description {
    switch (label) {
      case 'bercak daun':
        return 'Bercak pada daun akibat jamur atau bakteri';
      case 'daun termakan ulat':
        return 'Kerusakan daun akibat hama serangga';
      case 'daun sehat':
        return 'Tidak ada cacat terdeteksi';
      default:
        return 'Objek terdeteksi pada daun sawi';
    }
  }

  bool get isDefect => label != 'daun sehat';
}
