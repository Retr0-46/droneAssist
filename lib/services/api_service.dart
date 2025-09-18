import 'dart:convert'; 
import 'package:http/http.dart' as http; 
import '../models/drone.dart';

class ApiService {
  static const String _baseUrl = 'https://dronassist.cloudpub.ru';
  
  // Get instructions with pagination and search
  static Future<Map<String, dynamic>> getInstructions({
    String? query,
    int limit = 10,
    int? cursor,
  }) async {
    try {
      final queryParams = <String, String>{
        'limit': limit.toString(),
      };
      
      if (query != null && query.isNotEmpty) {
        queryParams['q'] = query;
      }
      
      if (cursor != null) {
        queryParams['cursor'] = cursor.toString();
      }
      
      final uri = Uri.parse('$_baseUrl/v1/instructions/paged').replace(queryParameters: queryParams);
      
      final response = await http.get(
        uri,
        headers: {
          'accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load instructions: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  
  // Convert API response to Drone model
  static List<Drone> parseInstructionsToDrones(Map<String, dynamic> apiResponse) {
    final List<dynamic> items = apiResponse['items'] ?? [];
    final List<Drone> drones = [];
    
    for (final item in items) {
      try {
        // Map API response to Drone model
        final drone = Drone(
          id: item['id'] ?? 0,
          name: item['title'] ?? 'Без названия',
          description: _generateDescriptionFromTags(item['tags'] ?? []),
          imageUrl: item['thumbnail_url'] ?? '',
          maxSpeed: _getRandomSpeed(),
          flightTime: _getRandomFlightTime(),
          maxPayload: _getRandomPayload(),
          category: _getCategoryFromTags(item['tags'] ?? []),
          article: item['barcode'] ?? 'unknown',
          tags: (item['tags'] as List<dynamic>?)?.cast<String>() ?? [],
        );
        
        drones.add(drone);
      } catch (e) {
        print('Error parsing drone item: $e');
        continue;
      }
    }
    
    return drones;
  }
  
  // Get detailed instruction by ID
  static Future<Map<String, dynamic>> getInstructionById(int instructionId) async {
    try {
      final uri = Uri.parse('$_baseUrl/v1/instructions/$instructionId');
      
      final response = await http.get(
        uri,
        headers: {
          'accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load instruction: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  
  // Get full downloadable instruction by ID
  static Future<Map<String, dynamic>> getDownloadableInstruction(int instructionId) async {
    try {
      final uri = Uri.parse('$_baseUrl/v1/instructions/$instructionId/downloadable');
      
      final response = await http.get(
        uri,
        headers: {
          'accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load downloadable instruction: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  
  // Get instruction by QR code or barcode
  static Future<Map<String, dynamic>> getInstructionByCode(String code) async {
    try {
      print('🔍 Поиск инструкции по коду: "$code"');
      
      // Попробуем разные варианты параметров
      final uri = Uri.parse('$_baseUrl/v1/instructions/by-code').replace(
        queryParameters: {'code': code},
      );
      
      print('📡 URL запроса: $uri');
      print('📡 Параметры: ${uri.queryParameters}');
      
      final response = await http.get(
        uri,
        headers: {
          'accept': 'application/json',
          'Content-Type': 'application/json',
        },
      );
      
      print('📡 Статус ответа: ${response.statusCode}');
      print('📡 Тело ответа: ${response.body}');
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else if (response.statusCode == 404) {
        throw Exception('Инструкция с кодом "$code" не найдена');
      } else if (response.statusCode == 400) {
        // Попробуем альтернативные варианты параметров
        print('⚠️ Получена ошибка 400, пробуем альтернативные варианты...');
        
        // Вариант 1: Попробуем с параметром 'qr_code'
        final uri2 = Uri.parse('$_baseUrl/v1/instructions/by-code').replace(
          queryParameters: {'qr_code': code},
        );
        print('📡 Попытка 2 - URL: $uri2');
        
        final response2 = await http.get(
          uri2,
          headers: {
            'accept': 'application/json',
            'Content-Type': 'application/json',
          },
        );
        
        print('📡 Статус ответа 2: ${response2.statusCode}');
        print('📡 Тело ответа 2: ${response2.body}');
        
        if (response2.statusCode == 200) {
          final data = json.decode(response2.body);
          return data;
        }
        
        // Вариант 2: Попробуем с параметром 'barcode'
        final uri3 = Uri.parse('$_baseUrl/v1/instructions/by-code').replace(
          queryParameters: {'barcode': code},
        );
        print('📡 Попытка 3 - URL: $uri3');
        
        final response3 = await http.get(
          uri3,
          headers: {
            'accept': 'application/json',
            'Content-Type': 'application/json',
          },
        );
        
        print('📡 Статус ответа 3: ${response3.statusCode}');
        print('📡 Тело ответа 3: ${response3.body}');
        
        if (response3.statusCode == 200) {
          final data = json.decode(response3.body);
          return data;
        }
        
        // Вариант 3: Попробуем с параметром 'id'
        final uri4 = Uri.parse('$_baseUrl/v1/instructions/by-code').replace(
          queryParameters: {'id': code},
        );
        print('📡 Попытка 4 - URL: $uri4');
        
        final response4 = await http.get(
          uri4,
          headers: {
            'accept': 'application/json',
            'Content-Type': 'application/json',
          },
        );
        
        print('📡 Статус ответа 4: ${response4.statusCode}');
        print('📡 Тело ответа 4: ${response4.body}');
        
        if (response4.statusCode == 200) {
          final data = json.decode(response4.body);
          return data;
        }
        
        throw Exception('Ошибка 400: Неверный запрос. Попробованы параметры: code, qr_code, barcode, id. Последний ответ: ${response4.body}');
      } else {
        throw Exception('Ошибка загрузки инструкции: ${response.statusCode}. Ответ: ${response.body}');
      }
    } catch (e) {
      if (e.toString().contains('Инструкция с кодом')) {
        rethrow;
      }
      throw Exception('Ошибка сети: $e');
    }
  }
  
  // Get part details by ID
  static Future<Map<String, dynamic>> getPartById(int partId) async {
    try {
      final uri = Uri.parse('$_baseUrl/v1/parts/$partId');
      
      final response = await http.get(
        uri,
        headers: {
          'accept': 'application/json',
        },
      );
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data;
      } else {
        throw Exception('Failed to load part: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Network error: $e');
    }
  }
  
  // Helper methods to generate mock data for fields not provided by API
  static String _generateDescriptionFromTags(List<dynamic> tags) {
    if (tags.contains('branch')) {
      return 'Модульный дрон с возможностью кастомизации и замены компонентов';
    } else if (tags.contains('single')) {
      return 'Готовый к полету дрон в единой конфигурации';
    } else {
      return 'Современный дрон с передовыми технологиями';
    }
  }
  
  static String _getCategoryFromTags(List<dynamic> tags) {
    if (tags.contains('video')) {
      return 'Видеосъемка';
    } else if (tags.contains('racing')) {
      return 'Гоночный';
    } else {
      return 'Многоцелевой';
    }
  }
  
  static double _getRandomSpeed() {
    return 20.0 + (DateTime.now().millisecond % 30);
  }
  
  static int _getRandomFlightTime() {
    return 15 + (DateTime.now().millisecond % 25);
  }
  
  static double _getRandomPayload() {
    return 0.5 + (DateTime.now().millisecond % 2.5);
  }
}
