/// Métiers autorisés par l'API (alignés sur professionTypes.js et GarageAuthController).
class ProfessionType {
  const ProfessionType({required this.value, required this.label});
  final String value;
  final String label;
}

const List<ProfessionType> professionTypes = [
  ProfessionType(value: 'mecanician_automobile', label: 'Mécanicien automobile'),
  ProfessionType(value: 'electricien_automobile', label: 'Électricien automobile'),
  ProfessionType(value: 'peintre_automobile', label: 'Peintre automobile'),
  ProfessionType(value: 'remorqueur', label: 'Remorqueur'),
  ProfessionType(value: 'soudure_automobiles', label: 'Soudure automobiles'),
  ProfessionType(value: 'vulcanisateur', label: 'Vulcanisateur'),
  ProfessionType(value: 'mecanician_moto', label: 'Mécanicien moto'),
  ProfessionType(value: 'electricien_moto', label: 'Électricien moto'),
  ProfessionType(value: 'peintre_moto', label: 'Peintre moto'),
  ProfessionType(value: 'tourneur', label: 'Tourneur'),
  ProfessionType(value: 'pieces_occasion_automobile', label: "Pièces d'occasion automobile"),
  ProfessionType(value: 'pieces_occasion_moto', label: "Pièces d'occasion moto"),
];

/// Types automobile : afficher le champ type véhicule (poids léger / poids lourd).
const automobileTypes = [
  'mecanician_automobile',
  'electricien_automobile',
  'peintre_automobile',
  'remorqueur',
  'soudure_automobiles',
  'vulcanisateur',
  'pieces_occasion_automobile',
];

bool isAutomobileType(String? type) {
  return type != null && automobileTypes.contains(type);
}

/// Types de véhicule pour les métiers automobile.
class VehicleType {
  const VehicleType({required this.value, required this.label});
  final String value;
  final String label;
}

const List<VehicleType> vehicleTypes = [
  VehicleType(value: 'poids_leger', label: 'Poids léger'),
  VehicleType(value: 'poids_lourd', label: 'Poids lourd'),
  VehicleType(value: 'les_deux', label: 'Les deux'),
];
