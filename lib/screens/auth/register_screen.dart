// lib/screens/auth/register_screen.dart
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import '../patient/home_patient_screen.dart';
import '../dentiste/home_dentiste_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _phoneController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  String _selectedRole = 'patient';
  

  void _validerEtInscrire() async {
  if (!_formKey.currentState!.validate()) return;
  setState(() => _isLoading = true);

  try {
    // 1. Passage de la variable _selectedRole à ton service d'inscription
    await _authService.inscriptionDirecte(
      nom: _nomController.text.trim(),
      prenom: _prenomController.text.trim(),
      telephone: _phoneController.text.trim(),
      role: _selectedRole, // Utilisation de ta variable
    );

    if (mounted) {
      // 2. Redirection intelligente immédiate selon le rôle choisi
      if (_selectedRole == 'dentiste') {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const HomeDentisteScreen())
        );
      } else {
        Navigator.pushReplacement(
          context, 
          MaterialPageRoute(builder: (_) => const HomePatientScreen())
        );
      }
    }
  } catch (e) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("Erreur : $e"),
        backgroundColor: AppTheme.errorRed,
      ));
    }
  } finally {
    if (mounted) setState(() => _isLoading = false);
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Center(
            child: SingleChildScrollView(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      "Créer un compte",
                      style: Theme.of(context).textTheme.headlineMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _nomController,
                      decoration: const InputDecoration(labelText: "Nom"),
                      validator: (v) => AppValidators.validerNom(v, "nom"),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _prenomController,
                      decoration: const InputDecoration(labelText: "Prénom"),
                      validator: (v) => AppValidators.validerNom(v, "prénom"),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        prefixText: "+261 ",
                        labelText: "Téléphone",
                        hintText: "34 12 345 67",
                      ),
                      validator: AppValidators.validerTelephone,
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _selectedRole,
                      decoration: const InputDecoration(labelText: "Vous êtes ?"),
                      items: const [
                        DropdownMenuItem(value: 'patient', child: Text('Patient')),
                        DropdownMenuItem(value: 'dentiste', child: Text('Dentiste')),
                      ],
                      onChanged: (value) {
                        if (value != null) setState(() => _selectedRole = value);
                      },
                    ),
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _validerEtInscrire,
                      child: _isLoading
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text("Créer mon compte"),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}