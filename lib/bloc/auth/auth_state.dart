import 'package:equatable/equatable.dart';

import '../../model/account/login_response_model.dart';

abstract class AuthState extends Equatable {}

class GetAuthTokenInitialState extends AuthState {
  @override
  List<Object?> get props => [];
}

class GetAuthTokenLoadingState extends AuthState {
  @override
  List<Object?> get props => [];
}

class GetAuthTokenLoadedState extends AuthState {
  final AuthModel resp;

  GetAuthTokenLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class GetAuthTokenErrorState extends AuthState {
  final String error;

  GetAuthTokenErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class GetAuthTokenWithRefreshLoadingState extends AuthState {
  @override
  List<Object?> get props => [];
}

class GetAuthTokenWithRefreshLoadedState extends AuthState {
  final AuthModel resp;

  GetAuthTokenWithRefreshLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class GetAuthTokenWithRefreshErrorState extends AuthState {
  final String error;

  GetAuthTokenWithRefreshErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class ChangePasswordLoadingState extends AuthState {
  @override
  List<Object?> get props => [];
}

class ChangePasswordLoadedState extends AuthState {
  final AuthModel resp;

  ChangePasswordLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class ChangePasswordErrorState extends AuthState {
  final String error;

  ChangePasswordErrorState(this.error);

  @override
  List<Object?> get props => [error];
}

class ShowLoaderLoadedState extends AuthState {
  final bool showLoader;

  ShowLoaderLoadedState(this.showLoader);

  @override
  List<Object?> get props => [showLoader];
}

class ThemeModeLoadedState extends AuthState {
  final String isDark;

  ThemeModeLoadedState(this.isDark);

  @override
  List<Object?> get props => [isDark];
}

class LogoutLoadingState extends AuthState {
  @override
  List<Object?> get props => [];
}

class LogoutLoadedState extends AuthState {
  final bool resp;

  LogoutLoadedState(this.resp);

  @override
  List<Object?> get props => [resp];
}

class LogoutErrorState extends AuthState {
  final String error;

  LogoutErrorState(this.error);

  @override
  List<Object?> get props => [error];
}
