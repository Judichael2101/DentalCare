import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:dental_care/models/rendez_vous.dart';

class RdvService {
  final SupabaseClient supabase = Supabase.instance.client;

  // --- RECHERCHE ---
  Future<List<Map<String, dynamic>>> recupererDentistes() async {
    final response = await supabase.from('profiles').select().eq('role', 'dentiste');
    return List<Map<String, dynamic>>.from(response);
  }

  /// Heures déjà prises (rendez-vous non annulés) d'un dentiste à une date.
  Future<Set<String>> _heuresReservees(String dentisteId, String dateString) async {
    final rdvs = await supabase
        .from('rendez_vous')
        .select('heure_debut, statut')
        .eq('dentiste_id', dentisteId)
        .eq('date_rdv', dateString);

    return rdvs
        .where((e) => e['statut'] != StatutRdv.annule.name)
        .map((e) => _hhmm(e['heure_debut'] as String))
        .toSet();
  }

  /// Créneaux libres d'un dentiste pour une date, triés par heure.
  /// La table `disponibilites` n'a pas de drapeau `est_libre` : un créneau est
  /// libre tant qu'aucun rendez-vous non annulé ne l'occupe.
  Future<List<String>> recupererCreneauxLibres(String dentisteId, DateTime date) async {
    final dateString = _formatDate(date);
    final dispos = await supabase
        .from('disponibilites')
        .select('heure_debut')
        .eq('dentiste_id', dentisteId)
        .eq('date_dispo', dateString)
        .order('heure_debut', ascending: true);

    final reservees = await _heuresReservees(dentisteId, dateString);

    final libres = dispos
        .map((e) => _hhmm(e['heure_debut'] as String))
        .where((h) => !reservees.contains(h))
        .toSet()
        .toList()
      ..sort();
    return libres;
  }

  /// Recherche intelligente : renvoie le tout premier créneau disponible d'un
  /// dentiste (à partir d'aujourd'hui), trié par date puis par heure.
  /// Renvoie `null` si aucun créneau n'est libre.
  Future<CreneauDisponible?> trouverProchainCreneau(String dentisteId) async {
    final aujourdhui = _formatDate(DateTime.now());

    final dispos = await supabase
        .from('disponibilites')
        .select('date_dispo, heure_debut')
        .eq('dentiste_id', dentisteId)
        .gte('date_dispo', aujourdhui)
        .order('date_dispo', ascending: true)
        .order('heure_debut', ascending: true);

    final rdvs = await supabase
        .from('rendez_vous')
        .select('date_rdv, heure_debut, statut')
        .eq('dentiste_id', dentisteId)
        .gte('date_rdv', aujourdhui);

    final pris = rdvs
        .where((e) => e['statut'] != StatutRdv.annule.name)
        .map((e) => '${e['date_rdv']}|${_hhmm(e['heure_debut'] as String)}')
        .toSet();

    for (final d in dispos) {
      final date = d['date_dispo'] as String;
      final heure = _hhmm(d['heure_debut'] as String);
      if (!pris.contains('$date|$heure')) {
        return CreneauDisponible(date: DateTime.parse(date), heure: heure);
      }
    }
    return null;
  }

  // --- STREAMS ---
  // On filtre manuellement après réception du flux (syntaxe robuste).

  Stream<List<RendezVous>> ecouterRendezVousParDateEtDentiste(DateTime date) {
    final dateString = _formatDate(date);
    final dentisteId = supabase.auth.currentUser!.id;

    return supabase
        .from('rendez_vous')
        .stream(primaryKey: ['id'])
        .map((list) => list
            .where((e) => e['date_rdv'] == dateString && e['dentiste_id'] == dentisteId)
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

  // --- ACTIONS ---

  Future<void> ajouterDisponibilite({required DateTime date, required String heure}) async {
    await supabase.from('disponibilites').insert({
      'dentiste_id': supabase.auth.currentUser!.id,
      'date_dispo': _formatDate(date),
      'heure_debut': _hhmm(heure),
    });
  }

  Future<void> terminerRendezVous(String rdvId, String notes) async {
    await supabase.from('rendez_vous').update({
      'statut': StatutRdv.termine.name,
      'notes': notes,
    }).eq('id', rdvId);
  }

  /// Planifie un rendez-vous de façon sûre. Comme `disponibilites` n'a pas de
  /// colonne `est_libre`, l'anti double-réservation se fait en vérifiant qu'il
  /// n'existe pas déjà un rendez-vous non annulé sur ce créneau juste avant
  /// l'insertion.
  Future<void> planifierRendezVous({
    required String dentisteId,
    required DateTime date,
    required String heure,
    required String typeSoin,
    String? motif,
  }) async {
    final dateString = _formatDate(date);
    final heureHHMM = _hhmm(heure);

    final reservees = await _heuresReservees(dentisteId, dateString);
    if (reservees.contains(heureHHMM)) {
      throw Exception("Ce créneau vient d'être réservé. Merci d'en choisir un autre.");
    }

    await supabase.from('rendez_vous').insert({
      'patient_id': supabase.auth.currentUser!.id,
      'dentiste_id': dentisteId,
      'date_rdv': dateString,
      'heure_debut': heureHHMM,
      'heure_fin': _heurePlus(heureHHMM, 30),
      'type_soin': typeSoin,
      'motif': motif,
      'statut': StatutRdv.confirme.name,
    });
  }

  /// Annule un rendez-vous. Le créneau redevient automatiquement disponible
  /// (il n'est plus masqué par un rendez-vous actif).
  Future<void> annulerRendezVous(String rdvId) async {
    await supabase
        .from('rendez_vous')
        .update({'statut': StatutRdv.annule.name}).eq('id', rdvId);
  }

  String _formatDate(DateTime date) => date.toIso8601String().split('T')[0];

  /// Normalise une heure SQL ("16:30" ou "16:30:00") en "HH:MM".
  String _hhmm(String heure) => heure.length >= 5 ? heure.substring(0, 5) : heure;

  /// Ajoute [minutes] minutes à une heure "HH:MM" et renvoie "HH:MM".
  String _heurePlus(String heure, int minutes) {
    final parts = heure.split(':');
    final total = int.parse(parts[0]) * 60 + int.parse(parts[1]) + minutes;
    final h = (total ~/ 60) % 24;
    final m = total % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}';
  }
}

/// Petit modèle décrivant un créneau disponible (recherche intelligente).
class CreneauDisponible {
  final DateTime date;
  final String heure;

  const CreneauDisponible({required this.date, required this.heure});
}
