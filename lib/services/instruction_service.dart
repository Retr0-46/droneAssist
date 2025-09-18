import 'dart:async';
import '../models/instruction.dart';

class InstructionService {
  // Mock fetch that simulates the new server JSON shape
  static Future<Instruction> fetchByArticle(String article) async {
    await Future.delayed(const Duration(milliseconds: 500));

    // Mock of NEW JSON shape coming from server
    final Map<String, dynamic> serverJson = {
      "id": 1,
      "title": "Обновленный заголовок",
      "description": "Новое описание",
      "parts": [
        {
          "id": 1,
          "name": "Frame A",
          "description": null,
          "qr_code": "QR123",
          "barcode": "BAR123",
          "classifier_id": "cls-1",
          "photo_base64": null
        }
      ],
      "steps": [
        {
          "step_number": 1,
          "description": "Распакуйте все компоненты дрона из коробки",
          "hint": "Перед сборкой убедитесь, что у вас чистое рабочее место",
          "photo_base64": "https://picsum.photos/seed/step1/800/600"
        },
        {
          "step_number": 2,
          "description": "Проверьте комплектность всех деталей",
          "hint": "Сверьте с инструкцией по комплектации",
          "photo_base64": "https://picsum.photos/seed/step2/800/600"
        },
        {
          "step_number": 3,
          "description": "Новый шаг",
          "hint": "Этот шаг должен создаться",
          "photo_base64": null
        },
        {
          "step_number": 4,
          "description": "Новый шаг",
          "hint": "Этот шаг должен создаться",
          "photo_base64": null
        }
      ]
    };

    // Adapt new JSON -> existing Instruction model
    final List<String> details = (serverJson['parts'] as List<dynamic>)
        .map((p) => (p['name'] as String?)?.trim())
        .where((e) => e != null && e!.isNotEmpty)
        .cast<String>()
        .toList();

    final List<String> detailsImages = (serverJson['parts'] as List<dynamic>)
        .map((p) => (p['photo_base64'] as String?) ?? '')
        .map((url) => url.isEmpty ? '': url)
        .toList();

    final List<dynamic> stepsArr = serverJson['steps'] as List<dynamic>;

    final List<String> steps = stepsArr
        .map((s) => (s['description'] as String?)?.trim() ?? '')
        .toList();

    final List<String> hints = stepsArr
        .map((s) => (s['hint'] as String?)?.trim() ?? '')
        .toList();

    final List<String> images = stepsArr
        .map((s) => (s['photo_base64'] as String?) ?? '')
        .toList();

    return Instruction(
      id: serverJson['id'] as int? ?? 0,
      article: article,
      title: serverJson['title'] as String? ?? '',
      description: serverJson['description'] as String? ?? '',
      details: details,
      detailsImages: detailsImages,
      steps: steps,
      images: images,
      hints: hints,
      tips: const <String>[],
      category: 'Сборка дронов',
      difficulty: 2,
      estimatedTime: steps.length * 3, // простая оценка
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
} 