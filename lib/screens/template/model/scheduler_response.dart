class Scheduler {
  final String? s0;
  final String? s1;
  final String? s2;
  final String? s3;
  final String? s4;
  final String? s5;
  final String? s6;
  final String? s7;
  final String? s8;
  final String? s9;

  Scheduler({
    this.s0,
    this.s1,
    this.s2,
    this.s3,
    this.s4,
    this.s5,
    this.s6,
    this.s7,
    this.s8,
    this.s9,
  });

  factory Scheduler.fromJson(Map<String, dynamic> json) {
    return Scheduler(
      s0: json['s0'],
      s1: json['s1'],
      s2: json['s2'],
      s3: json['s3'],
      s4: json['s4'],
      s5: json['s5'],
      s6: json['s6'],
      s7: json['s7'],
      s8: json['s8'],
      s9: json['s9'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      's0': s0,
      's1': s1,
      's2': s2,
      's3': s3,
      's4': s4,
      's5': s5,
      's6': s6,
      's7': s7,
      's8': s8,
      's9': s9,
    };
  }

  Map<String, String> asMap() {
    return {
      's0': s0!,
      's1': s1!,
      's2': s2!,
      's3': s3!,
      's4': s4!,
      's5': s5!,
      's6': s6!,
      's7': s7!,
      's8': s8!,
      's9': s9!,
    };
  }
}