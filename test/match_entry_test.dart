import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:futstats/models/match_entry.dart';
import 'package:futstats/utils/stats_calculator.dart';

void main() {
  test('MatchEntry parses Firestore data', () {
    final doc = _FakeDocumentSnapshot('abc123', {
      'userId': 'user1',
      'createdAt': Timestamp.fromDate(DateTime(2024, 1, 1)),
      'date': Timestamp.fromDate(DateTime(2024, 1, 2)),
      'type': 'F5',
      'teamA': 'A',
      'teamB': 'B',
      'goalsA': 3,
      'goalsB': 2,
      'myGoals': 1,
      'myAssists': 2,
    });

    final entry = MatchEntry.fromFirestore(doc);

    expect(entry.id, 'abc123');
    expect(entry.teamA, 'A');
    expect(entry.goalsB, 2);
  });

  test('StatsCalculator summarizes matches', () {
    final matches = [
      MatchEntry(
        id: '1',
        userId: 'user1',
        createdAt: DateTime(2024, 1, 1),
        date: DateTime(2024, 1, 1),
        type: 'F5',
        teamA: 'A',
        teamB: 'B',
        goalsA: 1,
        goalsB: 1,
        myGoals: 2,
        myAssists: 1,
      ),
      MatchEntry(
        id: '2',
        userId: 'user1',
        createdAt: DateTime(2024, 1, 2),
        date: DateTime(2024, 1, 2),
        type: 'F7',
        teamA: 'C',
        teamB: 'D',
        goalsA: 2,
        goalsB: 0,
        myGoals: 1,
        myAssists: 0,
      ),
    ];

    final summary = StatsCalculator.summarize(matches);

    expect(summary.matchesPlayed, 2);
    expect(summary.totalGoals, 3);
    expect(summary.totalAssists, 1);
    expect(summary.bestMatch?.id, '1');
  });
}

class _FakeDocumentSnapshot implements DocumentSnapshot<Map<String, dynamic>> {
  _FakeDocumentSnapshot(this._id, this._data);

  final String _id;
  final Map<String, dynamic> _data;

  @override
  Map<String, dynamic>? data() => _data;

  @override
  String get id => _id;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
