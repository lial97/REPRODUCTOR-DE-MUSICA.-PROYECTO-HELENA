import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/app_theme.dart';

/// Pantalla simple de configuración e información de la aplicación.
///
/// Por ahora funciona como un panel informativo, pero deja un lugar estable
/// donde agregar preferencias futuras.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const String _appName = 'Helena Music';
  static const String _appVersion = '2.2.0+1';

  @override
  /// Reutiliza colores y fondo de la biblioteca para mantener consistencia
  /// visual en toda la app.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configuracion'),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: DecoratedBox(
        decoration: context.appBackgroundDecoration,
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _ThemeModeCard(palette: palette),
              const SizedBox(height: 12),
              const _SettingsInfoCard(
                label: 'Aplicacion',
                value: _appName,
                icon: Icons.music_note_rounded,
              ),
              SizedBox(height: 12),
              _SettingsInfoCard(
                label: 'Version',
                value: _appVersion,
                icon: Icons.info_outline_rounded,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeModeCard extends StatelessWidget {
  const _ThemeModeCard({required this.palette});

  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final themeController = context.watch<ThemeController>();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tema',
              style: TextStyle(
                color: palette.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Puedes forzar el modo oscuro o dejar que la app siga el sistema.',
              style: TextStyle(color: palette.textSecondary),
            ),
            const SizedBox(height: 8),
            _ThemeOptionTile(
              palette: palette,
              title: 'Modo oscuro',
              subtitle: 'Usa siempre la paleta oscura de la app.',
              selected: themeController.preference == AppThemePreference.dark,
              onTap: () =>
                  themeController.setPreference(AppThemePreference.dark),
            ),
            _ThemeOptionTile(
              palette: palette,
              title: 'Basado en el sistema',
              subtitle: 'Sigue el modo claro u oscuro del dispositivo.',
              selected: themeController.preference == AppThemePreference.system,
              onTap: () =>
                  themeController.setPreference(AppThemePreference.system),
            ),
          ],
        ),
      ),
    );
  }
}

class _ThemeOptionTile extends StatelessWidget {
  const _ThemeOptionTile({
    required this.palette,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final AppPalette palette;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: selected ? palette.surfaceStrong : palette.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: selected ? palette.accent : palette.surfaceBorder,
            ),
          ),
          child: Row(
            children: [
              Icon(
                selected
                    ? Icons.radio_button_checked_rounded
                    : Icons.radio_button_off_rounded,
                color: selected ? palette.accent : palette.textSecondary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: palette.textPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(color: palette.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tarjeta de solo lectura usada para mostrar metadatos de la app dentro de
/// configuración.
class _SettingsInfoCard extends StatelessWidget {
  const _SettingsInfoCard({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  /// Presenta un par etiqueta-valor con icono para futuras secciones de ajustes.
  Widget build(BuildContext context) {
    final palette = context.palette;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: palette.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: palette.accentMuted,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: palette.textPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: palette.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: TextStyle(
                      color: palette.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
