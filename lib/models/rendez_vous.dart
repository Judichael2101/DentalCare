// lib/models/rendez_vous.dart
enum StatutRdv { confirme, termine, annule }

class RendezVous {
  final String id;
  final String date; // Format YYYY-MM-DD
  final String heureDebut;
  final String typeSoin;
  final StatutRdv statut;
  final String patientId;
  final String dentisteId;
  final String? patientNom;
  final String? patientPrenom;
  final String? dentisteNom;
  final String? dentistePrenom;
  final String? motif;
  final String? notes;

  RendezVous({
    required this.id,
    required this.date,
    required this.heureDebut,
    required this.typeSoin,
    required this.statut,
    required this.patientId,
    required this.dentisteId,
    this.patientNom,
    this.patientPrenom,
    this.dentisteNom,
    this.dentistePrenom,
    this.motif,
    this.notes,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'heure_debut': heureDebut,
      'type_soin': typeSoin,
      'statut': statut.name,
      'patient_id': patientId,
      'dentiste_id': dentisteId,
      'motif': motif,
      'notes': notes,
    };
  }

  factory RendezVous.fromMap(Map<String, dynamic> map) {
    return RendezVous(
      id: map['id'] ?? '',
      date: map['date'] ?? '',
      heureDebut: map['heure_debut'] ?? '',
      typeSoin: map['type_soin'] ?? '',
      statut: StatutRdv.values.firstWhere(
        (e) => e.name == map['statut'],
        orElse: () => StatutRdv.confirme,
      ),
      patientId: map['patient_id'] ?? '',
      dentisteId: map['dentiste_id'] ?? '',
      patientNom: map['patient_nom'],
      patientPrenom: map['patient_prenom'],
      dentisteNom: map['dentiste_nom'],
      dentistePrenom: map['dentiste_prenom'],
      motif: map['motif'],
      notes: map['notes'],
    );
  }
}