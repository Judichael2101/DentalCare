// lib/services/auth_service.dart
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Récupérer l'utilisateur actuellement connecté
  User? get utilisateurActuel => _supabase.auth.currentUser;

  // 1. INSCRIPTION SANS MOT DE PASSE
  Future<void> inscriptionDirecte({
    required String nom,
    required String prenom,
    required String telephone,
    required String role,
  }) async {
    try {
      // Nettoyage du numéro
      final numeroPropre = telephone.replaceAll(' ', '').replaceFirst(RegExp(r'^0'), '');
      final emailFictif = '$numeroPropre@dentalcare.mg';

      // On inscrit l'utilisateur via la méthode OTP anonyme/email de Supabase (sans mot de passe)
      final AuthResponse reponseAuth = await _supabase.auth.signUp(
        email: emailFictif,
        password: 'password_par_defaut_invisible', // Obligatoire pour Supabase en mode email, mais masqué pour l'utilisateur
      );

      if (reponseAuth.user == null) {
        throw Exception("Échec de la création du compte.");
      }

      // Insertion du profil dans la table publique
      await _supabase.from('profiles').insert({
        'id': reponseAuth.user!.id,
        'nom': nom,
        'prenom': prenom,
        'telephone': telephone,
        'role': role,
      });

    } catch (e) {
      throw Exception("Erreur d'inscription : $e");
    }
  }

  // 2. CONNEXION SANS MOT DE PASSE (Uniquement via le numéro de téléphone)
  Future<void> connexionDirecte(String telephone) async {
    try {
      final numeroPropre = telephone.replaceAll(' ', '').replaceFirst(RegExp(r'^0'), '');
      final emailFictif = '$numeroPropre@dentalcare.mg';

      // On connecte l'utilisateur en tâche de fond avec le jeton masqué
      await _supabase.auth.signInWithPassword(
        email: emailFictif,
        password: 'password_par_defaut_invisible',
      );
    } catch (e) {
      throw Exception("Numéro de téléphone introuvable ou non inscrit.");
    }
  }

  // 3. DÉCONNEXION
  Future<void> deconnexion() async {
    await _supabase.auth.signOut();
  }
}