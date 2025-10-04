import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/license_plate.dart';
import '../services/text_recognition_service.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextRecognitionService _recognitionService = TextRecognitionService();

  List<LicensePlate> _detectedPlates = [];
  bool _isProcessing = false;
  String? _imagePath;

  @override
  void dispose() {
    _recognitionService.dispose();
    super.dispose();
  }

  Future<void> _requestPermissions() async {
    final status = await Permission.camera.request();
    if (!status.isGranted) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Permissão de câmera necessária para continuar'),
            duration: Duration(seconds: 3),
          ),
        );
      }
    }
  }

  Future<void> _takePicture() async {
    await _requestPermissions();

    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 85,
      );

      if (photo != null) {
        await _processImage(photo.path);
      }
    } catch (e) {
      _showError('Erro ao capturar imagem: $e');
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 85,
      );

      if (image != null) {
        await _processImage(image.path);
      }
    } catch (e) {
      _showError('Erro ao selecionar imagem: $e');
    }
  }

  Future<void> _processImage(String imagePath) async {
    setState(() {
      _isProcessing = true;
      _imagePath = imagePath;
      _detectedPlates = [];
    });

    try {
      final plates = await _recognitionService.recognizePlatesFromImage(imagePath);

      setState(() {
        _detectedPlates = plates;
        _isProcessing = false;
      });

      if (plates.isEmpty) {
        _showError('Nenhuma placa detectada na imagem');
      }
    } catch (e) {
      setState(() {
        _isProcessing = false;
      });
      _showError('Erro ao processar imagem: $e');
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  void _copyToClipboard(String text) {
    // Implementar cópia para clipboard
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Placa $text copiada!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leitor de Placas'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Logo ou ícone
            Icon(
              Icons.car_rental,
              size: 100,
              color: Colors.blue.shade700,
            ),
            const SizedBox(height: 20),

            // Título
            const Text(
              'Reconhecimento de Placas',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),

            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 40),
              child: Text(
                'Tire uma foto ou selecione uma imagem da galeria',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
            ),
            const SizedBox(height: 40),

            // Botões de ação
            if (!_isProcessing) ...[
              ElevatedButton.icon(
                onPressed: _takePicture,
                icon: const Icon(Icons.camera_alt),
                label: const Text('Tirar Foto'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
              const SizedBox(height: 15),
              OutlinedButton.icon(
                onPressed: _pickFromGallery,
                icon: const Icon(Icons.photo_library),
                label: const Text('Escolher da Galeria'),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 15,
                  ),
                  textStyle: const TextStyle(fontSize: 18),
                ),
              ),
            ] else
              const CircularProgressIndicator(),

            const SizedBox(height: 40),

            // Resultados
            if (_detectedPlates.isNotEmpty) ...[
              const Divider(),
              const SizedBox(height: 20),
              const Text(
                'Placas Detectadas:',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _detectedPlates.length,
                  itemBuilder: (context, index) {
                    final plate = _detectedPlates[index];
                    return Card(
                      elevation: 4,
                      margin: const EdgeInsets.only(bottom: 15),
                      child: ListTile(
                        leading: Icon(
                          Icons.local_shipping,
                          color: Colors.blue.shade700,
                          size: 40,
                        ),
                        title: Text(
                          plate.formatted,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        subtitle: Text(
                          plate.type == PlateType.mercosul
                              ? 'Mercosul'
                              : 'Padrão Antigo',
                          style: TextStyle(
                            color: Colors.grey.shade600,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.copy),
                          onPressed: () => _copyToClipboard(plate.text),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
