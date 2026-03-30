import 'package:flutter/foundation.dart';

import '../models/launch_model.dart';
import '../models/rocket_model.dart';
import '../services/spacex_api_service.dart';

class HomeProvider extends ChangeNotifier {
  final SpaceXApiService apiService;

  HomeProvider({
    required this.apiService,
  });

  final List<RocketModel> _rockets = [];
  final List<LaunchModel> _launches = [];

  bool _isInitialLoading = true;
  bool _isLaunchesLoading = false;
  String? _errorMessage;
  int _selectedRocketIndex = 0;

  List<RocketModel> get rockets => List.unmodifiable(_rockets);
  List<LaunchModel> get launches => List.unmodifiable(_launches);

  bool get isInitialLoading => _isInitialLoading;
  bool get isLaunchesLoading => _isLaunchesLoading;
  String? get errorMessage => _errorMessage;
  int get selectedRocketIndex => _selectedRocketIndex;

  RocketModel? get selectedRocket {
    if (_rockets.isEmpty) return null;
    if (_selectedRocketIndex < 0 || _selectedRocketIndex >= _rockets.length) {
      return null;
    }
    return _rockets[_selectedRocketIndex];
  }

  Future<void> initialize() async {
    try {
      _isInitialLoading = true;
      _errorMessage = null;
      notifyListeners();

      final rocketsData = await apiService.fetchRockets();

      _rockets
        ..clear()
        ..addAll(rocketsData.take(4));

      if (_rockets.isNotEmpty) {
        _selectedRocketIndex = 0;
        await _loadLaunchesForSelectedRocket(notifyBefore: false);
      } else {
        _launches.clear();
      }
    } catch (e) {
      _errorMessage = e.toString();
      _launches.clear();
    } finally {
      _isInitialLoading = false;
      notifyListeners();
    }
  }

  Future<void> onRocketChanged(int index) async {
    if (index == _selectedRocketIndex) return;
    if (index < 0 || index >= _rockets.length) return;

    _selectedRocketIndex = index;
    notifyListeners();

    await _loadLaunchesForSelectedRocket();
  }

  Future<void> _loadLaunchesForSelectedRocket({
    bool notifyBefore = true,
  }) async {
    final rocket = selectedRocket;
    if (rocket == null) return;

    try {
      _errorMessage = null;
      _isLaunchesLoading = true;

      if (notifyBefore) {
        notifyListeners();
      }

      final launchesData = await apiService.fetchLaunchesByRocketId(rocket.id);

      _launches
        ..clear()
        ..addAll(launchesData);
    } catch (e) {
      _errorMessage = e.toString();
      _launches.clear();
    } finally {
      _isLaunchesLoading = false;
      notifyListeners();
    }
  }

  Future<void> retry() async {
    await initialize();
  }

  @override
  void dispose() {
    apiService.dispose();
    super.dispose();
  }
}