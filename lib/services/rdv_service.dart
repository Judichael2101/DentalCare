import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dental_care/models/rendez_vous.dart';

class RdvService {
  final SupabaseClient supabase = Supabase.instance.client;

  // --- RECHERCHE (Standard - fonctionne avec .eq) ---
  Future<List<Map<String, dynamic>>> recupererDentistes() async {
    final response = await supabase.from('profiles').select().eq('role', 'dentiste');
    return List<Map<String, dynamic>>.from(response);
  }

  Future<List<String>> recupererCreneauxLibres(String dentisteId, DateTime date) async {
    final dateString = date.toIso8601String().split('T')[0];
    final response = await supabase
        .from('disponibilites')
        .select('heure_debut')
        .eq('dentiste_id', dentisteId)
        .eq('date', dateString)
        .eq('est_libre', true);
    
    return List<String>.from(response.map((e) => e['heure_debut']));
  }

  // --- STREAMS (Syntaxe universelle et robuste) ---
  // On filtre manuellement après la réception du flux pour éviter les erreurs de compilation du SDK

  Stream<List<RendezVous>> ecouterRendezVousParDateEtDentiste(DateTime date) {
    final dateString = date.toIso8601String().split('T')[0];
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
      'date': date.toIso8601String().split('T')[0],
      'heure_debut': heure,
      'est_libre': true,
    });
  }

  Future<void> terminerRendezVous(String rdvId, String notes) async {
    await supabase.from('rendez_vous').update({
      'statut': 'terminé',
      'notes': notes,
    }).eq('id', rdvId);
  }

  Future<void> planifierRendezVous({
    required String dentisteId, 
    required DateTime date, 
    required String heure,
    required String motif,
  }) async {
    await supabase.from('rendez_vous').insert({
      'patient_id': supabase.auth.currentUser!.id,
      'dentiste_id': dentisteId,
      'date': date.toIso8601String().split('T')[0],
      'heure': heure,
      'motif': motif,
      'statut': 'confirmé',
    });
  }
}