import 'dart:developer';

import '../../repo/auth_repo.dart';
import '../../service/http_service.dart';
import '../../service/response/base_response.dart';
import 'auth_event.dart';
import 'auth_state.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc() : super(GetAuthTokenInitialState()) {
    on<GetAuthTokenEvent>(getAuthToken);
    on<GetAuthTokenWithRefreshEvent>(getAuthTokenWithRefreshToken);
    on<ChangePasswordEvent>(changePassword);
    on<ShowAuthLoaderEvent>(getLoaderStatus);
    on<ThemeModeLoaderEvent>(themeMode);
    on<LogoutEvent>(logout);
  }
}

void getAuthToken(GetAuthTokenEvent event, Emitter<AuthState> emit) async {
  try {
    emit(GetAuthTokenLoadingState());
    final data = await APIWeb().post(
      AuthRepo.getAuthToken(event.loginRequest.toJson()),
    );
    if (data is ErrorModel) {
      emit(GetAuthTokenErrorState(data.message!));
    } else {
      emit(GetAuthTokenLoadedState(data));
    }
  } catch (ex) {
    emit(GetAuthTokenErrorState(ex.toString()));
  }
}

void getAuthTokenWithRefreshToken(GetAuthTokenWithRefreshEvent event, Emitter<AuthState> emit) async {
  try {
    emit(GetAuthTokenWithRefreshLoadingState());
    final data = await APIWeb().post(
      AuthRepo.getAuthTokenWithRefresh(event.authWithRefreshRequest.toJson()),
    );
    if (data is ErrorModel) {
      emit(GetAuthTokenWithRefreshErrorState(data.message!));
    } else {
      emit(GetAuthTokenWithRefreshLoadedState(data));
    }
  } catch (ex) {
    emit(GetAuthTokenWithRefreshErrorState(ex.toString()));
  }
}

void changePassword(ChangePasswordEvent event, Emitter<AuthState> emit) async {
  try {
    emit(ChangePasswordLoadingState());
    final data = await APIWeb().post(
      AuthRepo.changePassword(event.changePasswordRequest.toJson()),
    );
    if (data is ErrorModel) {
      emit(ChangePasswordErrorState(data.message!));
    } else {
      emit(ChangePasswordLoadedState(data));
    }
  } catch (ex) {
    emit(ChangePasswordErrorState(ex.toString()));
  }
}

void logout(LogoutEvent event, Emitter<AuthState> emit) async {
  try {
    emit(LogoutLoadingState());
    final data = await APIWeb().post(AuthRepo.logout());
    if (data is ErrorModel) {
      emit(LogoutErrorState(data.message!));
    } else {
      emit(LogoutLoadedState(data));
    }
  } catch (ex) {
    emit(LogoutErrorState(ex.toString()));
  }
}

void getLoaderStatus(ShowAuthLoaderEvent event, Emitter<AuthState> emit) async {
  try {
    emit(ShowLoaderLoadedState(event.showLoader));
  } catch (ex) {}
}

void themeMode(ThemeModeLoaderEvent event, Emitter<AuthState> emit) async {
  try {
    emit(ThemeModeLoadedState(event.isDark));
  } catch (ex) {}
}
