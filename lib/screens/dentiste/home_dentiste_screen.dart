// lib/screens/dentiste/home_dentiste_screen.dart
import 'package:flutter/material.dart';
import '../../models/rendez_vous.dart';
import '../../services/auth_service.dart';
import '../../services/rdv_service.dart';
import '../auth/login_screen.dart';
import 'stats_dentiste_screen.dart';

class HomeDentisteScreen extends StatefulWidget {
  const HomeDentisteScreen({super.key});

  @override
  State<HomeDentisteScreen> createState() => _HomeDentisteScreenState();
}

class _HomeDentisteScreenState extends State<HomeDentisteScreen> {
  final AuthService _authService = AuthService();
  final RdvService _rdvService = RdvService();
  DateTime _dateSelectionnee = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final dateString = _dateSelectionnee.toIso8601String().split('T')[0];

    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Mon Cabinet", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 22)),
            Text("Espace Praticien", style: TextStyle(fontSize: 12, color: Colors.grey)),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
            child: IconButton(
              icon: const Icon(Icons.add_alarm_rounded, color: Colors.green, size: 24),
              tooltip: "Ouvrir un créneau",
              onPressed: () => _ouvrirAjoutDispo(context),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
            decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
            child: IconButton(
              icon: const Icon(Icons.analytics_outlined, color: Colors.blue, size: 24),
              tooltip: "Statistiques",
              onPressed: () {
                Navigator.push(context, MaterialPageRoute(builder: (_) => const StatsDentisteScreen()));
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: Colors.redAccent),
            onPressed: () async {
              await _authService.deconnexion();
              if (context.mounted) {
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
              }
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(bottomLeft: Radius.circular(24), bottomRight: Radius.circular(24)),
              boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10, offset: Offset(0, 4))],
            ),
            child: Row(
              children: [
                const Icon(Icons.calendar_today_rounded, color: Colors.blueAccent),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Journée de consultation", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.bold)),
                      Text(dateString, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  icon: const Icon(Icons.edit_calendar_rounded, size: 18),
                  label: const Text("Changer"),
                  onPressed: () async {
                    final DateTime? picked = await showDatePicker(
                      context: context,
                      initialDate: _dateSelectionnee,
                      firstDate: DateTime(2025),
                      lastDate: DateTime(2027),
                    );
                    if (picked != null) setState(() => _dateSelectionnee = picked);
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: StreamBuilder<List<RendezVous>>(
              stream: _rdvService.ecouterRendezVousParDateEtDentiste(_dateSelectionnee),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.event_busy_rounded, size: 80, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        const Text("Aucune consultation planifiée", style: TextStyle(color: Colors.grey, fontSize: 16, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }

                final listRdv = snapshot.data!;

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
                  itemCount: listRdv.length,
                  itemBuilder: (context, index) {
                    final rdv = listRdv[index];
                    bool isTermine = rdv.statut == StatutRdv.termine;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border(
                          left: BorderSide(
                            color: isTermine ? Colors.green : Colors.blueAccent,
                            width: 6,
                          ),
                        ),
                        boxShadow: [
                          BoxShadow(color: Colors.black.withValues(alpha: 0.03), blurRadius: 10, offset: const Offset(0, 4))
                        ],
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(Icons.access_time_filled_rounded, size: 16, color: Colors.black54),
                                      const SizedBox(width: 6),
                                      Text(rdv.heureDebut, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                                    ],
                                  ),
                                ),
                                const Spacer(),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isTermine ? Colors.green[50] : Colors.blue[50],
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    rdv.statut.name.toUpperCase(),
                                    style: TextStyle(color: isTermine ? Colors.green : Colors.blue, fontWeight: FontWeight.bold, fontSize: 11),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(
                              rdv.typeSoin,
                              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: Colors.black87),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Patient : ${rdv.patientNom?.toUpperCase() ?? ''} ${rdv.patientPrenom ?? ''}",
                              style: TextStyle(color: Colors.grey[700], fontWeight: FontWeight.w500, fontSize: 14),
                            ),
                            if (rdv.motif != null && rdv.motif!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Text(
                                "💬 ${rdv.motif}",
                                style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey[600], fontSize: 13),
                              ),
                            ],
                            if (isTermine && rdv.notes != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(color: Colors.green[50]!.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(12)),
                                child: Text("📝 Note de soin : ${rdv.notes}", style: const TextStyle(fontSize: 13, color: Colors.green)),
                              ),
                            ],
                            if (rdv.statut == StatutRdv.confirme) ...[
                              const SizedBox(height: 16),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    elevation: 0,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                  ),
                                  icon: const Icon(Icons.done_all_rounded, size: 18),
                                  label: const Text("Clôturer le soin", style: TextStyle(fontWeight: FontWeight.bold)),
                                  onPressed: () => _ouvrirValidationSoin(context, rdv.id),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _ouvrirAjoutDispo(BuildContext context) {
    String heureChoisie = "09:00";
    final heuresPossibles = ["08:00", "08:30", "09:00", "09:30", "10:00", "10:30", "11:00", "11:30", "14:00", "14:30", "15:00", "15:30", "16:00", "16:30"];

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Ouvrir un créneau libre", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900)),
                  IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
                ],
              ),
              const SizedBox(height: 8),
              Text("Date ciblée : ${_dateSelectionnee.toIso8601String().split('T')[0]}", style: const TextStyle(color: Colors.grey)),
              const SizedBox(height: 20),
              SizedBox(
                height: 120,
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 4, mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: 2.2),
                  itemCount: heuresPossibles.length,
                  itemBuilder: (context, i) {
                    final h = heuresPossibles[i];
                    bool isSelected = heureChoisie == h;
                    return InkWell(
                      onTap: () => setModalState(() => heureChoisie = h),
                      child: Container(
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.green : Colors.grey[100],
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: isSelected ? Colors.green : Colors.transparent),
                        ),
                        child: Text(h, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: FontWeight.bold)),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () async {
                  try {
                    await _rdvService.ajouterDisponibilite(date: _dateSelectionnee, heure: heureChoisie);
                    if (context.mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Créneau rendu disponible !"), backgroundColor: Colors.green),
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red));
                    }
                  }
                },
                child: const Text("Confirmer l'ouverture", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }

  void _ouvrirValidationSoin(BuildContext context, String rdvId) {
    final TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Compte-rendu médical", style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: notesController,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: "Saisissez vos observations cliniques...",
                filled: true,
                fillColor: Colors.grey[50],
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.green, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))),
            onPressed: () async {
              if (notesController.text.trim().isEmpty) return;
              try {
                await _rdvService.terminerRendezVous(rdvId, notesController.text.trim());
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Consultation validée."), backgroundColor: Colors.green));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Erreur : $e"), backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text("Enregistrer le soin", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}