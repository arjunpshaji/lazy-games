import 'package:flutter/material.dart';
import 'package:lazy_games/theme/app_theme.dart';

/// Handcrafted bespoke crest avatar option matching the Carved Walnut & Parchment palette.
class PlayerAvatar {
  final String id;
  final String name;
  final Color bgTop;
  final Color bgBottom;
  final Color iconColor;
  final Color rimColor;
  final IconData icon;

  const PlayerAvatar({
    required this.id,
    required this.name,
    required this.bgTop,
    required this.bgBottom,
    required this.iconColor,
    required this.rimColor,
    required this.icon,
  });
}

const List<PlayerAvatar> kPlayerAvatars = [
  PlayerAvatar(
    id: 'crown_knight',
    name: 'Crown Knight',
    bgTop: Color(0xFF9C382B),
    bgBottom: Color(0xFF5D1D15),
    iconColor: Color(0xFFFFD05A),
    rimColor: Color(0xFFF4B328),
    icon: Icons.workspace_premium_rounded,
  ),
  PlayerAvatar(
    id: 'forest_owl',
    name: 'Forest Owl',
    bgTop: Color(0xFF2E6B52),
    bgBottom: Color(0xFF193C2E),
    iconColor: Color(0xFFF6E0B4),
    rimColor: Color(0xFF74B133),
    icon: Icons.visibility_rounded,
  ),
  PlayerAvatar(
    id: 'brass_fox',
    name: 'Brass Fox',
    bgTop: Color(0xFFD18224),
    bgBottom: Color(0xFF8A4E0D),
    iconColor: Color(0xFFFFF4DC),
    rimColor: Color(0xFFFFCF5E),
    icon: Icons.local_fire_department_rounded,
  ),
  PlayerAvatar(
    id: 'cobalt_dragon',
    name: 'Cobalt Drake',
    bgTop: Color(0xFF2B76A8),
    bgBottom: Color(0xFF174361),
    iconColor: Color(0xFFF6E0B4),
    rimColor: Color(0xFF56B2E8),
    icon: Icons.shield_rounded,
  ),
  PlayerAvatar(
    id: 'plum_mage',
    name: 'Plum Mage',
    bgTop: Color(0xFF7E4AA6),
    bgBottom: Color(0xFF472560),
    iconColor: Color(0xFFFFD05A),
    rimColor: Color(0xFFA06AC9),
    icon: Icons.auto_awesome_rounded,
  ),
  PlayerAvatar(
    id: 'emerald_sage',
    name: 'Emerald Sage',
    bgTop: Color(0xFF3E8762),
    bgBottom: Color(0xFF1E4F37),
    iconColor: Color(0xFFFFF4DC),
    rimColor: Color(0xFF97D152),
    icon: Icons.eco_rounded,
  ),
  PlayerAvatar(
    id: 'ember_wolf',
    name: 'Ember Wolf',
    bgTop: Color(0xFFB8493A),
    bgBottom: Color(0xFF6B241A),
    iconColor: Color(0xFFFFE5B8),
    rimColor: Color(0xFFEB6559),
    icon: Icons.bolt_rounded,
  ),
  PlayerAvatar(
    id: 'golden_cat',
    name: 'Sun Cat',
    bgTop: Color(0xFFC99422),
    bgBottom: Color(0xFF7A560B),
    iconColor: Color(0xFFFFF8E8),
    rimColor: Color(0xFFFFC533),
    icon: Icons.wb_sunny_rounded,
  ),
  PlayerAvatar(
    id: 'teal_kraken',
    name: 'Tide Keeper',
    bgTop: Color(0xFF236E7A),
    bgBottom: Color(0xFF113F47),
    iconColor: Color(0xFFF6E0B4),
    rimColor: Color(0xFF5CC8D7),
    icon: Icons.explore_rounded,
  ),
  PlayerAvatar(
    id: 'slate_golem',
    name: 'Stone Guard',
    bgTop: Color(0xFF556370),
    bgBottom: Color(0xFF2C363F),
    iconColor: Color(0xFFFFD05A),
    rimColor: Color(0xFF8FA3B5),
    icon: Icons.fort_rounded,
  ),
  PlayerAvatar(
    id: 'amber_lion',
    name: 'Guild Lion',
    bgTop: Color(0xFFA66026),
    bgBottom: Color(0xFF5E3310),
    iconColor: Color(0xFFFFD05A),
    rimColor: Color(0xFFE59D42),
    icon: Icons.military_tech_rounded,
  ),
  PlayerAvatar(
    id: 'night_owl',
    name: 'Moon Scholar',
    bgTop: Color(0xFF394270),
    bgBottom: Color(0xFF1E2440),
    iconColor: Color(0xFFF6E0B4),
    rimColor: Color(0xFF8C9EFF),
    icon: Icons.dark_mode_rounded,
  ),
];

PlayerAvatar avatarById(String? id) {
  if (id == null) return kPlayerAvatars.first;
  return kPlayerAvatars.firstWhere(
    (a) => a.id == id,
    orElse: () => kPlayerAvatars.first,
  );
}

/// Framed circular crest widget used in HUD, Profile Setup, and Leaderboard rows.
class AvatarCrest extends StatelessWidget {
  final String avatarId;
  final double size;
  final bool selected;
  final VoidCallback? onTap;

  const AvatarCrest({
    super.key,
    required this.avatarId,
    this.size = 44,
    this.selected = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final av = avatarById(avatarId);
    final widget = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [av.bgTop, av.bgBottom],
        ),
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? QuestColors.starLit : av.rimColor,
          width: selected ? 3.2 : 2.2,
        ),
        boxShadow: [
          BoxShadow(
            color: selected
                ? const Color(0x88FFC533)
                : const Color(0x55000000),
            offset: const Offset(0, 2),
            blurRadius: selected ? 8 : 3,
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(av.icon, color: av.iconColor, size: size * 0.52),
    );

    if (onTap == null) return widget;
    return GestureDetector(onTap: onTap, child: widget);
  }
}
