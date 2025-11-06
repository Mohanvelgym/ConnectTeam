import 'package:ems/provider/indexProvider.dart';
import 'package:ems/screens/DashBoard/Indexes/announcement.dart';
import 'package:ems/screens/DashBoard/Indexes/feedback.dart';
import 'package:ems/utils/sharedpreferences.dart';
import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  final String userRole;
  const HomeScreen({super.key, required this.userRole});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // List of image URLs or assets for the carousel
  final List<String> imgList = [
    // 'assets/images/Logo.png',
    // 'assets/images/seya.jpg',
    'assets/images/EMS.png',
    'assets/images/newuser.png',
    'assets/images/Frame.png',
    'assets/images/doc.png',
  ];
  Map userDetails = {};

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    fetch();
  }

  fetch() async {
    var shared = await SharedPreferencesUtility.getUserData();
    setState(() {
      userDetails = shared;
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Map<String, dynamic>> sections = [];

    if (widget.userRole == "Admin" ||
        widget.userRole == "CEO" ||
        widget.userRole == "Employee") {
      sections.add({
        'title': "User",
        'icon': "assets/images/user_un.svg",
        'content': "Employees of company",
      });
    }

    sections.addAll([
      {
        'title': "Beverages",
        'icon': "assets/images/beverage_icon.svg",
        'content': "Choosing beverages ",
      },
      {
        'title': "Announcements",
        'icon': "assets/images/announce_un.svg",
        'content': "New updates",
      },
      {
        'title': "FeedBack",
        'icon': "assets/images/feedback_icon.svg",
        'content': "Send feedback",
      }
    ]);
    String getGreeting() {
      int hour = DateTime.now().hour;
      if (hour < 12) {
        return "Good morning";
      } else if (hour < 16) {
        return "Good afternoon";
      } else {
        return "Good evening";
      }
    }

    Shader linearGradient = const LinearGradient(
      colors: [Colors.yellow, Colors.orange, Colors.redAccent],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(const Rect.fromLTWH(0.0, 0.0, 200.0, 70.0));

    return Container(
      color: Colors.white,
      child: ListView(
        children: [
          // Carousel Slider
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(15),
              child: CarouselSlider.builder(
                itemCount: imgList.length,
                itemBuilder: (context, index, realIndex) {
                  return Image.asset(
                    imgList[index],
                    fit: BoxFit.cover,
                    width: double.infinity,
                  );
                },
                options: CarouselOptions(
                  autoPlay: true,
                  aspectRatio: 16 / 9,
                  enlargeCenterPage: true,
                  enableInfiniteScroll: true,
                  viewportFraction: 1.0,
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: userDetails.isEmpty
                      ? SizedBox()
                      : Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: "Hi ${userDetails["firstName"]}, ",
                                style: TextStyle(
                                  fontSize: 24,
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.bold,
                                  foreground: Paint()..shader = linearGradient,
                                ),
                              ),
                              TextSpan(
                                text: getGreeting(),
                                style: TextStyle(
                                  fontSize: 24,
                                  fontFamily: 'Nunito',
                                  fontWeight: FontWeight.normal,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                ),
              ),
            ],
          ),

          // GridView Section
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: GridView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 1.2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: sections.length,
              itemBuilder: (context, index) {
                var section = sections[index];
                return _buildGridItem(
                  section['title'],
                  section['icon'],
                  section['content'],
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGridItem(String title, String icon, String content) {
    return GestureDetector(
      onTap: () {
        var prov = Provider.of<IndexProvider>(context, listen: false);
        if (title == "User") {
          prov.setCurrentIndex(1);
        } else if (title == "Beverages" &&
            (widget.userRole == "Admin" || widget.userRole == "CEO")) {
          prov.setCurrentIndex(3);
        } else if (title == "Beverages" && widget.userRole == "Employee") {
          prov.setCurrentIndex(3);
        }
        if (title == "Announcements") {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AnnouncementsScreen(
                  userRole: widget.userRole ?? "",
                ),
              ));
        } else if (title == "Announcements") {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => AnnouncementsScreen(
                  userRole: widget.userRole ?? "",
                ),
              ));
        }
        if (title == "FeedBack") {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FeedbackFormScreen(),
              ));
        } else if (title == "FeedBack") {
          Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => FeedbackFormScreen(),
              ));
        }
      },
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              blurRadius: 6,
              spreadRadius: 2,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: Colors.grey.shade300, width: 0.8),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  CircleAvatar(
                      backgroundColor: Colors.redAccent.withOpacity(0.2),
                      radius: 20,
                      child: Builder(
                        builder: (context) {
                          try {
                            return SvgPicture.asset(
                              icon,
                              width: 30,
                              height: 25,
                              colorFilter: ColorFilter.mode(
                                Color.fromRGBO(249, 49, 6, 1),
                                BlendMode.srcIn,
                              ),
                            );
                          } catch (e) {
                            print("🔴 Error loading SVG: } - $e");
                            return Icon(Icons.error,
                                color: Colors.red); // Fallback icon
                          }
                        },
                      )),
                  const SizedBox(height: 5),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Nunito', // Add Nunito font here
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
              // const SizedBox(height: 5),
              Flexible(
                child: Text(
                  "($content)",
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                    fontFamily: 'Nunito', // Add Nunito font here
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
