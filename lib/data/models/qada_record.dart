/// Private Qada (missed) worship counter for self-tracking.
///
/// NOTE: Kept strictly local, private, and editable. Carries no theological
/// judgments or artificial pressure.
class QadaCounterState {
  const QadaCounterState({
    this.fajr = 0,
    this.dhuhr = 0,
    this.asr = 0,
    this.maghrib = 0,
    this.isha = 0,
    this.fastingDays = 0,
  });

  final int fajr;
  final int dhuhr;
  final int asr;
  final int maghrib;
  final int isha;
  final int fastingDays;

  int get totalPrayers => fajr + dhuhr + asr + maghrib + isha;

  QadaCounterState copyWith({
    int? fajr,
    int? dhuhr,
    int? asr,
    int? maghrib,
    int? isha,
    int? fastingDays,
  }) {
    return QadaCounterState(
      fajr: fajr ?? this.fajr,
      dhuhr: dhuhr ?? this.dhuhr,
      asr: asr ?? this.asr,
      maghrib: maghrib ?? this.maghrib,
      isha: isha ?? this.isha,
      fastingDays: fastingDays ?? this.fastingDays,
    );
  }

  Map<String, dynamic> toJson() => {
        'fajr': fajr,
        'dhuhr': dhuhr,
        'asr': asr,
        'maghrib': maghrib,
        'isha': isha,
        'fastingDays': fastingDays,
      };

  factory QadaCounterState.fromJson(Map<String, dynamic> json) {
    return QadaCounterState(
      fajr: json['fajr'] as int? ?? 0,
      dhuhr: json['dhuhr'] as int? ?? 0,
      asr: json['asr'] as int? ?? 0,
      maghrib: json['maghrib'] as int? ?? 0,
      isha: json['isha'] as int? ?? 0,
      fastingDays: json['fastingDays'] as int? ?? 0,
    );
  }
}
