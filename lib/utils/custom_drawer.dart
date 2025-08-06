import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';
import 'package:go_router/go_router.dart';
import 'package:horizon_grid_app/bloc/device/device_bloc.dart';
import 'package:horizon_grid_app/utils/route_path.dart';
import 'package:horizon_grid_app/utils/shared_preference.dart';
import 'package:horizon_grid_app/bloc/auth/auth_bloc.dart';
import 'package:horizon_grid_app/bloc/auth/auth_event.dart';
import 'package:horizon_grid_app/bloc/auth/auth_state.dart';
import 'package:horizon_grid_app/bloc/device/device_event.dart';
import 'package:horizon_grid_app/bloc/device/device_state.dart';
import 'package:horizon_grid_app/model/drawer_model.dart';
import 'package:horizon_grid_app/service/app_constants.dart';
import 'package:horizon_grid_app/utils/custom_colors.dart';
import 'package:horizon_grid_app/utils/custom_images.dart';

class CustomDrawer extends StatefulWidget {
  final String email;
  final String isDark;

  const CustomDrawer({super.key, required this.email, required this.isDark});

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  var session = PreferenceHelper();
  BuildContext? deviceContext;
  BuildContext? authContext;
  List<DrawerModel> list = [
    DrawerModel(CustomImages.homeLogo, "Home"),
    DrawerModel(CustomImages.themeLogo, " Change Theme"),
    DrawerModel(CustomImages.changePasswordIcon, " Change Password"),
  ];

  String themeChangeModeData = "3";

  @override
  void initState() {
    themeChangeModeData = widget.isDark;
    super.initState();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
  }

  reload() {
    if (mounted) {
      setState(() {
        // your update here
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<DeviceBloc, DeviceState>(
      buildWhen: (context, state) {
        return (state is GetDeviceListInitialState);
      },
      listener: (context, state) {},
      builder: (context, DeviceState state) {
        deviceContext = context;

        return BlocConsumer<AuthBloc, AuthState>(
          listener: (context, state) {
            if (state is LogoutLoadingState) {
            } else if (state is LogoutErrorState) {
              session.saveString(PreferenceHelper.TOKEN, "");
              GoRouter.of(context).pushReplacementNamed(RoutePath.loginScreen);
            } else if (state is LogoutLoadedState) {
              if (state.resp == true) {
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
            authContext = context;
            return buildDrawer(context);
          },
        );
      },
    );
  }

  Widget buildDrawer(BuildContext context) {
    var brightness = MediaQuery.of(context).platformBrightness;

    bool isDark =
        themeChangeModeData == "1"
            ? false
            : themeChangeModeData == "2"
            ? true
            : brightness == Brightness.dark;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.7,
        // Drawer width
        margin: const EdgeInsets.only(right: 15, top: 15, bottom: 15),
        // 20px gap
        decoration: BoxDecoration(
          color: isDark ? CustomColors.primaryColor : Colors.white,
          boxShadow: const [
            BoxShadow(
              color: Colors.black12,
              blurRadius: 10,
              offset: Offset(-5, 0),
            ),
          ],
          borderRadius: const BorderRadius.horizontal(
            left: Radius.circular(16),
            right: Radius.circular(16),
          ),
        ),
        child: Column(
          children: [
            Column(
              children: [
                const SizedBox(height: 20),
                SvgPicture.asset(
                  isDark ? CustomImages.logo2 : CustomImages.logo3,
                  semanticsLabel: 'Dart Logo',
                ),
                const SizedBox(height: 20),
                Text(
                  widget.email ?? 'spdemergeyncy@gmail.com',
                  maxLines: 1,
                  style: TextStyle(
                    overflow: TextOverflow.ellipsis,
                    color: isDark ? Colors.white : CustomColors.primaryColor,
                    fontFamily: AppConstants.poppinsFamily,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 15),
                const Divider(height: 1, color: CustomColors.powerOff),
                const SizedBox(height: 20),
                SizedBox(
                  height: 250,
                  child:
                      list.isNotEmpty == true
                          ? ListView.builder(
                            itemCount: list.length,
                            physics: NeverScrollableScrollPhysics(),
                            itemBuilder: (BuildContext conTxt, int index) {
                              return Padding(
                                padding: const EdgeInsets.only(
                                  left: 10,
                                  right: 10,
                                ),
                                child: Container(
                                  decoration: BoxDecoration(
                                    color:
                                        index == AppConstants.drawerCount
                                            ? isDark
                                                ? Colors.white
                                                : CustomColors.primaryColor
                                            : Colors.transparent,
                                    borderRadius: const BorderRadius.horizontal(
                                      left: Radius.circular(16),
                                      right: Radius.circular(16),
                                    ),
                                  ),
                                  child: InkWell(
                                    onTap: () {
                                      // selectedColor(context,index, isDark);

                                      setState(() {
                                        AppConstants.drawerCount = index;
                                        if (AppConstants.drawerCount == 0) {
                                        } else if (AppConstants.drawerCount ==
                                            1) {
                                          _showThemeChangeDialog(
                                            context,
                                            widget.isDark,
                                          );
                                        } else if (AppConstants.drawerCount ==
                                            2) {
                                          Navigator.pop(context);
                                          GoRouter.of(context).pushNamed(
                                            RoutePath.changePasswordScreen,
                                          );
                                        }
                                      });
                                    },
                                    child: ListTile(
                                      horizontalTitleGap: 5.0,
                                      contentPadding: const EdgeInsets.only(
                                        left: 20,
                                        right: 10,
                                      ),
                                      trailing: Icon(
                                        Icons.arrow_forward_ios_rounded,
                                        color:
                                            index == AppConstants.drawerCount
                                                ? isDark
                                                    ? CustomColors.primaryColor
                                                    : Colors.white
                                                : CustomColors.powerOff,
                                        size: 18,
                                      ),
                                      leading: SvgPicture.asset(
                                        width: 15,
                                        height: 15,
                                        list[index].icon,
                                        colorFilter: ColorFilter.mode(
                                          index == AppConstants.drawerCount
                                              ? isDark
                                                  ? CustomColors.primaryColor
                                                  : Colors.white
                                              : isDark
                                              ? Colors.white
                                              : CustomColors.primaryColor,
                                          BlendMode.srcIn,
                                        ),
                                        semanticsLabel: 'Dart Logo',
                                      ),
                                      title: Align(
                                        alignment:
                                            AlignmentDirectional.topStart,
                                        child: Text(
                                          list[index].name,
                                          style: TextStyle(
                                            color:
                                                index ==
                                                        AppConstants.drawerCount
                                                    ? isDark
                                                        ? CustomColors
                                                            .primaryColor
                                                        : Colors.white
                                                    : isDark
                                                    ? Colors.white
                                                    : CustomColors.primaryColor,
                                            fontFamily:
                                                AppConstants.poppinsFamily,
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          )
                          : SizedBox(),
                ),
              ],
            ),
            const SizedBox(height: 40),
            Spacer(),

            ListTile(
              contentPadding: EdgeInsets.only(left: 30, right: 20),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                color: CustomColors.powerOff,
                size: 18,
              ),
              leading: SvgPicture.asset(
                width: 18,
                height: 18,
                CustomImages.logoutLogo,
                colorFilter: ColorFilter.mode(
                  isDark ? Colors.white : CustomColors.primaryColor,
                  BlendMode.srcIn,
                ),
                semanticsLabel: 'Dart Logo',
              ),
              title: Text(
                'Logout',
                style: TextStyle(
                  color: isDark ? Colors.white : CustomColors.primaryColor,
                  fontFamily: AppConstants.poppinsFamily,
                  fontSize: 15,
                  fontWeight: FontWeight.w400,
                ),
              ),
              onTap: () {
                _showLogoutDialog(context, isDark);
              },
            ),
            const SizedBox(height: 10),

            Text(
              'V ${AppConstants.appVersion}',
              style: TextStyle(
                color: isDark ? Colors.white : CustomColors.primaryColor,
                fontFamily: AppConstants.poppinsFamily,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showLogoutDialog(BuildContext context, isDark) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          height: 250,
          child: Stack(
            children: [
              Positioned(
                right: 15,
                bottom: 180,
                child: InkWell(
                  onTap: () => Navigator.of(context).pop(),
                  child: SvgPicture.asset(
                    width: 40,
                    height: 40,
                    CustomImages.closeIcon,
                    semanticsLabel: 'Dart Logo',
                  ),
                ),
              ),
              Positioned(
                left: 0,
                bottom: 0,
                right: 0,
                child: Container(
                  height: 160,
                  decoration: BoxDecoration(
                    color: isDark ? CustomColors.primaryColor : Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(20),
                      topRight: Radius.circular(20),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      const SizedBox(height: 30),
                      Text(
                        "Are you sure you want to log out?",
                        style: TextStyle(
                          color:
                              isDark ? Colors.white : CustomColors.primaryColor,
                        ),
                      ),
                      const SizedBox(height: 30),
                      InkWell(
                        onTap: () {
                          Navigator.pop(context);

                          BlocProvider.of<AuthBloc>(
                            authContext!,
                          ).add(LogoutEvent());
                        },
                        child: Padding(
                          padding: const EdgeInsets.only(left: 20, right: 20),
                          child: Container(
                            decoration: BoxDecoration(
                              color:
                                  isDark
                                      ? CustomColors.darkPrimaryColor
                                      : CustomColors.primaryColor,
                              borderRadius: const BorderRadius.all(
                                Radius.circular(10),
                              ),
                            ),
                            child: const Padding(
                              padding: EdgeInsets.only(top: 10, bottom: 10),
                              child: Center(
                                child: Text(
                                  'Log Out',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontFamily: AppConstants.poppinsFamily,
                                    fontSize: 20,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void changeThemeMode(value) {
    session.saveString(PreferenceHelper.CHANGE_THEME_MODE, value);
    setState(() {
      themeChangeModeData = value;
    });
    BlocProvider.of<DeviceBloc>(
      deviceContext!,
    ).add(DeviceThemeModeLoaderEvent(themeChangeModeData));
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
                                      "ahgghjasgdjga ${themeChangeModeData}",
                                    );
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
                                      "ahgghjasgdjga ${themeChangeModeData}",
                                    );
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
                                      "ahgghjasgdjga ${themeChangeModeData}",
                                    );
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
                            FocusScope.of(context).unfocus();
                            reload();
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
        const Center(
          child: Text(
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
}
