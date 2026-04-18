/// Modelo persistible de una playlist creada por el usuario.
///
/// Solo guarda ids de canciones porque los metadatos reales se vuelven a
/// resolver desde la biblioteca del dispositivo cada vez que la app carga.
class AppPlaylist {
  const AppPlaylist({
    required this.id,
    required this.name,
    required this.songIds,
  });

  final String id;
  final String name;
  final List<int> songIds;

  /// Crea una copia inmutable para actualizar un solo campo sin reconstruir la
  /// playlist manualmente desde cero.
  AppPlaylist copyWith({String? id, String? name, List<int>? songIds}) {
    return AppPlaylist(
      id: id ?? this.id,
      name: name ?? this.name,
      songIds: songIds ?? this.songIds,
    );
  }

  /// Serializa la playlist para guardarla como JSON en `SharedPreferences`.
  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'songIds': songIds};
  }

  /// Reconstruye una playlist desde el JSON persistido localmente.
  factory AppPlaylist.fromJson(Map<String, dynamic> json) {
    return AppPlaylist(
      id: json['id'] as String,
      name: json['name'] as String,
      songIds: (json['songIds'] as List<dynamic>).cast<int>(),
    );
  }
}
