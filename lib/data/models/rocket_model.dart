class RocketModel {
  final String id;
  final String name;
  final List<String> images;

  const RocketModel({
    required this.id,
    required this.name,
    required this.images,
  });

  factory RocketModel.fromJson(Map<String, dynamic> json) {
    final flickrImages = (json['flickr_images'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .where((e) => e.isNotEmpty)
        .toList();

    return RocketModel(
      id: json['rocket_id']?.toString() ?? '',
      name: json['rocket_name']?.toString() ?? 'Unknown Rocket',
      images: flickrImages,
    );
  }

  String get previewImage {
    if (images.isNotEmpty) {
      return images.first;
    }
    return '';
  }
}