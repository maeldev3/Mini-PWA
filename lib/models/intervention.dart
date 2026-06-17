/// Modèle représentant une fiche d'intervention terrain.
class Intervention {
  final String? id;
  final String userId;
  final String animalType; // Chien / Chat / Autre
  final String commune;
  final DateTime interventionDate;
  final String urgencyLevel; // Faible / Moyen / Élevé
  final String? description;
  final DateTime? createdAt;

  Intervention({
    this.id,
    required this.userId,
    required this.animalType,
    required this.commune,
    required this.interventionDate,
    required this.urgencyLevel,
    this.description,
    this.createdAt,
  });

  factory Intervention.fromMap(Map<String, dynamic> map) {
    return Intervention(
      id: map['id'] as String?,
      userId: map['user_id'] as String,
      animalType: map['animal_type'] as String,
      commune: map['commune'] as String,
      interventionDate: DateTime.parse(map['intervention_date'] as String),
      urgencyLevel: map['urgency_level'] as String,
      description: map['description'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }

  /// Map utilisée pour l'insertion (sans id / created_at, gérés par la BDD).
  Map<String, dynamic> toInsertMap() {
    return {
      'user_id': userId,
      'animal_type': animalType,
      'commune': commune,
      'intervention_date': interventionDate.toIso8601String().split('T').first,
      'urgency_level': urgencyLevel,
      'description': description,
    };
  }
}
