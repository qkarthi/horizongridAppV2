import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/auth/auth_bloc.dart';
import 'package:horizon_grid_app/bloc/auth/auth_event.dart';
import 'package:horizon_grid_app/bloc/auth/auth_state.dart';
import 'package:horizon_grid_app/model/account/change_password_request_model.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/media_query.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/utils/shared_utility.dart';

class WidgetChangePassword extends StatefulWidget {
  const WidgetChangePassword({super.key, required this.screenType});

  final int screenType;

  @override
  State<WidgetChangePassword> createState() => _WidgetChangePasswordState();
}

class _WidgetChangePasswordState extends State<WidgetChangePassword> {
  TextEditingController oldPasswordTextEditingController =
  TextEditingController(text: "");
  TextEditingController newPasswordTextEditingController =
  TextEditingController(text: "");
  TextEditingController conformPasswordTextEditingController =
  TextEditingController(text: "");

  bool _oldPasswordObscureText = true;
  bool _newPasswordObscureText = true;
  bool _confirmPasswordObscureText = true;
  bool showShimmer = false;
  bool isDark = false;
  String themeChangeModeData = "3";

  BuildContext? globalBloc;
  var session = PreferenceHelper();

  ChangePasswordRequest? changePasswordRequest;

  @override
  void initState() {
    getThemeData();
    super.initState();
  }

  getThemeData() async {

    final preferenceHelper = PreferenceHelper();
    final themeMode = await preferenceHelper.getString(PreferenceHelper.CHANGE_THEME_MODE);
    setState(() {
      themeChangeModeData = themeMode ?? "3";

    });
  }

  Widget build(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;

    isDark = themeChangeModeData == "1" ? false : themeChangeModeData == "2" ? true : brightness == Brightness.dark;

    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is ChangePasswordLoadingState) {
        } else if (state is ChangePasswordErrorState) {
          showAppToast(msg:  state.error,textColor:  CustomColors.darkPrimaryColor,
            bgColor:   CustomColors.containerBG);
        } else if (state is ChangePasswordLoadedState) {
          if (state.resp.token != null && state.resp.token!.isNotEmpty) {
            showAppToast(msg: "Password changed successfully",textColor:  CustomColors.darkPrimaryColor,
             bgColor:    CustomColors.containerBG);

            BlocProvider.of<AuthBloc>(
              context,
            ).add(LogoutEvent());


          }
        }


        if (state is LogoutLoadingState) {
        } else if (state is LogoutErrorState) {
          Navigator.pop(context, true);
          session.saveString(PreferenceHelper.TOKEN, "");
          GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
        } else if (state is LogoutLoadedState) {
          if (state.resp == true) {
            Navigator.pop(context, true);
            session.saveString(PreferenceHelper.TOKEN, "");
            GoRouter.of(
              context,
            ).pushReplacementNamed(RoutePath.loginScreen);
          }
          if (mounted) {
            Navigator.of(context).pop();
          }
        }


      },
      builder: (context, AuthState state) {
        return buildChangePassword(context);
      },
    );
  }


  Widget buildChangePassword(BuildContext context) {
    return Column(
      children: [
        Column(children: [
          Container(
            height: CalculateWidgetHeight(0.024).widgetHeight,
          ),
          oldPasswordField(),
          Container(
            height: CalculateWidgetHeight(0.024).widgetHeight,
          ),
          newPasswordField(),
          Container(
            height: CalculateWidgetHeight(0.024).widgetHeight,
          ),
          confirmPasswordField(),
          const SizedBox(
            height: 12,
          ),
          Text(
            "Note: Password must be atleast 8 characters long.",

            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: CustomColors.darkPrimaryColor,),
            //  style: Theme.of(context).custom().textBody10_GreenDark_N,
          ),
          Container(
            height: CalculateWidgetHeight(0.040).widgetHeight,
          ),
        ]),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            changePasswordButton(context),
          ],
        ),
      ],
    );
  }

  Widget oldPasswordField() {
    return TextFormField(
      controller: oldPasswordTextEditingController,
      showCursor: true,
      obscureText: _oldPasswordObscureText,
      style: TextStyle(
          color: isDark
              ? Colors.white
              : CustomColors.primaryColor),
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      decoration: InputDecoration(
        labelText: 'Old Password',
        labelStyle: TextStyle(
            color: isDark
                ? Colors.white
                : CustomColors.primaryColor,
            fontSize: 15),
        hintText: 'Old Password',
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
            _oldPasswordObscureText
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
                    _oldPasswordObscureText = !_oldPasswordObscureText;
              },
            );
          },
        ),
      ),
    );
  }

  Widget newPasswordField() {
    return TextFormField(
      controller: newPasswordTextEditingController,
      showCursor: true,
      obscureText: _newPasswordObscureText,
      style: TextStyle(
          color: isDark
              ? Colors.white
              : CustomColors.primaryColor),
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      decoration: InputDecoration(
        labelText: 'New Password',
        labelStyle: TextStyle(
            color: isDark
                ? Colors.white
                : CustomColors.primaryColor,
            fontSize: 15),
        hintText: 'New Password',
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
            _newPasswordObscureText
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
                    _newPasswordObscureText = !_newPasswordObscureText;
              },
            );
          },
        ),
      ),
    );
  }

  Widget confirmPasswordField() {
    return TextFormField(
      controller: conformPasswordTextEditingController,
      showCursor: true,
      obscureText: _confirmPasswordObscureText,
      style: TextStyle(
          color: isDark
              ? Colors.white
              : CustomColors.primaryColor),
      enableSuggestions: false,
      autocorrect: false,
      keyboardType: TextInputType.visiblePassword,
      decoration: InputDecoration(
        labelText: 'Confirm Password',
        labelStyle: TextStyle(
            color: isDark
                ? Colors.white
                : CustomColors.primaryColor,
            fontSize: 15),
        hintText: 'Confirm Password',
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
            _confirmPasswordObscureText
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
                    _confirmPasswordObscureText = !_confirmPasswordObscureText;
              },
            );
          },
        ),
      ),
    );
  }

  Widget changePasswordButton(context) {
    return Column(
      children: [


        InkWell(
          onTap: (){
            checkNetworkConnect().then((internet) {
              if (internet) {
                FocusScopeNode currentFocus = FocusScope.of(context);
                FocusScope.of(context).requestFocus(FocusNode());
                if (!currentFocus.hasPrimaryFocus) {
                  currentFocus.unfocus();
                }
                if (oldPasswordTextEditingController.text.isEmpty) {
                  showAppToast(
                     msg:  "Old Password is required",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG);
                } else if (newPasswordTextEditingController
                    .text.isEmpty) {
                  showAppToast(
                      msg: "New Password is required",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG);
                } else if (conformPasswordTextEditingController
                    .text.isEmpty) {
                  showAppToast(
                     msg:  "Conform Password is required",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG);
                } else if (newPasswordTextEditingController
                    .text.length < 8 ) {
                  showAppToast(
                    msg:   "New Password must be atleast 8 characters long.",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG);
                  return;
                } else if (conformPasswordTextEditingController
                    .text.length < 8 ) {
                  showAppToast(
                     msg:  "Confirm Password must be atleast 8 characters long.",
                     textColor:  CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG);
                  return;
                }  else if (newPasswordTextEditingController.text ==
                    conformPasswordTextEditingController.text) {
                  changePasswordRequest = ChangePasswordRequest(
                    currentPassword: oldPasswordTextEditingController.text,
                    newPassword: newPasswordTextEditingController.text,
                  );
                  BlocProvider.of<AuthBloc>(context).add(ChangePasswordEvent(changePasswordRequest!));
                } else {
                  showAppToast(
                    msg:   "Password not matched",
                    textColor:   CustomColors.darkPrimaryColor,
                     bgColor:  CustomColors.containerBG);
                }
              }
            });
          },
          child: Container(
            width: double.infinity,
            height: 55,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: CustomColors.darkPrimaryColor,
            ),
            child: Center(
                child:  const Text(
                  "Submit",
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
      ],
    );
  }
}
