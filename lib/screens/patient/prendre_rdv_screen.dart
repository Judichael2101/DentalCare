// lib/screens/patient/prendre_rdv_screen.dart
import 'package:flutter/material.dart';
import '../../config/constants.dart';
import '../../services/rdv_service.dart';

class PrendreRdvScreen extends StatefulWidget {
  const PrendreRdvScreen({super.key});

  @override
  State<PrendreRdvScreen> createState() => _PrendreRdvScreenState();
}

class _PrendreRdvScreenState extends State<PrendreRdvScreen> {
  final RdvService _rdvService = RdvService();
  final _formKey = GlobalKey<FormState>();

  final _motifController = TextEditingController();

  List<Map<String, dynamic>> _dentistes = [];
  String? _idDentisteSelectionne;

  DateTime _dateSelectionnee = DateTime.now().add(const Duration(days: 1));
  List<String> _creneauxLibres = [];
  String? _heureSelectionnee;

  String? _typeSoinSelectionne;

  bool _chargementInitial = true;
  bool _chargementCreneaux = false;
  bool _soumissionEnCours = false;
  bool _rechercheIntelligenteEnCours = false;

  static const String _urgence = 'Urgence dentaire';

  bool get _estUrgence => _typeSoinSelectionne == _urgence;

  bool get _peutConfirmer =>
      _idDentisteSelectionne != null &&
      _heureSelectionnee != null &&
      _typeSoinSelectionne != null &&
      !_soumissionEnCours;

  @override
  void initState() {
    super.initState();
    _chargerDentistes();
  }

  @override
  void dispose() {
    _motifController.dispose();
    super.dispose();
  }

  Future<void> _chargerDentistes() async {
    try {
      final list = await _rdvService.recupererDentistes();
      setState(() {
        _dentistes = list;
        if (list.isNotEmpty) {
          _idDentisteSelectionne = list[0]['id'].toString();
          _chargerCreneauxLibres();
        }
        _chargementInitial = false;
      });
    } catch (e) {
      _afficherMessage("Erreur lors de la récupération des praticiens : $e", Colors.red);
      setState(() => _chargementInitial = false);
    }
  }

  Future<void> _chargerCreneauxLibres() async {
    if (_idDentisteSelectionne == null) return;
    setState(() {
      _chargementCreneaux = true;
      _heureSelectionnee = null;
      _creneauxLibres = [];
    });

    try {
      final heures = await _rdvService.recupererCreneauxLibres(
        _idDentisteSelectionne!,
        _dateSelectionnee,
      );
      setState(() {
        _creneauxLibres = heures;
        _chargementCreneaux = false;
      });
    } catch (e) {
      _afficherMessage("Erreur lors du chargement des créneaux : $e", Colors.red);
      setState(() => _chargementCreneaux = false);
    }
  }

  /// Recherche intelligente : trouve et sélectionne automatiquement le tout
  /// premier créneau disponible chez le praticien choisi.
  Future<void> _trouverPremierCreneau() async {
    if (_idDentisteSelectionne == null) return;
    setState(() => _rechercheIntelligenteEnCours = true);

    try {
      final creneau = await _rdvService.trouverProchainCreneau(_idDentisteSelectionne!);
      if (creneau == null) {
        _afficherMessage("Aucun créneau disponible chez ce praticien pour le moment.", Colors.orange);
        return;
      }

      setState(() => _dateSelectionnee = creneau.date);
      await _chargerCreneauxLibres();
      if (mounted) {
        setState(() => _heureSelectionnee = creneau.heure);
        _afficherMessage(
          "Premier créneau trouvé : le ${_formaterDate(creneau.date)} à ${creneau.heure}",
          Colors.green,
        );
      }
    } catch (e) {
      _afficherMessage("Recherche impossible : $e", Colors.red);
    } finally {
      if (mounted) setState(() => _rechercheIntelligenteEnCours = false);
    }
  }

  void _selectionnerDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dateSelectionnee,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (picked != null && picked != _dateSelectionnee) {
      setState(() => _dateSelectionnee = picked);
      _chargerCreneauxLibres();
    }
  }

  void _validerEtReserver() async {
    if (!_formKey.currentState!.validate()) return;
    if (_typeSoinSelectionne == null) {
      _afficherMessage("Veuillez choisir un type de soin", Colors.orange);
      return;
    }
    if (_heureSelectionnee == null) {
      _afficherMessage("Veuillez sélectionner un horaire", Colors.orange);
      return;
    }

    setState(() => _soumissionEnCours = true);

    try {
      await _rdvService.planifierRendezVous(
        dentisteId: _idDentisteSelectionne!,
        date: _dateSelectionnee,
        heure: _heureSelectionnee!,
        typeSoin: _typeSoinSelectionne!,
        motif: _motifController.text.trim(),
      );

      _afficherMessage("Votre rendez-vous a bien été enregistré !", Colors.green);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      // Le créneau a peut-être été pris entre-temps : on rafraîchit la liste.
      _afficherMessage(e.toString().replaceAll("Exception: ", ""), Colors.redAccent);
      _chargerCreneauxLibres();
    } finally {
      if (mounted) setState(() => _soumissionEnCours = false);
    }
  }

  void _afficherMessage(String msg, Color couleur) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: couleur),
    );
  }

  String _formaterDate(DateTime date) => "${date.day}/${date.month}/${date.year}";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Prendre un Rendez-vous"),
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
      ),
      body: _chargementInitial
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sélection du Praticien
                    const _TitreSection(icone: Icons.medical_services_rounded, texte: "Choisir un praticien"),
                    const SizedBox(height: 8),
                    DropdownButtonFormField<String>(
                      initialValue: _idDentisteSelectionne,
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      ),
                      items: _dentistes.map((dentiste) {
                        return DropdownMenuItem<String>(
                          value: dentiste['id'].toString(),
                          child: Text("Dr. ${dentiste['nom']?.toUpperCase() ?? ''} ${dentiste['prenom'] ?? ''}"),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _idDentisteSelectionne = val);
                        _chargerCreneauxLibres();
                      },
                    ),

                    const SizedBox(height: 16),

                    // Action intelligente : premier créneau disponible
                    _construireBoutonIntelligent(),

                    const SizedBox(height: 20),

                    // Type de Soin (chips interactives)
                    const _TitreSection(icone: Icons.healing_rounded, texte: "Type de soin"),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: AppConstants.typesSoins.map((soin) {
                        final bool estSelectionne = _typeSoinSelectionne == soin;
                        final bool estUrgence = soin == _urgence;
                        return ChoiceChip(
                          avatar: estUrgence
                              ? Icon(Icons.warning_amber_rounded,
                                  size: 18, color: estSelectionne ? Colors.white : Colors.redAccent)
                              : null,
                          label: Text(
                            soin,
                            style: TextStyle(
                              color: estSelectionne ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          selected: estSelectionne,
                          selectedColor: estUrgence ? Colors.redAccent : Colors.blueAccent,
                          backgroundColor: Colors.grey[100],
                          onSelected: (selected) {
                            setState(() => _typeSoinSelectionne = selected ? soin : null);
                            if (selected && estUrgence) {
                              // Urgence : on cherche tout de suite le créneau le plus tôt.
                              _trouverPremierCreneau();
                            }
                          },
                        );
                      }).toList(),
                    ),

                    if (_estUrgence) ...[
                      const SizedBox(height: 10),
                      _construireBanniereUrgence(),
                    ],

                    const SizedBox(height: 20),

                    // Sélection de la Date
                    const _TitreSection(icone: Icons.calendar_today_rounded, texte: "Date du rendez-vous"),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey[300]!)),
                      child: ListTile(
                        leading: const Icon(Icons.event_rounded, color: Colors.blueAccent),
                        title: Text(_formaterDate(_dateSelectionnee)),
                        trailing: const Text("Modifier",
                            style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                        onTap: () => _selectionnerDate(context),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Sélection de l'Horaire
                    const _TitreSection(icone: Icons.access_time_rounded, texte: "Horaires disponibles"),
                    const SizedBox(height: 8),
                    _construireCreneaux(),

                    const SizedBox(height: 24),

                    // Motif
                    TextFormField(
                      controller: _motifController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Précisions ou motif (optionnel)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Récapitulatif interactif
                    _construireRecapitulatif(),

                    const SizedBox(height: 24),

                    // Bouton de validation
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: Colors.grey[300],
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _peutConfirmer ? _validerEtReserver : null,
                        child: _soumissionEnCours
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("Confirmer le rendez-vous",
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _construireBoutonIntelligent() {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.blueAccent,
          side: const BorderSide(color: Colors.blueAccent),
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        icon: _rechercheIntelligenteEnCours
            ? const SizedBox(
                width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.bolt_rounded),
        label: Text(
          _rechercheIntelligenteEnCours ? "Recherche en cours..." : "Trouver le premier créneau disponible",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed:
            (_rechercheIntelligenteEnCours || _idDentisteSelectionne == null) ? null : _trouverPremierCreneau,
      ),
    );
  }

  Widget _construireBanniereUrgence() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withValues(alpha: 0.4)),
      ),
      child: const Row(
        children: [
          Icon(Icons.priority_high_rounded, color: Colors.redAccent),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Mode urgence : nous avons recherché le créneau le plus proche pour vous.",
              style: TextStyle(color: Colors.redAccent, fontWeight: FontWeight.w600, fontSize: 13),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construireCreneaux() {
    if (_chargementCreneaux) {
      return const Center(child: LinearProgressIndicator());
    }
    if (_creneauxLibres.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Text(
          "Aucun créneau disponible pour cette date. Essayez une autre date ou « Trouver le premier créneau disponible ».",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _creneauxLibres.map((heure) {
        final bool estSelectionne = _heureSelectionnee == heure;
        return ChoiceChip(
          label: Text(
            heure,
            style: TextStyle(
              color: estSelectionne ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          selected: estSelectionne,
          selectedColor: Colors.blueAccent,
          backgroundColor: Colors.grey[100],
          onSelected: (selected) {
            setState(() => _heureSelectionnee = selected ? heure : null);
          },
        );
      }).toList(),
    );
  }

  Widget _construireRecapitulatif() {
    if (!_peutConfirmer && _heureSelectionnee == null) {
      return const SizedBox.shrink();
    }
    final dentiste = _dentistes.firstWhere(
      (d) => d['id'].toString() == _idDentisteSelectionne,
      orElse: () => <String, dynamic>{},
    );
    final nomDentiste = dentiste.isEmpty
        ? "—"
        : "Dr. ${dentiste['nom']?.toUpperCase() ?? ''} ${dentiste['prenom'] ?? ''}";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.blue.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.blueAccent.withValues(alpha: 0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.fact_check_rounded, color: Colors.blueAccent, size: 18),
              SizedBox(width: 6),
              Text("Récapitulatif", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blueAccent)),
            ],
          ),
          const SizedBox(height: 10),
          _ligneRecap(Icons.medical_services_rounded, nomDentiste),
          _ligneRecap(Icons.healing_rounded, _typeSoinSelectionne ?? "Type de soin à choisir"),
          _ligneRecap(Icons.event_rounded, _formaterDate(_dateSelectionnee)),
          _ligneRecap(Icons.access_time_rounded, _heureSelectionnee ?? "Horaire à choisir"),
        ],
      ),
    );
  }

  Widget _ligneRecap(IconData icone, String texte) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icone, size: 18, color: Colors.grey[600]),
          const SizedBox(width: 8),
          Expanded(child: Text(texte, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

class _TitreSection extends StatelessWidget {
  final IconData icone;
  final String texte;

  const _TitreSection({required this.icone, required this.texte});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icone, size: 18, color: Colors.blueAccent),
        const SizedBox(width: 6),
        Text(texte, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
