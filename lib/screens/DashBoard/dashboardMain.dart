import 'package:ems/utils/sharedpreferences.dart';
import 'package:flutter/material.dart';
import 'package:ems/provider/indexProvider.dart';
import 'package:ems/screens/DashBoard/Indexes/Home.dart';
import 'package:ems/screens/DashBoard/Indexes/UserList.dart';
import 'package:ems/screens/DashBoard/Indexes/announcement.dart';
import 'package:ems/screens/DashBoard/Indexes/beverages.dart';
import 'package:ems/screens/DashBoard/Indexes/dailyStatus.dart';
import 'package:ems/screens/DashBoard/Indexes/feedback.dart';
import 'package:ems/screens/DashBoard/Indexes/workReport.dart';
import 'package:ems/screens/login/login.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

class DashBoard extends StatefulWidget {
  const DashBoard({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _DashBoardState createState() => _DashBoardState();
}

class _DashBoardState extends State<DashBoard> {
  DateTime? _lastPressedAt;
  Map? userDetails;

  @override
  void initState() {
    super.initState();
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.white,
        statusBarIconBrightness: Brightness.dark,
        systemNavigationBarColor: Colors.white,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
    );
    _fetchUser();
  }

  String? userRole;
  String usrName = '';
  String emailId = '';
  _fetchUser() async {
    var fetchedUser = await SharedPreferencesUtility.getUserData();
    if (mounted) {
      setState(() {
        userDetails = fetchedUser;
        userRole = userDetails!["userType"] ?? "Employee";
        userRole!.isEmpty ? userRole = "CEO" : userRole = userRole;
        usrName = "${userDetails!['firstName']} ${userDetails!["lastName"]}";
        emailId = userDetails!["emailId"];
      });
    }
    print("userDetails :::: $userDetails");
  }

  @override
  void dispose() {
    super.dispose();
  }

  // @override
  // void didChangeDependencies() {
  //   super.didChangeDependencies();
  //   if (mounted) {
  //     SystemChrome.setSystemUIOverlayStyle(
  //       const SystemUiOverlayStyle(
  //         statusBarColor: Colors.white,
  //         statusBarBrightness: Brightness.light,
  //         statusBarIconBrightness: Brightness.dark,
  //         systemNavigationBarColor: Colors.white,
  //         systemNavigationBarIconBrightness: Brightness.dark,
  //       ),
  //     );
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    int currentIndex = Provider.of<IndexProvider>(context).currentIndex;
    String imageUrl = "";

    final List<Widget> ceoScreens = [
      HomeScreen(
        userRole: userRole ?? "Employee",
      ),
      UserListScreen(
        role: userRole ?? "Employee",
      ),
      const DailyStatusScreen(),
      BeveragePollingScreen(),
      WorkReportScreen(),
    ];

    final List<Widget> adminScreens = [
      HomeScreen(
        userRole: userRole ?? "Employee",
      ),
      UserListScreen(
        role: userRole ?? "Employee",
      ),
      const DailyStatusScreen(),
      BeveragePollingScreen(),
      WorkReportScreen(),
    ];

    final List<Widget> employeeScreens = [
      HomeScreen(
        userRole: userRole ?? "Employee",
      ),
      UserListScreen(
        role: userRole ?? "Employee",
      ),
      const DailyStatusScreen(),
      BeveragePollingScreen(),
    ];

    List<Widget> screens;
    if (userRole == "CEO") {
      screens = ceoScreens;
    } else if (userRole == "Admin") {
      screens = adminScreens;
    } else {
      screens = employeeScreens;
    }

    List<Map<String, String>> getNavItems() {
      if (userRole == "CEO" || userRole == "Admin") {
        return [
          {"icon": "assets/images/home_un.svg", "label": "Home"},
          {"icon": "assets/images/user_icon.svg", "label": "User List"},
          {"icon": "assets/images/daily_icon.svg", "label": "Daily Status"},
          {"icon": "assets/images/beverage_icon.svg", "label": "Beverage"},
          {"icon": "assets/images/work_icon.svg", "label": "Work Report"},
        ];
      } else {
        return [
          {"icon": "assets/images/home_un.svg", "label": "Home"},
          {"icon": "assets/images/user_icon.svg", "label": "User List"},
          {"icon": "assets/images/daily_icon.svg", "label": "Daily Status"},
          {"icon": "assets/images/beverage_icon.svg", "label": "Beverage"},
        ];
      }
    }

    List<Map<String, String>> navItems = getNavItems();
    // final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
          statusBarColor: Colors.white,
          statusBarBrightness: Brightness.light,
          statusBarIconBrightness: Brightness.dark,
          systemNavigationBarIconBrightness: Brightness.dark,
          systemNavigationBarColor: Colors.white),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (bool didPop, Object? result) async {
          if (currentIndex == 0) {
            if (_lastPressedAt == null ||
                DateTime.now().difference(_lastPressedAt!) >
                    Duration(seconds: 2)) {
              _lastPressedAt = DateTime.now();
              Fluttertoast.showToast(
                msg: "Press again to exit",
                toastLength: Toast.LENGTH_SHORT,
                gravity: ToastGravity.BOTTOM,
                backgroundColor: Colors.black54,
                textColor: Colors.white,
                fontSize: 16.0,
              );
            } else {
              // Exit the app
              SystemNavigator.pop();
            }
          } else {
            var prov = Provider.of<IndexProvider>(context, listen: false);
            prov.setCurrentIndex(0);
            // prov.jumpToPageIndex(0);
          }
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque, // Captures taps outside the widget
          onTap: () {
            FocusScope.of(context)
                .unfocus(); // Hide keyboard & dropdown on outside tap
          },
          child: SafeArea(
            maintainBottomViewPadding: true,
            child: Consumer<IndexProvider>(builder: (context, provider, child) {
              return Scaffold(
                appBar: AppBar(
                  backgroundColor: Colors.white,
                  centerTitle: true,
                  toolbarHeight: 75.0,
                  scrolledUnderElevation: 0,
                  iconTheme: const IconThemeData(
                    color: Colors.redAccent,
                  ),
                  title: SvgPicture.asset(
                    "assets/images/scs_svg.svg",
                    fit: BoxFit.contain,
                    width: 150,
                    height: 80,
                  ),
                  leading: Builder(
                    builder: (context) {
                      return IconButton(
                        icon: Icon(
                          Icons.menu,
                          size: 30,
                        ),
                        onPressed: () {
                          Scaffold.of(context).openDrawer();
                          Future.microtask(
                            () {
                              FocusScope.of(context).unfocus();
                            },
                          );
                        },
                      );
                    },
                  ),
                ),
                drawer: Drawer(
                  width: MediaQuery.of(context).size.width * 0.65,
                  child: Column(
                    children: [
                      Expanded(
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: <Widget>[
                            DrawerHeader(
                              decoration: BoxDecoration(
                                color: Color.fromRGBO(249, 49, 6, 1),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  CircleAvatar(
                                    radius: 30.0,
                                    backgroundColor: Colors.white,
                                    // assets\images\seya_soft_technology_solutions_logo.jpeg
                                    backgroundImage:
                                        AssetImage("assets/images/profile.png"),
                                    // child: FittedBox(
                                    //   child: SvgPicture.asset(
                                    //     'assets/images/profile.svg',
                                    //     width:
                                    //         60,
                                    //     height: 60,
                                    //     fit: BoxFit.contain,
                                    //   ),
                                    // ),
                                  ),
                                  SizedBox(height: 10),
                                  Text(
                                    usrName,
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontFamily: "Nunito",
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    userRole ?? '',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 15,
                                      fontFamily: "Nunito",
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ..._buildDrawerItems(
                                userRole ?? '', context, provider),
                            ListTile(
                              leading: SvgPicture.asset(
                                "assets/images/announce_un.svg",
                                width: 24,
                                height: 24,
                                colorFilter: ColorFilter.mode(
                                  Colors.grey,
                                  BlendMode.srcIn,
                                ),
                              ),
                              title: Text(
                                "Announcements",
                                style: TextStyle(fontFamily: "Nunito"),
                              ),
                              onTap: () {
                                // provider.setCurrentIndex(0);
                                Fluttertoast.cancel();
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) => AnnouncementsScreen(
                                            userRole: userRole ?? "",
                                          )),
                                );
                              },
                            ),

                            // Feedback ListTile
                            ListTile(
                              leading: SvgPicture.asset(
                                "assets/images/feedback_icon.svg",
                                width: 24,
                                height: 24,
                                colorFilter: ColorFilter.mode(
                                  Colors.grey,
                                  BlendMode.srcIn,
                                ),
                              ),
                              title: Text(
                                "Feedback",
                                style: TextStyle(fontFamily: "Nunito"),
                              ),
                              onTap: () {
                                // provider.setCurrentIndex(0);
                                Fluttertoast.cancel();
                                Navigator.pop(context);
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (context) =>
                                          FeedbackFormScreen()),
                                );
                              },
                            ),
                            const Divider(),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.1,
                            ),
                          ],
                        ),
                      ),
                      ListTile(
                        leading: SvgPicture.asset(
                          "assets/images/logout_icon.svg",
                          width: 20.0,
                          height: 20.0,
                        ),
                        title: const Text(
                          'Logout',
                          style: TextStyle(
                            fontFamily: "Nunito",
                          ),
                        ),
                        subtitle: Text(
                          emailId,
                          style: TextStyle(
                            fontSize: 12.0,
                            color: Colors.grey,
                            fontFamily: "Nunito",
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        onTap: () {
                          Fluttertoast.cancel();
                          Navigator.pop(context);
                          _logout(context);
                        },
                      ),
                    ],
                  ),
                ),
                body: RefreshIndicator(
                  onRefresh: () async {
                    await _fetchUser();
                  },
                  child: screens[provider.currentIndex < screens.length
                      ? provider.currentIndex
                      : 0],
                ),
                bottomNavigationBar: Builder(
                  builder: (context) {
                    double screenWidth = MediaQuery.of(context).size.width;
                    double screenHeight = MediaQuery.of(context).size.height;

                    // Adjust sizes dynamically based on screen width
                    double iconSize =
                        screenWidth > 600 ? 30 : 24; // Larger for tablets
                    double navHeight = screenHeight > 800
                        ? 80
                        : 65; // Reduce height on smaller screens

                    return SizedBox(
                      height: navHeight,
                      child: BottomNavigationBar(
                        type: BottomNavigationBarType.fixed,
                        currentIndex: provider.currentIndex < navItems.length
                            ? provider.currentIndex
                            : 0,
                        onTap: (index) {
                          Fluttertoast.cancel();
                          provider.setCurrentIndex(index);
                        },
                        selectedItemColor: const Color.fromRGBO(249, 49, 6, 1),
                        unselectedItemColor: Colors.grey,
                        backgroundColor: Colors.white,
                        elevation: 5,
                        items: navItems.map((item) {
                          int index = navItems.indexOf(item);
                          return BottomNavigationBarItem(
                            icon: SvgPicture.asset(
                              item["icon"]!,
                              width: iconSize,
                              height: iconSize,
                              colorFilter: ColorFilter.mode(
                                provider.currentIndex == index
                                    ? const Color.fromRGBO(249, 49, 6, 1)
                                    : Colors.grey,
                                BlendMode.srcIn,
                              ),
                            ),
                            label: item["label"],
                          );
                        }).toList(),
                      ),
                    );
                  },
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  List<Widget> _buildDrawerItems(
      String userRole, BuildContext context, IndexProvider provider) {
    if (userRole == "CEO") {
      return [
        _buildDrawerItem(context,
            icon: "assets/images/home_un.svg",
            title: 'Home',
            index: 0,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/user_icon.svg",
            title: 'User List',
            index: 1,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/daily_icon.svg",
            title: 'Daily Status',
            index: 2,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/beverage_icon.svg",
            title: 'Beverage',
            index: 3,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/work_icon.svg",
            title: 'Work Report',
            index: 4,
            provider: provider),
      ];
    } else if (userRole == "Admin") {
      return [
        _buildDrawerItem(context,
            icon: "assets/images/home_un.svg",
            title: 'Home',
            index: 0,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/user_icon.svg",
            title: 'User List',
            index: 1,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/daily_icon.svg",
            title: 'Daily Status',
            index: 2,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/beverage_icon.svg",
            title: 'Beverage',
            index: 3,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/work_icon.svg",
            title: 'Work Report',
            index: 4,
            provider: provider),
      ];
    } else {
      return [
        _buildDrawerItem(context,
            icon: "assets/images/home_un.svg",
            title: 'Home',
            index: 0,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/user_icon.svg",
            title: 'User List',
            index: 1,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/daily_icon.svg",
            title: 'Daily Status',
            index: 2,
            provider: provider),
        _buildDrawerItem(context,
            icon: "assets/images/beverage_icon.svg",
            title: 'Beverage',
            index: 3,
            provider: provider),
      ];
    }
  }

  Widget _buildDrawerItem(BuildContext context,
      {required String icon,
      required String title,
      required int index,
      required IndexProvider provider}) {
    return Container(
      color: index == provider.currentIndex
          // ignore: deprecated_member_use
          ? Color.fromRGBO(249, 49, 6, 0.15)
          : Colors.transparent,
      child: ListTile(
        leading: SvgPicture.asset(
          icon,
          width: 24,
          height: 24,
          colorFilter: ColorFilter.mode(
            provider.currentIndex == index
                ? Color.fromRGBO(249, 49, 6, 1)
                : Colors.grey,
            BlendMode.srcIn,
          ),
        ),
        title: Text(
          title,
          style: TextStyle(fontFamily: "Nunito"),
        ),
        onTap: () {
          Fluttertoast.cancel();
          provider.setCurrentIndex(index);
          Navigator.pop(context);
        },
      ),
    );
  }

  void _logout(BuildContext context) async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12), // Rounded corners
          ),
          title: Text(
            'Confirm Logout',
            style: TextStyle(
              fontFamily: "Nunito",
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: Text(
            'Are you sure you want to logout?',
            style: TextStyle(
              fontFamily: "Nunito",
              fontSize: 16,
            ),
          ),
          actions: <Widget>[
            // Cancel button
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: "Nunito",
                  fontSize: 14,
                  color: Colors.red,
                ),
              ),
            ),
            // Logout button
            TextButton(
              onPressed: () async {
                SharedPreferences prefs = await SharedPreferences.getInstance();

                await prefs.setBool('isLoggedIn', false);
                await SharedPreferencesUtility.clearUserData();
                Provider.of<IndexProvider>(context, listen: false)
                    .resetProvider();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                );
              },
              child: Text(
                'Logout',
                style: TextStyle(
                  fontFamily: "Nunito",
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
