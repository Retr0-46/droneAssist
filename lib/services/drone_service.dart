import 'dart:async';
import 'dart:convert';
import '../models/drone.dart';

class DroneService {
  // Mock данные о дронах
  static const List<Map<String, dynamic>> _mockDrones = [
    {
      "id": 1,
      "name": "DJI Mavic 3",
      "description": "Профессиональный дрон с камерой Hasselblad",
      "imageUrl": "https://yandex-images.clstorage.net/5S0cRb188/370e97j7j/evu0Ida3VUWFQGC1SSIy2LPlsV-J8J-KNYxSdVAUtZ_UgbNtNV6-qhB1T7OfokmZjHt44A15eLHC79MiZFd77k_mrUW-whkI5F05oGFKAtDvlJga7eXOim2tAiEgDZ3utPmjhYVeejrQkc8zDzrVLf1CBb18SRmsw0YSAmjK1r_Oa9XMW5eZ9Sl4jPncQsYAluldz2EA39fVhOqYyCRt5rRp7w3BCu56BLlv_2uuxVGx0nXJAIwdREMaX-o04vZzIpe1fCercUGV1GhRWEbWeBoVkWuRgMcvIWx2uLCEhe4obSvF2Qri9oDZe8ODhimtNUKllYh8McxfCrcquAImd577HWDDyzUBKYzwySCebhhyZREfLXRrY11cEsxokH1CUNWnaVXqUho4rROrz35h9aGm1R1sMElUj1rTzixOEtMaLynspwdBqYX02GUckj5cmlkR8wlkp4_ZIGKcUIw5gmh9991p4joCiMW3wz-O3QX5UmnpoBQlNPMCR1JwshLXkgd1eIO_Gf0NAEDtMKaa0M4BtRtZuGOrnbDelFxEYfrEUfNFRbJKhojxa_czThGFne6R6TBkiSTzHiOSPOKmZx6P5ShnX4kFqXj0WbQ2ihxOnbVreYg_C2n8GmwsGA3GCEkrQTkKwvKcra8n_wrJPQGeFcksmKWEr_bbLqgWFvvyKylcq1s11UV02FmsIh5Q4g2ZM9U4u3uZJPKsqJytLsDN902Z6q4CQD2no39mkVVVWpkdfKS16EPSUxYILvb_rmMpZD9bjbEdMGzhEJayqNK1-Ud1MK87LWDW6LCYveJYoX9FafqiruBVy1__9n3V3XrdGYAkxVBDCte6cL6Sk3Y_tfTDI-2xlbxwXTAijoiaaYXPBUxvQ5GwQuB4IDXu7E2XIcFm2q708aNzt5JJLaV2VRGkjMloM-7PImhW9hdC4yHMc7_BSWE0wGmkcj5ccoX5x9UsW9tRVJIEKMBs",
      "maxSpeed": 72.0,
      "flightTime": 46,
      "maxPayload": 2.0,
      "category": "Профессиональный",
      "article": "drone01",
      "tags": ["professional", "video", "4k"]
    },
    {
      "id": 2,
      "name": "Parrot Anafi",
      "description": "Компактный дрон для путешествий Компактный дрон для путешествий Компактный дрон для путешествий Компактный дрон для путешествий",
      "imageUrl": "https://via.placeholder.com/400x300/50C878/FFFFFF?text=Parrot+Anafi",
      "maxSpeed": 55.0,
      "flightTime": 25,
      "maxPayload": 0.5,
      "category": "Любительский",
      "article": "drone02",
      "tags": ["amateur", "compact", "travel"]
    },
    {
      "id": 3,
      "name": "Autel EVO II",
      "description": "Дрон с 8K камерой и длительным полетом",
      "imageUrl": "https://via.placeholder.com/400x300/FF6B35/FFFFFF?text=Autel+EVO+II",
      "maxSpeed": 65.0,
      "flightTime": 40,
      "maxPayload": 1.2,
      "category": "Профессиональный",
      "article": "drone03",
      "tags": ["professional", "8k", "long-range"]
    },
    {
      "id": 4,
      "name": "Skydio 2",
      "description": "Автономный дрон с AI-слежением",
      "imageUrl": "https://via.placeholder.com/400x300/9B59B6/FFFFFF?text=Skydio+2",
      "maxSpeed": 58.0,
      "flightTime": 23,
      "maxPayload": 0.8,
      "category": "Автономный",
      "article": "drone04",
      "tags": ["autonomous", "ai", "tracking"]
    },
    {
      "id": 5,
      "name": "DJI Mini 3 Pro",
      "description": "Легкий дрон с 4K камерой",
      "imageUrl": "https://via.placeholder.com/400x300/3498DB/FFFFFF?text=DJI+Mini+3+Pro",
      "maxSpeed": 57.0,
      "flightTime": 34,
      "maxPayload": 0.3,
      "category": "Любительский",
      "article": "drone05",
      "tags": ["amateur", "lightweight", "4k"]
    },
    {
      "id": 6,
      "name": "Yuneec Typhoon H",
      "description": "Гексакоптер с 4K камерой",
      "imageUrl": "https://via.placeholder.com/400x300/E74C3C/FFFFFF?text=Yuneec+Typhoon+H",
      "maxSpeed": 70.0,
      "flightTime": 25,
      "maxPayload": 1.5,
      "category": "Профессиональный",
      "article": "drone06",
      "tags": ["professional", "hexacopter", "4k"]
    }
  ];

  // Имитация задержки сети
  static const Duration _networkDelay = Duration(milliseconds: 800);

  // Получить список всех дронов
  static Future<List<Drone>> getDrones() async {
    // Имитируем задержку сети
    await Future.delayed(_networkDelay);
    
    // Имитируем случайную ошибку сети (5% вероятность)
    if (DateTime.now().millisecondsSinceEpoch % 100 < 5) {
      throw Exception('Ошибка сети: не удалось загрузить данные о дронах');
    }

    // Конвертируем JSON в объекты Drone
    return _mockDrones
        .map((json) => Drone.fromJson(json))
        .toList();
  }

  // Получить дрон по ID
  static Future<Drone?> getDroneById(int id) async {
    await Future.delayed(_networkDelay);
    
    if (id < 0 || id >= _mockDrones.length) {
      return null;
    }
    
    return Drone.fromJson(_mockDrones[id]);
  }

  // Поиск дронов по названию
  static Future<List<Drone>> searchDrones(String query) async {
    await Future.delayed(_networkDelay);
    
    if (query.isEmpty) {
      return getDrones();
    }
    
    final lowercaseQuery = query.toLowerCase();
    final filteredDrones = _mockDrones
        .where((drone) => 
            drone['name'].toLowerCase().contains(lowercaseQuery) ||
            drone['description'].toLowerCase().contains(lowercaseQuery) ||
            drone['category'].toLowerCase().contains(lowercaseQuery))
        .map((json) => Drone.fromJson(json))
        .toList();
    
    return filteredDrones;
  }

  // Получить дроны по категории
  static Future<List<Drone>> getDronesByCategory(String category) async {
    await Future.delayed(_networkDelay);
    
    final filteredDrones = _mockDrones
        .where((drone) => drone['category'] == category)
        .map((json) => Drone.fromJson(json))
        .toList();
    
    return filteredDrones;
  }

  // Имитация обновления данных
  static Future<void> refreshDrones() async {
    await Future.delayed(_networkDelay);
    // В реальном приложении здесь был бы запрос к серверу
  }

  // Имитация добавления нового дрона
  static Future<Drone> addDrone(Drone drone) async {
    await Future.delayed(_networkDelay);
    
    // Имитируем генерацию нового ID
    final newId = _mockDrones.length;
    final newDroneData = {
      ...drone.toJson(),
      'id': newId,
    };
    
    // В реальном приложении здесь был бы POST запрос к серверу
    return Drone.fromJson(newDroneData);
  }

  // Имитация обновления дрона
  static Future<Drone> updateDrone(int id, Drone drone) async {
    await Future.delayed(_networkDelay);
    
    if (id < 0 || id >= _mockDrones.length) {
      throw Exception('Дрон с ID $id не найден');
    }
    
    // В реальном приложении здесь был бы PUT запрос к серверу
    return drone;
  }

  // Имитация удаления дрона
  static Future<bool> deleteDrone(int id) async {
    await Future.delayed(_networkDelay);
    
    if (id < 0 || id >= _mockDrones.length) {
      return false;
    }
    
    // В реальном приложении здесь был бы DELETE запрос к серверу
    return true;
  }
} 