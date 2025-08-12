import 'package:horizon_grid_app/model/device/device_onoff_request.dart';
import 'package:horizon_grid_app/model/device/device_list_response.dart'
    as device_list;
import 'package:horizon_grid_app/model/log_response.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/service/http_service.dart';
import 'package:horizon_grid_app/service/response/base_response.dart';
import 'package:horizon_grid_app/screens/template/model/scheduler_response.dart';

class DeviceRepo {
  static getDeviceList() {
    return HttpService(
      url: AppConstants.baseSecondURL + AppConstants.getDeviceList,
      body: {},
      parse: (response) {
        BaseResponseModel baseResponse = response;
        device_list.DeviceListResponseModel temp = device_list
            .DeviceListResponseModel.fromJson(baseResponse.data);
        return temp;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static getSchedule(body) {
    return HttpService(
      url: AppConstants.baseSecondURL + AppConstants.schedule,
      body: body,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        Scheduler temp = Scheduler.fromJson(baseResponse.data);
        return temp;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static deviceOnOff(deviceId, body) {
    return HttpService(
      url:
          AppConstants.baseURL + AppConstants.deviceOnOff + deviceId.toString(),
      body: body,
      parse: (response) {
        BaseResponseModel baseResponse = response;

        return baseResponse;
      },
      errparse: (response) {
        BaseResponseModel err = response;
        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static deviceOffCheck(deviceId, body) {
    return HttpService(
      url:
          AppConstants.baseURL +
          AppConstants.deviceOffline +
          deviceId.toString(),
      body: body,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        DeviceCheck check = DeviceCheck.fromJson(baseResponse.data);
        return check;
      },
      errparse: (response) {
        BaseResponseModel err = response;
        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static deviceEdit(deviceId, body) {
    return HttpService(
      url:
          "${AppConstants.baseURL}${AppConstants.deviceEdit}$deviceId/SHARED_SCOPE",
      body: body,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        return baseResponse;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static updateSharedScope(deviceId, body) {
    return HttpService(
      url:
          "${AppConstants.baseURL}${AppConstants.deviceEdit}$deviceId/SHARED_SCOPE",
      body: body,
      parse: (response) {
        BaseResponseModel baseResponse = response;
        return baseResponse;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }

  static getLogs(deviceId, queryParameter) {
    String queryString = Uri(queryParameters: queryParameter).query;

    return HttpService(
      url:
          "${AppConstants.baseURL + AppConstants.deviceEdit + deviceId}/values/timeseries?$queryString",
      parse: (response) {
        BaseResponseModel baseResponse = response;
        LogResponse temp = LogResponse.fromJson(baseResponse.data);
        return temp;
      },
      errparse: (response) {
        BaseResponseModel err = response;

        ErrorModel errResponse = err.error!;
        return errResponse;
      },
    );
  }
}
