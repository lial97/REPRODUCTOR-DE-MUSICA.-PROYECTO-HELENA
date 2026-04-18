import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_playlist.dart';

/// Servicio central de audio y estado compartido de la app.
///
/// Se encarga de:
/// - sincronizar el estado del `AudioPlayer` con la UI,
/// - administrar la cola activa de reproducción,
/// - persistir playlists creadas por el usuario.
class AudioService extends ChangeNotifier {
  static const String _playlistsStorageKey = 'user_playlists';

  /// Suscribe el servicio a los streams del reproductor para que cualquier
  /// cambio de posición, duración, buffer o reproducción refresque la interfaz.
  AudioService() {
    _positionSubscription = _player.positionStream.listen((position) {
      _position = position;
      notifyListeners();
    });

    _durationSubscription = _player.durationStream.listen((duration) {
      _duration = duration ?? Duration.zero;
      notifyListeners();
    });

    _bufferedPositionSubscription = _player.bufferedPositionStream.listen((
      bufferedPosition,
    ) {
      _bufferedPosition = bufferedPosition;
      notifyListeners();
    });

    _currentIndexSubscription = _player.currentIndexStream.listen((index) {
      _currentIndex = index ?? -1;
      notifyListeners();
    });

    _playerStateSubscription = _player.playerStateStream.listen((state) async {
      _isPlaying = state.playing;
      notifyListeners();

      if (state.processingState == ProcessingState.completed) {
        if (hasNext) {
          await next();
        } else {
          await _player.seek(Duration.zero);
          await _player.pause();
        }
      }
    });
  }

  final AudioPlayer _player = AudioPlayer();

  late final StreamSubscription<Duration> _positionSubscription;
  late final StreamSubscription<Duration?> _durationSubscription;
  late final StreamSubscription<Duration> _bufferedPositionSubscription;
  late final StreamSubscription<int?> _currentIndexSubscription;
  late final StreamSubscription<PlayerState> _playerStateSubscription;

  List<SongModel> _playlist = const [];
  List<AppPlaylist> _userPlaylists = const [];
  int _currentIndex = -1;
  Duration _position = Duration.zero;
  Duration _duration = Duration.zero;
  Duration _bufferedPosition = Duration.zero;
  bool _isPlaying = false;
  bool _isLoading = false;

  AudioPlayer get player => _player;
  List<SongModel> get playlist => List.unmodifiable(_playlist);
  List<AppPlaylist> get userPlaylists => List.unmodifiable(_userPlaylists);
  int get currentIndex => _currentIndex;
  SongModel? get currentSong => _songAt(_currentIndex);
  SongModel? get nextSong => _songAt(_player.nextIndex);
  Duration get position => _position;
  Duration get duration => _duration;
  Duration get bufferedPosition => _bufferedPosition;
  bool get isPlaying => _isPlaying;
  bool get isLoading => _isLoading;
  bool get isShuffleEnabled => _player.shuffleModeEnabled;
  bool get hasSong => currentSong != null;
  bool get hasNext => _player.hasNext;
  bool get hasPrevious => _player.hasPrevious;
  int? get currentSongId => currentSong?.id;

  /// Progreso reproducido entre 0 y 1 para barras de avance compactas.
  double get progress {
    if (_duration.inMilliseconds <= 0) return 0;
    return _position.inMilliseconds / _duration.inMilliseconds;
  }

  /// Progreso descargado en buffer entre 0 y 1.
  double get bufferedProgress {
    if (_duration.inMilliseconds <= 0) return 0;
    return _bufferedPosition.inMilliseconds / _duration.inMilliseconds;
  }

  /// Permite a la UI resaltar rápidamente si una tarjeta representa la canción
  /// activa sin tener que comparar objetos completos.
  bool isCurrentSong(int songId) => currentSong?.id == songId;

  SongModel? _songAt(int? index) {
    if (index == null || index < 0 || index >= _playlist.length) {
      return null;
    }

    return _playlist[index];
  }

  /// Recupera playlists guardadas localmente cuando la app arranca.
  ///
  /// Si no existe información previa simplemente deja la colección vacía.
  Future<void> loadPlaylists() async {
    final preferences = await SharedPreferences.getInstance();
    final rawPlaylists = preferences.getString(_playlistsStorageKey);

    if (rawPlaylists == null || rawPlaylists.isEmpty) {
      return;
    }

    final decoded = jsonDecode(rawPlaylists) as List<dynamic>;
    _userPlaylists = decoded
        .map((item) => AppPlaylist.fromJson(item as Map<String, dynamic>))
        .toList();
    notifyListeners();
  }

  /// Crea una playlist nueva validando nombre y evitando ids repetidos dentro
  /// de la misma lista.
  Future<void> createPlaylist({
    required String name,
    required List<int> songIds,
  }) async {
    final trimmedName = name.trim();
    final uniqueSongIds = songIds.toSet().toList();

    if (trimmedName.isEmpty || uniqueSongIds.isEmpty) {
      return;
    }

    _userPlaylists = [
      ..._userPlaylists,
      AppPlaylist(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmedName,
        songIds: uniqueSongIds,
      ),
    ];

    await _persistPlaylists();
    notifyListeners();
  }

  /// Agrega una canción a una playlist existente.
  ///
  /// Si la canción ya estaba incluida, no realiza cambios para evitar
  /// duplicados y mantener la operación idempotente.
  Future<void> addSongToPlaylist({
    required String playlistId,
    required int songId,
  }) async {
    _userPlaylists = _userPlaylists.map((playlist) {
      if (playlist.id != playlistId || playlist.songIds.contains(songId)) {
        return playlist;
      }

      return playlist.copyWith(songIds: [...playlist.songIds, songId]);
    }).toList();

    await _persistPlaylists();
    notifyListeners();
  }

  /// Elimina una playlist completa tanto de memoria como del almacenamiento.
  Future<void> deletePlaylist(String playlistId) async {
    _userPlaylists = _userPlaylists
        .where((playlist) => playlist.id != playlistId)
        .toList();
    await _persistPlaylists();
    notifyListeners();
  }

  /// Convierte los ids guardados en una playlist a canciones reales de la
  /// biblioteca actual del dispositivo.
  ///
  /// Esto permite tolerar cambios en la biblioteca: si una canción ya no existe,
  /// simplemente se omite.
  List<SongModel> songsForPlaylist(
    AppPlaylist playlist,
    List<SongModel> librarySongs,
  ) {
    final songsById = {for (final song in librarySongs) song.id: song};

    return playlist.songIds
        .map((songId) => songsById[songId])
        .whereType<SongModel>()
        .toList();
  }

  /// Suma la duración total de un conjunto de canciones para mostrar métricas
  /// de playlists o grupos.
  Duration durationForSongs(Iterable<SongModel> songs) {
    var totalMilliseconds = 0;

    for (final song in songs) {
      totalMilliseconds += song.duration ?? 0;
    }

    return Duration(milliseconds: totalMilliseconds);
  }

  /// Calcula la duración de una playlist resolviendo primero sus canciones
  /// contra la biblioteca actual.
  Duration durationForPlaylist(
    AppPlaylist playlist,
    List<SongModel> librarySongs,
  ) {
    return durationForSongs(songsForPlaylist(playlist, librarySongs));
  }

  /// Guarda todas las playlists en almacenamiento local como una lista JSON.
  Future<void> _persistPlaylists() async {
    final preferences = await SharedPreferences.getInstance();
    final payload = jsonEncode(
      _userPlaylists.map((playlist) => playlist.toJson()).toList(),
    );
    await preferences.setString(_playlistsStorageKey, payload);
  }

  /// Reemplaza la cola activa y salta inmediatamente a la canción elegida.
  ///
  /// La cola se copia para aislar el estado interno del servicio de listas que
  /// vienen desde la UI.
  Future<void> setPlaylist(List<SongModel> songs, int index) async {
    if (songs.isEmpty || index < 0 || index >= songs.length) return;

    _playlist = List<SongModel>.from(songs);
    _currentIndex = index;
    _isLoading = true;
    _position = Duration.zero;
    _duration = Duration.zero;
    _bufferedPosition = Duration.zero;
    notifyListeners();

    try {
      await _player.setAudioSources(
        _playlist.map(_buildAudioSource).toList(),
        initialIndex: index,
        initialPosition: Duration.zero,
      );
      if (isShuffleEnabled) {
        await _player.shuffle();
        await _player.setShuffleModeEnabled(true);
      }
      await _player.play();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Alterna entre pausa y reproducción según el estado actual del player.
  Future<void> togglePlayback() async {
    if (!hasSong) return;

    if (_isPlaying) {
      await pause();
    } else {
      await resume();
    }
  }

  /// Pausa la reproducción actual sin perder posición.
  Future<void> pause() async {
    await _player.pause();
  }

  /// Reanuda la reproducción solo si ya existe una canción seleccionada.
  Future<void> resume() async {
    if (!hasSong) return;
    await _player.play();
  }

  /// Mueve la reproducción a un punto específico del audio.
  Future<void> seek(Duration position) async {
    await _player.seek(position);
  }

  /// Avanza al siguiente elemento de la cola.
  Future<void> next() async {
    if (!hasNext) return;
    await _player.seekToNext();
    await _player.play();
  }

  /// Retrocede en la cola o reinicia la canción actual según el contexto.
  ///
  /// Si ya pasaron más de dos segundos, el comportamiento esperado para el
  /// usuario suele ser volver al inicio de la pista. Si no, intenta ir a la
  /// canción anterior; y si no existe, simplemente reinicia la actual.
  Future<void> previous() async {
    if (!hasSong) return;

    if (_position.inSeconds > 2) {
      await seek(Duration.zero);
      return;
    }

    if (!hasPrevious) {
      await seek(Duration.zero);
      return;
    }

    await _player.seekToPrevious();
    await _player.play();
  }

  /// Activa o desactiva el orden aleatorio de la cola actual.
  ///
  /// La canción en reproducción se mantiene, pero los saltos siguiente/anterior
  /// pasan a usar el orden efectivo generado por `just_audio`.
  Future<void> toggleShuffleMode() async {
    if (_playlist.isEmpty) {
      return;
    }

    if (isShuffleEnabled) {
      await _player.setShuffleModeEnabled(false);
    } else {
      await _player.shuffle();
      await _player.setShuffleModeEnabled(true);
    }

    notifyListeners();
  }

  /// Convierte una canción del dispositivo en una fuente reproducible con
  /// metadatos para notificación, pantalla de bloqueo y controles remotos.
  ///
  /// Android y iOS usan estos datos para construir el mini reproductor nativo
  /// del sistema y mantener la información visible fuera de la app.
  AudioSource _buildAudioSource(SongModel song) {
    return AudioSource.file(
      song.data,
      tag: MediaItem(
        id: song.id.toString(),
        title: song.title,
        artist: song.artist ?? 'Artista desconocido',
        album: song.album,
        duration: song.duration == null
            ? null
            : Duration(milliseconds: song.duration!),
      ),
    );
  }

  @override
  /// Libera streams y el reproductor nativo para evitar fugas de recursos.
  void dispose() {
    _positionSubscription.cancel();
    _durationSubscription.cancel();
    _bufferedPositionSubscription.cancel();
    _currentIndexSubscription.cancel();
    _playerStateSubscription.cancel();
    _player.dispose();
    super.dispose();
  }
}
