class AuthModel {
  final String? token;
  final String? refreshToken;
  final String? scope;

  AuthModel({required this.token, required this.refreshToken, this.scope});

  factory AuthModel.fromJson(Map<String, dynamic> json) {
    return AuthModel(
      token: json['token'] as String?,
      refreshToken: json['refreshToken'] as String?,
      scope: json['scope'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {'token': token, 'refreshToken': refreshToken, 'scope': scope};
  }
}

class LoginRequest {
  String? username;
  String? password;

  LoginRequest({this.username, this.password});

  LoginRequest.fromJson(Map<String, dynamic> json) {
    username = json['username'];
    password = json['password'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['username'] = this.username;
    data['password'] = this.password;
    return data;
  }
}

class AuthWithRefreshRequest {
  String? refreshToken;

  AuthWithRefreshRequest({this.refreshToken});

  AuthWithRefreshRequest.fromJson(Map<String, dynamic> json) {
    refreshToken = json['refreshToken'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['refreshToken'] = this.refreshToken;
    return data;
  }
}
