import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/screens/DashBoard/widgets/beverage_widget.dart';
import 'package:ems/services/api_config.dart';
import 'package:ems/utils/sharedpreferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../common/Appbar/common_Appbar.dart';
import '../widgets/beverage_tab_bar.dart';

class BeveragePollingScreen extends StatefulWidget {
  const BeveragePollingScreen({super.key});

  @override
  _BeveragePollingScreenState createState() => _BeveragePollingScreenState();
}

class _BeveragePollingScreenState extends State<BeveragePollingScreen> {
  List<Map<String, dynamic>> beverages = [];
  List<Map<String, dynamic>> votes = [];
  String? selectedBeverage;
  bool sessionExpired = false;
  bool isLoadingBeverages = true;
  bool isLoadingVotes = true;
  String? userId;
  String? userName;

  @override
  void initState() {
    super.initState();
    loadUserData();
  }

  Future<void> loadUserData() async {
    var shared = await SharedPreferencesUtility.getUserData();
    userId = shared["userId"].toString();
    userName = shared["firstName"].toString();
    await Future.wait([fetchBeverages(), fetchVotes()]);
  }

  Future<void> fetchBeverages() async {
    try {
      if (!mounted) return; // ADD THIS

      setState(() => sessionExpired = false);
      await Future.delayed(Duration(seconds: 1));

      final response = await ApiService.fetchBeverages();
      if (!response.hasError && response.data != null) {
        if (!mounted) return;

        setState(() {
          beverages = response.data!;
          // print(beverages);
          isLoadingBeverages = false;
        });
      } else {
        setState(() {
          beverages = [
            {'beverageId': 11, 'name': 'Tea', 'totalCount': 0},
            {'beverageId': 12, 'name': 'Coffee', 'totalCount': 0},
            {'beverageId': 13, 'name': 'Horlicks', 'totalCount': 0},
            {'beverageId': 14, 'name': 'Boost', 'totalCount': 0},
            {'beverageId': 15, 'name': 'Milk', 'totalCount': 0},
            {'beverageId': 16, 'name': 'None', 'totalCount': 0}
          ];
        });
        showError(response.error);
      }
    } catch (e) {
      setState(() {
        beverages = [
          {'beverageId': 11, 'name': 'Tea', 'totalCount': 0},
          {'beverageId': 12, 'name': 'Coffee', 'totalCount': 0},
          {'beverageId': 13, 'name': 'Horlicks', 'totalCount': 0},
          {'beverageId': 14, 'name': 'Boost', 'totalCount': 0},
          {'beverageId': 15, 'name': 'Milk', 'totalCount': 0},
          {'beverageId': 16, 'name': 'None', 'totalCount': 0}
        ];
      });
      showError("Error fetching beverages: $e");
    }
  }

  Future<void> fetchVotes() async {
    try {
      await Future.delayed(Duration(seconds: 1));
      final response = await ApiService.fetchVotes();

      if (!response.hasError && response.data != null) {
        List<Map<String, dynamic>> fetchedVotes = response.data!;
        fetchedVotes.sort((a, b) {
          if (a["beverageName"] == "None") return 1;
          if (b["beverageName"] == "None") return -1;
          return a["beverageName"].compareTo(b["beverageName"]);
        });

        // print(fetchedVotes);

        String? beverage = fetchedVotes.firstWhere(
          (bev) => bev["userNames"].contains(userName),
          orElse: () => {},
        )["beverageName"];

        if (mounted) {
          setState(() {
            votes = fetchedVotes;
            selectedBeverage = beverage;
            isLoadingVotes = false;
          });
        }

        print("Selected Beverage: $selectedBeverage");
      } else {
        setState(() {
          final List<Map<String, dynamic>> beverageList = [
            {"beverageName": "Boost", "totalCount": 0, "userNames": []},
            {"beverageName": "Coffee", "totalCount": 0, "userNames": []},
            {"beverageName": "Horlicks", "totalCount": 0, "userNames": []},
            {"beverageName": "Milk", "totalCount": 0, "userNames": []},
            {"beverageName": "Tea", "totalCount": 0, "userNames": []},
            {"beverageName": "None", "totalCount": 0, "userNames": []},
          ];
          String? beverage = beverageList.firstWhere(
            (bev) => bev["userNames"].contains(userName),
            orElse: () => {},
          )["beverageName"];

          if (mounted) {
            setState(() {
              votes = beverageList;
              selectedBeverage = beverage;
              isLoadingVotes = false;
            });
          }
        });
        showError(response.error);
      }
    } catch (e) {
      setState(() {
        final List<Map<String, dynamic>> beverageList = [
          {"beverageName": "Boost", "totalCount": 0, "userNames": []},
          {"beverageName": "Coffee", "totalCount": 0, "userNames": []},
          {"beverageName": "Horlicks", "totalCount": 0, "userNames": []},
          {"beverageName": "Milk", "totalCount": 0, "userNames": []},
          {"beverageName": "Tea", "totalCount": 0, "userNames": []},
          {"beverageName": "None", "totalCount": 0, "userNames": []},
        ];
        String? beverage = beverageList.firstWhere(
          (bev) => bev["userNames"].contains(userName),
          orElse: () => {},
        )["beverageName"];

        if (mounted) {
          setState(() {
            votes = beverageList;
            selectedBeverage = beverage;
            isLoadingVotes = false;
          });
        }
      });
      showError("Error fetching votes: $e");
    }
  }

  void showError(String? error) {
    if (!mounted) return;
    setState(() {
      sessionExpired = true;
      isLoadingBeverages = false;
      isLoadingVotes = false;
    });
    ToastHelper.showToast(error ?? "Something went wrong", isSuccess: false);
  }

  void _updateSelection(Map beverage) async {
    TimeOfDay now = TimeOfDay.fromDateTime(DateTime.now());
    bool isMorningSlot = (now.hour == 10 && now.minute >= 0) ||
        (now.hour == 10 && now.minute <= 59);
    bool isEveningSlot =
        (now.hour == 15) || (now.hour == 16 && now.minute <= 29);

    if (!(isMorningSlot || isEveningSlot)) {
      ToastHelper.showToast(
          "Voting is allowed only from 10AM - 11AM and 3PM - 4:30PM.",
          isSuccess: false,
          isWarning: true);
      return;
    }

    if (selectedBeverage == beverage["name"]) return;

    var data = {
      "userId": userId ?? "",
      "beverageId": beverage["beverageId"],
      "count": 1
    };

    var result = await ApiService.voteBeverage(data);
    if (result.hasError) {
      ToastHelper.showToast(result.data?.toString() ?? "Server error",
          isSuccess: false);
    } else {
      await Future.wait([fetchBeverages(), fetchVotes()]);
      ToastHelper.showToast("You selected ${beverage["name"]}");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: commonAppBar("Beverage Polling"),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: const Text(
                        "Choose the Beverage you want !",
                        style: TextStyle(
                          fontSize: 18,
                          fontFamily: "Nunito",
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: MediaQuery.of(context).size.height * 0.25,
              color: const Color.fromRGBO(255, 247, 202, 1),
              padding: const EdgeInsets.all(8.0),
              child: isLoadingBeverages
                  ? buildShimmerBeverageGrid()
                  : buildBeverageSelection(),
            ),
            isLoadingVotes
                ? buildShimmerEffect(context)
                : BeverageTabBar(votes: votes),
          ],
        ),
      ),
    );
  }

  Widget buildBeverageSelection() {
    return GridView.builder(
      shrinkWrap: true,
      // physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1.4,
      ),
      itemCount: beverages.length,
      itemBuilder: (context, index) {
        String beverage = beverages[index]["name"];
        bool isSelected = selectedBeverage == beverage;

        return GestureDetector(
          onTap: () => _updateSelection(beverages[index]),
          child: Container(
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color.fromRGBO(255, 226, 165, 1)
                  : Colors.white,
              border: Border.all(width: 0.1),
              borderRadius: BorderRadius.circular(12.0),
              boxShadow: [
                const BoxShadow(
                  blurRadius: 0.0,
                  spreadRadius: 0.0,
                  offset: Offset(1, 1),
                  color: Colors.grey,
                )
              ],
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const SizedBox(height: 5),
                SvgPicture.asset(
                  path(beverage),
                  width: 25,
                  height: 30,
                  colorFilter: ColorFilter.mode(
                      // Colors.grey
                      _getDefaultIconColor(beverage),
                      BlendMode.srcIn),
                ),
                const SizedBox(height: 8),
                Text(
                  "$beverage (${beverages[index]["totalCount"] ?? 0})",
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    fontFamily: "Nunito",
                  ),
                ),
                const SizedBox(height: 5),
              ],
            ),
          ),
        );
      },
    );
  }
}

String path(String beverage) {
  switch (beverage.toLowerCase()) {
    case "tea":
      return "assets/images/tea.svg";
    case "coffee":
      return "assets/images/coffee.svg";
    case "horlicks":
      return "assets/images/horlicks.svg";
    case "boost":
      return "assets/images/boost.svg";
    case "milk":
      return "assets/images/milk.svg";
    case "none":
      return "assets/images/beverage_non.svg";
    default:
      return "assets/images/beverage_non.svg";
  }
}

Color _getDefaultIconColor(String beverage) {
  switch (beverage.toLowerCase()) {
    case "tea":
      return Colors.brown.shade400;
    case "coffee":
      return Colors.brown.shade600;
    case "horlicks":
      return Colors.green;
    case "boost":
      return Colors.orange;
    case "milk":
      return Colors.blue;
    case "none":
      return Colors.grey;
    default:
      return Colors.black;
  }
}
