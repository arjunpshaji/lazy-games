import 'package:flutter/material.dart';
import 'package:lazy_games/providers/player_progress_provider.dart';
import 'package:lazy_games/services/audio_service.dart';
import 'package:lazy_games/theme/app_theme.dart';
import 'package:lazy_games/widgets/quest_ui/quest_button.dart';
import 'package:lazy_games/widgets/quest_ui/quest_frame.dart';
import 'package:lazy_games/widgets/quest_ui/result_popups.dart';
import 'package:provider/provider.dart';

/// Parchment Settings Scroll modal with chunky `ON` / `OFF` toggles (Refs 3, 4, 5).
class SettingsScrollModal extends StatefulWidget {
  const SettingsScrollModal({super.key});

  @override
  State<SettingsScrollModal> createState() => _SettingsScrollModalState();
}

class _SettingsScrollModalState extends State<SettingsScrollModal> {
  @override
  Widget build(BuildContext context) {
    ThemeController? themeCtrl;
    try {
      themeCtrl = context.watch<ThemeController>();
    } catch (_) {}
    final progress = context.read<PlayerProgressProvider>();

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 370),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 18),
              child: ParchmentCard(
                padding: const EdgeInsets.fromLTRB(20, 36, 20, 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _SettingRow(
                      icon: Icons.volume_up_rounded,
                      label: 'Sound FX',
                      value: AudioService.instance.soundEnabled,
                      onChanged: (v) {
                        setState(() => AudioService.instance.soundEnabled = v);
                      },
                    ),
                    const SizedBox(height: 12),
                    _SettingRow(
                      icon: Icons.vibration_rounded,
                      label: 'Haptics',
                      value: AudioService.instance.hapticsEnabled,
                      onChanged: (v) {
                        setState(() => AudioService.instance.hapticsEnabled = v);
                      },
                    ),
                    if (themeCtrl != null) ...[
                      const SizedBox(height: 12),
                      _SettingRow(
                        icon: Icons.dark_mode_rounded,
                        label: 'Dark Wood',
                        value: themeCtrl.isDark,
                        onChanged: (_) => themeCtrl!.toggle(),
                      ),
                    ],
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: QuestButton(
                            label: 'Reset',
                            style: QuestButtonStyle.red,
                            height: 44,
                            onPressed: () {
                              showDialog(
                                context: context,
                                builder: (confirmCtx) => ConfirmParchmentDialog(
                                  title: 'RESET DATA?',
                                  message:
                                      'Clear all XP, coins, stars, and unlocked board skins?',
                                  onNo: () => Navigator.of(confirmCtx).pop(),
                                  onYes: () async {
                                    await progress.resetAllProgress();
                                    if (confirmCtx.mounted) {
                                      Navigator.of(confirmCtx).pop();
                                    }
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: QuestButton(
                            label: 'Save',
                            style: QuestButtonStyle.green,
                            height: 44,
                            onPressed: () => Navigator.of(context).pop(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const RibbonBanner(
              text: 'SETTINGS',
              color: QuestColors.btnBlue,
              shadowColor: QuestColors.btnBlueLip,
              fontSize: 24,
            ),
            Positioned(
              right: -4,
              top: 6,
              child: QuestIconButton(
                icon: Icons.close_rounded,
                style: QuestButtonStyle.red,
                size: 36,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _SettingRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: QuestColors.wellSurface,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: QuestColors.woodOutline, width: 1.5),
          ),
          child: Icon(icon, color: QuestColors.parchmentLight, size: 19),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            label.toUpperCase(),
            style: displayStyle(
              context,
              fontSize: 22,
              color: QuestColors.parchmentInk,
            ),
          ),
        ),
        QuestToggleSwitch(value: value, onChanged: onChanged),
      ],
    );
  }
}
