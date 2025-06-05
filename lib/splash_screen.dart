import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/screens/device/device_details/device_details.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/custom_images.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  var session = PreferenceHelper();

  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 3));
    var loginData = await session.getString(PreferenceHelper.TOKEN);

    if (loginData?.isNotEmpty == true) {
      GoRouter.of(context).pushReplacementNamed(RoutePath.deviceScreen);
    } else {
      GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: CustomColors.primaryColor,
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            bottom: 0,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgPicture.asset(
                  width: 120,
                  height: 120,
                  CustomImages.logo2,
                  semanticsLabel: 'Dart Logo',
                ),
                const SizedBox(height: 20),
                SvgPicture.asset(
                  width: 190,
                  height: 14,
                  CustomImages.logoName,
                  semanticsLabel: 'Dart Logo',
                ),
              ],
            ),
          ),
          Positioned(
            bottom: 10,
            right: 0,
            left: 0,
            child: Column(
              children: [
                Text(
                  'V ${AppConstants.appVersion}',
                  maxLines: 1,
                  style: const TextStyle(
                    fontFamily: AppConstants.poppinsFamily,
                    fontWeight: FontWeight.w500,
                    color: Colors.white,
                    overflow: TextOverflow.ellipsis,
                    fontSize: 15,
                  ),
                ),
                SizedBox(height: 10),
                SizedBox(
                  width: 15,
                  height: 15,
                  child: CircularProgressIndicator(
                    strokeWidth: 1,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
