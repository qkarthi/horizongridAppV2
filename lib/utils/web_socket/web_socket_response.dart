class WebSocketResponse {
  int? cmdId;
  dynamic data;
  List<Update>? update;
  int? errorCode;
  dynamic errorMsg;
  int? allowedEntities;
  String? cmdUpdateType;

  WebSocketResponse({
    this.cmdId,
    this.data,
    this.update,
    this.errorCode,
    this.errorMsg,
    this.allowedEntities,
    this.cmdUpdateType,
  });

  WebSocketResponse.fromJson(Map<String, dynamic> json) {
    cmdId = json['cmdId'];
    data = json['data'];
    if (json['update'] != null) {
      update = <Update>[];
      json['update'].forEach((v) {
        update!.add(new Update.fromJson(v));
      });
    }
    errorCode = json['errorCode'];
    errorMsg = json['errorMsg'];
    allowedEntities = json['allowedEntities'];
    cmdUpdateType = json['cmdUpdateType'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['cmdId'] = this.cmdId;
    data['data'] = this.data;
    if (this.update != null) {
      data['update'] = this.update!.map((v) => v.toJson()).toList();
    }
    data['errorCode'] = this.errorCode;
    data['errorMsg'] = this.errorMsg;
    data['allowedEntities'] = this.allowedEntities;
    data['cmdUpdateType'] = this.cmdUpdateType;
    return data;
  }
}

class Update {
  EntityId? entityId;
  Latest? latest;
  dynamic timeseries;
  dynamic aggLatest;

  Update({this.entityId, this.latest, this.timeseries, this.aggLatest});

  Update.fromJson(Map<String, dynamic> json) {
    entityId =
        json['entityId'] != null
            ? new EntityId.fromJson(json['entityId'])
            : null;
    latest =
        json['latest'] != null ? new Latest.fromJson(json['latest']) : null;
    timeseries = json['timeseries'];
    aggLatest = json['aggLatest'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.entityId != null) {
      data['entityId'] = entityId!.toJson();
    }
    if (this.latest != null) {
      data['latest'] = latest!.toJson();
    }
    data['timeseries'] = timeseries;
    data['aggLatest'] = aggLatest;
    return data;
  }
}

class EntityId {
  String? entityType;
  String? id;

  EntityId({this.entityType, this.id});

  EntityId.fromJson(Map<String, dynamic> json) {
    entityType = json['entityType'];
    id = json['id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['entityType'] = this.entityType;
    data['id'] = this.id;
    return data;
  }
}

class Latest {
  TIMESERIES? tIMESERIES;
  TIMESERIES? attribute;

  Latest({this.tIMESERIES});

  Latest.fromJson(Map<String, dynamic> json) {
    tIMESERIES =
        json['TIME_SERIES'] != null
            ? new TIMESERIES.fromJson(json['TIME_SERIES'])
            : null;
    attribute=json['ATTRIBUTE'] != null ? new TIMESERIES.fromJson(json['ATTRIBUTE']):null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.tIMESERIES != null) {
      data['TIME_SERIES'] = this.tIMESERIES!.toJson();
    }
    if (this.attribute != null) {
      data['ATTRIBUTE'] = this.attribute!.toJson();
    }
    return data;
  }
}

class TIMESERIES {
  TimeSeriesData? a1sta;
  TimeSeriesData? a2sta;
  TimeSeriesData? a2st;
  TimeSeriesData? a1st;
  TimeSeriesData? volb;
  TimeSeriesData? voly;
  TimeSeriesData? volr;
  TimeSeriesData? curb;
  TimeSeriesData? cury;
  TimeSeriesData? curr;
  TimeSeriesData? curd;
  TimeSeriesData? cure;
  TimeSeriesData? curf;
  TimeSeriesData? elst;
  TimeSeriesData? a1et;
  TimeSeriesData? a1ops;
  TimeSeriesData? l;

  TIMESERIES({
    this.a1sta,
    this.a2sta,
    this.voly,
    this.volb,
    this.volr,
    this.curb,
    this.curr,
    this.cury,
    this.a1st,
    this.a2st,
    this.curd,
    this.cure,
    this.curf,
    this.elst,
    this.a1et,
    this.a1ops,
    this.l,
  });

  TIMESERIES.fromJson(Map<String, dynamic> json) {
    // a1sta =
    //     json['a1sta'] != null
    //         ? new TimeSeriesData.fromJson(json['a1sta'])
    //         : null;
    // a1sta =
    //     json['a1sta'] != null
    //         ? new TimeSeriesData.fromJson(json['a1sta'])
    //         : null;
    a1st =
        json['j'] != null ? new TimeSeriesData.fromJson(json['j']) : null;
    l =
        json['l'] != null ? new TimeSeriesData.fromJson(json['l']) : null;
    volb =
        json['c'] != null ? new TimeSeriesData.fromJson(json['c']) : null;
    voly =
        json['b'] != null ? new TimeSeriesData.fromJson(json['b']) : null;
    volr =
        json['a'] != null ? new TimeSeriesData.fromJson(json['a']) : null;
    curb =
        json['f'] != null ? new TimeSeriesData.fromJson(json['f']) : null;
    cury =
        json['e'] != null ? new TimeSeriesData.fromJson(json['e']) : null;
    curr =
        json['d'] != null ? new TimeSeriesData.fromJson(json['d']) : null;
    curd =
        json['g'] != null ? new TimeSeriesData.fromJson(json['g']) : null;
    cure =
        json['h'] != null ? new TimeSeriesData.fromJson(json['h']) : null;
    curf = json['i'] != null ? new TimeSeriesData.fromJson(json['i']) : null;
    elst = json['o'] != null ? new TimeSeriesData.fromJson(json['o']) : null;
    a1et = json['k'] != null ? new TimeSeriesData.fromJson(json['k']) : null;
    a1ops = json['a1ops'] != null ? new TimeSeriesData.fromJson(json['a1ops']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    // data['a1sta'] = a1sta != null ? this.a1sta!.toJson() : null;
    // data['a2sta'] = a2sta != null ? this.a2sta!.toJson() : null;
    data['j'] = a1st != null ? this.a1st!.toJson() : null;
    data['i'] = a2st != null ? this.a2st!.toJson() : null;
    data['c'] = volb != null ? this.volb!.toJson() : null;
    data['b'] = voly != null ? this.voly!.toJson() : null;
    data['a'] = volr != null ? this.volr!.toJson() : null;
    data['f'] = curb != null ? this.curb!.toJson() : null;
    data['d'] = curr != null ? this.curr!.toJson() : null;
    data['e'] = cury != null ? this.cury!.toJson() : null;
    data['g'] = curd != null ? this.curd!.toJson() : null;
    data['h'] = cure != null ? this.cure!.toJson() : null;
    data['i'] = curf != null ? this.curf!.toJson() : null;
    data['k'] = a1et != null ? this.a1et!.toJson() : null;
    data['o'] = elst != null ? this.elst!.toJson() : null;
    data['a1ops'] = a1ops != null ? this.a1ops!.toJson() : null;
    return data;
  }
}

class TimeSeriesData {
  int? ts;
  String? value;

  TimeSeriesData({this.ts, this.value});

  TimeSeriesData.fromJson(Map<String, dynamic> json) {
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
