import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dental_care/models/rendez_vous.dart';

class RdvService {
  final SupabaseClient supabase = Supabase.instance.client;

  // --- RECHERCHE (Standard - fonctionne avec .eq) ---
  Future<List<Map<String, dynamic>>> recupererDentistes() async {
    final response = await supabase.from('profiles').select().eq('role', 'dentiste');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Récupère les créneaux libres d'un dentiste pour une date, triés par heure.
  Future<List<String>> recupererCreneauxLibres(String dentisteId, DateTime date) async {
    final dateString = _formatDate(date);
    final response = await supabase
        .from('disponibilites')
        .select('heure_debut')
        .eq('dentiste_id', dentisteId)
        .eq('date', dateString)
        .eq('est_libre', true)
        .order('heure_debut', ascending: true);

    return List<String>.from(response.map((e) => e['heure_debut']));
  }

  /// Recherche intelligente : renvoie le tout premier créneau disponible
  /// d'un dentiste (à partir d'aujourd'hui), trié par date puis par heure.
  /// Renvoie `null` si aucun créneau n'est ouvert.
  Future<CreneauDisponible?> trouverProchainCreneau(String dentisteId) async {
    final aujourdhui = _formatDate(DateTime.now());
    final response = await supabase
        .from('disponibilites')
        .select('date, heure_debut')
        .eq('dentiste_id', dentisteId)
        .eq('est_libre', true)
        .gte('date', aujourdhui)
        .order('date', ascending: true)
        .order('heure_debut', ascending: true)
        .limit(1);

    if (response.isEmpty) return null;
    final premier = response.first;
    return CreneauDisponible(
      date: DateTime.parse(premier['date']),
      heure: premier['heure_debut'] as String,
    );
  }

  // --- STREAMS (Syntaxe universelle et robuste) ---
  // On filtre manuellement après la réception du flux pour éviter les erreurs de compilation du SDK

  Stream<List<RendezVous>> ecouterRendezVousParDateEtDentiste(DateTime date) {
    final dateString = _formatDate(date);
    final dentisteId = supabase.auth.currentUser!.id;

    return supabase
        .from('rendez_vous')
        .stream(primaryKey: ['id'])
        .map((list) => list
            .where((e) => e['date'] == dateString && e['dentiste_id'] == dentisteId)
            .map((e) => RendezVous.fromMap(e))
            .toList());
  }

  Stream<List<RendezVous>> ecouterRendezVousPatient() {
    final patientId = supabase.auth.currentUser!.id;
    return supabase
        .from('rendez_vous')
        .stream(primaryKey: ['id'])
        .map((list) => list
            .where((e) => e['patient_id'] == patientId)
            .map((e) => RendezVous.fromMap(e))
            .toList());
  }

  /// Alias lisible pour l'écran "Mes rendez-vous" du patient.
  Stream<List<RendezVous>> ecouterMesRendezVous() => ecouterRendezVousPatient();

  Stream<List<RendezVous>> ecouterTousLesRdvDuDentiste() {
    final dentisteId = supabase.auth.currentUser!.id;
    return supabase
        .from('rendez_vous')
        .stream(primaryKey: ['id'])
        .map((list) => list
            .where((e) => e['dentiste_id'] == dentisteId)
            .map((e) => RendezVous.fromMap(e))
            .toList());
  }

  // --- ACTIONS (Écriture) ---

  Future<void> ajouterDisponibilite({required DateTime date, required String heure}) async {
    await supabase.from('disponibilites').insert({
      'dentiste_id': supabase.auth.currentUser!.id,
      'date': _formatDate(date),
      'heure_debut': heure,
      'est_libre': true,
    });
  }

  Future<void> terminerRendezVous(String rdvId, String notes) async {
    await supabase.from('rendez_vous').update({
      'statut': StatutRdv.termine.name,
      'notes': notes,
    }).eq('id', rdvId);
  }

  /// Planifie un rendez-vous de façon sûre :
  /// 1. réserve le créneau (est_libre = false) de manière atomique pour éviter
  ///    les doubles réservations ;
  /// 2. insère le rendez-vous avec le bon nom de colonne (`heure_debut`) et le
  ///    type de soin associé.
  Future<void> planifierRendezVous({
    required String dentisteId,
    required DateTime date,
    required String heure,
    required String typeSoin,
    String? motif,
  }) async {
    final dateString = _formatDate(date);

    // Étape 1 : on tente de "prendre" le créneau. Le filtre est_libre == true
    // garantit qu'un seul patient peut le réserver (anti double-réservation).
    final creneauxReserves = await supabase
        .from('disponibilites')
        .update({'est_libre': false})
        .eq('dentiste_id', dentisteId)
        .eq('date', dateString)
        .eq('heure_debut', heure)
        .eq('est_libre', true)
        .select();

    if (creneauxReserves.isEmpty) {
      throw Exception("Ce créneau vient d'être réservé. Merci d'en choisir un autre.");
    }

    // Étape 2 : on crée le rendez-vous.
    try {
      await supabase.from('rendez_vous').insert({
        'patient_id': supabase.auth.currentUser!.id,
        'dentiste_id': dentisteId,
        'date': dateString,
        'heure_debut': heure,
        'type_soin': typeSoin,
        'motif': motif,
        'statut': StatutRdv.confirme.name,
      });
    } catch (e) {
      // En cas d'échec, on relibère le créneau pour ne pas le perdre.
      await supabase
          .from('disponibilites')
          .update({'est_libre': true})
          .eq('dentiste_id', dentisteId)
          .eq('date', dateString)
          .eq('heure_debut', heure);
      rethrow;
    }
  }

  /// Annule un rendez-vous et relibère le créneau correspondant.
  Future<void> annulerRendezVous(String rdvId) async {
    final rdv = await supabase
        .from('rendez_vous')
        .select('dentiste_id, date, heure_debut')
        .eq('id', rdvId)
        .single();

    await supabase
        .from('rendez_vous')
        .update({'statut': StatutRdv.annule.name}).eq('id', rdvId);

    // On remet le créneau à disposition des autres patients.
    await supabase
        .from('disponibilites')
        .update({'est_libre': true})
        .eq('dentiste_id', rdv['dentiste_id'])
        .eq('date', rdv['date'])
        .eq('heure_debut', rdv['heure_debut']);
  }

  String _formatDate(DateTime date) => date.toIso8601String().split('T')[0];
}

/// Petit modèle décrivant un créneau disponible (utilisé par la recherche
/// intelligente du prochain créneau).
class CreneauDisponible {
  final DateTime date;
  final String heure;

  const CreneauDisponible({required this.date, required this.heure});
}
