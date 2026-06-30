// Tests unitaires du modèle RendezVous.
import 'package:flutter_test/flutter_test.dart';
import 'package:dental_care/models/rendez_vous.dart';

void main() {
  group('RendezVous.fromMap', () {
    test('lit correctement les champs principaux', () {
      final rdv = RendezVous.fromMap({
        'id': 'r1',
        'date_rdv': '2026-07-01',
        'heure_debut': '09:00:00',
        'heure_fin': '09:30:00',
        'type_soin': 'Détartrage',
        'statut': 'confirme',
        'patient_id': 'p1',
        'dentiste_id': 'd1',
        'dentiste_nom': 'House',
        'dentiste_prenom': 'Greg',
      });

      expect(rdv.id, 'r1');
      expect(rdv.date, '2026-07-01');
      // L'heure SQL "09:00:00" est normalisée en "HH:MM".
      expect(rdv.heureDebut, '09:00');
      expect(rdv.heureFin, '09:30');
      expect(rdv.typeSoin, 'Détartrage');
      expect(rdv.statut, StatutRdv.confirme);
      expect(rdv.dentisteNom, 'House');
    });

    test('retombe sur StatutRdv.confirme pour un statut inconnu', () {
      final rdv = RendezVous.fromMap({'statut': 'valeur_invalide'});
      expect(rdv.statut, StatutRdv.confirme);
    });

    test('le nom du statut est cohérent avec la base (sans accent)', () {
      expect(StatutRdv.termine.name, 'termine');
      expect(StatutRdv.confirme.name, 'confirme');
      expect(StatutRdv.annule.name, 'annule');
    });
  });
}
