import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:io';
import 'dart:async';
import '../services/api_service.dart';
import '../models/drone.dart';
import 'assembly_page.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> with WidgetsBindingObserver {
  MobileScannerController? _controller;
  final TextEditingController _manualController = TextEditingController();
  bool _isProcessing = false;
  bool _isCameraInitialized = false;
  bool _isStarted = false;
  String? _lastCode;
  String? _errorMessage;
  StreamSubscription<Object?>? _subscription; // Добавляем подписку на события

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Добавляем небольшую задержку для стабильности
    Future.delayed(const Duration(milliseconds: 100), () {
      _initializeCamera();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _subscription?.cancel(); // Отменяем подписку
    if (_isStarted && _controller != null) {
      _controller!.stop();
      _isStarted = false;
    }
    if (_controller != null) {
      _controller!.dispose();
      _controller = null;
    }
    _manualController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    print('📱 Изменение состояния приложения: $state');
    if (state == AppLifecycleState.resumed) {
      // Проверяем, нужно ли запускать камеру
      if (_controller != null && _controller!.value.isInitialized) {
        if (!_isStarted) {
          print('📷 Камера инициализирована, но не запущена, запускаем...');
          _startCamera();
        } else {
          print('📷 Камера уже запущена, ничего не делаем');
        }
      } else {
        print('📷 Камера не инициализирована, инициализируем...');
        _initializeCamera();
      }
    } else if (state == AppLifecycleState.paused) {
      if (_isStarted) {
        print('📷 Останавливаем камеру на паузе');
        _controller?.stop();
        _isStarted = false;
      }
    }
  }

  Future<void> _initializeCamera() async {
    try {
      print('📷 Инициализация камеры...');
      
      // Проверяем, не инициализирована ли уже камера
      if (_controller != null && _controller!.value.isInitialized) {
        print('📷 Камера уже инициализирована, пропускаем...');
        return;
      }
      
      setState(() {
        _errorMessage = null;
      });

      // Отменяем предыдущую подписку если есть
      await _subscription?.cancel();
      _subscription = null;

      // Если контроллер уже существует, освобождаем его
      if (_controller != null) {
        if (_isStarted) {
          await _controller!.stop();
          _isStarted = false;
        }
        await _controller!.dispose();
        _controller = null;
      }

      _controller = MobileScannerController(
        autoStart: true, // Изменяем на true
        detectionSpeed: DetectionSpeed.noDuplicates,
        facing: CameraFacing.back,
        torchEnabled: false,
        formats: [BarcodeFormat.qrCode, BarcodeFormat.code128, BarcodeFormat.code39],
      );

      // Убираем ручной вызов start() - контроллер запустится автоматически
      _isStarted = true;
      
      setState(() {
        _isCameraInitialized = true;
      });
      print('✅ Камера инициализирована успешно');
    } catch (e) {
      print('❌ Ошибка инициализации камеры: $e');
      setState(() {
        _errorMessage = 'Ошибка инициализации камеры: $e';
        _isCameraInitialized = false;
      });
    }
  }

  Future<void> _startCamera() async {
    try {
      if (_controller != null && !_isStarted) {
        await _controller!.start();
        _isStarted = true;
        print('✅ Камера запущена');
      }
    } catch (e) {
      print('❌ Ошибка запуска камеры: $e');
      if (e.toString().contains('already started')) {
        _isStarted = true;
      } else {
        setState(() {
          _errorMessage = 'Ошибка запуска камеры: $e';
          _isCameraInitialized = false;
        });
      }
    }
  }

  void _goToAssembly(String instructionId) {
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssemblyPage(instructionId: int.parse(instructionId)),
      ),
    );
  }

  Future<void> openDroneByArticle(String article) async {
    try {
      print('🔍 Поиск инструкции для артикула: $article');
      
      // Показываем индикатор загрузки
      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return const AlertDialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            content: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Поиск инструкции...',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );

      // Используем новый API метод для поиска по коду
      final instructionData = await ApiService.getInstructionByCode(article);
      print('✅ Инструкция найдена: ${instructionData['title']}');
      
      // Закрываем индикатор загрузки
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Создаем объект Drone из полученных данных
      final drone = Drone(
        id: instructionData['id'] ?? 0,
        name: instructionData['title'] ?? 'Без названия',
        description: instructionData['description'] ?? 'Описание недоступно',
        imageUrl: instructionData['thumbnail_url'] ?? '',
        maxSpeed: _getRandomSpeed(),
        flightTime: _getRandomFlightTime(),
        maxPayload: _getRandomPayload(),
        category: _getCategoryFromTags(instructionData['tags'] ?? []),
        article: instructionData['barcode'] ?? article,
        tags: (instructionData['tags'] as List<dynamic>?)?.cast<String>() ?? [],
      );

      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: Text(
            drone.name,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                drone.description,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 8),
              Text(
                'Артикул: ${drone.article}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                'Отмена',
                style: TextStyle(color: Colors.grey),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _goToAssembly(drone.id.toString());
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Начать сборку'),
            ),
          ],
        ),
      );
    } catch (e) {
      print('❌ Ошибка поиска инструкции: $e');
      
      // Закрываем индикатор загрузки
      if (mounted) {
        Navigator.of(context).pop();
      }
      
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Ошибка: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  // Изменяем сигнатуру метода - теперь он принимает BarcodeCapture напрямую
  void _onDetect(BarcodeCapture capture) {
    try {
      print('🔍 _onDetect вызван!');
      if (_isProcessing) return;
      final barcodes = capture.barcodes;
      if (barcodes.isEmpty) return;

      final String? value = barcodes.first.rawValue;
      if (value == null || value.isEmpty) return;

      print('📱 Найден код: "$value"');
      print('📱 Тип кода: ${barcodes.first.format}');
      print('📱 Длина кода: ${value.length}');
      print('📱 Код содержит только цифры: ${RegExp(r'^\d+$').hasMatch(value)}');
      print('📱 Код содержит только буквы: ${RegExp(r'^[a-zA-Z]+$').hasMatch(value)}');
      print('📱 Код содержит буквы и цифры: ${RegExp(r'^[a-zA-Z0-9]+$').hasMatch(value)}');

      if (_lastCode == value) return;
      _lastCode = value;

      _isProcessing = true;
      // Убираем остановку камеры - пусть продолжает работать

      if (!mounted) return;
      
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          backgroundColor: Colors.grey[900],
          title: const Text(
            'QR код найден!',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Артикул: $value',
                style: const TextStyle(color: Colors.white70, fontSize: 16),
              ),
              const SizedBox(height: 8),
              Text(
                'Тип: ${barcodes.first.format}',
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 16),
              const Text(
                'Что хотите сделать?',
                style: TextStyle(color: Colors.white, fontSize: 14),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                _isProcessing = false;
                // Убираем перезапуск камеры
              },
              child: const Text(
                'Продолжить сканирование',
                style: TextStyle(color: Colors.blue),
              ),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await openDroneByArticle(value);
                _isProcessing = false;
                // Убираем перезапуск камеры
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
              ),
              child: const Text('Открыть карточку'),
            ),
          ],
        ),
      );
    } catch (e) {
      print('❌ Ошибка в _onDetect: $e');
      _isProcessing = false;
    }
  }

  Future<void> _restartCamera() async {
    // Упрощаем - просто сбрасываем флаг обработки
    _isProcessing = false;
  }

  void _retryCamera() {
    print(' Повторная попытка инициализации камеры...');
    _isStarted = false;
    _initializeCamera();
  }

  // Helper methods to generate mock data for fields not provided by API
  String _generateDescriptionFromTags(List<dynamic> tags) {
    if (tags.contains('branch')) {
      return 'Модульный дрон с возможностью кастомизации и замены компонентов';
    } else if (tags.contains('single')) {
      return 'Готовый к полету дрон в единой конфигурации';
    } else {
      return 'Современный дрон с передовыми технологиями';
    }
  }
  
  String _getCategoryFromTags(List<dynamic> tags) {
    if (tags.contains('video')) {
      return 'Видеосъемка';
    } else if (tags.contains('racing')) {
      return 'Гоночный';
    } else {
      return 'Многоцелевой';
    }
  }
  
  double _getRandomSpeed() {
    return 20.0 + (DateTime.now().millisecond % 30);
  }
  
  int _getRandomFlightTime() {
    return 15 + (DateTime.now().millisecond % 25);
  }
  
  double _getRandomPayload() {
    return 0.5 + (DateTime.now().millisecond % 2.5);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Camera preview
          if (_isCameraInitialized && _controller != null)
          Positioned.fill(
            child: MobileScanner(
              controller: _controller!,
              onDetect: _onDetect, // Возвращаем onDetect
              overlayBuilder: (context, constraints) {
                return _ScannerOverlay();
              },
              errorBuilder: (context, error) {
                return _buildErrorWidget(error);
              },
            ),
          ),

          // Error widget if camera failed
          if (!_isCameraInitialized || _errorMessage != null)
            Positioned.fill(
              child: _buildCameraErrorWidget(),
            ),

          // Top title
          SafeArea(
            child: Column(
              children: [
                const SizedBox(height: 24),
                const Text(
                  'ОТСКАНИРУЙТЕ QR КОД',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
                const Spacer(),

                // Manual input
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),
                      const Text(
                        'ИЛИ ВВЕДИТЕ АРТИКУЛ ВРУЧНУЮ',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.white.withOpacity(0.3)),
                        ),
                        child: TextField(
                          controller: _manualController,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                          decoration: const InputDecoration(
                            hintText: 'A A 9 9 9 9',
                            hintStyle: TextStyle(
                              color: Colors.white70,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                            border: InputBorder.none,
                          ),
                          textAlign: TextAlign.center,
                          onSubmitted: (v) async {
                            if (v.trim().isNotEmpty) {
                              await openDroneByArticle(v.trim());
                            }
                          },
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (_isCameraInitialized && _controller != null)
                      IconButton(
                        onPressed: () {
                            _controller!.toggleTorch();
                        },
                        icon: const Icon(
                          Icons.flash_on,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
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

  Widget _buildErrorWidget(MobileScannerException error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: Colors.red,
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              'Ошибка камеры: ${error.errorCode.name}',
              style: const TextStyle(color: Colors.white, fontSize: 18),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              error.errorDetails?.message ?? 'Неизвестная ошибка',
              style: const TextStyle(color: Colors.white70, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _retryCamera,
              child: const Text('Повторить'),
            ),
          ],
        ),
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

class _ScannerOverlay extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth * 0.75;
        final double height = width;
        final double left = (constraints.maxWidth - width) / 2;
        final double top = (constraints.maxHeight - height) / 2.5;

        return Stack(
          children: [
            // Dimmed background
            Positioned.fill(
              child: Container(color: Colors.black.withOpacity(0.35)),
            ),
            // Transparent cutout with border
            Positioned(
              left: left,
              top: top,
              width: width,
              height: height,
              child: CustomPaint(
                painter: _CutoutPainter(),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CutoutPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(20));

    final borderPaint = Paint()
      ..color = Colors.white.withOpacity(0.9)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3;

    canvas.drawRRect(rrect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}