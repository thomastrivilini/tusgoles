import 'package:cloud_firestore/cloud_firestore.dart';

class MatchEntry {
  MatchEntry({
    required this.id,
    required this.userId,
    required this.createdAt,
    required this.date,
    required this.type,
    required this.teamA,
    required this.teamB,
    required this.goalsA,
    required this.goalsB,
    required this.myGoals,
    required this.myAssists,
  });

  final String id;
  final String userId;
  final DateTime createdAt;
  final DateTime date;
  final String type;
  final String teamA;
  final String teamB;
  final int goalsA;
  final int goalsB;
  final int myGoals;
  final int myAssists;

  factory MatchEntry.fromFirestore(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw StateError('Documento vacío');
    }
    return MatchEntry(
      id: doc.id,
      userId: data['userId'] as String,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      date: (data['date'] as Timestamp).toDate(),
      type: data['type'] as String,
      teamA: data['teamA'] as String,
      teamB: data['teamB'] as String,
      goalsA: (data['goalsA'] as num).toInt(),
      goalsB: (data['goalsB'] as num).toInt(),
      myGoals: (data['myGoals'] as num).toInt(),
      myAssists: (data['myAssists'] as num).toInt(),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'createdAt': Timestamp.fromDate(createdAt),
      'date': Timestamp.fromDate(date),
      'type': type,
      'teamA': teamA,
      'teamB': teamB,
      'goalsA': goalsA,
      'goalsB': goalsB,
      'myGoals': myGoals,
      'myAssists': myAssists,
    };
  }

  MatchEntry copyWith({
    String? id,
    String? userId,
    DateTime? createdAt,
    DateTime? date,
    String? type,
    String? teamA,
    String? teamB,
    int? goalsA,
    int? goalsB,
    int? myGoals,
    int? myAssists,
  }) {
    return MatchEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      createdAt: createdAt ?? this.createdAt,
      date: date ?? this.date,
      type: type ?? this.type,
      teamA: teamA ?? this.teamA,
      teamB: teamB ?? this.teamB,
      goalsA: goalsA ?? this.goalsA,
      goalsB: goalsB ?? this.goalsB,
      myGoals: myGoals ?? this.myGoals,
      myAssists: myAssists ?? this.myAssists,
    );
  }
}
