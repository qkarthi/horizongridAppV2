import 'package:equatable/equatable.dart';

import '../../model/account/change_password_request_model.dart';
import '../../model/account/login_response_model.dart';

abstract class AuthEvent extends Equatable {}

class GetAuthTokenEvent extends AuthEvent {
  final LoginRequest loginRequest;

  GetAuthTokenEvent(this.loginRequest);

  @override
  List<Object?> get props => [loginRequest];
}

class GetAuthTokenWithRefreshEvent extends AuthEvent {
  final AuthWithRefreshRequest authWithRefreshRequest;

  GetAuthTokenWithRefreshEvent(this.authWithRefreshRequest);

  @override
  List<Object?> get props => [authWithRefreshRequest];
}

class ChangePasswordEvent extends AuthEvent {
  final ChangePasswordRequest changePasswordRequest;

  ChangePasswordEvent(this.changePasswordRequest);

  @override
  List<Object?> get props => [changePasswordRequest];
}

class LogoutEvent extends AuthEvent {
  LogoutEvent();

  @override
  List<Object?> get props => [];
}

class ShowAuthLoaderEvent extends AuthEvent {
  final bool showLoader;

  ShowAuthLoaderEvent(this.showLoader);

  @override
  List<Object?> get props => [showLoader];
}

class ThemeModeLoaderEvent extends AuthEvent {
  final String isDark;

  ThemeModeLoaderEvent(this.isDark);

  @override
  List<Object?> get props => [isDark];
}
