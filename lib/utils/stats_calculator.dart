import '../models/match_entry.dart';

class StatsSummary {
  const StatsSummary({
    required this.matchesPlayed,
    required this.totalGoals,
    required this.totalAssists,
    required this.avgGoals,
    required this.avgAssists,
    required this.bestMatch,
  });

  final int matchesPlayed;
  final int totalGoals;
  final int totalAssists;
  final double avgGoals;
  final double avgAssists;
  final MatchEntry? bestMatch;
}

class StatsCalculator {
  static StatsSummary summarize(List<MatchEntry> matches) {
    if (matches.isEmpty) {
      return const StatsSummary(
        matchesPlayed: 0,
        totalGoals: 0,
        totalAssists: 0,
        avgGoals: 0,
        avgAssists: 0,
        bestMatch: null,
      );
    }

    final totalGoals = matches.fold<int>(0, (sum, m) => sum + m.myGoals);
    final totalAssists = matches.fold<int>(0, (sum, m) => sum + m.myAssists);
    final matchesPlayed = matches.length;

    MatchEntry best = matches.first;
    for (final match in matches.skip(1)) {
      if (match.myGoals > best.myGoals) {
        best = match;
      } else if (match.myGoals == best.myGoals && match.date.isAfter(best.date)) {
        best = match;
      }
    }

    return StatsSummary(
      matchesPlayed: matchesPlayed,
      totalGoals: totalGoals,
      totalAssists: totalAssists,
      avgGoals: totalGoals / matchesPlayed,
      avgAssists: totalAssists / matchesPlayed,
      bestMatch: best,
    );
  }
}
