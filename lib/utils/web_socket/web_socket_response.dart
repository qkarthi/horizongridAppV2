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
      data['entityId'] = this.entityId!.toJson();
    }
    if (this.latest != null) {
      data['latest'] = this.latest!.toJson();
    }
    data['timeseries'] = this.timeseries;
    data['aggLatest'] = this.aggLatest;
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

  Latest({this.tIMESERIES});

  Latest.fromJson(Map<String, dynamic> json) {
    tIMESERIES =
        json['TIME_SERIES'] != null
            ? new TIMESERIES.fromJson(json['TIME_SERIES'])
            : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    if (this.tIMESERIES != null) {
      data['TIME_SERIES'] = this.tIMESERIES!.toJson();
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
  });

  TIMESERIES.fromJson(Map<String, dynamic> json) {
    a1sta =
        json['a1sta'] != null
            ? new TimeSeriesData.fromJson(json['a1sta'])
            : null;
    a1sta =
        json['a1sta'] != null
            ? new TimeSeriesData.fromJson(json['a1sta'])
            : null;
    a1st =
        json['a1st'] != null ? new TimeSeriesData.fromJson(json['a1st']) : null;
    a2st =
        json['a2st'] != null ? new TimeSeriesData.fromJson(json['a2st']) : null;
    volb =
        json['volb'] != null ? new TimeSeriesData.fromJson(json['volb']) : null;
    voly =
        json['voly'] != null ? new TimeSeriesData.fromJson(json['voly']) : null;
    volr =
        json['volr'] != null ? new TimeSeriesData.fromJson(json['volr']) : null;
    curb =
        json['curb'] != null ? new TimeSeriesData.fromJson(json['curb']) : null;
    cury =
        json['cury'] != null ? new TimeSeriesData.fromJson(json['cury']) : null;
    curr =
        json['curr'] != null ? new TimeSeriesData.fromJson(json['curr']) : null;
    curd =
        json['curd'] != null ? new TimeSeriesData.fromJson(json['curd']) : null;
    cure =
        json['cure'] != null ? new TimeSeriesData.fromJson(json['cure']) : null;
    curf =
        json['curf'] != null ? new TimeSeriesData.fromJson(json['curf']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['a1sta'] = a1sta != null ? this.a1sta!.toJson() : null;
    data['a2sta'] = a2sta != null ? this.a2sta!.toJson() : null;
    data['a1st'] = a2sta != null ? this.a1st!.toJson() : null;
    data['a2st'] = a2sta != null ? this.a2st!.toJson() : null;
    data['volb'] = volb != null ? this.volb!.toJson() : null;
    data['voly'] = voly != null ? this.voly!.toJson() : null;
    data['volr'] = volr != null ? this.volr!.toJson() : null;
    data['curb'] = curb != null ? this.curb!.toJson() : null;
    data['curr'] = curb != null ? this.curr!.toJson() : null;
    data['cury'] = curb != null ? this.cury!.toJson() : null;
    data['curd'] = curb != null ? this.curd!.toJson() : null;
    data['cure'] = curb != null ? this.cure!.toJson() : null;
    data['curf'] = curb != null ? this.curf!.toJson() : null;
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
