import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class BeverageTabBar extends StatefulWidget {
  final List<Map<String, dynamic>> votes;

  const BeverageTabBar({super.key, required this.votes});

  @override
  // ignore: library_private_types_in_public_api
  _BeverageTabBarState createState() => _BeverageTabBarState();
}

class _BeverageTabBarState extends State<BeverageTabBar>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: widget.votes.length, vsync: this);
    _tabController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  IconData _getBeverageIcon(String beverage) {
    switch (beverage.toLowerCase()) {
      case "tea":
        return Icons.local_cafe;
      case "coffee":
        return Icons.coffee;
      case "horlicks":
        return Icons.local_drink;
      case "boost":
        return Icons.bolt;
      case "milk":
        return Icons.local_drink;
      case "none":
        return Icons.not_interested;
      default:
        return Icons.local_drink;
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
        return Colors.brown;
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

  @override
  Widget build(BuildContext context) {
    if (widget.votes.isEmpty) {
      return SizedBox(
        height: MediaQuery.of(context).size.height * 0.4,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const Center(
              child: Text(
                "No beverages available",
                style: TextStyle(
                    fontSize: 16, color: Colors.grey, fontFamily: "Nunito"),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: const Text(
                  "Votes",
                  style: TextStyle(
                    fontSize: 18,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: const Text(
                    "( Polling 10am -11am | 3pm -4:30pm )",
                    style: TextStyle(
                      fontSize: 14,
                      fontFamily: "Nunito",
                      fontWeight: FontWeight.w200,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: MediaQuery.of(context).size.height * 0.4,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 5, right: 5),
                  child: TabBar(
                    dividerColor: Colors.transparent,
                    controller: _tabController,
                    isScrollable: true,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 5.0),
                    indicator: const UnderlineTabIndicator(
                      borderSide: BorderSide(width: 3.0, color: Colors.red),
                      insets: EdgeInsets.symmetric(horizontal: 16.0),
                    ),
                    tabs: widget.votes.asMap().entries.map((entry) {
                      int index = entry.key;
                      var vote = entry.value;
                      String beverageName = vote["beverageName"] ?? "Unknown";
                      List<String> users =
                          List<String>.from(vote["userNames"] ?? []);
                      bool isSelected = _tabController.index == index;

                      return Tab(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? Color.fromRGBO(255, 226, 165, 1)
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(10.0),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SvgPicture.asset(
                                path(beverageName),
                                width: 25,
                                height: 25,
                                colorFilter: ColorFilter.mode(
                                  _getDefaultIconColor(beverageName),
                                  BlendMode.srcIn,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                "$beverageName (${users.length})",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontFamily: "Nunito",
                                  color:
                                      isSelected ? Colors.black : Colors.black,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 40.0),
                  child: TabBarView(
                    controller: _tabController,
                    children: widget.votes.map((vote) {
                      List<String> users =
                          List<String>.from(vote["userNames"] ?? []);

                      return users.isNotEmpty
                          ? ListView.builder(
                              shrinkWrap: true,
                              padding: const EdgeInsets.all(10.0),
                              itemCount: users.length,
                              itemBuilder: (context, index) {
                                return Container(
                                  margin:
                                      const EdgeInsets.symmetric(vertical: 5),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.primaries[
                                          index % Colors.primaries.length],
                                      child: const Icon(Icons.person,
                                          color: Colors.white),
                                    ),
                                    title: Text(
                                      users[index],
                                      style: const TextStyle(
                                          fontFamily: "Nunito",
                                          fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                );
                              },
                            )
                          : Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  SvgPicture.asset(
                                    "assets/images/beverage_non.svg",
                                    width: 50,
                                  ),
                                  Text(
                                    "No voters",
                                    style: TextStyle(
                                        fontSize: 16,
                                        color: Colors.grey.shade600,
                                        fontFamily: "Nunito"),
                                  ),
                                ],
                              ),
                            );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
