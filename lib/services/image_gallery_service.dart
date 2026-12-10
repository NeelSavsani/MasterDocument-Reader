import 'package:flutter/services.dart';

class GalleryAlbum {
  const GalleryAlbum({
    required this.id,
    required this.name,
    required this.count,
    required this.coverPath,
  });

  final String id;
  final String name;
  final int count;
  final String coverPath;

  factory GalleryAlbum.fromMap(Map<Object?, Object?> map) => GalleryAlbum(
    id: map['id'] as String? ?? 'all',
    name: map['name'] as String? ?? 'Album',
    count: map['count'] as int? ?? 0,
    coverPath: map['coverPath'] as String? ?? '',
  );
}

class GalleryImage {
  const GalleryImage({
    required this.id,
    required this.path,
    required this.name,
  });

  final String id;
  final String path;
  final String name;

  factory GalleryImage.fromMap(Map<Object?, Object?> map) => GalleryImage(
    id: map['id'] as String? ?? '',
    path: map['path'] as String? ?? '',
    name: map['name'] as String? ?? 'Image',
  );
}

class ImageGalleryService {
  ImageGalleryService._();

  static const _channel = MethodChannel('master_document_reader/sharing');

  static Future<List<GalleryAlbum>> getAlbums() async {
    final result = await _channel.invokeListMethod<Object?>('getImageAlbums');
    return (result ?? const <Object?>[])
        .whereType<Map<Object?, Object?>>()
        .map(GalleryAlbum.fromMap)
        .toList(growable: false);
  }

  static Future<List<GalleryImage>> getImages(String albumId) async {
    final result = await _channel.invokeListMethod<Object?>(
      'getImages',
      <String, Object?>{'bucketId': albumId},
    );
    return (result ?? const <Object?>[])
        .whereType<Map<Object?, Object?>>()
        .map(GalleryImage.fromMap)
        .toList(growable: false);
  }
}
