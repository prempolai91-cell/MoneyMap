import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class CommunityChallenge {
  final String id;
  final String title;
  final String cadence; // Weekly or Monthly
  final String description;
  final int points;

  const CommunityChallenge({
    required this.id,
    required this.title,
    required this.cadence,
    required this.description,
    required this.points,
  });
}

const List<CommunityChallenge> communityChallenges = [
  CommunityChallenge(
    id: 'weekly_7day_log',
    title: '7-Day Discipline Logging',
    cadence: 'Weekly',
    description: 'Record at least 7 personal or business entries to build daily awareness.',
    points: 100,
  ),
  CommunityChallenge(
    id: 'monthly_under_budget',
    title: 'Under-Budget Month',
    cadence: 'Monthly',
    description: 'Set a monthly budget and keep total monthly spending within your cap.',
    points: 150,
  ),
  CommunityChallenge(
    id: 'monthly_sip_savings',
    title: 'Consistent Savings & SIP',
    cadence: 'Monthly',
    description: 'Log a savings contribution or Mutual Fund SIP this month.',
    points: 150,
  ),
  CommunityChallenge(
    id: 'asset_builder',
    title: 'Net Worth & Asset Check-in',
    cadence: 'Monthly',
    description: 'Record at least 1 asset or liability to keep your balance sheet accurate.',
    points: 100,
  ),
];

class AchievementBadge {
  final String id;
  final String title;
  final String description;
  final int points;
  final bool unlocked;

  const AchievementBadge({
    required this.id,
    required this.title,
    required this.description,
    required this.points,
    required this.unlocked,
  });
}

class CommunityController extends ChangeNotifier {
  final FlutterSecureStorage _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  String? _loadedUserId;
  bool _publicProfileEnabled = false;
  String _publicUsername = '';
  Set<String> _joinedChallenges = {};

  bool get publicProfileEnabled => _publicProfileEnabled;
  String get publicUsername => _publicUsername;
  Set<String> get joinedChallenges => _joinedChallenges;

  String _key(String userId) => 'moneymap_community_$userId';

  Future<void> ensureLoaded(String? userId) async {
    if (userId == null || userId.isEmpty) return;
    if (_loadedUserId == userId) return;
    _loadedUserId = userId;

    try {
      final raw = await _storage.read(key: _key(userId));
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          _publicProfileEnabled = decoded['public_enabled'] == true;
          _publicUsername = decoded['username']?.toString() ?? '';
          final joined = decoded['joined'];
          if (joined is List) {
            _joinedChallenges = joined.map((e) => e.toString()).toSet();
          }
          notifyListeners();
          return;
        }
      }
    } catch (_) {}
    _publicProfileEnabled = false;
    _publicUsername = '';
    _joinedChallenges = {};
    notifyListeners();
  }

  Future<void> updatePrivacy({
    required String userId,
    required bool enabled,
    required String username,
  }) async {
    await ensureLoaded(userId);
    _publicProfileEnabled = enabled;
    _publicUsername = username.trim();
    notifyListeners();
    await _persist(userId);
  }

  Future<void> toggleChallenge({
    required String userId,
    required String challengeId,
  }) async {
    await ensureLoaded(userId);
    final next = Set<String>.from(_joinedChallenges);
    if (next.contains(challengeId)) {
      next.remove(challengeId);
    } else {
      next.add(challengeId);
    }
    _joinedChallenges = next;
    notifyListeners();
    await _persist(userId);
  }

  Future<void> _persist(String userId) async {
    try {
      await _storage.write(
        key: _key(userId),
        value: jsonEncode({
          'public_enabled': _publicProfileEnabled,
          'username': _publicUsername,
          'joined': _joinedChallenges.toList(),
        }),
      );
    } catch (_) {}
  }
}
