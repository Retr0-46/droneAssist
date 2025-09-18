import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_tensorflow_lite/flutter_tensorflow_lite.dart';
import 'dart:async';

class RecognizePage extends StatefulWidget {
  const RecognizePage({super.key});

  @override
  State<RecognizePage> createState() => _RecognizePageState();
}

class _RecognizePageState extends State<RecognizePage> with WidgetsBindingObserver {
  CameraImage? cameraImage;
  CameraController? cameraController;
  String output = '';
  bool _isProcessing = false;
  bool _isCameraInitialized = false;
  String? _errorMessage;
  List<CameraDescription>? cameras;
  Timer? _recognitionTimer;
  bool _modelLoaded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    loadModel();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _recognitionTimer?.cancel();
    cameraController?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    } else if (state == AppLifecycleState.paused) {
      cameraController?.stopImageStream();
    }
  }

  Future<void> _initializeCamera() async {
    try {
      setState(() {
        _errorMessage = null;
      });

      cameras = await availableCameras();
      if (cameras == null || cameras!.isEmpty) {
        throw Exception('Камеры не найдены');
      }

      cameraController = CameraController(
        cameras![0], 
        ResolutionPreset.high,
        enableAudio: false,
      );
      
      await cameraController!.initialize();
      
      if (!mounted) return;

      // Начинаем поток кадров и сохраняем последний кадр для периодического распознавания
      await cameraController!.startImageStream((imageStream) {
        cameraImage = imageStream;
      });

      setState(() {
        _isCameraInitialized = true;
      });

      // Запускаем распознавание с интервалом
      _startRecognitionTimer();
    } catch (e) {
      setState(() {
        _errorMessage = 'Ошибка инициализации камеры: $e';
        _isCameraInitialized = false;
      });
    }
  }

  void _startRecognitionTimer() {
    _recognitionTimer?.cancel();
    _recognitionTimer = Timer.periodic(const Duration(milliseconds: 800), (timer) {
      if (cameraImage != null && !_isProcessing && _modelLoaded) {
        runModel();
      }
    });
  }

  runModel() async {
    if (cameraImage != null && !_isProcessing && _modelLoaded) {
      setState(() {
        _isProcessing = true;
      });

      try {
        var predictions = await Tflite.runModelOnFrame(
          bytesList: cameraImage!.planes.map((plane) {
            return plane.bytes;
          }).toList(),
          imageHeight: cameraImage!.height,
          imageWidth: cameraImage!.width,
          imageMean: 127.5,
          imageStd: 127.5,
          rotation: 90,
          numResults: 3,
          threshold: 0.1,
          asynch: true,
        );

        if (predictions != null && predictions.isNotEmpty) {
          // Библиотека возвращает список map с ключом 'label'
          final label = predictions.first['label']?.toString() ?? 'Неизвестная деталь';
          setState(() {
            output = label;
          });
        }
      } catch (e) {
        // Игнорируем единичные ошибки инференса, чтобы не спамить UI
      } finally {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  loadModel() async {
    try {
      await Tflite.loadModel(
        model: "assets/model.tflite", 
        labels: "assets/labels.txt"
      );
      setState(() {
        _modelLoaded = true;
      });
    } catch (e) {
      setState(() {
        _modelLoaded = false;
      });
    }
  }

  void _retryCamera() {
    _initializeCamera();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraInitialized && cameraController != null)
            Positioned.fill(
              child: AspectRatio(
                aspectRatio: cameraController!.value.aspectRatio,
                child: CameraPreview(cameraController!),
              ),
            ),

          // Error widget if camera failed
          if (!_isCameraInitialized || _errorMessage != null)
            Positioned.fill(
              child: _buildCameraErrorWidget(),
            ),

          // Overlay с рамкой для распознавания
          if (_isCameraInitialized && cameraController != null)
            Center(
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: _isProcessing ? Colors.green : Colors.white,
                    width: 3,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: _isProcessing
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: Colors.green,
                          strokeWidth: 3,
                        ),
                      )
                    : null,
              ),
            ),

          // Топ заголовок (жестко оцентрирован)
          SafeArea(
            child: SizedBox(
              height: 72,
              child: Center(
                child: Text(
                  'РАСПОЗНАВАНИЕ ДЕТАЛИ',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),

          // Нижний блок с результатом и подсказками
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 72),
                const Spacer(),

                // Статус модели
                if (!_modelLoaded)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Text(
                        'Загрузка модели...',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),

                // Результат распознавания
                if (output.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.green.withOpacity(0.5)),
                      ),
                      child: Column(
                        children: [
                          const Text(
                            'РАСПОЗНАННАЯ ДЕТАЛЬ:',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              letterSpacing: 1,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            output,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),

                const SizedBox(height: 16),

                // Инструкции
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'Наведите камеру на деталь дрона',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Система автоматически распознает деталь',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 14,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),

          // Back button
          SafeArea(
            child: Align(
              alignment: Alignment.topLeft,
              child: IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCameraErrorWidget() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.camera_alt_outlined,
              color: Colors.white70,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage ?? 'Камера не инициализирована',
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _retryCamera,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Повторить инициализацию'),
            ),
          ],
        ),
      ),
    );
  }
} 
