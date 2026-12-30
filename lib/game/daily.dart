import 'dart:math';

enum Prize {
  hints('Bantuan'),
  rockets('Roket'),
  diamonds('Diamond');

  final String label;
  const Prize(this.label);
}

typedef Gift = (Prize, int);

/// Calendar boundaries are identical on devices in different time zones.
int wibDay(DateTime now) =>
    now.toUtc().add(const Duration(hours: 7)).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

class Daily {
  static const limit = 2;
  static const schedule = <Gift>[
    (Prize.hints, 1),
    (Prize.diamonds, 3),
    (Prize.rockets, 1),
    (Prize.diamonds, 5),
    (Prize.hints, 2),
    (Prize.rockets, 2),
    (Prize.diamonds, 10),
  ];
  int day = 0, streak = 0, watched = 0;
  bool claimed = false;
  // Only record confirmed claims. Visits alone do not award a gift.
  int _taken = 0;
  int _trackedFrom = 0;
  bool hasHistory(int i) => i >= _trackedFrom;
  bool taken(int i) =>
      i == index ? claimed : i < index && (_taken & (1 << i)) != 0;
  List<int> boostTimes = [];
  Daily();
  Daily.restore(Map<String, dynamic>? data) {
    if (data == null) return;
    day = data['day'] as int;
    streak = data['streak'] as int;
    watched = data['watched'] as int;
    claimed = data['claimed'] as bool;
    _taken = (data['taken'] as int? ?? 0) & 127;
    _trackedFrom = data['trackedFrom'] as int? ?? index;
    if (claimed) _taken |= 1 << index;
    boostTimes = List<int>.from(data['boostTimes'] ?? const []);
    if (day < 0 ||
        streak < 0 ||
        watched < 0 ||
        watched > limit ||
        boostTimes.length > 20 ||
        (streak == 0) != (day == 0)) {
      throw const FormatException('Data harian rusak');
    }
  }
  Map<String, dynamic> toJson() => {
    'day': day,
    'streak': streak,
    'claimed': claimed,
    'taken': _taken,
    'trackedFrom': _trackedFrom,
    'watched': watched,
    'boostTimes': boostTimes,
  };

  bool visit(DateTime now) {
    final today = wibDay(now);
    if (today <= day) return false;
    streak = (day == today - 1) ? streak + 1 : 1;
    if (index == 0) {
      _taken = 0;
      _trackedFrom = 0;
    }
    day = today;
    claimed = false;
    watched = 0;
    return true;
  }

  int get index => max(0, streak - 1) % 7;
  int get bonus => min(3, max(0, streak - 1) ~/ 7) * 2;
  Gift gift(int i) => i == 6 ? (Prize.diamonds, 10 + bonus) : schedule[i];
  bool canClaim(DateTime now) => day == wibDay(now) && !claimed;
  Gift? claim(DateTime now) {
    if (!canClaim(now)) return null;
    claimed = true;
    _taken |= 1 << index;
    return gift(index);
  }

  int remaining(Prize kind, DateTime now) {
    if (day != wibDay(now)) return 0;
    if (kind == Prize.diamonds) return limit - watched;
    final cutoff = now.subtract(const Duration(days: 1)).millisecondsSinceEpoch;
    return 20 - boostTimes.where((t) => t > cutoff).length;
  }

  Gift? earned(Prize kind, DateTime now, Random random) {
    if (remaining(kind, now) <= 0) return null;
    if (kind == Prize.diamonds) {
      watched++;
      return (kind, 1 + random.nextInt(3));
    }
    final cutoff = now.subtract(const Duration(days: 1)).millisecondsSinceEpoch;
    boostTimes.removeWhere((t) => t <= cutoff);
    boostTimes.add(now.millisecondsSinceEpoch);
    return (kind, 1);
  }
}
