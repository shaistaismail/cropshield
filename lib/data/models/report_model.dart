class ReportModel {
  final String? crop; // Agar aapke paas 'crop' ya 'name' naam ka field hai
  final String? diseaseName;
  final double? healthScore;
  final dynamic date;

  ReportModel({this.crop, this.diseaseName, this.healthScore, this.date});

  // 👇 Yeh getter add karein taake report.cropName error na de
  String get cropName => crop ?? 'Unknown Crop';

  // Factory constructor agar JSON se data lete hain
  factory ReportModel.fromJson(Map<String, dynamic> json) {
    return ReportModel(
      crop: json['crop'] ?? json['cropName'] ?? json['name'],
      diseaseName: json['diseaseName'] ?? json['disease'],
      healthScore: (json['healthScore'] ?? json['confidence'])?.toDouble(),
      date: json['date'],
    );
  }
}