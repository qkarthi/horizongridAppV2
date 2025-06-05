class LogResponse {
  List<Dlog>? dlog;

  LogResponse({this.dlog});

  LogResponse.fromJson(Map<String, dynamic> json) {
    if (json['dlog'] != null) {
      dlog = <Dlog>[];
      json['dlog'].forEach((v) {
        dlog!.add(new Dlog.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.dlog != null) {
      data['dlog'] = this.dlog!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Dlog {
  int? ts;
  String? value;

  Dlog({this.ts, this.value});

  Dlog.fromJson(Map<String, dynamic> json) {
    ts = json['ts'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['ts'] = this.ts;
    data['value'] = this.value;
    return data;
  }
}
