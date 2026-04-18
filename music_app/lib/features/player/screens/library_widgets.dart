import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../../../core/models/app_playlist.dart';
import '../../../core/services/audio_service.dart';

const accentColor = Color(0xFF26FCD4);
const surfaceColor = Color(0xFFF4FFFD);
const surfaceStrong = Color(0xFFE9FFFA);
const surfaceBorder = Color(0x3326FCD4);
const textPrimary = Color(0xFF10211E);
const textSecondary = Color(0xFF58706B);
const appBackground = BoxDecoration(
  gradient: LinearGradient(
    colors: [Color(0xFFFFFFFF), Color(0xFFF6FFFC), Color(0xFFEFFFFA)],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  ),
);

/// Vista intermedia usada por la UI para representar un grupo de canciones
/// listo para pintar, ya sea por artista o por género.
class SongGroupView {
  const SongGroupView({required this.title, required this.songs});
  final String title;
  final List<SongModel> songs;
}

/// Agrupa canciones por artista usando nombres normalizados para que valores
/// vacíos o desconocidos queden bajo un mismo encabezado legible.
List<SongGroupView> buildArtistGroups(
  List<SongModel> songs,
  List<ArtistModel> artists,
) {
  final byArtist = <String, List<SongModel>>{};
  for (final song in songs) {
    final name = normalizeArtist(song.artist);
    byArtist.putIfAbsent(name, () => []).add(song);
  }
  final names = {
    ...artists.map((a) => normalizeArtist(a.artist)),
    ...byArtist.keys,
  }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return names.map((name) {
    final items = [...(byArtist[name] ?? const <SongModel>[])]
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return SongGroupView(title: name, songs: items);
  }).toList();
}

/// Agrupa canciones por género con el mismo criterio usado en la vista de
/// artistas: una clave estable y canciones ordenadas alfabéticamente.
List<SongGroupView> buildGenreGroups(
  List<SongModel> songs,
  List<GenreModel> genres,
) {
  final byGenre = <String, List<SongModel>>{};
  for (final song in songs) {
    final name = normalizeGenre(song.genre);
    byGenre.putIfAbsent(name, () => []).add(song);
  }
  final names = {
    ...genres.map((g) => normalizeGenre(g.genre)),
    ...byGenre.keys,
  }.toList()..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
  return names.map((name) {
    final items = [...(byGenre[name] ?? const <SongModel>[])]
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return SongGroupView(title: name, songs: items);
  }).toList();
}

/// Traduce valores nulos o marcados como desconocidos por Android a una etiqueta
/// consistente para la interfaz.
String normalizeArtist(String? artist) {
  final trimmed = artist?.trim() ?? '';
  return trimmed.isEmpty || trimmed == '<unknown>'
      ? 'Artista desconocido'
      : trimmed;
}

/// Evita mostrar géneros vacíos en la UI y unifica la etiqueta de fallback.
String normalizeGenre(String? genre) {
  final trimmed = genre?.trim() ?? '';
  return trimmed.isEmpty ? 'Sin genero' : trimmed;
}

/// Barra de tabs reutilizable para alternar entre pistas, artistas, géneros y
/// playlists.
class LibraryTabs extends StatelessWidget {
  const LibraryTabs({super.key});
  @override
  /// Define una apariencia visual consistente para toda la navegación interna de
  /// la biblioteca.
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: surfaceBorder),
      ),
      child: TabBar(
        isScrollable: true,
        tabAlignment: TabAlignment.start,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        labelPadding: const EdgeInsets.symmetric(horizontal: 20),
        indicatorSize: TabBarIndicatorSize.tab,
        dividerColor: Colors.transparent,
        labelColor: textPrimary,
        unselectedLabelColor: textSecondary,
        indicator: BoxDecoration(
          color: surfaceStrong,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: surfaceBorder),
        ),
        tabs: const [
          Tab(text: 'Pistas'),
          Tab(text: 'Artistas'),
          Tab(text: 'Generos'),
          Tab(text: 'Listas de reproduccion'),
        ],
      ),
    );
  }
}

/// Tab de canciones individuales.
///
/// Mezcla buscador y listado en un solo `ListView` para que ambos participen del
/// mismo scroll y del gesto de refresco.
class TracksTab extends StatelessWidget {
  const TracksTab({
    super.key,
    required this.songs,
    required this.controller,
    required this.onChanged,
    required this.onClear,
    required this.onSongTap,
    required this.onSongMore,
    required this.onRefresh,
  });

  final List<SongModel> songs;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  final ValueChanged<int> onSongTap;
  final ValueChanged<SongModel> onSongMore;
  final Future<void> Function() onRefresh;

  @override
  /// Muestra el buscador arriba y luego la lista filtrada; si no hay resultados
  /// mantiene visible la barra de búsqueda y un estado vacío.
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: accentColor,
      onRefresh: onRefresh,
      child: Scrollbar(
        interactive: true,
        thumbVisibility: true,
        radius: const Radius.circular(999),
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
          itemCount: songs.isEmpty ? 2 : songs.length + 1,
          separatorBuilder: (_, index) => index == 0
              ? const SizedBox(height: 12)
              : const SizedBox(height: 6),
          itemBuilder: (context, index) {
            if (index == 0) {
              return SearchBarCard(
                controller: controller,
                onChanged: onChanged,
                onClear: onClear,
              );
            }
            if (songs.isEmpty) {
              return const EmptyStateCard(
                message: 'No se encontraron canciones con esa busqueda.',
              );
            }
            final song = songs[index - 1];
            return SongTileCard(
              song: song,
              onTap: () => onSongTap(index - 1),
              onMore: () => onSongMore(song),
            );
          },
        ),
      ),
    );
  }
}

/// Tab genérico para vistas agrupadas como artistas y géneros.
class GroupTab extends StatelessWidget {
  const GroupTab({
    super.key,
    required this.groups,
    required this.emptyMessage,
    required this.onPlayGroup,
    required this.onSongTap,
    required this.onSongMore,
    required this.onRefresh,
  });

  final List<SongGroupView> groups;
  final String emptyMessage;
  final ValueChanged<List<SongModel>> onPlayGroup;
  final void Function(List<SongModel>, int) onSongTap;
  final ValueChanged<SongModel> onSongMore;
  final Future<void> Function() onRefresh;

  @override
  /// Filtra grupos vacíos antes de pintar para que la UI solo muestre secciones
  /// que realmente tienen canciones reproducibles.
  Widget build(BuildContext context) {
    final visible = groups.where((group) => group.songs.isNotEmpty).toList();
    return RefreshIndicator(
      color: accentColor,
      onRefresh: onRefresh,
      child: Scrollbar(
        interactive: true,
        thumbVisibility: true,
        radius: const Radius.circular(999),
        child: visible.isEmpty
            ? ListView(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 120),
                children: [EmptyStateCard(message: emptyMessage)],
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                itemCount: visible.length,
                separatorBuilder: (_, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final group = visible[index];
                  return GroupCard(
                    group: group,
                    onPlayAll: () => onPlayGroup(group.songs),
                    onSongTap: (songIndex) => onSongTap(group.songs, songIndex),
                    onSongMore: onSongMore,
                  );
                },
              ),
      ),
    );
  }
}

/// Tab encargado de listar y administrar playlists creadas por el usuario.
class PlaylistsTab extends StatelessWidget {
  const PlaylistsTab({
    super.key,
    required this.librarySongs,
    required this.onCreatePlaylist,
    required this.onPlayPlaylist,
    required this.onRefresh,
  });

  final List<SongModel> librarySongs;
  final Future<void> Function([SongModel?]) onCreatePlaylist;
  final Future<void> Function(AppPlaylist) onPlayPlaylist;
  final Future<void> Function() onRefresh;

  @override
  /// Escucha a [AudioService] porque las playlists cambian sin recargar la
  /// biblioteca del dispositivo.
  Widget build(BuildContext context) {
    return Consumer<AudioService>(
      builder: (context, audioService, _) {
        final playlists = audioService.userPlaylists;
        return RefreshIndicator(
          color: accentColor,
          onRefresh: onRefresh,
          child: Scrollbar(
            interactive: true,
            thumbVisibility: true,
            radius: const Radius.circular(999),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
              children: [
                FilledButton.icon(
                  onPressed: () => onCreatePlaylist(),
                  style: FilledButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Crear lista de reproduccion'),
                ),
                const SizedBox(height: 16),
                if (playlists.isEmpty)
                  const EmptyStateCard(
                    message:
                        'Todavia no has creado listas de reproduccion. Crea una para agrupar tus canciones favoritas.',
                  )
                else
                  ...playlists.map((playlist) {
                    final songs = audioService.songsForPlaylist(
                      playlist,
                      librarySongs,
                    );
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: PlaylistListTileCard(
                        playlist: playlist,
                        songCount: songs.length,
                        duration: audioService.durationForSongs(songs),
                        onTap: () => onPlayPlaylist(playlist),
                        onDelete: () =>
                            audioService.deletePlaylist(playlist.id),
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// Campo de búsqueda con estilo de tarjeta para la biblioteca.
class SearchBarCard extends StatelessWidget {
  const SearchBarCard({
    super.key,
    required this.controller,
    required this.onChanged,
    required this.onClear,
  });
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final VoidCallback onClear;
  @override
  /// Expone limpiar y cambio de texto desde arriba para que el estado siga
  /// viviendo en la pantalla principal.
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: surfaceBorder),
      ),
      child: TextField(
        controller: controller,
        onChanged: onChanged,
        style: const TextStyle(color: textPrimary),
        cursorColor: accentColor,
        decoration: InputDecoration(
          hintText: 'Buscar por titulo, artista o genero',
          hintStyle: const TextStyle(color: textSecondary),
          prefixIcon: const Icon(Icons.search_rounded, color: textSecondary),
          suffixIcon: controller.text.isEmpty
              ? null
              : IconButton(
                  onPressed: onClear,
                  icon: const Icon(Icons.close_rounded, color: textSecondary),
                ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 13,
          ),
        ),
      ),
    );
  }
}

/// Tarjeta individual de canción en la biblioteca.
class SongTileCard extends StatelessWidget {
  const SongTileCard({
    super.key,
    required this.song,
    required this.onTap,
    required this.onMore,
  });
  final SongModel song;
  final VoidCallback onTap;
  final VoidCallback onMore;
  @override
  /// Usa `select` para reconstruirse solo cuando cambia si esta canción es la
  /// activa o si está reproduciéndose, reduciendo renders innecesarios.
  Widget build(BuildContext context) {
    final audioState = context
        .select<AudioService, ({bool isActive, bool isPlaying})>(
          (audioService) => (
            isActive: audioService.isCurrentSong(song.id),
            isPlaying: audioService.isPlaying,
          ),
        );

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: audioState.isActive ? surfaceStrong : surfaceColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: audioState.isActive
                  ? accentColor.withValues(alpha: 0.45)
                  : surfaceBorder,
            ),
          ),
          child: Row(
            children: [
              Hero(
                tag: 'artwork-${song.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: QueryArtworkWidget(
                    id: song.id,
                    type: ArtworkType.AUDIO,
                    artworkHeight: 58,
                    artworkWidth: 58,
                    keepOldArtwork: true,
                    nullArtworkWidget: Container(
                      width: 58,
                      height: 58,
                      color: surfaceStrong,
                      child: const Icon(
                        Icons.graphic_eq_rounded,
                        color: textSecondary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      song.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: audioState.isActive ? accentColor : textPrimary,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      song.artist ?? 'Artista desconocido',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textSecondary,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              if (audioState.isActive)
                Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: accentColor.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    audioState.isPlaying
                        ? Icons.equalizer_rounded
                        : Icons.pause_circle_outline_rounded,
                    color: textPrimary,
                    size: 20,
                  ),
                )
              else
                IconButton(
                  onPressed: onMore,
                  icon: const Icon(
                    Icons.more_vert_rounded,
                    color: textSecondary,
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta resumen para un artista o género, con reproducción total y una vista
/// previa de sus primeras canciones.
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.group,
    required this.onPlayAll,
    required this.onSongTap,
    required this.onSongMore,
  });
  final SongGroupView group;
  final VoidCallback onPlayAll;
  final ValueChanged<int> onSongTap;
  final ValueChanged<SongModel> onSongMore;
  @override
  /// Limita la vista previa a cuatro pistas para mantener la tarjeta compacta
  /// sin impedir reproducir el grupo completo.
  Widget build(BuildContext context) {
    final preview = group.songs.take(4).toList();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${group.songs.length} canciones',
                        style: const TextStyle(color: textSecondary),
                      ),
                    ],
                  ),
                ),
                FilledButton.icon(
                  onPressed: onPlayAll,
                  style: FilledButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.black,
                  ),
                  icon: const Icon(Icons.play_arrow_rounded),
                  label: const Text('Reproducir'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...List.generate(preview.length, (index) {
              final song = preview[index];
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == preview.length - 1 ? 0 : 8,
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () => onSongTap(index),
                    borderRadius: BorderRadius.circular(18),
                    child: Ink(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceStrong,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  song.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: textPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  song.artist ?? 'Artista desconocido',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => onSongMore(song),
                            icon: const Icon(
                              Icons.more_horiz_rounded,
                              color: textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        ),
      ),
    );
  }
}

/// Tarjeta resumida de playlist con acceso rápido para reproducirla o borrarla.
class PlaylistListTileCard extends StatelessWidget {
  const PlaylistListTileCard({
    super.key,
    required this.playlist,
    required this.songCount,
    required this.duration,
    required this.onTap,
    required this.onDelete,
  });
  final AppPlaylist playlist;
  final int songCount;
  final Duration duration;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  @override
  /// Expone métricas básicas de la playlist sin resolver otra pantalla.
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surfaceColor,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: surfaceBorder),
          ),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: accentColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(
                  Icons.queue_music_rounded,
                  color: textPrimary,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      playlist.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$songCount canciones - ${formatDuration(duration)}',
                      style: const TextStyle(color: textSecondary),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: onDelete,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Hoja modal para crear playlists seleccionando varias canciones de la
/// biblioteca actual.
class CreatePlaylistSheet extends StatefulWidget {
  const CreatePlaylistSheet({
    super.key,
    required this.songs,
    this.preselectedSongId,
  });
  final List<SongModel> songs;
  final int? preselectedSongId;
  @override
  State<CreatePlaylistSheet> createState() => _CreatePlaylistSheetState();
}

class _CreatePlaylistSheetState extends State<CreatePlaylistSheet> {
  final TextEditingController _nameController = TextEditingController();
  late final Set<int> _selectedSongIds;

  @override
  /// Si la hoja se abrió desde una canción concreta, la deja marcada para
  /// reducir pasos al usuario.
  void initState() {
    super.initState();
    _selectedSongIds = {
      if (widget.preselectedSongId != null) widget.preselectedSongId!,
    };
  }

  @override
  /// Libera el controlador del nombre de la playlist.
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  /// Adapta el padding al teclado para que el botón de guardar siga accesible
  /// cuando el usuario escribe el nombre de la playlist.
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final bottomInset = mediaQuery.viewInsets.bottom;

    return SafeArea(
      top: false,
      child: AnimatedPadding(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: mediaQuery.size.height * 0.78,
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: Colors.black12,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Crear playlist',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: textPrimary,
                        ),
                      ),
                      const SizedBox(height: 14),
                      TextField(
                        controller: _nameController,
                        decoration: InputDecoration(
                          hintText: 'Nombre de la playlist',
                          filled: true,
                          fillColor: surfaceColor,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(18),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Selecciona canciones',
                        style: TextStyle(color: textSecondary),
                      ),
                      const SizedBox(height: 8),
                      Expanded(
                        child: ListView.separated(
                          padding: const EdgeInsets.only(bottom: 12),
                          itemCount: widget.songs.length,
                          separatorBuilder: (_, index) =>
                              const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final song = widget.songs[index];
                            final selected = _selectedSongIds.contains(song.id);
                            return CheckboxListTile(
                              value: selected,
                              activeColor: accentColor,
                              contentPadding: EdgeInsets.zero,
                              title: Text(
                                song.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              subtitle: Text(
                                song.artist ?? 'Artista desconocido',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              onChanged: (_) => setState(
                                () => selected
                                    ? _selectedSongIds.remove(song.id)
                                    : _selectedSongIds.add(song.id),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _selectedSongIds.isEmpty
                        ? null
                        : () async {
                            final audioService = context.read<AudioService>();
                            final navigator = Navigator.of(context);
                            await audioService.createPlaylist(
                              name: _nameController.text,
                              songIds: _selectedSongIds.toList(),
                            );
                            if (!mounted) return;
                            navigator.pop();
                          },
                    style: FilledButton.styleFrom(
                      backgroundColor: accentColor,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                    icon: const Icon(Icons.check_rounded),
                    label: const Text('Guardar playlist'),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Muestra acciones contextuales para una canción.
///
/// La hoja usa el estado de [AudioService] para listar playlists existentes y
/// agregar la pista elegida sin salir de la biblioteca.
Future<void> showSongActionsSheet({
  required BuildContext context,
  required SongModel song,
  required Future<void> Function() onCreatePlaylist,
}) async {
  final audioService = context.read<AudioService>();
  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: const Color(0xFFFBFFFE),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (sheetContext) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              song.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              song.artist ?? 'Artista desconocido',
              style: const TextStyle(color: textSecondary),
            ),
            const SizedBox(height: 20),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.playlist_add_rounded,
                color: textPrimary,
              ),
              title: const Text('Crear nueva playlist con esta cancion'),
              onTap: () async {
                Navigator.pop(sheetContext);
                await onCreatePlaylist();
              },
            ),
            if (audioService.userPlaylists.isNotEmpty)
              ...audioService.userPlaylists.map(
                (playlist) => ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.library_music_rounded,
                    color: textPrimary,
                  ),
                  title: Text('Agregar a ${playlist.name}'),
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await audioService.addSongToPlaylist(
                      playlistId: playlist.id,
                      songId: song.id,
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

/// Tarjeta de estado vacío reutilizable para biblioteca, búsqueda y playlists.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({super.key, required this.message});
  final String message;
  @override
  /// Centraliza la presentación de mensajes vacíos para no repetir estilos en
  /// cada tab.
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 86,
              height: 86,
              decoration: const BoxDecoration(
                color: surfaceStrong,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.library_music_rounded,
                size: 42,
                color: textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: textSecondary, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

/// Convierte una duración a texto legible para la UI.
///
/// Usa `HH:MM:SS` cuando hay horas y `MM:SS` para pistas o playlists cortas.
String formatDuration(Duration duration) {
  final hours = duration.inHours;
  final minutes = duration.inMinutes.remainder(60);
  final seconds = duration.inSeconds.remainder(60);
  String twoDigits(int value) => value.toString().padLeft(2, '0');
  if (hours > 0) {
    return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
  return '${twoDigits(duration.inMinutes)}:${twoDigits(seconds)}';
}
