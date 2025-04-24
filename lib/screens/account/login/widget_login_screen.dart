import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';

import '../../../bloc/auth/auth_bloc.dart';
import '../../../bloc/auth/auth_event.dart';
import '../../../bloc/auth/auth_state.dart';
import '../../../model/account/login_response_model.dart';
import '../../../service/app_constants.dart';
import '../../../utils/custom_colors.dart';
import '../../../utils/custom_images.dart';
import '../../../utils/custom_message.dart';
import '../../../utils/route_path.dart';
import '../../../utils/shared_preference.dart';
import '../../../utils/shared_utility.dart';

class WidgetLoginScreen extends StatefulWidget {
  const WidgetLoginScreen({super.key, required this.screenType});

  final int screenType;

  @override
  State<WidgetLoginScreen> createState() => _WidgetLoginScreenState();
}

class _WidgetLoginScreenState extends State<WidgetLoginScreen> {

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  bool passwordVisible = false;
  bool isDark = false;

  var session = PreferenceHelper();

  String themeChangeModeData = "3";

  bool isLoading = false;
  bool isDispose = false;
  String? errorMessage;

  @override
  void initState() {
    // TODO: implement initState

    getThemeData();
    super.initState();
  }

  getThemeData() async {

    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(PreferenceHelper.CHANGE_THEME_MODE);
    themeChangeModeData = themeMode ?? "3";
  }


  @override
  Widget build(BuildContext context) {

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        _listenerLoginBloc(context, state);
      },
      builder: (context, AuthState state) {
        return buildLogin(context);
      },
    );
  }

  _listenerLoginBloc(context, state) {
    if (state is GetAuthTokenLoadingState) {
      BlocProvider.of<AuthBloc>(context).add(ShowAuthLoaderEvent(true));
    } else if (state is GetAuthTokenErrorState) {
      BlocProvider.of<AuthBloc>(context).add(ShowAuthLoaderEvent(false));
      toastMessage(state.error, CustomColors.darkPrimaryColor,
       CustomColors.containerBG);

    } else if (state is GetAuthTokenLoadedState) {
      BlocProvider.of<AuthBloc>(context).add(ShowAuthLoaderEvent(false));
      if (state.resp.token!.isNotEmpty) {


        log(state.resp.token!);
        session.saveString(PreferenceHelper.TOKEN,"${state.resp.token}");


        GoRouter.of(context)
            .pushReplacementNamed(
            RoutePath.deviceScreen);
      } else {
        toastMessage("Auth token is empty",CustomColors.darkPrimaryColor,
            CustomColors.containerBG);
      }
    }

  }



  Widget buildLogin(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;

    isDark = themeChangeModeData == "1" ? false : themeChangeModeData == "2" ? true : brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
            statusBarBrightness: Brightness.light,
            // systemNavigationBarColor: Colors.white,
            statusBarColor: isDark
                ? CustomColors.primaryColor
                : CustomColors.darkPrimaryColor),
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height,

                  ),
                  child: IntrinsicHeight(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 80),
                        Center(
                          child: SvgPicture.asset(
                            width: 100,
                            height: 120,
                            isDark
                                ? CustomImages.darkLogoWithName
                                : CustomImages.logoWithName,
                            semanticsLabel: 'Dart Logo',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Center(
                          child: Text(
                            'V ${AppConstants.appVersion}',
                            maxLines: 1,
                            style:  TextStyle(
                              fontFamily: AppConstants.poppinsFamily,
                              fontWeight: FontWeight.w700,
                              color:  isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                              overflow: TextOverflow.ellipsis,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(height: 50),
                        Text(
                          "Sign In",
                          style: TextStyle(
                            fontSize: 28,
                            color: isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            fontFamily: AppConstants.poppinsFamily,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: emailController,
                          style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor),
                          cursorColor: isDark
                              ? Colors.white
                              : CustomColors.primaryColor,
                          decoration: InputDecoration(
                            labelText: 'Email',
                            labelStyle: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                                fontSize: 16),
                            hintText: 'Email',
                            hintStyle: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                                fontSize: 10),
                            focusColor: isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                                  width: 1.5,
                                ),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            disabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                                  width: 2,
                                ),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: isDark
                                      ? CustomColors.darkPrimaryBG
                                      : CustomColors.primaryColor,
                                  width: 2,
                                ),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            fillColor: isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            prefixIcon: Icon(
                              Icons.email,
                              size: 18,
                              color: isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                            ),
                            border: OutlineInputBorder(
                              borderSide: BorderSide(
                                  color: isDark
                                      ? CustomColors.darkPrimaryBG
                                      : CustomColors.primaryColor),
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextField(
                          controller: passwordController,
                          obscureText: passwordVisible,
                          style: TextStyle(
                              color: isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor),
                          decoration: InputDecoration(
                            labelText: 'Password',
                            labelStyle: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                                fontSize: 15),
                            hintText: 'Password',
                            hintStyle: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                                fontSize: 10),
                            focusColor: isDark
                                ? Colors.white
                                : CustomColors.primaryColor,
                            enabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                                  width: 1.5,
                                ),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            disabledBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: isDark
                                      ? CustomColors.darkPrimaryBG
                                      : CustomColors.primaryColor,
                                  width: 2,
                                ),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(
                                  color: isDark
                                      ? CustomColors.darkPrimaryBG
                                      : CustomColors.primaryColor,
                                  width: 2,
                                ),
                                borderRadius:
                                BorderRadius.all(Radius.circular(10))),
                            prefixIcon: Icon(
                              Icons.lock,
                              size: 18,
                              color: isDark
                                  ? Colors.white
                                  : CustomColors.primaryColor,
                            ),
                            border: const OutlineInputBorder(
                                borderSide: BorderSide()),
                            suffixIcon: IconButton(
                              icon: Icon(
                                passwordVisible
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                                size: 18,
                                color: isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                              ),
                              onPressed: () {
                                setState(
                                      () {
                                    passwordVisible = !passwordVisible;
                                  },
                                );
                              },
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        if (errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: Center(
                              child: Text(
                                errorMessage!,
                                style: const TextStyle(color: Colors.red),
                              ),
                            ),
                          ),
                        const SizedBox(height: 0),
                        InkWell(
                          onTap: () {
                            _showThemeChangeDialog(
                                context, themeChangeModeData);
                          },
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.settings,
                                size: 18,
                                color: isDark
                                    ? Colors.white
                                    : CustomColors.primaryColor,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "Change Theme",
                                style: TextStyle(
                                    fontSize: 15,
                                    color: isDark
                                        ? Colors.white
                                        : CustomColors.primaryColor,
                                    fontFamily: AppConstants.poppinsFamily,
                                    fontWeight: FontWeight.w500),
                              )
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        InkWell(
                          onTap: isLoading == true
                              ? null
                              : () async {
                            setState(() {
                              errorMessage = "";
                            });
                            if (emailController.text.isEmpty) {
                              CustomMessage.show(
                                  context, "Email Does not empty",
                                  onOkPressed: () {
                                    context.pop();
                                  });
                            } else if (passwordController
                                .text.isEmpty) {
                              CustomMessage.show(context,
                                  "Password Does not empty",
                                  onOkPressed: () {
                                    context.pop();
                                  });
                            } else {
                              FocusScope.of(context).unfocus();

                              Map<String, String> hashmap = {
                                "username": emailController.text.trim(),
                                "password": passwordController.text.trim()
                              };
                              session.saveString(PreferenceHelper.USER_DETAILS,hashmap.toString());

                              LoginRequest loginRequest =
                              LoginRequest(
                                username: emailController.text.trim(),
                                password: passwordController.text.trim(),
                              );

                              BlocProvider.of<AuthBloc>(context).add(GetAuthTokenEvent(loginRequest));
                            }
                          },
                          child: Container(
                            width: double.infinity,
                            height: 55,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              color: CustomColors.primaryColor,
                            ),
                            child: Center(
                                child: isLoading
                                    ? const CircularProgressIndicator(
                                    color: Colors.white)
                                    : const Text(
                                  "Sign In",
                                  style: TextStyle(
                                      fontSize: 20,
                                      color: Colors.white,
                                      fontFamily: AppConstants
                                          .poppinsFamily,
                                      fontWeight:
                                      FontWeight.w700),
                                )),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Center(
                            child: Text(
                              "Forgot Password",
                              style: TextStyle(
                                  fontSize: 15,
                                  color: isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                                  fontFamily: AppConstants.poppinsFamily,
                                  fontWeight: FontWeight.w500),
                            )),
                        const Spacer(),
                        Center(
                          child: Text("Don't have an account? ",
                              style: TextStyle(
                                  color: isDark
                                      ? Colors.white
                                      : CustomColors.primaryColor,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 15)),
                        ),
                        const SizedBox(height: 20),
                        Center(
                          child: Container(
                            decoration: const BoxDecoration(
                                color: CustomColors.lightPrimaryColor,
                                borderRadius:
                                BorderRadius.all(Radius.circular(5))),
                            child: Padding(
                              padding: const EdgeInsets.only(
                                  left: 12, right: 12, top: 6, bottom: 6),
                              child: GestureDetector(
                                onTap: () async {},
                                child: const Text(
                                  "Create Account",
                                  style: TextStyle(
                                      color: CustomColors.primaryColor,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 15),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        )


    );
  }



  Future<void> _showThemeChangeDialog(BuildContext context, theme) async {
    await showDialog<void>(
      context: context,
      barrierColor: Colors.grey,
      builder: (BuildContext context) {
        String themeChangeModeData = theme != "" && theme != null ? theme : "3";

        return Dialog(
          insetPadding: EdgeInsets.zero, // Remove padding for full-screen
          child: StatefulBuilder(
            builder: (BuildContext context, StateSetter setState) {
              return Container(
                decoration: BoxDecoration(
                  color: Colors.white, // Background color
                  borderRadius: BorderRadius.circular(10), // Custom radius
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text(
                        "Theme Change",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 25,
                          fontFamily: AppConstants.poppinsFamily,
                          color: CustomColors.primaryColor,
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      "Are you sure you want to Change theme?",
                      style: TextStyle(
                        fontFamily: AppConstants.poppinsFamily,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    const SizedBox(height: 50),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              // Light Mode Image
                              _buildThemeOption(
                                onTap: () {
                                  setState(() {
                                    themeChangeModeData = "1";
                                    print(
                                        "ahgghjasgdjga ${themeChangeModeData}");
                                  });
                                },
                                isSelected: themeChangeModeData == "1",
                                label: "Light Mode",
                                image: CustomImages.lightMode,
                              ),
                              // Dark Mode Image
                              _buildThemeOption(
                                onTap: () {
                                  setState(() {
                                    themeChangeModeData = "2";
                                    print(
                                        "ahgghjasgdjga ${themeChangeModeData}");
                                  });
                                },
                                isSelected: themeChangeModeData == "2",
                                label: "Dark Mode",
                                image: CustomImages.darkMode,
                              ),
                              // Auto Mode Image
                              _buildAutoModeOption(
                                onTap: () {
                                  setState(() {
                                    themeChangeModeData = "3";
                                    print(
                                        "ahgghjasgdjga ${themeChangeModeData}");
                                  });
                                },
                                isSelected: themeChangeModeData == "3",
                                leftImage: CustomImages.darkMode,
                                rightImage: CustomImages.autoDark,
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                    const SizedBox(height: 40),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _buildDialogButton(
                          label: "Cancel",
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                        ),
                        _buildDialogButton(
                          label: "Update",
                          onTap: () {

                            changeThemeMode(themeChangeModeData);
                            Navigator.of(context).pop();
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildThemeOption({
    required VoidCallback onTap,
    required bool isSelected,
    required String label,
    required String image,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? Colors.red : Colors.transparent,
                width: 4,
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Container(
                height: 100,
                width: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                  image: DecorationImage(
                    image: AssetImage(image),
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: CustomColors.primaryColor,
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAutoModeOption({
    required VoidCallback onTap,
    required bool isSelected,
    required String leftImage,
    required String rightImage,
  }) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        InkWell(
          onTap: onTap,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? Colors.red : Colors.transparent,
                width: 4,
              ),
              borderRadius: BorderRadius.circular(5),
            ),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Row(
                children: [
                  Container(
                    height: 100,
                    width: 35,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(5),
                        bottomLeft: Radius.circular(5),
                      ),
                      image: DecorationImage(
                        image: AssetImage(leftImage),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Container(
                    height: 100,
                    width: 35,
                    decoration: BoxDecoration(
                      borderRadius: const BorderRadius.only(
                        topRight: Radius.circular(5),
                        bottomRight: Radius.circular(5),
                      ),
                      image: DecorationImage(
                        image: AssetImage(rightImage),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: const Text(
            'Auto Mode',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: CustomColors.primaryColor,
              fontFamily: AppConstants.poppinsFamily,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDialogButton({
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: const BorderRadius.all(Radius.circular(50)),
      onTap: onTap,
      child: Container(
        width: 150,
        height: 50,
        decoration: const BoxDecoration(
          color: CustomColors.primaryColor,
          borderRadius: BorderRadius.all(Radius.circular(50)),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontFamily: AppConstants.poppinsFamily,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }


  void changeThemeMode(value){
    session.saveString(PreferenceHelper.CHANGE_THEME_MODE, value,);
    themeChangeModeData= value;

    BlocProvider.of<AuthBloc>(context).add(ThemeModeLoaderEvent(themeChangeModeData));
  }


}
