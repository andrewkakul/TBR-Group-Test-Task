class LaunchModel {
  final int id;
  final String missionName;
  final DateTime? launchDateLocal;
  final String launchSiteName;
  final String? wikipediaUrl;

  const LaunchModel({
    required this.id,
    required this.missionName,
    required this.launchDateLocal,
    required this.launchSiteName,
    required this.wikipediaUrl,
  });

  factory LaunchModel.fromJson(Map<String, dynamic> json) {
    final links = json['links'] as Map<String, dynamic>?;
    final launchSite = json['launch_site'] as Map<String, dynamic>?;

    return LaunchModel(
      id: json['flight_number'] as int? ?? 0,
      missionName: json['mission_name']?.toString() ?? 'Unknown mission',
      launchDateLocal:
      DateTime.tryParse(json['launch_date_local']?.toString() ?? ''),
      launchSiteName:
      launchSite?['site_name_long']?.toString() ??
          launchSite?['site_name']?.toString() ??
          'Unknown launch site',
      wikipediaUrl: links?['wikipedia']?.toString(),
    );
  }
}