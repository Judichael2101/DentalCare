// lib/screens/dentiste/stats_dentiste_screen.dart
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../models/rendez_vous.dart';
import '../../services/rdv_service.dart';
import '../../widgets/stat_card.dart';

class StatsDentisteScreen extends StatelessWidget {
  const StatsDentisteScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final RdvService rdvService = RdvService();

    return Scaffold(
      appBar: AppBar(title: const Text("Analyses & Statistiques")),
      body: StreamBuilder<List<RendezVous>>(
        stream: rdvService.ecouterTousLesRdvDuDentiste(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final totalRdvs = snapshot.data ?? [];
          
          // Calculs des métriques
          final termines = totalRdvs.where((r) => r.statut == StatutRdv.termine).length;
          final confirmes = totalRdvs.where((r) => r.statut == StatutRdv.confirme).length;
          final annules = totalRdvs.where((r) => r.statut == StatutRdv.annule).length;

          // Calcul de la répartition par type de soin
          final Map<String, int> soinsMap = {};
          for (var rdv in totalRdvs) {
            soinsMap[rdv.typeSoin] = (soinsMap[rdv.typeSoin] ?? 0) + 1;
          }
          final topSoins = soinsMap.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(
            padding: const EdgeInsets.all(24.0),
            children: [
              Text(
                "Vue d'ensemble de votre activité",
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              
              // Grille de cartes de statistiques
              StatCard(
                title: "Rendez-vous Total",
                value: totalRdvs.length.toString(),
                icon: Icons.analytics_outlined,
                color: Colors.blue,
              ),
              const SizedBox(height: 12),
              StatCard(
                title: "Soins Terminés",
                value: termines.toString(),
                icon: Icons.check_circle_rounded,
                color: AppTheme.successGreen,
              ),
              const SizedBox(height: 12),
              StatCard(
                title: "À venir / Confirmés",
                value: confirmes.toString(),
                icon: Icons.hourglass_empty_rounded,
                color: Colors.orange,
              ),
              const SizedBox(height: 12),
              StatCard(
                title: "Consultations Annulées",
                value: annules.toString(),
                icon: Icons.cancel_rounded,
                color: AppTheme.errorRed,
              ),
              
              const SizedBox(height: 32),
              Text(
                "Top des soins prodigués",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              
              if (topSoins.isEmpty)
                const Text("Aucune donnée disponible pour le moment.", style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic))
              else
                Card(
                  elevation: 1,
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: topSoins.map((entry) {
                        final pourcent = totalRdvs.isEmpty ? 0.0 : (entry.value / totalRdvs.length);
                        return ListTile(
                          title: Text(entry.key, style: const TextStyle(fontWeight: FontWeight.w500)),
                          trailing: Text("${entry.value} rdv", style: const TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6.0),
                            child: LinearProgressIndicator(
                              value: pourcent,
                              backgroundColor: Colors.grey.withValues(alpha: 0.1),
                              color: Colors.blueAccent,
                              minHeight: 6,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}