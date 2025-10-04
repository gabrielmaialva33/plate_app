import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import '../models/license_plate.dart';
import 'plate_validator_service.dart';

class TextRecognitionService {
  final TextRecognizer _textRecognizer = TextRecognizer();

  /// Processa uma imagem e retorna placas detectadas
  Future<List<LicensePlate>> recognizePlatesFromImage(String imagePath) async {
    try {
      // Cria InputImage do caminho do arquivo
      final inputImage = InputImage.fromFilePath(imagePath);

      // Processa a imagem com ML Kit
      final recognizedText = await _textRecognizer.processImage(inputImage);

      // Extrai todo o texto reconhecido
      final fullText = _extractAllText(recognizedText);

      // Busca por placas no texto
      final plates = PlateValidatorService.extractPlatesFromText(fullText);

      return plates;
    } catch (e) {
      print('Erro ao reconhecer texto: $e');
      return [];
    }
  }

  /// Extrai todo o texto de RecognizedText
  String _extractAllText(RecognizedText recognizedText) {
    final buffer = StringBuffer();

    for (final block in recognizedText.blocks) {
      for (final line in block.lines) {
        buffer.write(line.text);
        buffer.write(' ');
      }
    }

    return buffer.toString();
  }

  /// Libera recursos
  void dispose() {
    _textRecognizer.close();
  }
}
