import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class InstructionCacheService {
  static const String _cacheDirName = 'instruction_cache';
  static const String _instructionsFileName = 'instructions.json';
  
  // Кэшировать инструкцию
  static Future<void> cacheInstruction(int instructionId, Map<String, dynamic> instructionData) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final instructionsFile = File('${cacheDir.path}/$_instructionsFileName');
      
      // Загружаем существующие кэшированные инструкции
      Map<String, dynamic> cachedInstructions = {};
      if (await instructionsFile.exists()) {
        final content = await instructionsFile.readAsString();
        cachedInstructions = json.decode(content);
      }
      
      // Добавляем/обновляем инструкцию
      cachedInstructions[instructionId.toString()] = {
        'data': instructionData,
        'cachedAt': DateTime.now().toIso8601String(),
      };
      
      // Сохраняем обратно в файл
      await instructionsFile.writeAsString(json.encode(cachedInstructions));
    } catch (e) {
      print('Error caching instruction: $e');
    }
  }
  
  // Получить кэшированную инструкцию
  static Future<Map<String, dynamic>?> getCachedInstruction(int instructionId) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final instructionsFile = File('${cacheDir.path}/$_instructionsFileName');
      
      if (!await instructionsFile.exists()) {
        return null;
      }
      
      final content = await instructionsFile.readAsString();
      final cachedInstructions = json.decode(content);
      
      final instructionKey = instructionId.toString();
      if (cachedInstructions.containsKey(instructionKey)) {
        final cached = cachedInstructions[instructionKey];
        return cached['data'];
      }
      
      return null;
    } catch (e) {
      print('Error getting cached instruction: $e');
      return null;
    }
  }
  
  // Проверить, есть ли инструкция в кэше
  static Future<bool> hasCachedInstruction(int instructionId) async {
    try {
      final cacheDir = await _getCacheDirectory();
      final instructionsFile = File('${cacheDir.path}/$_instructionsFileName');
      
      if (!await instructionsFile.exists()) {
        return false;
      }
      
      final content = await instructionsFile.readAsString();
      final cachedInstructions = json.decode(content);
      
      return cachedInstructions.containsKey(instructionId.toString());
    } catch (e) {
      print('Error checking cached instruction: $e');
      return false;
    }
  }
  
  // Очистить кэш
  static Future<void> clearCache() async {
    try {
      final cacheDir = await _getCacheDirectory();
      final instructionsFile = File('${cacheDir.path}/$_instructionsFileName');
      
      if (await instructionsFile.exists()) {
        await instructionsFile.delete();
      }
    } catch (e) {
      print('Error clearing cache: $e');
    }
  }
  
  // Получить размер кэша
  static Future<int> getCacheSize() async {
    try {
      final cacheDir = await _getCacheDirectory();
      final instructionsFile = File('${cacheDir.path}/$_instructionsFileName');
      
      if (!await instructionsFile.exists()) {
        return 0;
      }
      
      return await instructionsFile.length();
    } catch (e) {
      print('Error getting cache size: $e');
      return 0;
    }
  }
  
  // Получить директорию кэша
  static Future<Directory> _getCacheDirectory() async {
    final appDir = await getApplicationDocumentsDirectory();
    final cacheDir = Directory('${appDir.path}/$_cacheDirName');
    
    if (!await cacheDir.exists()) {
      await cacheDir.create(recursive: true);
    }
    
    return cacheDir;
  }
} 