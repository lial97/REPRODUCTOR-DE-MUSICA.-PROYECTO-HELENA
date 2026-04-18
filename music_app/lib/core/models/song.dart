/// Modelo auxiliar de canción.
///
/// Hoy la UI usa principalmente `SongModel` de `on_audio_query`, pero esta clase
/// deja preparado un formato simple si más adelante se necesita desacoplar la
/// capa de presentación del plugin.
class Song {
  final String title;
  final String artist;
  final String path;
  final String? album;
  final String? coverUrl;

  Song({
    required this.title,
    required this.artist,
    required this.path,
    this.album,
    this.coverUrl,
  });
}
