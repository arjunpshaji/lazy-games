import 'package:flutter/foundation.dart';
import 'package:games_services/games_services.dart';

/// Cross-platform wrapper for Google Play Games Services (Android) & Game Center (iOS).
/// Gracefully no-ops on Web/Desktop so builds stay green everywhere.
class PlayGamesService {
  PlayGamesService._();
  static final PlayGamesService instance = PlayGamesService._();

  // Replace these placeholder IDs with your Google Play Console / App Store Connect IDs
  static const String androidTotalXpLeaderboardId = 'REPLACE_WITH_PLAY_GAMES_XP_BOARD_ID';
  static const String iosTotalXpLeaderboardId = 'REPLACE_WITH_GAME_CENTER_XP_BOARD_ID';

  static const Map<String, (String android, String ios)> _achievementIds = {
    'first_win': ('REPLACE_ACH_FIRST_WIN', 'first_win'),
    'three_star': ('REPLACE_ACH_THREE_STAR', 'three_star'),
    'five_wins': ('REPLACE_ACH_FIVE_WINS', 'five_wins'),
    'daily_spinner': ('REPLACE_ACH_DAILY_SPIN', 'daily_spinner'),
    'skin_collector': ('REPLACE_ACH_SKIN_COLLECTOR', 'skin_collector'),
    'streak_3': ('REPLACE_ACH_STREAK_3', 'streak_3'),
    'multiplayer_champ': ('REPLACE_ACH_MULTIPLAYER', 'multiplayer_champ'),
    'level_5': ('REPLACE_ACH_LEVEL_5', 'level_5'),
  };

  bool _signedIn = false;
  String? _playerName;
  String? _playerId;

  bool get isPlatformSupported =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  bool get isSignedIn => _signedIn;
  String? get playerName => _playerName;
  String? get playerId => _playerId;

  Future<bool> signIn() async {
    if (!isPlatformSupported) return false;
    try {
      await GameAuth.signIn();
      final player = await GameAuth.player.first;
      if (player != null) {
        _signedIn = true;
        _playerName = player.displayName;
        _playerId = player.playerID;
        return true;
      }
      return false;
    } catch (e) {
      debugPrint('[PlayGamesService] signIn unavailable: $e');
      return false;
    }
  }

  Future<void> submitTotalXp(int totalXp) async {
    if (!isPlatformSupported || !_signedIn) return;
    if (androidTotalXpLeaderboardId.startsWith('REPLACE_')) return;
    try {
      await Leaderboards.submitScore(
        score: Score(
          androidLeaderboardID: androidTotalXpLeaderboardId,
          iOSLeaderboardID: iosTotalXpLeaderboardId,
          value: totalXp,
        ),
      );
    } catch (e) {
      debugPrint('[PlayGamesService] submitScore failed: $e');
    }
  }

  Future<void> unlockAchievement(String localAchievementId) async {
    if (!isPlatformSupported || !_signedIn) return;
    final ids = _achievementIds[localAchievementId];
    if (ids == null || ids.$1.startsWith('REPLACE_')) return;
    try {
      await Achievements.unlock(
        achievement: Achievement(androidID: ids.$1, iOSID: ids.$2),
      );
    } catch (e) {
      debugPrint('[PlayGamesService] unlockAchievement failed: $e');
    }
  }

  Future<void> showNativeLeaderboards() async {
    if (!isPlatformSupported || !_signedIn) return;
    try {
      await Leaderboards.showLeaderboards(
        androidLeaderboardID: androidTotalXpLeaderboardId,
        iOSLeaderboardID: iosTotalXpLeaderboardId,
      );
    } catch (e) {
      debugPrint('[PlayGamesService] showLeaderboards failed: $e');
    }
  }

  Future<void> showNativeAchievements() async {
    if (!isPlatformSupported || !_signedIn) return;
    try {
      await Achievements.showAchievements();
    } catch (e) {
      debugPrint('[PlayGamesService] showAchievements failed: $e');
    }
  }
}
