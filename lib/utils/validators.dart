// lib/utils/validators.dart
class AppValidators {
  static String? validerTelephone(String? value) {
    if (value == null || value.isEmpty) {
      return "Le numéro de téléphone est obligatoire";
    }
    final cleanValue = value.replaceAll(' ', '');
    final phoneRegex = RegExp(r'^(0)?(32|33|34|37|38)\d{7}$');
    
    if (!phoneRegex.hasMatch(cleanValue)) {
      return "Format invalide (ex: 34 12 345 67)";
    }
    return null;
  }

  static String? validerNom(String? value, String nomChamp) {
    if (value == null || value.trim().isEmpty) {
      return "Le champ $nomChamp est obligatoire";
    }
    return null;
  }
}