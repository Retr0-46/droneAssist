import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/instruction.dart';
import '../services/api_service.dart';
import '../services/instruction_cache_service.dart';
import 'home_page.dart';
import 'recognize_page.dart';

class AssemblyPage extends StatefulWidget {
  final int instructionId;
  
  const AssemblyPage({super.key, required this.instructionId});

  @override
  State<AssemblyPage> createState() => _AssemblyPageState();
}

class _AssemblyPageState extends State<AssemblyPage> {
  late Instruction _instruction;
  bool _isLoading = true;
  bool _detailsConfirmed = false;
  int _currentStep = 0;
  final List<bool> _stepCompleted = [];
  bool _isFromCache = false;

  @override
  void initState() {
    super.initState();
    _loadInstruction();
  }

  Future<void> _loadInstruction() async {
    try {
      // Сначала проверяем кэш
      final cachedInstruction = await InstructionCacheService.getCachedInstruction(widget.instructionId);
      
      if (cachedInstruction != null) {
        // Используем кэшированную инструкцию
        _isFromCache = true;
        _createInstructionFromData(cachedInstruction);
        return;
      }
      
      // Если нет в кэше, загружаем через API
      final apiResponse = await ApiService.getDownloadableInstruction(widget.instructionId);
      
      // Кэшируем инструкцию для офлайн использования
      await InstructionCacheService.cacheInstruction(widget.instructionId, apiResponse);
      
      // Создаем Instruction из API ответа
      _isFromCache = false;
      _createInstructionFromData(apiResponse);
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось загрузить инструкцию: $e')),
      );
    }
  }
  
  Future<void> _refreshInstruction() async {
    setState(() {
      _isLoading = true;
    });
    
    try {
      // Очищаем кэш для этой инструкции
      await InstructionCacheService.clearCache();
      
      // Загружаем свежую версию с сервера
      final apiResponse = await ApiService.getDownloadableInstruction(widget.instructionId);
      
      // Кэшируем новую версию
      await InstructionCacheService.cacheInstruction(widget.instructionId, apiResponse);
      
      // Создаем Instruction из API ответа
      _createInstructionFromData(apiResponse);
      
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Не удалось обновить инструкцию: $e')),
      );
    }
  }
  
  void _createInstructionFromData(Map<String, dynamic> data) {
    print('Creating instruction from data: $data'); // Отладочная информация
    
    // Обрабатываем части
    final parts = data['parts'] as List<dynamic>? ?? [];
    final details = <String>[];
    final detailsImages = <String>[];
    
    for (final part in parts) {
      details.add(part['name'] ?? '');
      detailsImages.add(part['photo_base64'] ?? '');
    }
    
    // Обрабатываем шаги
    final stepsData = data['steps'] as List<dynamic>? ?? [];
    final steps = <String>[];
    final hints = <String>[];
    final stepImages = <String>[]; // Новая коллекция изображений шагов
    
    for (final step in stepsData) {
      steps.add(step['description'] ?? '');
      hints.add(step['hint'] ?? '');
      stepImages.add(step['photo_base64'] ?? '');
    }
    
    // Если шагов нет, создаем fallback шаги на основе частей
    if (steps.isEmpty && details.isNotEmpty) {
      for (int i = 0; i < details.length; i++) {
        steps.add('Установите ${details[i]}');
        hints.add('Следуйте инструкции по установке');
        stepImages.add('');
      }
    }
    
    // Если все еще нет шагов, создаем базовый шаг
    if (steps.isEmpty) {
      steps.add('Подготовьте рабочее место и инструменты');
      hints.add('Убедитесь, что у вас есть все необходимые компоненты');
      stepImages.add('');
    }
    
    // Создаем Instruction из данных
    _instruction = Instruction(
      id: data['id'] ?? 0,
      article: data['barcode'] ?? '',
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      details: details,
      detailsImages: detailsImages,
      steps: steps,
      images: stepImages, // Используем изображения шагов из API
      hints: hints,
      tips: [],
      category: 'assembly',
      difficulty: 2,
      estimatedTime: 60,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    
    print('Created instruction: ${_instruction.steps.length} steps, ${_instruction.details.length} details'); // Отладочная информация
    
    _stepCompleted
      ..clear()
      ..addAll(List<bool>.filled(_instruction.steps.length, false));
    setState(() {
      _isLoading = false;
    });
  }

  void _confirmDetails() {
    setState(() {
      _detailsConfirmed = true;
    });
  }

  void _completeStep(int stepIndex) {
    setState(() {
      _stepCompleted[stepIndex] = true;
    });
  }

  void _nextStep() {
    if (_currentStep < _instruction.steps.length - 1) {
      setState(() {
        _currentStep++;
      });
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() {
        _currentStep--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: Colors.blue,
        body: const Center(
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 3,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.blue,
      body: SafeArea(
        child: Column(
          children: [
            // Заголовок
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white),
                  ),
                  Expanded(
                    child: Text(
                      _instruction.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  IconButton(
                    onPressed: _refreshInstruction,
                    icon: const Icon(Icons.refresh, color: Colors.white),
                    tooltip: 'Обновить инструкцию',
                  ),
                ],
              ),
            ),

            // Основной контент
            Expanded(
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(30),
                    topRight: Radius.circular(30),
                  ),
                ),
                child: _detailsConfirmed ? _buildAssemblySteps() : _buildDetailsConfirmation(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailsConfirmation() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Описание
          Text(
            _instruction.description,
            style: const TextStyle(
              fontSize: 18,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Информация о сборке
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.blue.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Icon(Icons.timer, color: Colors.blue[700], size: 24),
                    const SizedBox(width: 12),
                    Text(
                      'Время сборки: ${_instruction.estimatedTime} мин',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.blue[700],
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      _isFromCache ? Icons.cloud_download : Icons.cloud_sync,
                      color: _isFromCache ? Colors.orange[700] : Colors.green[700],
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Text(
                      _isFromCache ? 'Загружено из кэша' : 'Загружено с сервера',
                      style: TextStyle(
                        fontSize: 14,
                        color: _isFromCache ? Colors.orange[700] : Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          // Заголовок деталей
          const Text(
            'Необходимые детали:',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Список деталей
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 1.2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
            ),
            itemCount: _instruction.details.length,
            itemBuilder: (context, index) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey[300]!),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        color: Colors.white,
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.network(
                          _instruction.detailsImages[index],
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              Icons.image,
                              color: Colors.grey[400],
                              size: 30,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        _instruction.details[index],
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          
          const SizedBox(height: 32),
          
          // Кнопка "Не могу определить деталь"
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => RecognizePage(),
                  ),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.orange[600],
                side: BorderSide(color: Colors.grey[400]!),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Не могу определить деталь',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
              ),
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Кнопка подтверждения
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: _confirmDetails,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              child: const Text(
                'Все детали готовы, начать сборку',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAssemblySteps() {
    // Проверяем, что у нас есть шаги
    if (_instruction.steps.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 64,
              ),
              SizedBox(height: 16),
              Text(
                'Нет доступных шагов сборки',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 8),
              Text(
                'Попробуйте обновить инструкцию',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }
    
    return Column(
      children: [
        // Прогресс бар
        Container(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Шаг ${_currentStep + 1} из ${_instruction.steps.length}',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black54,
                    ),
                  ),
                  Text(
                    '${((_currentStep + 1) / _instruction.steps.length * 100).round()}%',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: (_currentStep + 1) / _instruction.steps.length,
                backgroundColor: Colors.grey[300],
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.blue),
                minHeight: 8,
              ),
            ],
          ),
        ),

        // Текущий шаг
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // Изображение шага
                Container(
                  width: double.infinity,
                  height: 250,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.grey[100],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: _instruction.images.isNotEmpty && _currentStep < _instruction.images.length
                        ? Image.network(
                            _instruction.images[_currentStep],
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) {
                              return Container(
                                color: Colors.grey[300],
                                child: Icon(
                                  Icons.image,
                                  color: Colors.grey[400],
                                  size: 60,
                                ),
                              );
                            },
                          )
                        : Container(
                            color: Colors.grey[300],
                            child: Icon(
                              Icons.image,
                              color: Colors.grey[400],
                              size: 60,
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Описание шага
                Text(
                  _instruction.steps[_currentStep],
                  style: const TextStyle(
                    fontSize: 18,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 24),
                
                // Подсказки
                if (_instruction.hints.isNotEmpty && _currentStep < _instruction.hints.length && _instruction.hints[_currentStep].isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.amber.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.amber.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.lightbulb, color: Colors.amber[700], size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _instruction.hints[_currentStep],
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.amber[700],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                
                const SizedBox(height: 32),
                
                // Кнопки навигации
                Row(
                  children: [
                    if (_currentStep > 0)
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _previousStep,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.grey[300],
                            foregroundColor: Colors.black87,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Text('Назад'),
                        ),
                      ),
                    if (_currentStep > 0) const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          if (!_stepCompleted[_currentStep]) {
                            _completeStep(_currentStep);
                          } else {
                            if (_currentStep < _instruction.steps.length - 1) {
                              _nextStep();
                            } else {
                              Navigator.pushNamedAndRemoveUntil(context, '/home', (route) => false);
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _stepCompleted[_currentStep] ? Colors.green : Colors.blue,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: Text(
                          _stepCompleted[_currentStep] 
                            ? (_currentStep < _instruction.steps.length - 1 ? 'Следующий шаг' : 'Завершить сборку')
                            : 'Шаг выполнен',
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ],
    );
  }
} 