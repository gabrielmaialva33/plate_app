import '../models/license_plate.dart';

class PlateValidatorService {
  // Regex para placa padrão antigo: ABC1234 (3 letras + 4 números)
  static final _oldPlateRegex = RegExp(r'^[A-Z]{3}[0-9]{4}$');

  // Regex para placa Mercosul: ABC1D23 (3 letras + 1 número + 1 letra + 2 números)
  static final _mercosulPlateRegex = RegExp(r'^[A-Z]{3}[0-9][A-Z][0-9]{2}$');

  // Regex para encontrar padrões de placa em texto (com ou sem hífen)
  static final _platePatternRegex = RegExp(r'[A-Z]{3}-?[0-9]{1}[A-Z0-9]{1}[0-9]{2}');

  /// Extrai placas de um texto reconhecido por OCR
  static List<LicensePlate> extractPlatesFromText(String text) {
    final plates = <LicensePlate>[];

    // Remove espaços e converte para uppercase
    final cleanText = text.replaceAll(' ', '').toUpperCase();

    // Encontra todos os padrões que parecem placas
    final matches = _platePatternRegex.allMatches(cleanText);

    for (final match in matches) {
      final plateText = match.group(0)!.replaceAll('-', '');

      // Valida se é uma placa válida
      final plate = validatePlate(plateText);
      if (plate.isValid) {
        plates.add(plate);
      }
    }

    return plates;
  }

  /// Valida e classifica uma placa
  static LicensePlate validatePlate(String plateText) {
    // Remove hífen e espaços, converte para uppercase
    final clean = plateText.replaceAll(RegExp(r'[-\s]'), '').toUpperCase();

    // Verifica se tem 7 caracteres
    if (clean.length != 7) {
      return LicensePlate(
        text: plateText,
        type: PlateType.old,
        isValid: false,
      );
    }

    // Verifica se é Mercosul
    if (_mercosulPlateRegex.hasMatch(clean)) {
      return LicensePlate(
        text: clean,
        type: PlateType.mercosul,
        isValid: true,
      );
    }

    // Verifica se é padrão antigo
    if (_oldPlateRegex.hasMatch(clean)) {
      return LicensePlate(
        text: clean,
        type: PlateType.old,
        isValid: true,
      );
    }

    // Não é uma placa válida
    return LicensePlate(
      text: plateText,
      type: PlateType.old,
      isValid: false,
    );
  }

  /// Corrige erros comuns de OCR em placas
  static String correctOcrErrors(String text) {
    // Substitui caracteres que o OCR pode confundir
    return text
        .replaceAll('O', '0') // O -> 0
        .replaceAll('I', '1') // I -> 1
        .replaceAll('S', '5') // S -> 5
        .replaceAll('Z', '2') // Z -> 2
        .replaceAll('B', '8'); // B -> 8
  }
}
