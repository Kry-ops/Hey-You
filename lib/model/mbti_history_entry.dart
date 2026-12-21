import 'mbti_data.dart';

/// Satu catatan riwayat hasil Test MBTI yang tersimpan di database lokal.
class MbtiHistoryEntry {
  const MbtiHistoryEntry({
    this.id,
    required this.userId,
    required this.mbtiType,
    required this.mbtiTitle,
    required this.ePercent,
    required this.sPercent,
    required this.tPercent,
    required this.jPercent,
    required this.takenAt,
  });

  final int? id;
  final int userId;
  final String mbtiType;
  final String mbtiTitle;
  final double ePercent;
  final double sPercent;
  final double tPercent;
  final double jPercent;
  final DateTime takenAt;

  String get description => mbtiResults[mbtiType]?.description ?? '';

  MbtiOutcome toOutcome() {
    return MbtiOutcome(mbtiType, [ePercent, sPercent, tPercent, jPercent]);
  }

  MbtiHistoryEntry copyWith({
    int? id,
    int? userId,
    String? mbtiType,
    String? mbtiTitle,
    double? ePercent,
    double? sPercent,
    double? tPercent,
    double? jPercent,
    DateTime? takenAt,
  }) {
    return MbtiHistoryEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      mbtiType: mbtiType ?? this.mbtiType,
      mbtiTitle: mbtiTitle ?? this.mbtiTitle,
      ePercent: ePercent ?? this.ePercent,
      sPercent: sPercent ?? this.sPercent,
      tPercent: tPercent ?? this.tPercent,
      jPercent: jPercent ?? this.jPercent,
      takenAt: takenAt ?? this.takenAt,
    );
  }

  Map<String, Object?> toMap() {
    return {
      if (id != null) 'id': id,
      'user_id': userId,
      'mbti_type': mbtiType,
      'mbti_title': mbtiTitle,
      'e_percent': ePercent,
      's_percent': sPercent,
      't_percent': tPercent,
      'j_percent': jPercent,
      'taken_at': takenAt.toIso8601String(),
    };
  }

  factory MbtiHistoryEntry.fromMap(Map<String, Object?> map) {
    final takenAtRaw = map['taken_at'] as String?;
    return MbtiHistoryEntry(
      id: (map['id'] as num?)?.toInt(),
      userId: (map['user_id'] as num).toInt(),
      mbtiType: map['mbti_type'] as String,
      mbtiTitle: map['mbti_title'] as String,
      ePercent: (map['e_percent'] as num).toDouble(),
      sPercent: (map['s_percent'] as num).toDouble(),
      tPercent: (map['t_percent'] as num).toDouble(),
      jPercent: (map['j_percent'] as num).toDouble(),
      takenAt: (takenAtRaw != null ? DateTime.tryParse(takenAtRaw) : null) ??
          DateTime.now(),
    );
  }

  factory MbtiHistoryEntry.fromOutcome({
    required int userId,
    required MbtiOutcome outcome,
    DateTime? takenAt,
  }) {
    final percents = outcome.firstPercents;
    double percentAt(int index) =>
        index < percents.length ? percents[index] : 0.5;

    return MbtiHistoryEntry(
      userId: userId,
      mbtiType: outcome.type,
      mbtiTitle: mbtiResults[outcome.type]?.title ?? '',
      ePercent: percentAt(0),
      sPercent: percentAt(1),
      tPercent: percentAt(2),
      jPercent: percentAt(3),
      takenAt: takenAt ?? DateTime.now(),
    );
  }
}
