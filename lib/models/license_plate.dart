enum PlateType {
  old, // ABC1234 - Padrão antigo
  mercosul, // ABC1D23 - Padrão Mercosul
}

class LicensePlate {
  final String text;
  final PlateType type;
  final bool isValid;

  LicensePlate({
    required this.text,
    required this.type,
    required this.isValid,
  });

  String get formatted {
    if (!isValid || text.length != 7) return text;

    // Formata como ABC-1234 ou ABC-1D23
    return '${text.substring(0, 3)}-${text.substring(3)}';
  }

  @override
  String toString() => formatted;
}
