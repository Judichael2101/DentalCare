// lib/screens/patient/home_patient_screen.dart
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'historique_rdv_screen.dart';
import 'prendre_rdv_screen.dart'; // Importation de l'écran de prise de RDV

class HomePatientScreen extends StatefulWidget {
  const HomePatientScreen({super.key});

  @override
  State<HomePatientScreen> createState() => _HomePatientScreenState();
}

class _HomePatientScreenState extends State<HomePatientScreen> {
  final supabase = Supabase.instance.client;
  String? userEmail;

  @override
  void initState() {
    super.initState();
    userEmail = supabase.auth.currentUser?.email;
  }

  /// Déconnexion sécurisée qui vide l'historique des routes
  Future<void> _deconnexion() async {
    await supabase.auth.signOut();
    if (mounted) {
      // Nettoie la pile de navigation pour empêcher le retour arrière vers l'espace santé
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        title: const Text("Mon Espace Santé", style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: _deconnexion,
            tooltip: "Déconnexion",
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bandeau de Bienvenue
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(32),
                  bottomRight: Radius.circular(32),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Bonjour !",
                    style: TextStyle(color: Colors.white70, fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    userEmail ?? "Patient",
                    style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 10),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Section Actions de l'application
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Que souhaitez-vous faire ?",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87),
                  ),
                  const SizedBox(height: 16),

                  // Carte 1 : Prendre un rendez-vous
                  _construireMenuCard(
                    context,
                    titre: "Prendre un rendez-vous",
                    description: "Trouvez un créneau disponible avec votre dentiste.",
                    icone: Icons.calendar_month_rounded,
                    couleurIcone: Colors.blueAccent,
                    auClic: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const PrendreRdvScreen()),
                      );
                    },
                  ),

                  const SizedBox(height: 14),

                  // Carte 2 : Historique & Mes Rendez-vous
                  _construireMenuCard(
                    context,
                    titre: "Mes Rendez-vous & Suivi",
                    description: "Consultez vos consultations à venir et l'historique de vos soins.",
                    icone: Icons.history_edu_rounded,
                    couleurIcone: Colors.green,
                    auClic: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const HistoriqueRdvScreen()),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construireMenuCard(
    BuildContext context, {
    required String titre,
    required String description,
    required IconData icone,
    required Color couleurIcone,
    required VoidCallback auClic,
  }) {
    return InkWell(
      onTap: auClic,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: couleurIcone.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icone, color: couleurIcone, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titre,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(color: Colors.grey[600], fontSize: 13, height: 1.3),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: Colors.grey[400]),
          ],
        ),
      ),
    );
  }
}