import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:provider/provider.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';

/// Pantalla de reproducción completa.
///
/// Muestra la canción activa, el progreso, la cola inmediata y controles para
/// navegar dentro de la playlist actual administrada por [AudioService].
class PlayerControls extends StatelessWidget {
  const PlayerControls({super.key});

  @override
  /// Reacciona directamente al estado del servicio de audio para reflejar
  /// posición, buffer, canción actual y botones disponibles.
  Widget build(BuildContext context) {
    final palette = context.palette;
    final accentColor = palette.accent;
    final surfaceColor = palette.surface;
    final textPrimary = palette.textPrimary;
    final textSecondary = palette.textSecondary;

    return Consumer<AudioService>(
      builder: (context, audioService, _) {
        final song = audioService.currentSong;
        if (song == null) {
          return Scaffold(
            body: Center(
              child: Text(
                'No hay ninguna cancion seleccionada.',
                style: TextStyle(color: palette.textPrimary),
              ),
            ),
          );
        }

        final sliderMax = audioService.duration.inSeconds > 0
            ? audioService.duration.inSeconds.toDouble()
            : 1.0;
        final sliderValue = audioService.position.inSeconds
            .clamp(0, sliderMax.toInt())
            .toDouble();
        final bufferedValue = audioService.bufferedProgress.clamp(0.0, 1.0);
        final nextSong = audioService.nextSong;

        return Scaffold(
          body: DecoratedBox(
            decoration: context.appBackgroundDecoration,
            child: SafeArea(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final artworkSize = constraints.maxHeight < 760
                      ? 210.0
                      : constraints.maxWidth > 420
                      ? 280.0
                      : 238.0;

                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 16),
                    child: SizedBox(
                      height: constraints.maxHeight,
                      child: Column(
                        children: [
                          Row(
                            children: [
                              IconButton(
                                onPressed: () => Navigator.pop(context),
                                icon: Icon(
                                  Icons.keyboard_arrow_down_rounded,
                                  color: textPrimary,
                                ),
                              ),
                              Expanded(
                                child: Text(
                                  'Reproduciendo ahora',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.3,
                                    color: textPrimary,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: audioService.isShuffleEnabled
                                    ? 'Desactivar aleatorio'
                                    : 'Activar aleatorio',
                                onPressed: audioService.toggleShuffleMode,
                                icon: Icon(
                                  Icons.shuffle_rounded,
                                  color: audioService.isShuffleEnabled
                                      ? accentColor
                                      : textSecondary,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 280),
                            curve: Curves.easeOutCubic,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(34),
                              gradient: LinearGradient(
                                colors: [
                                  palette.playerShellStart,
                                  palette.playerShellEnd,
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              border: Border.all(color: palette.surfaceBorder),
                              boxShadow: [
                                BoxShadow(
                                  color: palette.playerShadow,
                                  blurRadius: 24,
                                  offset: Offset(0, 12),
                                ),
                              ],
                            ),
                            child: Hero(
                              tag: 'artwork-${song.id}',
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(24),
                                child: QueryArtworkWidget(
                                  id: song.id,
                                  type: ArtworkType.AUDIO,
                                  size: 1000,
                                  quality: 100,
                                  artworkHeight: artworkSize,
                                  artworkWidth: artworkSize,
                                  artworkFit: BoxFit.cover,
                                  artworkQuality: FilterQuality.high,
                                  keepOldArtwork: true,
                                  nullArtworkWidget: Container(
                                    width: artworkSize,
                                    height: artworkSize,
                                    decoration: BoxDecoration(
                                      color: surfaceColor,
                                      borderRadius: BorderRadius.circular(24),
                                    ),
                                    child: Icon(
                                      Icons.album_rounded,
                                      size: 82,
                                      color: textSecondary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              audioService.isPlaying
                                  ? 'En reproduccion'
                                  : 'En pausa',
                              style: TextStyle(
                                color: accentColor,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            song.title,
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: textPrimary,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            song.artist ?? 'Artista desconocido',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: textSecondary,
                              fontSize: 15,
                            ),
                          ),
                          const SizedBox(height: 18),
                          SliderTheme(
                            data: SliderTheme.of(context).copyWith(
                              activeTrackColor: accentColor,
                              inactiveTrackColor: palette.surfaceStrong,
                              thumbColor: accentColor,
                              overlayColor: palette.accentMuted,
                              trackHeight: 4,
                              thumbShape: const RoundSliderThumbShape(
                                enabledThumbRadius: 7,
                              ),
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Positioned.fill(
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                    ),
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionallySizedBox(
                                        alignment: Alignment.centerLeft,
                                        widthFactor: bufferedValue.isNaN
                                            ? 0
                                            : bufferedValue,
                                        child: Container(
                                          height: 4,
                                          decoration: BoxDecoration(
                                            color: palette.playerBuffered,
                                            borderRadius: BorderRadius.circular(
                                              999,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Slider(
                                  min: 0,
                                  max: sliderMax,
                                  value: sliderValue,
                                  onChanged: (value) {
                                    audioService.seek(
                                      Duration(seconds: value.toInt()),
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _formatTime(audioService.position),
                                style: TextStyle(color: textSecondary),
                              ),
                              Text(
                                _formatTime(audioService.duration),
                                style: TextStyle(color: textSecondary),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _ControlButton(
                                icon: Icons.skip_previous_rounded,
                                size: 34,
                                onPressed: audioService.hasPrevious
                                    ? audioService.previous
                                    : null,
                              ),
                              const SizedBox(width: 14),
                              Container(
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: accentColor,
                                  boxShadow: [
                                    BoxShadow(
                                      color: accentColor.withValues(
                                        alpha: 0.24,
                                      ),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                  ],
                                ),
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 220),
                                  child: IconButton(
                                    key: ValueKey(audioService.isPlaying),
                                    padding: const EdgeInsets.all(20),
                                    iconSize: 42,
                                    color: Colors.black,
                                    onPressed: audioService.togglePlayback,
                                    icon: Icon(
                                      audioService.isPlaying
                                          ? Icons.pause_rounded
                                          : Icons.play_arrow_rounded,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              _ControlButton(
                                icon: Icons.skip_next_rounded,
                                size: 34,
                                onPressed: audioService.hasNext
                                    ? audioService.next
                                    : null,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: surfaceColor,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: palette.surfaceBorder),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: palette.accentMuted,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Icon(
                                    Icons.queue_music_rounded,
                                    color: accentColor,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        audioService.isShuffleEnabled
                                            ? 'Siguiente aleatoria'
                                            : 'Siguiente cancion',
                                        style: TextStyle(
                                          color: textSecondary,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        nextSong?.title ??
                                            'No hay mas canciones en la cola',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: textPrimary,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  nextSong == null
                                      ? '--:--'
                                      : _formatTime(
                                          nextSong.duration == null
                                              ? Duration.zero
                                              : Duration(
                                                  milliseconds:
                                                      nextSong.duration!,
                                                ),
                                        ),
                                  style: TextStyle(
                                    color: textSecondary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }

  /// Formatea tiempos del reproductor para el slider y la tarjeta de siguiente
  /// canción.
  String _formatTime(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    String twoDigits(int value) => value.toString().padLeft(2, '0');

    if (hours > 0) {
      return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
    }

    return '${twoDigits(duration.inMinutes)}:${twoDigits(seconds)}';
  }
}

/// Botón compacto reutilizable para acciones de salto anterior y siguiente.
class _ControlButton extends StatelessWidget {
  const _ControlButton({
    required this.icon,
    required this.size,
    required this.onPressed,
  });

  final IconData icon;
  final double size;
  final VoidCallback? onPressed;

  @override
  /// Mantiene consistencia visual y deja que el estado deshabilitado venga
  /// directamente del servicio de audio.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return IconButton(
      iconSize: size,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        foregroundColor: palette.textPrimary,
        disabledForegroundColor: Theme.of(context).brightness == Brightness.dark
            ? Colors.white24
            : Colors.black26,
      ),
      icon: Icon(icon),
    );
  }
}
