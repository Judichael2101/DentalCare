// lib/screens/auth/login_screen.dart
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/material.dart';
import '../../config/theme.dart';
import '../../services/auth_service.dart';
import '../../utils/validators.dart';
import 'register_screen.dart';
import '../patient/home_patient_screen.dart';
import '../dentiste/home_dentiste_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phoneController = TextEditingController();
  final _authService = AuthService();
  bool _isLoading = false;

void _seConnecter() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      await _authService.connexionDirecte(_phoneController.text.trim());
      
      // Récupération du rôle depuis Supabase
      final user = Supabase.instance.client.auth.currentUser;
      final profil = await Supabase.instance.client
          .from('profiles')
          .select('role')
          .eq('id', user!.id)
          .single();

      final String role = profil['role'];

      if (mounted) {
        if (role == 'dentiste') {
          // !!! RETRAIT DU const ICI !!!
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomeDentisteScreen()));
        } else {
          // !!! RETRAIT DU const ICI !!!
          Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePatientScreen()));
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
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text("Dental Care", style: Theme.of(context).textTheme.headlineLarge, textAlign: TextAlign.center),
              const SizedBox(height: 40),
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: "Numéro de téléphone", hintText: "0341234567"),
                validator: AppValidators.validerTelephone,
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _isLoading ? null : _seConnecter,
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("Se connecter"),
              ),
              TextButton(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const RegisterScreen())),
                child: Text("Pas encore de compte ? S'inscrire", style: TextStyle(color: AppTheme.chocolateText)),
              )
            ],
          ),
        ),
      ),
    );
  }
}