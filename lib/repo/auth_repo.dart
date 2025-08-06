import 'package:horizon_grid_app/model/account/login_response_model.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/service/http_service.dart';
import 'package:horizon_grid_app/service/response/base_response.dart';

class AuthRepo {
  static getAuthToken(Map<String, dynamic> authTokenJson) {
    return HttpService(
      url: AppConstants.baseURL + AppConstants.loginApi,
      body: authTokenJson,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        AuthModel temp = AuthModel.fromJson(baseResponse.data);
        return temp;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static getAuthTokenWithRefresh(Map<String, dynamic> authTokenJson) {
    return HttpService(
      url: AppConstants.baseURL + AppConstants.loginApi,
      body: authTokenJson,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        AuthModel temp = AuthModel.fromJson(baseResponse.data);
        return temp;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }


  static changePassword(Map<String, dynamic> changePasswordJson) {
    return HttpService(
      url: AppConstants.baseURL + AppConstants.changePasswordApi,
      body: changePasswordJson,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        AuthModel temp = AuthModel.fromJson(baseResponse.data);
        return temp;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static logout() {
    return HttpService(
      url: AppConstants.baseURL + AppConstants.logOut,
      body: {},
      parse: (response) {
        bool val = true;
        return val;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }
}
