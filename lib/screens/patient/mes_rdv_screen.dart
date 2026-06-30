// lib/screens/patient/mes_rdv_screen.dart
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/rendez_vous.dart';
import '../../services/rdv_service.dart';

class MesRendezVousScreen extends StatefulWidget {
  const MesRendezVousScreen({super.key});

  @override
  State<MesRendezVousScreen> createState() => _MesRendezVousScreenState();
}

class _MesRendezVousScreenState extends State<MesRendezVousScreen> {
  final RdvService _rdvService = RdvService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Mes Rendez-vous"),
      ),
      body: StreamBuilder<List<RendezVous>>(
        stream: _rdvService.ecouterMesRendezVous(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24.0),
                child: Text(
                  "Vous n'avez pas encore planifié de rendez-vous.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
                ),
              ),
            );
          }

          final listeRdvs = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16.0),
            itemCount: listeRdvs.length,
            itemBuilder: (context, index) {
              final rdv = listeRdvs[index];

              // Détermination de la couleur selon le statut
              Color statutColor = Colors.blue;
              if (rdv.statut == StatutRdv.annule) statutColor = AppTheme.errorRed;
              if (rdv.statut == StatutRdv.termine) statutColor = AppTheme.successGreen;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 8),
                elevation: 2,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              rdv.typeSoin,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.blueAccent,
                              ),
                            ),
                          ),
                          Chip(
                            label: Text(
                              rdv.statut.name.toUpperCase(),
                              style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                            backgroundColor: statutColor,
                          ),
                        ],
                      ),
                      const Divider(height: 20),
                      
                      // Affichage dynamique du Dentiste assigné
                      Row(
                        children: [
                          const Icon(Icons.medication, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            "Praticien : Dr. ${rdv.patientNom?.toUpperCase() ?? ''} ${rdv.patientPrenom ?? 'Dentiste'}",
                            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(Icons.calendar_month, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            "Date : ${rdv.dateRdv.toIso8601String().split('T')[0]}",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),

                      Row(
                        children: [
                          const Icon(Icons.access_time, size: 20, color: Colors.grey),
                          const SizedBox(width: 8),
                          Text(
                            "Horaire : ${rdv.heureDebut} - ${rdv.heureFin}",
                            style: const TextStyle(fontSize: 14),
                          ),
                        ],
                      ),
                      
                      if (rdv.motif != null && rdv.motif!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(Icons.description, size: 20, color: Colors.grey),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                "Motif : ${rdv.motif}",
                                style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 14, color: Colors.black87),
                              ),
                            ),
                          ],
                        ),
                      ],

                      // Encadré vert pour afficher le compte-rendu médical une fois terminé
                      if (rdv.statut == StatutRdv.termine && rdv.notes != null && rdv.notes!.isNotEmpty) ...[
                        const SizedBox(height: 16),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.green.withValues(alpha: 0.05),
                            border: Border.all(color: AppTheme.successGreen.withValues(alpha: 0.3)),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(Icons.assignment_turned_in, color: AppTheme.successGreen, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    "Compte-rendu de consultation :",
                                    style: TextStyle(color: AppTheme.successGreen, fontWeight: FontWeight.bold, fontSize: 13),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                rdv.notes!,
                                style: const TextStyle(color: Colors.black87, fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],

                      // Option d'annulation si le rendez-vous est encore confirmé
                      if (rdv.statut == StatutRdv.confirme) ...[
                        const SizedBox(height: 12),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(foregroundColor: AppTheme.errorRed),
                            icon: const Icon(Icons.cancel_outlined, size: 18),
                            label: const Text("Annuler le rendez-vous"),
                            onPressed: () => _confirmerAnnulation(context, rdv.id),
                          ),
                        )
                      ],
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  // Boîte de dialogue de confirmation d'annulation
  void _confirmerAnnulation(BuildContext context, String rdvId) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Annuler ce rendez-vous ?"),
        content: const Text("Cette action est irréversible. Êtes-vous sûr de vouloir libérer ce créneau ?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Retour"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.errorRed),
            onPressed: () async {
              try {
                await _rdvService.annulerRendezVous(rdvId);
                if (context.mounted) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Rendez-vous annulé avec succès.")),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Erreur : $e")),
                  );
                }
              }
            },
            child: const Text("Confirmer l'annulation", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}