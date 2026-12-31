import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:lazy_games/models/player_progress.dart';
import 'package:lazy_games/services/play_games_service.dart';
import 'package:lazy_games/services/supabase_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

enum CloudSyncStatus { local, syncing, synced, error }

/// Persistent offline-first gamification engine:
/// Local `shared_preferences` cache + background Supabase sync (`profiles` + `game_progress`)
/// + Play Games Services achievement/leaderboard hooks + Profile & Avatar state.
class PlayerProgressProvider extends ChangeNotifier {
  static const String _storageKey = 'lazy_games_quest_progress_v1';

  String _username = 'Adventurer';
  String _avatarId = 'crown_knight';
  bool _profileSetupDone = false;
  String? _playGamesId;
  String? _playGamesName;

  int _totalXp = 0;
  int _coins = 100;
  int _currentStreak = 1;
  int _bestStreak = 1;
  String? _lastPlayDate;
  String? _lastSpinDate;

  int _hints = 3;
  int _undos = 3;
  int _skips = 1;

  String _activeSkinId = 'walnut';
  Set<String> _ownedSkins = {'walnut'};
  Set<String> _unlockedAchievements = {};
  Map<String, GameProgressRecord> _gameRecords = {};

  CloudSyncStatus _syncStatus = CloudSyncStatus.local;
  bool _loaded = false;
  bool _testMode = false;
  StreamSubscription<AuthState>? _authSub;
  Timer? _syncDebounce;

  PlayerProgressProvider() {
    _load();
    _attachAuthListener();
  }

  /// Isolated constructor for unit & widget tests (no network/storage calls).
  @visibleForTesting
  PlayerProgressProvider.seeded({
    String username = 'Adventurer',
    String avatarId = 'crown_knight',
    bool profileSetupDone = true,
    int totalXp = 0,
    int coins = 100,
    int hints = 3,
    int undos = 3,
    int skips = 1,
    int currentStreak = 1,
    String? lastSpinDate,
  })  : _username = username,
        _avatarId = avatarId,
        _profileSetupDone = profileSetupDone,
        _totalXp = totalXp,
        _coins = coins,
        _hints = hints,
        _undos = undos,
        _skips = skips,
        _currentStreak = currentStreak,
        _bestStreak = currentStreak,
        _lastSpinDate = lastSpinDate,
        _loaded = true,
        _testMode = true;

  @override
  void dispose() {
    _authSub?.cancel();
    _syncDebounce?.cancel();
    super.dispose();
  }

  void _attachAuthListener() {
    try {
      _authSub = SupabaseService.instance.onAuthStateChange.listen((data) {
        if (data.event == AuthChangeEvent.signedIn ||
            data.event == AuthChangeEvent.tokenRefreshed ||
            data.event == AuthChangeEvent.userUpdated) {
          syncFromCloud();
        }
        notifyListeners();
      });
    } catch (_) {
      // Supabase may not be initialized in unit tests.
    }
  }

  bool get isLoaded => _loaded;
  String get username => _username;
  String get avatarId => _avatarId;
  bool get profileSetupDone => _profileSetupDone;
  String? get playGamesId => _playGamesId;
  String? get playGamesName => _playGamesName;
  CloudSyncStatus get syncStatus => _syncStatus;

  int get totalXp => _totalXp;
  int get coins => _coins;
  int get currentStreak => _currentStreak;
  int get bestStreak => _bestStreak;
  int get hints => _hints;
  int get undos => _undos;
  int get skips => _skips;
  String get activeSkinId => _activeSkinId;
  Set<String> get ownedSkins => Set.unmodifiable(_ownedSkins);
  Set<String> get unlockedAchievements => Set.unmodifiable(_unlockedAchievements);

  BoardSkin get activeSkin => kBoardSkins.firstWhere(
        (s) => s.id == _activeSkinId,
        orElse: () => kBoardSkins.first,
      );

  int get totalWins => _gameRecords.values.fold(0, (sum, r) => sum + r.wins);
  int get totalStarsEarned =>
      _gameRecords.values.fold(0, (sum, r) => sum + r.totalStars);

  static int xpRequiredForLevel(int level) {
    if (level <= 1) return 0;
    int sum = 0;
    for (int l = 1; l < level; l++) {
      sum += (100 * l + 25 * math.pow(l - 1, 1.4)).round();
    }
    return sum;
  }

  int get playerLevel {
    int lvl = 1;
    while (lvl < 99 && _totalXp >= xpRequiredForLevel(lvl + 1)) {
      lvl++;
    }
    return lvl;
  }

  int get xpIntoCurrentLevel =>
      (_totalXp - xpRequiredForLevel(playerLevel)).clamp(0, 999999);

  int get xpForNextLevel {
    final cur = xpRequiredForLevel(playerLevel);
    final next = xpRequiredForLevel(playerLevel + 1);
    return (next - cur).clamp(1, 999999);
  }

  double get levelProgress =>
      (xpIntoCurrentLevel / xpForNextLevel).clamp(0.0, 1.0);

  bool get canSpinToday => _lastSpinDate != _todayKey();

  GameProgressRecord recordFor(String gameId) =>
      _gameRecords[gameId] ?? const GameProgressRecord();

  static String _todayKey([DateTime? now]) {
    final d = now ?? DateTime.now();
    return '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  /// Saves display name & chosen crest avatar locally and syncs to Supabase.
  Future<void> updateProfile({
    required String username,
    required String avatarId,
    bool markSetupDone = true,
  }) async {
    final clean = username.trim();
    if (clean.isNotEmpty) {
      _username = clean.length > 20 ? clean.substring(0, 20) : clean;
    }
    _avatarId = avatarId;
    if (markSetupDone) _profileSetupDone = true;
    await _persist();
    notifyListeners();
    _scheduleCloudSync();
  }

  /// Connects Google Play Games Services (Android) / Game Center (iOS).
  Future<bool> connectPlayGames() async {
    final ok = await PlayGamesService.instance.signIn();
    if (!ok) return false;
    _playGamesId = PlayGamesService.instance.playerId;
    _playGamesName = PlayGamesService.instance.playerName;
    if (!_profileSetupDone &&
        _playGamesName != null &&
        _playGamesName!.trim().isNotEmpty) {
      _username = _playGamesName!.trim();
    }
    await _persist();
    notifyListeners();
    _scheduleCloudSync();
    return true;
  }

  void _touchDailyStreak() {
    final today = _todayKey();
    if (_lastPlayDate == today) return;

    if (_lastPlayDate != null) {
      final yesterday =
          _todayKey(DateTime.now().subtract(const Duration(days: 1)));
      if (_lastPlayDate == yesterday) {
        _currentStreak++;
      } else {
        _currentStreak = 1;
      }
    } else {
      _currentStreak = 1;
    }
    if (_currentStreak > _bestStreak) _bestStreak = _currentStreak;
    _lastPlayDate = today;
  }

  RewardReceipt recordWin({
    required String gameId,
    int level = 1,
    int stars = 3,
    int score = 0,
    bool isMultiplayer = false,
  }) {
    _touchDailyStreak();
    final prevLevel = playerLevel;
    final clampedStars = stars.clamp(1, 3);
    final config = GameLevelConfig.forLevel(level);

    final baseXp = isMultiplayer ? 50 : config.baseXp;
    final baseCoins = isMultiplayer ? 30 : config.baseCoins;

    final prev = recordFor(gameId);
    final prevStars = prev.starsForLevel(level);
    final newStars = math.max(0, clampedStars - prevStars);
    final starBonusCoins = newStars * 10;

    final updatedStars = Map<int, int>.from(prev.levelStars);
    if (clampedStars > prevStars) {
      updatedStars[level] = clampedStars;
    }

    final shouldUnlockNext = !isMultiplayer &&
        level == prev.unlockedLevel &&
        level < GameLevelConfig.totalLevels;
    final nextUnlocked =
        shouldUnlockNext ? prev.unlockedLevel + 1 : prev.unlockedLevel;

    final computedScore = score > 0 ? score : (baseXp * 10 + clampedStars * 150);

    _gameRecords[gameId] = prev.copyWith(
      unlockedLevel: nextUnlocked,
      levelStars: updatedStars,
      bestScore: math.max(prev.bestScore, computedScore),
      wins: prev.wins + 1,
      plays: prev.plays + 1,
    );

    _totalXp += baseXp;
    _coins += baseCoins + starBonusCoins;

    final newLevel = playerLevel;
    final leveledUp = newLevel > prevLevel;
    if (leveledUp) {
      _coins += 100;
      _hints += 1;
      _undos += 1;
    }

    final unlocked = _evaluateAchievements(
      starsEarned: clampedStars,
      isMultiplayer: isMultiplayer,
    );

    // Non-blocking Play Games sync
    PlayGamesService.instance.submitTotalXp(_totalXp);
    for (final a in unlocked) {
      PlayGamesService.instance.unlockAchievement(a.id);
    }

    _persist();
    notifyListeners();
    _scheduleCloudSync(gameId: gameId);

    return RewardReceipt(
      xpEarned: baseXp,
      coinsEarned: baseCoins,
      starsEarned: clampedStars,
      newStarsBonusCoins: starBonusCoins,
      score: computedScore,
      leveledUp: leveledUp,
      newLevel: newLevel,
      nextLevelUnlocked: shouldUnlockNext,
      newlyUnlocked: unlocked,
    );
  }

  RewardReceipt recordCompletion({
    required String gameId,
    int level = 1,
    int score = 0,
    bool isDraw = false,
    bool isMultiplayer = false,
  }) {
    _touchDailyStreak();
    final prevLevel = playerLevel;
    final xp = isDraw ? 25 : 15;
    final coins = isDraw ? 15 : 10;

    final prev = recordFor(gameId);
    _gameRecords[gameId] = prev.copyWith(
      bestScore: math.max(prev.bestScore, score),
      plays: prev.plays + 1,
    );

    _totalXp += xp;
    _coins += coins;

    final newLevel = playerLevel;
    final leveledUp = newLevel > prevLevel;
    if (leveledUp) {
      _coins += 100;
      _hints += 1;
      _undos += 1;
    }

    final unlocked = _evaluateAchievements(
      starsEarned: 0,
      isMultiplayer: isMultiplayer,
    );

    _persist();
    notifyListeners();
    _scheduleCloudSync(gameId: gameId);

    return RewardReceipt(
      xpEarned: xp,
      coinsEarned: coins,
      starsEarned: 0,
      newStarsBonusCoins: 0,
      score: score,
      leveledUp: leveledUp,
      newLevel: newLevel,
      nextLevelUnlocked: false,
      newlyUnlocked: unlocked,
    );
  }

  bool consumeHint() {
    if (_hints <= 0) return false;
    _hints--;
    _persist();
    notifyListeners();
    _scheduleCloudSync();
    return true;
  }

  bool consumeUndo() {
    if (_undos <= 0) return false;
    _undos--;
    _persist();
    notifyListeners();
    _scheduleCloudSync();
    return true;
  }

  bool consumeSkip() {
    if (_skips <= 0) return false;
    _skips--;
    _persist();
    notifyListeners();
    _scheduleCloudSync();
    return true;
  }

  bool buyPowerUp(ShopItem item) {
    if (_coins < item.cost) return false;
    _coins -= item.cost;
    switch (item.kind) {
      case ShopItemKind.hints:
        _hints += item.amount;
      case ShopItemKind.undos:
        _undos += item.amount;
      case ShopItemKind.skips:
        _skips += item.amount;
      case ShopItemKind.skin:
        if (item.skinId != null) {
          _ownedSkins.add(item.skinId!);
          _activeSkinId = item.skinId!;
        }
    }
    _evaluateAchievements();
    _persist();
    notifyListeners();
    _scheduleCloudSync();
    return true;
  }

  bool buyOrEquipSkin(BoardSkin skin) {
    if (_ownedSkins.contains(skin.id)) {
      _activeSkinId = skin.id;
      _persist();
      notifyListeners();
      _scheduleCloudSync();
      return true;
    }
    if (_coins < skin.cost) return false;
    _coins -= skin.cost;
    _ownedSkins.add(skin.id);
    _activeSkinId = skin.id;
    _evaluateAchievements();
    _persist();
    notifyListeners();
    _scheduleCloudSync();
    return true;
  }

  SpinPrize? claimDailySpin({int? forcedIndex}) {
    if (!canSpinToday) return null;
    final idx = forcedIndex ?? math.Random().nextInt(kDailySpinPrizes.length);
    final prize = kDailySpinPrizes[idx % kDailySpinPrizes.length];
    _lastSpinDate = _todayKey();

    switch (prize.kind) {
      case SpinPrizeKind.coins:
        _coins += prize.amount;
      case SpinPrizeKind.hints:
        _hints += prize.amount;
      case SpinPrizeKind.undos:
        _undos += prize.amount;
      case SpinPrizeKind.skips:
        _skips += prize.amount;
      case SpinPrizeKind.xp:
        _totalXp += prize.amount;
    }

    _evaluateAchievements(spunWheel: true);
    _persist();
    notifyListeners();
    _scheduleCloudSync();
    return prize;
  }

  List<AchievementDef> _evaluateAchievements({
    int starsEarned = 0,
    bool isMultiplayer = false,
    bool spunWheel = false,
  }) {
    final fresh = <AchievementDef>[];

    void grant(String id) {
      if (_unlockedAchievements.contains(id)) return;
      final def = kAchievements.firstWhere(
        (a) => a.id == id,
        orElse: () => kAchievements.first,
      );
      _unlockedAchievements.add(id);
      _coins += def.rewardCoins;
      fresh.add(def);
    }

    if (totalWins >= 1) grant('first_win');
    if (starsEarned >= 3) grant('three_star');
    if (totalWins >= 5) grant('five_wins');
    if (spunWheel || _lastSpinDate != null) grant('daily_spinner');
    if (_ownedSkins.length > 1) grant('skin_collector');
    if (_currentStreak >= 3) grant('streak_3');
    if (isMultiplayer) grant('multiplayer_champ');
    if (playerLevel >= 5) grant('level_5');

    return fresh;
  }

  // ── Cloud Sync (Supabase Postgres) ─────────────────────────────────────────

  void _scheduleCloudSync({String? gameId}) {
    if (_testMode) return;
    _syncDebounce?.cancel();
    _syncDebounce = Timer(const Duration(milliseconds: 500), () {
      syncToCloud(onlyGameId: gameId);
    });
  }

  /// Pulls cloud profile & game_progress and merges non-destructively (keeps highest).
  Future<void> syncFromCloud() async {
    if (_testMode) return;
    try {
      final uid = await SupabaseService.instance.ensureAuthenticated();
      _syncStatus = CloudSyncStatus.syncing;
      notifyListeners();

      final db = SupabaseService.instance.client;
      final profileRow = await db
          .from('profiles')
          .select()
          .eq('id', uid)
          .maybeSingle();

      if (profileRow != null) {
        final cloudName = (profileRow['username'] as String?)?.trim();
        if (cloudName != null && cloudName.isNotEmpty) {
          if (!_profileSetupDone || _username == 'Adventurer') {
            _username = cloudName;
            _profileSetupDone = true;
          }
        }
        final cloudAvatar = profileRow['avatar_id'] as String?;
        if (cloudAvatar != null && cloudAvatar.isNotEmpty && !_profileSetupDone) {
          _avatarId = cloudAvatar;
        }
        _totalXp = math.max(_totalXp, (profileRow['total_xp'] as num?)?.toInt() ?? 0);
        _coins = math.max(_coins, (profileRow['coins'] as num?)?.toInt() ?? 100);
        _hints = math.max(_hints, (profileRow['hints'] as num?)?.toInt() ?? 3);
        _undos = math.max(_undos, (profileRow['undos'] as num?)?.toInt() ?? 3);
        _skips = math.max(_skips, (profileRow['skips'] as num?)?.toInt() ?? 1);
        _bestStreak = math.max(
          _bestStreak,
          (profileRow['best_streak'] as num?)?.toInt() ?? 1,
        );
        final cloudSkins = (profileRow['owned_skins'] as List?)?.cast<String>() ?? [];
        _ownedSkins.addAll(cloudSkins);
        final cloudAch =
            (profileRow['unlocked_achievements'] as List?)?.cast<String>() ?? [];
        _unlockedAchievements.addAll(cloudAch);
        _playGamesId ??= profileRow['play_games_id'] as String?;
      }

      final gpRows = await db
          .from('game_progress')
          .select()
          .eq('user_id', uid);

      for (final raw in (gpRows as List<dynamic>)) {
        final row = raw as Map<String, dynamic>;
        final gid = row['game_id'] as String;
        final cloudRec = GameProgressRecord.fromJson({
          'unlockedLevel': row['unlocked_level'],
          'levelStars': row['level_stars'],
          'bestScore': row['best_score'],
          'wins': row['wins'],
          'plays': row['plays'],
        });
        final localRec = recordFor(gid);
        final mergedStars = Map<int, int>.from(localRec.levelStars);
        cloudRec.levelStars.forEach((lvl, s) {
          mergedStars[lvl] = math.max(mergedStars[lvl] ?? 0, s);
        });
        _gameRecords[gid] = GameProgressRecord(
          unlockedLevel: math.max(localRec.unlockedLevel, cloudRec.unlockedLevel),
          levelStars: mergedStars,
          bestScore: math.max(localRec.bestScore, cloudRec.bestScore),
          wins: math.max(localRec.wins, cloudRec.wins),
          plays: math.max(localRec.plays, cloudRec.plays),
        );
      }

      await _persist();
      await syncToCloud();
    } catch (e) {
      debugPrint('[PlayerProgressProvider] syncFromCloud error: $e');
      _syncStatus = CloudSyncStatus.error;
      notifyListeners();
    }
  }

  /// Upserts profile & game progress rows to Supabase safely under RLS.
  Future<void> syncToCloud({String? onlyGameId}) async {
    if (_testMode) return;
    try {
      final uid = SupabaseService.instance.userId;
      if (uid == null) return;
      _syncStatus = CloudSyncStatus.syncing;
      notifyListeners();

      final db = SupabaseService.instance.client;
      await db.from('profiles').upsert({
        'id': uid,
        'username': _username,
        'avatar_id': _avatarId,
        'total_xp': _totalXp,
        'coins': _coins,
        'hints': _hints,
        'undos': _undos,
        'skips': _skips,
        'current_streak': _currentStreak,
        'best_streak': _bestStreak,
        'last_play_date': _lastPlayDate,
        'last_spin_date': _lastSpinDate,
        'active_skin_id': _activeSkinId,
        'owned_skins': _ownedSkins.toList(),
        'unlocked_achievements': _unlockedAchievements.toList(),
        'play_games_id': _playGamesId,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });

      final ids = onlyGameId != null
          ? [onlyGameId]
          : _gameRecords.keys.toList();
      if (ids.isNotEmpty) {
        final rows = ids
            .where((id) => _gameRecords.containsKey(id))
            .map((id) {
          final r = _gameRecords[id]!;
          return {
            'user_id': uid,
            'game_id': id,
            'unlocked_level': r.unlockedLevel,
            'level_stars': r.levelStars.map((k, v) => MapEntry(k.toString(), v)),
            'best_score': r.bestScore,
            'wins': r.wins,
            'plays': r.plays,
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          };
        }).toList();
        if (rows.isNotEmpty) {
          await db.from('game_progress').upsert(rows);
        }
      }

      _syncStatus = CloudSyncStatus.synced;
      notifyListeners();
    } catch (e) {
      debugPrint('[PlayerProgressProvider] syncToCloud error: $e');
      _syncStatus = CloudSyncStatus.error;
      notifyListeners();
    }
  }

  Future<void> resetAllProgress() async {
    _totalXp = 0;
    _coins = 100;
    _currentStreak = 1;
    _bestStreak = 1;
    _lastPlayDate = null;
    _lastSpinDate = null;
    _hints = 3;
    _undos = 3;
    _skips = 1;
    _activeSkinId = 'walnut';
    _ownedSkins = {'walnut'};
    _unlockedAchievements = {};
    _gameRecords = {};
    await _persist();
    notifyListeners();
    _scheduleCloudSync();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_storageKey);
      if (raw != null && raw.isNotEmpty) {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        _username = (map['username'] as String?) ?? 'Adventurer';
        _avatarId = (map['avatarId'] as String?) ?? 'crown_knight';
        _profileSetupDone = (map['profileSetupDone'] as bool?) ?? false;
        _playGamesId = map['playGamesId'] as String?;
        _playGamesName = map['playGamesName'] as String?;
        _totalXp = (map['totalXp'] as num?)?.toInt() ?? 0;
        _coins = (map['coins'] as num?)?.toInt() ?? 100;
        _currentStreak = (map['currentStreak'] as num?)?.toInt() ?? 1;
        _bestStreak = (map['bestStreak'] as num?)?.toInt() ?? 1;
        _lastPlayDate = map['lastPlayDate'] as String?;
        _lastSpinDate = map['lastSpinDate'] as String?;
        _hints = (map['hints'] as num?)?.toInt() ?? 3;
        _undos = (map['undos'] as num?)?.toInt() ?? 3;
        _skips = (map['skips'] as num?)?.toInt() ?? 1;
        _activeSkinId = map['activeSkinId'] as String? ?? 'walnut';
        _ownedSkins =
            ((map['ownedSkins'] as List?)?.cast<String>() ?? ['walnut']).toSet();
        _unlockedAchievements =
            ((map['unlockedAchievements'] as List?)?.cast<String>() ?? [])
                .toSet();
        final rawRecords = map['gameRecords'] as Map<String, dynamic>? ?? {};
        _gameRecords = rawRecords.map(
          (k, v) => MapEntry(
            k,
            GameProgressRecord.fromJson(v as Map<String, dynamic>),
          ),
        );
      }
      _touchDailyStreak();
    } catch (_) {
      // Safe fallback in isolated tests or restricted storage.
    } finally {
      _loaded = true;
      notifyListeners();
      if (!_testMode) {
        unawaited(syncFromCloud());
      }
    }
  }

  Future<void> _persist() async {
    if (_testMode) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = {
        'username': _username,
        'avatarId': _avatarId,
        'profileSetupDone': _profileSetupDone,
        'playGamesId': _playGamesId,
        'playGamesName': _playGamesName,
        'totalXp': _totalXp,
        'coins': _coins,
        'currentStreak': _currentStreak,
        'bestStreak': _bestStreak,
        'lastPlayDate': _lastPlayDate,
        'lastSpinDate': _lastSpinDate,
        'hints': _hints,
        'undos': _undos,
        'skips': _skips,
        'activeSkinId': _activeSkinId,
        'ownedSkins': _ownedSkins.toList(),
        'unlockedAchievements': _unlockedAchievements.toList(),
        'gameRecords': _gameRecords.map((k, v) => MapEntry(k, v.toJson())),
      };
      await prefs.setString(_storageKey, jsonEncode(payload));
    } catch (_) {
      // Ignore persistence failures on ephemeral test hosts.
    }
  }
}
