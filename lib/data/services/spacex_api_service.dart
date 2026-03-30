import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/launch_model.dart';
import '../models/rocket_model.dart';

class SpaceXApiService {
  static const String _baseUrl = 'https://api.spacexdata.com/v3';

  final http.Client _client;

  SpaceXApiService({http.Client? client}) : _client = client ?? http.Client();

  Future<List<RocketModel>> fetchRockets() async {
    final response = await _client.get(Uri.parse('$_baseUrl/rockets'));

    if (response.statusCode != 200) {
      throw Exception('Failed to load rockets');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

    return data
        .map((json) => RocketModel.fromJson(json as Map<String, dynamic>))
        .where((rocket) => rocket.id.isNotEmpty)
        .toList();
  }

  Future<List<LaunchModel>> fetchLaunchesByRocketId(String rocketId) async {
    final response = await _client.get(
      Uri.parse('$_baseUrl/launches?rocket_id=$rocketId'),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load launches');
    }

    final List<dynamic> data = jsonDecode(response.body) as List<dynamic>;

    final launches = data
        .map((json) => LaunchModel.fromJson(json as Map<String, dynamic>))
        .toList();

    launches.sort((a, b) {
      final aDate = a.launchDateLocal;
      final bDate = b.launchDateLocal;

      if (aDate == null && bDate == null) return 0;
      if (aDate == null) return 1;
      if (bDate == null) return -1;

      return bDate.compareTo(aDate);
    });

    return launches;
  }

  void dispose() {
    _client.close();
  }
}