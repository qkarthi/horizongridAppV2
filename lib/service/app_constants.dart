
class AppConstants{

static String appVersion= "1.5.4kighfx";
  static String dummyBaseURL= 'https://fakestoreapi.com/';
  // static String baseURL= 'http://qkarthi.asuscomm.com:8873/api/';
  // static String baseSecondURL = 'http://qkarthi.asuscomm.com:8085/';

  //static String baseURL= 'http://horizongrid.in:8873/api/';
  //static String baseSecondURL = 'http://horizongrid.in:8085/';


  static String baseURL= 'https://dashboard.horizongrid.in/api/';
  static String baseSecondURL = 'https://api.horizongrid.in/';

  static String token= '';

  static bool isDeviceScreen= false;

  static int drawerCount= 0;



//device
  static const deviceOnOff = "plugins/rpc/oneway/";
  static const deviceOffline = "rpc/twoway/";
  static const deviceEdit = "plugins/telemetry/DEVICE/";




  // thingsboard
  static const loginApi = "auth/login";
  static const changePasswordApi = "auth/changePassword";
  static const getUserDetails = "auth/user";
  static const getDevices= "tenant/deviceInfos?page=0&pageSize=100";
  static const getDeviceList = "getData";
  static const schedule = "schedule";
  static const logOut = "auth/logout";




  //font family
  static const poppinsFamily = "Poppins";


}