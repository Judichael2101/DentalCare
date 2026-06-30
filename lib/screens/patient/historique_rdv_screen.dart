// lib/screens/patient/historique_rdv_screen.dart
import 'package:flutter/material.dart';
import '../../models/rendez_vous.dart';
import '../../services/rdv_service.dart';

class HistoriqueRdvScreen extends StatefulWidget {
  const HistoriqueRdvScreen({super.key});

  @override
  State<HistoriqueRdvScreen> createState() => _HistoriqueRdvScreenState();
}

class _HistoriqueRdvScreenState extends State<HistoriqueRdvScreen> with SingleTickerProviderStateMixin {
  final RdvService _rdvService = RdvService();
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        title: const Text("Mes Rendez-vous", style: TextStyle(fontWeight: FontWeight.w900)),
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.blueAccent,
          unselectedLabelColor: Colors.grey,
          indicatorColor: Colors.blueAccent,
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
          tabs: const [
            Tab(text: "À venir"),
            Tab(text: "Historique / Passés"),
          ],
        ),
      ),
      body: StreamBuilder<List<RendezVous>>(
        stream: _rdvService.ecouterRendezVousPatient(), 
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_today_outlined, size: 70, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text("Aucun rendez-vous enregistré", style: TextStyle(color: Colors.grey, fontSize: 16)),
                ],
              ),
            );
          }

          final tousLesRdv = snapshot.data!;
          final maintenant = DateTime.now();

          // Filtrage dynamique des rendez-vous
          final rdvAvenir = tousLesRdv.where((rdv) {
            try {
              final dateRdv = DateTime.parse("${rdv.date} ${rdv.heureDebut}");
              return dateRdv.isAfter(maintenant) && rdv.statut != StatutRdv.termine;
            } catch (_) {
              return rdv.statut != StatutRdv.termine;
            }
          }).toList();

          final rdvPasses = tousLesRdv.where((rdv) {
            try {
              final dateRdv = DateTime.parse("${rdv.date} ${rdv.heureDebut}");
              return dateRdv.isBefore(maintenant) || rdv.statut == StatutRdv.termine;
            } catch (_) {
              return rdv.statut == StatutRdv.termine;
            }
          }).toList();

          return TabBarView(
            controller: _tabController,
            children: [
              _construireListeRdv(rdvAvenir, estAvenir: true),
              _construireListeRdv(rdvPasses, estAvenir: false),
            ],
          );
        },
      ),
    );
  }

  Widget _construireListeRdv(List<RendezVous> liste, {required bool estAvenir}) {
    if (liste.isEmpty) {
      return Center(
        child: Text(
          estAvenir ? "Aucun rendez-vous à venir" : "Aucun historique de consultation",
          style: const TextStyle(color: Colors.grey, fontSize: 14),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: liste.length,
      itemBuilder: (context, index) {
        final rdv = liste[index];
        final bool estTermine = rdv.statut == StatutRdv.termine;

        return Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 4))
            ],
            border: Border.all(color: Colors.grey[100]!),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.event_available_rounded, size: 18, color: Colors.blueAccent),
                        const SizedBox(width: 6),
                        Text(
                          "${rdv.date} à ${rdv.heureDebut}",
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.black87),
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: estTermine ? Colors.green[50] : Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        rdv.statut.name.toUpperCase(),
                        style: TextStyle(
                          color: estTermine ? Colors.green : Colors.blueAccent,
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 24),
                Text(
                  rdv.typeSoin,
                  style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: Colors.black87),
                ),
                const SizedBox(height: 4),
                Text(
                  "Praticien : Dr. ${rdv.dentisteNom?.toUpperCase() ?? ''} ${rdv.dentistePrenom ?? ''}",
                  style: TextStyle(color: Colors.grey[600], fontSize: 14, fontWeight: FontWeight.w500),
                ),
                if (rdv.motif != null && rdv.motif!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Text(
                    "Mon motif : ${rdv.motif}",
                    style: TextStyle(color: Colors.grey[500], fontSize: 13, fontStyle: FontStyle.italic),
                  ),
                ],
                if (estTermine && rdv.notes != null && rdv.notes!.isNotEmpty) ...[
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green[50]!.withValues(alpha: 0.6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.rate_review_rounded, size: 16, color: Colors.green),
                            SizedBox(width: 6),
                            Text("Compte-rendu du praticien :", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.green)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          rdv.notes!,
                          style: const TextStyle(fontSize: 13, color: Colors.black87),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}