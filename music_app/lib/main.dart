import 'package:flutter/material.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:provider/provider.dart';

import 'core/services/audio_service.dart';
import 'core/theme/app_theme.dart';
import 'features/player/screens/player_screen.dart';

/// Punto de entrada de la app.
///
/// Inicia el árbol de widgets y deja disponible el estado global del
/// reproductor desde el arranque.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AppBootstrap());
}

/// Espera la integración con el sistema multimedia antes de crear el player.
///
/// Si la inicialización tarda demasiado o falla, la app continúa arrancando para
/// no volver a quedarse congelada en la pantalla de carga.
class AppBootstrap extends StatefulWidget {
  const AppBootstrap({super.key});

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<AppBootstrap> {
  late final Future<void> _bootstrapFuture;

  @override
  void initState() {
    super.initState();
    _bootstrapFuture = _initBackgroundAudio().timeout(
      const Duration(seconds: 4),
      onTimeout: () {
        debugPrint(
          'La inicializacion del audio en segundo plano excedio el tiempo esperado.',
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<void>(
      future: _bootstrapFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: buildLightTheme(),
            darkTheme: buildDarkTheme(),
            home: const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }

        return const MyApp();
      },
    );
  }
}

Future<void> _initBackgroundAudio() async {
  await JustAudioBackground.init(
    androidNotificationChannelId: 'com.example.music_app.channel.audio',
    androidNotificationChannelName: 'Reproduccion de audio',
    androidNotificationChannelDescription:
        'Controles de reproduccion en segundo plano',
    androidNotificationOngoing: true,
    androidStopForegroundOnPause: true,
  );
}

/// Configura la aplicación raíz, el tema visual y la inyección del servicio
/// que administra reproducción y playlists.
class MyApp extends StatelessWidget {
  const MyApp({super.key, this.home});

  final Widget? home;

  @override
  /// Expone [AudioService] a toda la app para que la biblioteca, el mini player
  /// y la pantalla de reproducción compartan el mismo estado.
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeController()..loadPreference(),
        ),
        ChangeNotifierProvider(create: (_) => AudioService()..loadPlaylists()),
      ],
      child: Consumer<ThemeController>(
        builder: (context, themeController, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildLightTheme(),
          darkTheme: buildDarkTheme(),
          themeMode: themeController.themeMode,
          home: home ?? const PlayerScreen(),
        ),
      ),
    );
  }
}
