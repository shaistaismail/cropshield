class ExpertModel {
  final String id;
  final String name;
  final String specialty;
  final bool isOnline;

  ExpertModel({
    required this.id,
    required this.name,
    required this.specialty,
    required this.isOnline,
  });

  factory ExpertModel.fromMap(String id, Map<String, dynamic> map) {
    return ExpertModel(
      id: id,
      name: (map['name'] ?? 'Expert') as String,
      specialty: (map['specialty'] ?? 'Crop Doctor') as String,
      isOnline: (map['isOnline'] ?? false) as bool,
    );
  }

  Map<String, dynamic> toMap() => {
    'name': name,
    'specialty': specialty,
    'isOnline': isOnline,
  };
}