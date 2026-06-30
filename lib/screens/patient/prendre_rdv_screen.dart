// lib/screens/patient/prendre_rdv_screen.dart
import 'package:flutter/material.dart';
import '../../services/rdv_service.dart';

class PrendreRdvScreen extends StatefulWidget {
  const PrendreRdvScreen({super.key});

  @override
  State<PrendreRdvScreen> createState() => _PrendreRdvScreenState();
}

class _PrendreRdvScreenState extends State<PrendreRdvScreen> {
  final RdvService _rdvService = RdvService();
  final _formKey = GlobalKey<FormState>();
  
  final _soinController = TextEditingController();
  final _motifController = TextEditingController();

  List<Map<String, dynamic>> _dentistes = [];
  String? _idDentisteSelectionne;
  
  DateTime _dateSelectionnee = DateTime.now().add(const Duration(days: 1));
  List<String> _creneauxLibres = [];
  String? _heureSelectionnee;
  
  bool _chargementInitial = true;
  bool _chargementCreneaux = false;
  bool _soumissionEnCours = false;

  @override
  void initState() {
    super.initState();
    _chargerDentistes();
  }

  @override
  void dispose() {
    _soinController.dispose();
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
      // Remplacez l'ancien appel par celui-ci avec les noms des paramètres :
        final heures = await _rdvService.recupererCreneauxLibres(
        _idDentisteSelectionne!, 
        _dateSelectionnee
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
      motif: _motifController.text.trim(), // Utilisez 'motif' ici
    );

      _afficherMessage("Votre rendez-vous a bien été enregistré !", Colors.green);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      _afficherMessage(e.toString().replaceAll("Exception: ", ""), Colors.redAccent);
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
                    const Text("Choisir un praticien", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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

                    const SizedBox(height: 20),

                    // Sélection de la Date
                    const Text("Date du rendez-vous", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    Card(
                      margin: EdgeInsets.zero,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey[300]!)),
                      child: ListTile(
                        leading: const Icon(Icons.calendar_today_rounded, color: Colors.blueAccent),
                        title: Text("${_dateSelectionnee.day}/${_dateSelectionnee.month}/${_dateSelectionnee.year}"),
                        trailing: const Text("Modifier", style: TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
                        onTap: () => _selectionnerDate(context),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Sélection de l'Horaire
                    const Text("Horaires disponibles", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    const SizedBox(height: 8),
                    _chargementCreneaux
                        ? const Center(child: LinearProgressIndicator())
                        : _creneauxLibres.isEmpty
                            ? const Text("Aucun créneau disponible pour cette date.", style: TextStyle(color: Colors.grey))
                            : Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: _creneauxLibres.map((heure) {
                                  final bool estSelectionne = _heureSelectionnee == heure;
                                  return ChoiceChip(
                                    label: Text(heure, style: TextStyle(color: estSelectionne ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                                    selected: estSelectionne,
                                    selectedColor: Colors.blueAccent,
                                    backgroundColor: Colors.grey[100],
                                    onSelected: (selected) {
                                      setState(() => _heureSelectionnee = selected ? heure : null);
                                    },
                                  );
                                }).toList(),
                              ),

                    const SizedBox(height: 24),

                    // Type de Soin
                    TextFormField(
                      controller: _soinController,
                      decoration: InputDecoration(
                        labelText: "Type de soin demandé (ex: Détartrage, Consultation...)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      validator: (v) => v == null || v.trim().isEmpty ? "Champs obligatoire" : null,
                    ),

                    const SizedBox(height: 16),

                    // Motif
                    TextFormField(
                      controller: _motifController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: "Précisions ou motif (optionnel)",
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // Bouton de validation
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blueAccent,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        onPressed: _soumissionEnCours ? null : _validerEtReserver,
                        child: _soumissionEnCours
                            ? const CircularProgressIndicator(color: Colors.white)
                            : const Text("Confirmer le rendez-vous", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}