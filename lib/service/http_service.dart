import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:horizon_grid_app/service/response/base_response.dart';
import 'package:horizon_grid_app/service/response/error_response.dart';
import 'package:http/http.dart' as http;
import '../main.dart';
import '../utils/shared_preference.dart';
import '../utils/shared_utility.dart';
import 'app_constants.dart';

class HttpService<T> {
  final String? url;
  final dynamic body;
  T Function(BaseResponseModel response)? parse;
  T Function(BaseResponseModel response)? errparse;

  HttpService({this.url, this.body, this.parse, this.errparse});
}

class APIWeb {

  Future<T> getDeviceList<T>(HttpService<T> resource) async {
    try {
      bool isNetworkConnected = await checkNetwork();

      if (isNetworkConnected) {

            var request = http.Request(
                'GET',
                Uri.parse("${AppConstants.baseSecondURL}getData"),
              )
              ..headers.addAll({
                "Authorization": "Bearer ${await PreferenceHelper().getString(PreferenceHelper.TOKEN)}",
                HttpHeaders.contentTypeHeader: "application/json",
              });
            var params = {};
            request.body = jsonEncode(params);
            final response = await request.send().timeout(
              const Duration(seconds: 100),
            );
            dynamic body = await response.stream.bytesToString();


        dynamic res;

        var responseJson = jsonDecode(body);
            log(body+"getdata");

        if (response.statusCode == 200) {
          res = resource.parse!(BaseResponseModel.success(responseJson));
        } else {
          final data = ErrorResponseModel.fromJson(responseJson);
          res = resource.errparse!(
            BaseResponseModel.error(
              ErrorModel(message: data.message ?? "", code: data.status),
            ),
          );
        }
        return res;
      } else {
        return buildExceptionMessage(resource, "Enable your internet", 700);
      }
    } catch (ex) {
      return buildExceptionMessage(resource, ex.toString(), 600);
    }
  }

  Future<T> get<T>(HttpService<T> resource) async {
    try {
      bool isNetworkConnected = await checkNetwork();

      if (isNetworkConnected) {

        var request = http.Request(
          'GET',
          Uri.parse(resource.url!),
        )..headers.addAll({
          "Content-Type": "application/json",
          "Authorization":
          "Bearer ${await PreferenceHelper().getString(PreferenceHelper.TOKEN)}",
        });
        var params = {};

        final response = await request.send().timeout(
          const Duration(seconds: 100),
        );
        dynamic body = await response.stream.bytesToString();


        dynamic res;


        Map<String,dynamic> responseJson={};
        if(body.toString().isNotEmpty){
          responseJson = jsonDecode(body);
        }

        log(body+"getdata");
        // request.body = jsonEncode(params);
        // http.Response response = (await request.send().timeout(const Duration(seconds: 100))) as http.Response;
        //
        // // final response = await http
        // //     .get(
        // //       Uri.parse(resource.url!),
        // //       headers: {
        // //         "Content-Type": "application/json",
        // //         "Authorization":
        // //             "Bearer ${await PreferenceHelper().getString(PreferenceHelper.TOKEN)}",
        // //       },
        // //     )
        // //     .timeout(const Duration(seconds: 100));
        // dynamic res;
        // log(response.body+"getdata");
        // var responseJson = jsonDecode(response.body);
        if (response.statusCode == 200) {
          res = resource.parse!(BaseResponseModel.success(responseJson));
        } else {
          final data = ErrorResponseModel.fromJson(responseJson);
          res = resource.errparse!(
            BaseResponseModel.error(
              ErrorModel(message: data.message ?? "", code: data.status),
            ),
          );
        }
        return res;
      } else {
        return buildExceptionMessage(resource, "Enable your internet", 700);
      }
    } catch (ex) {
      return buildExceptionMessage(resource, ex.toString(), 600);
    }
  }

  Future<T> post<T>(HttpService<T> resource) async {
    try {
      bool isNetworkConnected = await checkNetwork();

      if (isNetworkConnected) {

        var request = http.Request(
          'POST',
          Uri.parse(resource.url!),
        )
          ..headers.addAll({
            "Authorization": "Bearer ${await PreferenceHelper().getString(PreferenceHelper.TOKEN)}",
            HttpHeaders.contentTypeHeader: "application/json",
            "callMethod": "DOCTOR_AVAILABILITY",
          });
        var params = resource.body;
        request.body = jsonEncode(params);
        final response = await request.send().timeout(
          const Duration(seconds: 100),
        );
        dynamic body = await response.stream.bytesToString();
        dynamic res;
        log(body.toString());
        log(response.statusCode.toString()+"Response");
        Map<String,dynamic> responseJson={};
        if(body.toString().isNotEmpty){
         responseJson = jsonDecode(body);
        }
        if (response.statusCode == 200) {
          res = resource.parse!(BaseResponseModel.success(responseJson));

        } else {
          final data = ErrorResponseModel.fromJson(responseJson);

          if(data.status == 401 && data.errorCode == 11)
          {
            return buildTokenExpiredNavigator(resource);
          }
          else
          {
            res = resource.errparse!(
              BaseResponseModel.error(
                ErrorModel(message: data.message ?? "", code: data.status),
              ),
            );
          }
        }
        return res;
      } else {
        return buildExceptionMessage(resource, "Enable your internet", 700);
      }
    } catch (ex) {
      return buildExceptionMessage(resource, ex.toString(), 600);
    }
  }

  buildTokenExpiredNavigator(dynamic resource) {
    var session = PreferenceHelper();
    session.saveString(PreferenceHelper.TOKEN, "");

    NavigationService.goToLogin();

    Fluttertoast.showToast(msg: "Session expired, Please login again to continue.");
    buildTokenExpiredErrorResponse(resource);
  }

  buildTokenExpiredErrorResponse(dynamic resource) {
    return resource.errparse!(BaseResponseModel.error(
      ErrorModel(message:  "Session expired, Please login again to continue.", code: 401),
    ),);
  }

  buildExceptionMessage(resource, message, statusCode) {
    return resource.errparse!(
      BaseResponseModel.error(ErrorModel(message: message, code: statusCode)),
    );
  }
}
