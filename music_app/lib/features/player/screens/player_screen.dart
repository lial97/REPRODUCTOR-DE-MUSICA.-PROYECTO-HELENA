import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/models/app_playlist.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../widgets/mini_player.dart';
import 'library_widgets.dart';
import 'player_controls.dart';
import 'settings_screen.dart';

/// Pantalla principal de la app.
///
/// Carga la biblioteca del dispositivo, organiza las pestañas y coordina la
/// navegación hacia el reproductor completo o la configuración.
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({super.key});

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  final OnAudioQuery _audioQuery = OnAudioQuery();
  final TextEditingController _searchController = TextEditingController();

  List<SongModel> _songs = const [];
  List<ArtistModel> _artists = const [];
  List<GenreModel> _genres = const [];
  bool _isLoading = true;
  String? _errorMessage;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadLibrary();
  }

  /// Solicita permisos y luego consulta canciones, artistas y géneros.
  ///
  /// La carga se concentra aquí para que todos los tabs usen una sola fuente de
  /// verdad y puedan refrescarse con pull-to-refresh.
  Future<void> _loadLibrary() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final status = await _requestPermission();
    if (!mounted) return;

    if (!status.isGranted) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Permiso denegado para leer el audio del dispositivo.';
      });
      return;
    }

    try {
      // Se consultan entidades por separado porque la UI mezcla vistas por
      // canción con agrupaciones por artista y género.
      final songs = await _audioQuery.querySongs(
        sortType: SongSortType.TITLE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      final artists = await _audioQuery.queryArtists(
        sortType: ArtistSortType.ARTIST,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );
      final genres = await _audioQuery.queryGenres(
        sortType: GenreSortType.GENRE,
        orderType: OrderType.ASC_OR_SMALLER,
        uriType: UriType.EXTERNAL,
        ignoreCase: true,
      );

      if (!mounted) return;
      setState(() {
        _songs = songs;
        _artists = artists;
        _genres = genres;
        _isLoading = false;
        _errorMessage = songs.isEmpty
            ? 'No se encontraron canciones en el dispositivo.'
            : null;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = 'No se pudo cargar tu biblioteca musical.';
      });
    }
  }

  /// Intenta primero el permiso específico de audio y, como respaldo para
  /// versiones o dispositivos más antiguos, prueba también almacenamiento.
  Future<PermissionStatus> _requestPermission() async {
    final audioStatus = await Permission.audio.request();
    if (audioStatus.isGranted) return audioStatus;

    final storageStatus = await Permission.storage.request();
    if (storageStatus.isGranted) return PermissionStatus.granted;

    return audioStatus;
  }

  /// Filtra la lista principal usando el texto ingresado en la barra de búsqueda.
  ///
  /// La búsqueda se aplica sobre título, artista y género para evitar que el
  /// usuario tenga que cambiar de pestaña para encontrar una pista.
  List<SongModel> get _filteredSongs {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) return _songs;
    return _songs.where((song) {
      return song.title.toLowerCase().contains(query) ||
          (song.artist ?? '').toLowerCase().contains(query) ||
          (song.genre ?? '').toLowerCase().contains(query);
    }).toList();
  }

  List<SongGroupView> get _artistGroups => buildArtistGroups(_songs, _artists);
  List<SongGroupView> get _genreGroups => buildGenreGroups(_songs, _genres);

  /// Envía a [AudioService] la cola que se debe reproducir y abre la pantalla de
  /// controles completos ubicada sobre la biblioteca.
  Future<void> _openPlayer(List<SongModel> songs, int index) async {
    if (songs.isEmpty) return;
    final audioService = context.read<AudioService>();
    await audioService.setPlaylist(songs, index);
    if (!mounted) return;
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const PlayerControls()),
    );
  }

  /// Reproduce una playlist guardada resolviendo sus ids contra la biblioteca
  /// actual del dispositivo.
  Future<void> _playPlaylist(AppPlaylist playlist) async {
    final audioService = context.read<AudioService>();
    final songs = audioService.songsForPlaylist(playlist, _songs);
    await _openPlayer(songs, 0);
  }

  /// Muestra la hoja modal para crear playlists y, opcionalmente, deja una
  /// canción preseleccionada cuando la acción nace desde el menú de una pista.
  Future<void> _showCreatePlaylistSheet([SongModel? preselectedSong]) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFFBFFFE),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => CreatePlaylistSheet(
        songs: _songs,
        preselectedSongId: preselectedSong?.id,
      ),
    );
  }

  /// Abre acciones rápidas sobre una canción, como crear una playlist nueva o
  /// agregarla a una existente.
  Future<void> _showSongActions(SongModel song) async {
    await showSongActionsSheet(
      context: context,
      song: song,
      onCreatePlaylist: () => _showCreatePlaylistSheet(song),
    );
  }

  @override
  /// Libera el controlador del campo de búsqueda cuando la pantalla se destruye.
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  /// Construye la biblioteca con tabs y decide entre estado de carga, error o
  /// contenido disponible.
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 4,
      child: Scaffold(
        extendBody: true,
        appBar: AppBar(
          titleSpacing: 16,
          title: const Align(
            alignment: Alignment.centerLeft,
            child: Text('Helena Music', textAlign: TextAlign.left),
          ),
          centerTitle: false,
          elevation: 0,
          backgroundColor: Colors.transparent,
          actions: [
            IconButton(
              tooltip: 'Configuracion',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()),
                );
              },
              icon: const Icon(Icons.settings_rounded),
            ),
          ],
        ),
        bottomNavigationBar: const MiniPlayer(),
        body: DecoratedBox(
          decoration: context.appBackgroundDecoration,
          child: SafeArea(
            top: false,
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage != null
                ? EmptyStateCard(message: _errorMessage!)
                : Column(
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
                        child: LibraryTabs(),
                      ),
                      Expanded(
                        child: TabBarView(
                          children: [
                            TracksTab(
                              songs: _filteredSongs,
                              controller: _searchController,
                              onChanged: (value) =>
                                  setState(() => _searchQuery = value),
                              onClear: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              onSongTap: (index) =>
                                  _openPlayer(_filteredSongs, index),
                              onSongMore: _showSongActions,
                              onRefresh: _loadLibrary,
                            ),
                            GroupTab(
                              groups: _artistGroups,
                              emptyMessage:
                                  'No se encontraron artistas en tu biblioteca.',
                              onPlayGroup: (songs) => _openPlayer(songs, 0),
                              onSongTap: _openPlayer,
                              onSongMore: _showSongActions,
                              onRefresh: _loadLibrary,
                            ),
                            GroupTab(
                              groups: _genreGroups,
                              emptyMessage:
                                  'No se encontraron generos en tu biblioteca.',
                              onPlayGroup: (songs) => _openPlayer(songs, 0),
                              onSongTap: _openPlayer,
                              onSongMore: _showSongActions,
                              onRefresh: _loadLibrary,
                            ),
                            PlaylistsTab(
                              librarySongs: _songs,
                              onCreatePlaylist: _showCreatePlaylistSheet,
                              onPlayPlaylist: _playPlaylist,
                              onRefresh: _loadLibrary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
