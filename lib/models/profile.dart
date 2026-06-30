class Profile {
  final String id;
  final String role;
  final String nom;
  final String prenom;
  final String telephone;
  final String ville;

  Profile({
    required this.id,
    required this.role,
    required this.nom,
    required this.prenom,
    required this.telephone,
    required this.ville,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    return Profile(
      id: json['id'],
      role: json['role'],
      nom: json['nom'],
      prenom: json['prenom'],
      telephone: json['telephone'],
      ville: json['ville'] ?? 'Antananarivo',
    );
  }
}