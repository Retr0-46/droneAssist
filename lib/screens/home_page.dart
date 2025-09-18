import 'dart:async';
import 'dart:ui';
import 'package:flutter/material.dart';
import '../models/drone.dart';
import '../services/api_service.dart';
import '../services/instruction_cache_service.dart';
import 'assembly_page.dart';
import '../screens/scanner_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _showSearchBar = true;
  int? _selectedDroneIndex;
  List<Drone> _drones = [];
  bool _isLoading = true;
  
  // Добавить эти переменные для поиска
  bool _isSearching = false;
  Timer? _searchDebounceTimer;
  String _currentSearchQuery = '';

  // Переменные для пагинации
  int? _nextCursor;
  bool _hasMore = true;
  bool _isLoadingMore = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadDrones();
  }

  // Загрузка данных дронов с сервера
  Future<void> _loadDrones({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _isLoading = true;
        _nextCursor = null;
        _hasMore = true;
        _drones.clear();
      });
    } else {
      setState(() {
        _isLoading = true;
      });
    }

    try {
      final apiResponse = await ApiService.getInstructions(
        limit: 10,
        cursor: _nextCursor,
      );
      final drones = ApiService.parseInstructionsToDrones(apiResponse);
      
      setState(() {
        if (isRefresh) {
          _drones = drones;
        } else {
          _drones.addAll(drones);
        }
        _nextCursor = apiResponse['next_cursor'];
        _hasMore = apiResponse['has_more'] ?? false;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      // Показываем ошибку пользователю
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  // Загрузка дополнительных дронов
  Future<void> _loadMoreDrones() async {
    if (_isLoadingMore || !_hasMore || _currentSearchQuery.isNotEmpty) return;

    setState(() {
      _isLoadingMore = true;
    });

    try {
      final apiResponse = await ApiService.getInstructions(
        limit: 10,
        cursor: _nextCursor,
      );
      final drones = ApiService.parseInstructionsToDrones(apiResponse);
      
      setState(() {
        _drones.addAll(drones);
        _nextCursor = apiResponse['next_cursor'];
        _hasMore = apiResponse['has_more'] ?? false;
        _isLoadingMore = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingMore = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Ошибка загрузки дополнительных данных: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _searchDebounceTimer?.cancel();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Логика скрытия/показа поисковой строки
    if (_scrollController.offset > 80 && _showSearchBar) {
      setState(() {
        _showSearchBar = false;
      });
    } else if (_scrollController.offset <= 80 && !_showSearchBar) {
      setState(() {
        _showSearchBar = true;
      });
    }

    // Пагинация - загружаем больше данных при достижении конца
    if (_scrollController.position.pixels >= 
        _scrollController.position.maxScrollExtent - 200) {
      _loadMoreDrones();
    }
  }

  // Поиск дронов
  void _searchDrones(String query) async {
    // Отменяем предыдущий таймер
    _searchDebounceTimer?.cancel();
    
    // Устанавливаем новый таймер для задержки поиска
    _searchDebounceTimer = Timer(const Duration(milliseconds: 500), () async {
      if (query.isEmpty) {
        _currentSearchQuery = '';
        await _loadDrones(isRefresh: true);
        return;
      }

      setState(() {
        _isSearching = true;
        _currentSearchQuery = query;
      });

      try {
        final apiResponse = await ApiService.getInstructions(query: query, limit: 10);
        final drones = ApiService.parseInstructionsToDrones(apiResponse);
        
        if (mounted) {
          setState(() {
            _drones = drones;
            _isSearching = false;
            _nextCursor = apiResponse['next_cursor'];
            _hasMore = apiResponse['has_more'] ?? false;
          });
        }
      } catch (e) {
        if (mounted) {
          setState(() {
            _isSearching = false;
          });
          
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Ошибка поиска: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    });
  }

  // Обновление данных
  Future<void> _refreshDrones() async {
    await _loadDrones(isRefresh: true);
  }

  void _selectDrone(int index) {
    setState(() {
      _selectedDroneIndex = _selectedDroneIndex == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Модальная карточка с детальной информацией о дроне
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blue, Colors.lightBlue],
              ),
            ),
            child: SafeArea(
              child: Column(
                children: [
                  // Заголовок
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                    child: Text(
                      "Доступные дроны",
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  
                  // Список дронов
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 3,
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _refreshDrones,
                            color: Colors.white,
                            backgroundColor: Colors.transparent,
                            child: CustomScrollView(
                              controller: _scrollController,
                              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                              slivers: [
                                SliverAppBar(
                                  floating: true,
                                  backgroundColor: Colors.transparent,
                                  elevation: 0,
                                  expandedHeight: 120,
                                  collapsedHeight: 80,
                                  flexibleSpace: FlexibleSpaceBar(
                                    background: Container(
                                      decoration: const BoxDecoration(
                                        gradient: LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: [Colors.blue, Colors.lightBlue],
                                        ),
                                      ),
                                      child: SafeArea(
                                        child: Padding(
                                          padding: const EdgeInsets.all(16),
                                          child: Column(
                                            children: [
                                              // Поисковая строка
                                              AnimatedSlide(
                                                duration: const Duration(milliseconds: 600),
                                                curve: Curves.easeOutCubic,
                                                offset: _showSearchBar ? Offset.zero : const Offset(0, -1),
                                                child: AnimatedOpacity(
                                                  duration: const Duration(milliseconds: 500),
                                                  curve: Curves.easeOutCubic,
                                                  opacity: _showSearchBar ? 1.0 : 0.0,
                                                  child: AnimatedContainer(
                                                    duration: const Duration(milliseconds: 600),
                                                    curve: Curves.easeOutCubic,
                                                    height: _showSearchBar ? 80 : 0,
                                                    child: ClipRRect(
                                                      borderRadius: BorderRadius.circular(20),
                                                      child: BackdropFilter(
                                                        filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                                        child: Container(
                                                          padding: const EdgeInsets.symmetric(horizontal: 20),
                                                          decoration: BoxDecoration(
                                                            borderRadius: BorderRadius.circular(20),
                                                            color: Colors.white.withOpacity(0.2),
                                                            border: Border.all(
                                                              color: Colors.white.withOpacity(0.3),
                                                              width: 1.5,
                                                            ),
                                                          ),
                                                          child: TextField(
                                                            controller: _searchController,
                                                            style: const TextStyle(color: Colors.white),
                                                            decoration: const InputDecoration(
                                                              hintText: "Поиск дронов...",
                                                              hintStyle: TextStyle(color: Colors.white70),
                                                              border: InputBorder.none,
                                                              icon: Icon(Icons.search, color: Colors.white70),
                                                            ),
                                                            onChanged: _searchDrones,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  pinned: false,
                                  snap: true,
                                ),
                                SliverPadding(
                                  padding: const EdgeInsets.all(16),
                                  sliver: SliverList(
                                    delegate: SliverChildBuilderDelegate(
                                      (context, index) {
                                        // Если поиск, показываем индикатор загрузки
                                        if (_isSearching && index == 0) {
                                          return Container(
                                            padding: const EdgeInsets.all(16),
                                            child: const Center(
                                              child: Column(
                                                children: [
                                                  CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                  SizedBox(height: 8),
                                                  Text(
                                                    'Поиск...',
                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }

                                        // Если это последний элемент и есть еще данные для загрузки
                                        if (index == _drones.length && _hasMore && !_isLoadingMore) {
                                          return Container(
                                            padding: const EdgeInsets.all(16),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          );
                                        }

                                        // Если это последний элемент и загружаем больше
                                        if (index == _drones.length && _isLoadingMore) {
                                          return Container(
                                            padding: const EdgeInsets.all(16),
                                            child: const Center(
                                              child: Column(
                                                children: [
                                                  CircularProgressIndicator(
                                                    color: Colors.white,
                                                    strokeWidth: 2,
                                                  ),
                                                  SizedBox(height: 8),
                                                  Text(
                                                    'Загружаем еще...',
                                                    style: TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          );
                                        }

                                        // Если это последний элемент и больше нет данных
                                        if (index == _drones.length && !_hasMore) {
                                          return Container(
                                            padding: const EdgeInsets.all(16),
                                            child: const Center(
                                              child: Text(
                                                'Все дроны загружены',
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                          );
                                        }

                                        final drone = _drones[index];
                                        
                                        return Container(
                                          margin: const EdgeInsets.only(bottom: 16),
                                          height: 280,
                                          child: GestureDetector(
                                            onTap: () => _selectDrone(index),
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(20),
                                              child: BackdropFilter(
                                                filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                                                child: Container(
                                                  decoration: BoxDecoration(
                                                    borderRadius: BorderRadius.circular(20),
                                                    color: Colors.white.withOpacity(0.2),
                                                    border: Border.all(
                                                      color: Colors.white.withOpacity(0.3),
                                                      width: 1.5,
                                                    ),
                                                  ),
                                                  child: Padding(
                                                    padding: const EdgeInsets.all(16),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        // Заголовок карточки
                                                        Row(
                                                          children: [
                                                            Container(
                                                              width: 55,
                                                              height: 55,
                                                              decoration: BoxDecoration(
                                                                borderRadius: BorderRadius.circular(15),
                                                                color: Colors.white.withOpacity(0.2),
                                                              ),
                                                              child: ClipRRect(
                                                                borderRadius: BorderRadius.circular(15),
                                                                child: Image.network(
                                                                  drone.imageUrl,
                                                                  width: 55,
                                                                  height: 55,
                                                                  fit: BoxFit.cover,
                                                                  loadingBuilder: (context, child, loadingProgress) {
                                                                    if (loadingProgress == null) return child;
                                                                    return Container(
                                                                      width: 55,
                                                                      height: 55,
                                                                      decoration: BoxDecoration(
                                                                        color: Colors.white.withOpacity(0.1),
                                                                        borderRadius: BorderRadius.circular(15),
                                                                      ),
                                                                      child: const Center(
                                                                        child: CircularProgressIndicator(
                                                                          strokeWidth: 2,
                                                                          color: Colors.white,
                                                                        ),
                                                                      ),
                                                                    );
                                                                  },
                                                                  errorBuilder: (context, error, stackTrace) {
                                                                    return Container(
                                                                      width: 55,
                                                                      height: 55,
                                                                      decoration: BoxDecoration(
                                                                        color: Colors.white.withOpacity(0.2),
                                                                        borderRadius: BorderRadius.circular(15),
                                                                      ),
                                                                      child: const Icon(
                                                                        Icons.flight,
                                                                        color: Colors.white,
                                                                        size: 30,
                                                                      ),
                                                                    );
                                                                  },
                                                                ),
                                                              ),
                                                            ),
                                                            const SizedBox(width: 14),
                                                            Expanded(
                                                              child: Column(
                                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                                children: [
                                                                  Text(
                                                                    drone.name,
                                                                    style: const TextStyle(
                                                                      fontSize: 17,
                                                                      fontWeight: FontWeight.bold,
                                                                      color: Colors.white,
                                                                    ),
                                                                  ),
                                                                  Text(
                                                                    drone.category,
                                                                    style: TextStyle(
                                                                      fontSize: 13,
                                                                      color: Colors.white.withOpacity(0.8),
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ],
                                                        ),
                                                        
                                                        const SizedBox(height: 12),
                                                    
                                                        // Описание
                                                        Text(
                                                          drone.description,
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            color: Colors.white.withOpacity(0.9),
                                                          ),
                                                          maxLines: 2,
                                                          overflow: TextOverflow.ellipsis,
                                                        ),
                                                        
                                                        const SizedBox(height: 6),
                                        
                                                        // Теги
                                                        if (drone.tags.isNotEmpty)
                                                          Wrap(
                                                            spacing: 6,
                                                            runSpacing: 3,
                                                            children: drone.tags.map((tag) {
                                                              return Container(
                                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                                                                decoration: BoxDecoration(
                                                                  color: Colors.white.withOpacity(0.2),
                                                                  borderRadius: BorderRadius.circular(10),
                                                                  border: Border.all(
                                                                    color: Colors.white.withOpacity(0.3),
                                                                    width: 1,
                                                                  ),
                                                                ),
                                                                child: Text(
                                                                  tag,
                                                                  style: TextStyle(
                                                                    fontSize: 11,
                                                                    color: Colors.white.withOpacity(0.9),
                                                                    fontWeight: FontWeight.w500,
                                                                  ),
                                                                ),
                                                              );
                                                            }).toList(),
                                                          ),
                                                        
                                                        const SizedBox(height: 12),
                                                        
                                                        // Характеристики дрона
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                                          children: [
                                                            _buildInfoItem(
                                                              Icons.speed,
                                                              "${drone.maxSpeed.toInt()} км/ч",
                                                              "Скорость",
                                                            ),
                                                            _buildInfoItem(
                                                              Icons.timer,
                                                              "${drone.flightTime} мин",
                                                              "Время полета",
                                                            ),
                                                            _buildInfoItem(
                                                              Icons.inventory,
                                                              "${drone.maxPayload} кг",
                                                              "Грузоподъемность",
                                                            ),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        );
                                      },
                                      childCount: _drones.length + (_hasMore || _isLoadingMore ? 1 : 0),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
          
          // Модальная карточка с детальной информацией о дроне
          if (_selectedDroneIndex != null)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => _selectDrone(_selectedDroneIndex!),
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: GestureDetector(
                      onTap: () {}, // Предотвращаем закрытие при нажатии на карточку
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.easeOutCubic,
                        margin: const EdgeInsets.all(20),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(25),
                          color: Colors.white.withOpacity(0.2),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 1.5,
                          ),
                        ),
                        child: BackdropFilter(
                          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Заголовок
                              Row(
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(20),
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(20),
                                      child: Image.network(
                                        _drones[_selectedDroneIndex!].imageUrl,
                                        width: 80,
                                        height: 80,
                                        fit: BoxFit.cover,
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.1),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: const Center(
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                                color: Colors.white,
                                              ),
                                            ),
                                          );
                                        },
                                        errorBuilder: (context, error, stackTrace) {
                                          return Container(
                                            width: 80,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.white.withOpacity(0.2),
                                              borderRadius: BorderRadius.circular(20),
                                            ),
                                            child: const Icon(
                                              Icons.flight,
                                              color: Colors.white,
                                              size: 40,
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 20),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          _drones[_selectedDroneIndex!].name,
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        Text(
                                          _drones[_selectedDroneIndex!].category,
                                          style: TextStyle(
                                            fontSize: 16,
                                            color: Colors.white.withOpacity(0.8),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () => _selectDrone(_selectedDroneIndex!),
                                    icon: const Icon(Icons.close, color: Colors.white, size: 30),
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 20),
                              
                              // Описание
                              Text(
                                _drones[_selectedDroneIndex!].description,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: Colors.white.withOpacity(0.9),
                                ),
                              ),
                              
                              const SizedBox(height: 16),
                              
                              // Теги
                              if (_drones[_selectedDroneIndex!].tags.isNotEmpty)
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  children: _drones[_selectedDroneIndex!].tags.map((tag) {
                                    return Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        borderRadius: BorderRadius.circular(15),
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.3),
                                          width: 1,
                                        ),
                                      ),
                                      child: Text(
                                        tag,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Colors.white.withOpacity(0.9),
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              
                              const SizedBox(height: 24),
                              
                              // Характеристики
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  _buildInfoItem(
                                    Icons.speed,
                                    "${_drones[_selectedDroneIndex!].maxSpeed} км/ч",
                                    "Скорость",
                                  ),
                                  _buildInfoItem(
                                    Icons.timer,
                                    "${_drones[_selectedDroneIndex!].flightTime} мин",
                                    "Время полета",
                                  ),
                                  _buildInfoItem(
                                    Icons.inventory,
                                    "${_drones[_selectedDroneIndex!].maxPayload} кг",
                                    "Грузоподъемность",
                                  ),
                                ],
                              ),
                              
                              const SizedBox(height: 30),
                              
                                                            // Кнопка "Начать сборку"
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    try {
                                      // Показываем индикатор загрузки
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
                                                    'Проверка инструкции...',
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

                                      // Сначала проверяем кеш
                                      final cachedInstruction = await InstructionCacheService.getCachedInstruction(
                                        _drones[_selectedDroneIndex!].id,
                                      );

                                      if (cachedInstruction != null) {
                                        // Закрываем индикатор загрузки
                                        if (mounted) {
                                          Navigator.of(context).pop();
                                        }

                                        // Если есть в кеше, сразу переходим к сборке
                                        if (mounted) {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => AssemblyPage(
                                                instructionId: _drones[_selectedDroneIndex!].id,
                                              ),
                                            ),
                                          );
                                        }
                                        return;
                                      }

                                      // Если в кеше нет, пытаемся загрузить с сервера
                                      final instruction = await ApiService.getDownloadableInstruction(
                                        _drones[_selectedDroneIndex!].id,
                                      );

                                      // Закрываем индикатор загрузки
                                      if (mounted) {
                                        Navigator.of(context).pop();
                                      }

                                      // Если успешно загрузили, переходим к сборке
                                      if (mounted) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => AssemblyPage(
                                              instructionId: _drones[_selectedDroneIndex!].id,
                                            ),
                                          ),
                                        );
                                      }
                                    } catch (e) {
                                      // Закрываем индикатор загрузки
                                      if (mounted) {
                                        Navigator.of(context).pop();
                                      }

                                      // Показываем ошибку пользователю
                                      if (mounted) {
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              backgroundColor: Colors.white.withOpacity(0.95),
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(20),
                                              ),
                                              title: Row(
                                                children: [
                                                  Icon(
                                                    Icons.error_outline,
                                                    color: Colors.red,
                                                    size: 28,
                                                  ),
                                                  const SizedBox(width: 8),
                                                  const Text(
                                                    'Ошибка загрузки',
                                                    style: TextStyle(
                                                      fontSize: 18,
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              content: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    'Не удалось загрузить инструкцию по сборке.',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.grey[700],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 8),
                                                  Text(
                                                    'Возможные причины:',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w600,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '• Отсутствует подключение к интернету\n• Сервер временно недоступен\n• Ошибка в данных инструкции\n• Инструкция не была загружена ранее',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: Colors.grey[600],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              actions: [
                                                TextButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                  child: const Text(
                                                    'Закрыть',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.blue,
                                                    ),
                                                  ),
                                                ),
                                                ElevatedButton(
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                    // Повторяем попытку
                                                    _selectDrone(_selectedDroneIndex!);
                                                  },
                                                  style: ElevatedButton.styleFrom(
                                                    backgroundColor: Colors.blue,
                                                    foregroundColor: Colors.white,
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                  ),
                                                  child: const Text(
                                                    'Повторить',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.white.withOpacity(0.2),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(vertical: 18),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                  child: const Text(
                                    "Начать сборку",
                                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      
      // Кнопка камеры в правом нижнем углу
      floatingActionButton: ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              color: Colors.white.withOpacity(0.2),
              border: Border.all(
                color: Colors.white.withOpacity(0.3),
                width: 1.5,
              ),
            ),
            child: FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CameraPage()),
                );
              },
              backgroundColor: Colors.transparent,
              elevation: 0,
              child: const Icon(
                Icons.camera_alt,
                color: Colors.white,
                size: 30,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoItem(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: Colors.white, size: 18),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 9,
            color: Colors.white.withOpacity(0.7),
          ),
        ),
      ],
    );
  }
}