import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../screens/player_controls.dart';

/// Reproductor compacto fijo al pie de la biblioteca.
///
/// Sirve como resumen persistente de la reproducción actual y como acceso rápido
/// a la pantalla completa de controles.
class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  /// Solo se muestra cuando existe una canción activa; fuera de ese caso no
  /// ocupa espacio en el layout principal.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Consumer<AudioService>(
      builder: (context, audioService, _) {
        final song = audioService.currentSong;
        if (song == null) {
          return const SizedBox.shrink();
        }

        final progress = audioService.progress.clamp(0.0, 1.0);

        return AnimatedSlide(
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          offset: const Offset(0, 0),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: LinearGradient(
                      colors: [palette.miniPlayerStart, palette.miniPlayerEnd],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    border: Border.all(color: palette.miniPlayerBorder),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x33000000),
                        blurRadius: 18,
                        offset: Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Stack(
                        children: [
                          LinearProgressIndicator(
                            value: audioService.bufferedProgress.clamp(
                              0.0,
                              1.0,
                            ),
                            minHeight: 4,
                            backgroundColor: Colors.white10,
                            valueColor: AlwaysStoppedAnimation(
                              palette.miniPlayerBuffered,
                            ),
                          ),
                          LinearProgressIndicator(
                            value: progress.isNaN ? 0 : progress,
                            minHeight: 4,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation(
                              palette.miniPlayerProgress,
                            ),
                          ),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: InkWell(
                                borderRadius: BorderRadius.circular(18),
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => const PlayerControls(),
                                    ),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    children: [
                                      _MiniArtwork(songId: song.id),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              song.title,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w700,
                                                color: palette
                                                    .miniPlayerPrimaryIcon,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              song.artist ??
                                                  'Artista desconocido',
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: palette
                                                    .miniPlayerSecondaryIcon,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            IconButton(
                              tooltip: 'Anterior',
                              onPressed: audioService.hasPrevious
                                  ? audioService.previous
                                  : null,
                              color: palette.miniPlayerSecondaryIcon,
                              disabledColor: Colors.white24,
                              icon: const Icon(Icons.skip_previous_rounded),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 220),
                              child: IconButton.filled(
                                key: ValueKey(audioService.isPlaying),
                                tooltip: audioService.isPlaying
                                    ? 'Pausar'
                                    : 'Reproducir',
                                style: IconButton.styleFrom(
                                  backgroundColor:
                                      palette.miniPlayerButtonBackground,
                                  foregroundColor:
                                      palette.miniPlayerButtonForeground,
                                ),
                                onPressed: audioService.togglePlayback,
                                icon: Icon(
                                  audioService.isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                ),
                              ),
                            ),
                            IconButton(
                              tooltip: 'Siguiente',
                              onPressed: audioService.hasNext
                                  ? audioService.next
                                  : null,
                              color: palette.miniPlayerSecondaryIcon,
                              disabledColor: Colors.white24,
                              icon: const Icon(Icons.skip_next_rounded),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Miniatura de portada reutilizada por el mini player.
class _MiniArtwork extends StatelessWidget {
  const _MiniArtwork({required this.songId});

  final int songId;

  @override
  /// Reusa el mismo `Hero` del reproductor completo para que la transición entre
  /// ambas pantallas se sienta continua.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Hero(
      tag: 'artwork-$songId',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: QueryArtworkWidget(
          id: songId,
          type: ArtworkType.AUDIO,
          size: 700,
          quality: 100,
          artworkBorder: BorderRadius.zero,
          artworkFit: BoxFit.cover,
          artworkQuality: FilterQuality.high,
          nullArtworkWidget: Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: palette.surfaceStrong,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              Icons.music_note_rounded,
              color: palette.miniPlayerPrimaryIcon,
            ),
          ),
          artworkHeight: 52,
          artworkWidth: 52,
          keepOldArtwork: true,
        ),
      ),
    );
  }
}
