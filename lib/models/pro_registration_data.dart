/// Données collectées lors de l'inscription professionnel.
class ProRegistrationData {
  ProRegistrationData();

  // Étape 1 - Services
  String? type;
  String? vehicleType;

  // Étape 2 - Identité
  String? raisonSociale;
  String? telephone;
  String? telephoneWhatsapp;
  String? email;
  String? password;

  // Étape 3 - Localisation
  String? pays;
  String? ville;
  String? adresse;
  double? latitude;
  double? longitude;

  Map<String, dynamic> toApiPayload() {
    final payload = <String, dynamic>{
      'type': type,
      'raison_sociale': raisonSociale,
      'pays': pays ?? '',
      'ville': ville ?? '',
      'adresse': adresse ?? '',
      'telephone': telephone,
      'email': email,
      'password': password,
    };
    if (telephoneWhatsapp != null && telephoneWhatsapp!.isNotEmpty) {
      payload['telephone_whatsapp'] = telephoneWhatsapp;
    }
    if (vehicleType != null && vehicleType!.isNotEmpty) {
      payload['vehicle_type'] = vehicleType;
    }
    if (latitude != null) payload['latitude'] = latitude;
    if (longitude != null) payload['longitude'] = longitude;
    return payload;
  }
}
