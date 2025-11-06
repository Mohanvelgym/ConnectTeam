import 'dart:io';

import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/screens/DashBoard/widgets/beverage_widget.dart';
import 'package:ems/screens/DashBoard/widgets/date_picker_custom.dart';
import 'package:ems/services/api_config.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../common/Appbar/common_Appbar.dart';

class AnnouncementsScreen extends StatefulWidget {
  final String userRole;
  const AnnouncementsScreen({super.key, required this.userRole});

  @override
  // ignore: library_private_types_in_public_api
  _AnnouncementsScreenState createState() => _AnnouncementsScreenState();
}

class _AnnouncementsScreenState extends State<AnnouncementsScreen> {
  final TextEditingController _messageController = TextEditingController();
  final TextEditingController _subjectController = TextEditingController();
  List<dynamic> _announcements = [];
  bool _isLoading = true;
  bool _sendannouncement = true;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    _fetchAnnouncements();
  }

  Future<void> _fetchAnnouncements() async {
    setState(() {
      _isLoading = true;
    });

    try {
      await Future.delayed(Duration(milliseconds: 500));
      final response = await ApiService.fetchAnnouncements();

      if (response != null) {
        if (mounted) {
          setState(() {
            _announcements = response;
            // var m = _announcements.last;
            // print(m);

            _announcements.sort((a, b) {
              DateTime dateA = DateTime.parse(a['localDateTime']);
              DateTime dateB = DateTime.parse(b['localDateTime']);
              return dateB.compareTo(dateA);
            });
            // print(_announcements);
            _isLoading = false;
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
        ToastHelper.showToast("Failed to load announcements.",
            isSuccess: false);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      if (e is SocketException) {
        ToastHelper.showToast(
            "Connection timed out. Please check your internet connection.",
            isSuccess: false);
      } else {
        ToastHelper.showToast("Unexpected error occurred: $e",
            isSuccess: false);
      }
    }
  }

  Future<void> _postAnnouncement() async {
    final String message = _messageController.text.trim();
    final String subject = _subjectController.text.trim();

    if (message.isEmpty || subject.isEmpty) {
      ToastHelper.showToast("Write something in subject and message",
          isSuccess: false);
      return;
    }

    setState(() {
      _sendannouncement = false;
    });

    final DateFormat formatter = DateFormat('yyyy-MM-dd');
    final payload = {
      "subject": subject,
      "message": message,
      if (_fromDate != null && _toDate != null) ...{
        "fromDate": formatter.format(_fromDate!),
        "toDate": formatter.format(_toDate!),
      }
    };

    print(payload);

    final bool isSuccess = await ApiService.postAnnouncement(payload);

    setState(() {
      _sendannouncement = true;
    });

    if (isSuccess) {
      ToastHelper.showToast(
        _fromDate != null && _toDate != null
            ? "Leave Announced"
            : "Announcement sent successfully",
        isSuccess: true,
      );
      _messageController.clear();
      _subjectController.clear();
      _fromDate = null;
      _toDate = null;

      _fetchAnnouncements();
    } else {
      ToastHelper.showToast("Failed to load announcement", isSuccess: false);
    }
  }

  String formatAnnouncementDate(String utcString) {
    final dateTimeUtc = DateTime.parse(utcString).toUtc();
    final localDateTime = dateTimeUtc.toLocal();

    // Format with correct meridian
    final formatted = DateFormat('dd-MM-yyyy hh:mm a').format(localDateTime);
    return formatted;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Prevent back if sending announcement is in progress
        return _sendannouncement;
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.light.copyWith(
            statusBarColor: Colors.white,
            statusBarIconBrightness: Brightness.dark,
            systemNavigationBarIconBrightness: Brightness.dark,
            systemNavigationBarColor: Colors.white),
        child: GestureDetector(
          onTap: () {
            FocusScope.of(context).unfocus();
          },
          child: Scaffold(
            backgroundColor: Colors.white,
            appBar:
                commonAppBar("Official Announcements", automaticImply: true),
            body: Padding(
              padding: const EdgeInsets.all(16.0),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    (widget.userRole == "Admin" || widget.userRole == "CEO")
                        ? Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white
                                  .withOpacity(0.8), // Soft glass effect
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                  color: Colors.grey.withOpacity(0.3)),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 8,
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // Header Row
                                Row(
                                  children: [
                                    Icon(Icons.notifications_active_outlined,
                                        color: Colors.redAccent, size: 22),
                                    SizedBox(width: 10),
                                    Text(
                                      "Announcements",
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "Nunito",
                                        color: Colors.black87,
                                      ),
                                    ),
                                    Expanded(child: SizedBox()),
                                    (_fromDate != null && _toDate != null)
                                        ? Padding(
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 8.0),
                                            child: Column(
                                              children: [
                                                Text(
                                                  '${_fromDate!.day.toString().padLeft(2, '0')}/${_fromDate!.month.toString().padLeft(2, '0')}/${_fromDate!.year}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    // fontWeight: FontWeight.bold,
                                                    fontFamily: "Nunito",
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                Text(
                                                  'to',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    // fontWeight: FontWeight.bold,
                                                    fontFamily: "Nunito",
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                Text(
                                                  '${_toDate!.day.toString().padLeft(2, '0')}/${_toDate!.month.toString().padLeft(2, '0')}/${_toDate!.year}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    // fontWeight: FontWeight.bold,
                                                    fontFamily: "Nunito",
                                                    color: Colors.black87,
                                                  ),
                                                )
                                              ],
                                            ),
                                          )
                                        : SizedBox(),
                                    GestureDetector(
                                        onTap: () async {
                                          final result = await showDialog<
                                              Map<String, DateTime?>>(
                                            context: context,
                                            builder: (context) =>
                                                const CustomDateRangePicker(),
                                          );

                                          if (result != null) {
                                            _fromDate = result['from'];
                                            _toDate = result['to'];
                                            // Use fromDate and toDate in your screen
                                          }
                                        },
                                        child: SvgPicture.asset(
                                            'assets/images/date_picker.svg'))
                                  ],
                                ),
                                SizedBox(height: 8),
                                Divider(thickness: 1, color: Colors.grey[300]),
                                SizedBox(height: 10),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(10),
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: TextField(
                                    controller: _subjectController,
                                    maxLines: 1,
                                    decoration: InputDecoration(
                                      hintText: "Type your Subject here...",
                                      hintStyle:
                                          TextStyle(fontFamily: "Nunito"),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.all(12),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 10),
                                Container(
                                  decoration: BoxDecoration(
                                    color: Colors.grey[100],
                                    borderRadius: BorderRadius.circular(10),
                                    border:
                                        Border.all(color: Colors.grey[300]!),
                                  ),
                                  child: TextField(
                                    controller: _messageController,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      hintText:
                                          "Type your announcement here...",
                                      hintStyle:
                                          TextStyle(fontFamily: "Nunito"),
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.all(12),
                                    ),
                                  ),
                                ),
                                SizedBox(height: 15),

                                Center(
                                  child: GestureDetector(
                                    onTap: _sendannouncement
                                        ? _postAnnouncement
                                        : null,
                                    child: AnimatedContainer(
                                      duration: Duration(milliseconds: 200),
                                      width: double.infinity,
                                      height: 45,
                                      decoration: BoxDecoration(
                                        gradient: LinearGradient(
                                          colors: _sendannouncement
                                              ? [
                                                  Colors.redAccent,
                                                  Colors.redAccent
                                                ]
                                              : [Colors.grey, Colors.grey],
                                        ),
                                        borderRadius: BorderRadius.circular(12),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.blueAccent
                                                .withOpacity(0.3),
                                            blurRadius: 6,
                                            offset: Offset(0, 3),
                                          ),
                                        ],
                                      ),
                                      alignment: Alignment.center,
                                      child: _sendannouncement
                                          ? Text(
                                              " Announce Now",
                                              style: TextStyle(
                                                  fontFamily: "Nunito",
                                                  fontSize: 16,
                                                  color: Colors.white),
                                            )
                                          : SizedBox(
                                              height: 18,
                                              width: 18,
                                              child: CircularProgressIndicator(
                                                color: Colors.white,
                                                strokeWidth: 2,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : SizedBox(),
                    const SizedBox(height: 10),
                    const Text(
                      "Recent Announcements:",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: "Nunito"),
                    ),
                    const SizedBox(height: 10),
                    _isLoading
                        ? buildShimmerAnnouncements()
                        : _announcements.isEmpty
                            ? const Center(
                                child: Text(
                                "No announcements available",
                                style: TextStyle(fontFamily: "Nunito"),
                              ))
                            : ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: _announcements.length,
                                itemBuilder: (context, index) {
                                  final announcement = _announcements[index];
                                  final dateString = announcement[
                                      'localDateTime']; // e.g., "2025-04-16T21:43:01.870841"
                                  final formattedDate =
                                      formatAnnouncementDate(dateString);

                                  return Align(
                                    alignment: Alignment.centerLeft,
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          vertical: 6, horizontal: 10),
                                      child: ClipPath(
                                        clipper: AnnouncementBubbleClipper(),
                                        child: Container(
                                          constraints: BoxConstraints(
                                            maxWidth: MediaQuery.of(context)
                                                    .size
                                                    .width *
                                                0.95,
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                              vertical: 10, horizontal: 14),
                                          decoration: BoxDecoration(
                                            color: Colors.blueGrey.shade50,
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.grey
                                                    .withOpacity(0.2),
                                                blurRadius: 4,
                                                offset: Offset(2, 2),
                                              ),
                                            ],
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                announcement['subject'] ??
                                                    'Dear Team,',
                                                style:
                                                    GoogleFonts.notoSansTamil(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                  textStyle: const TextStyle(
                                                    // fontFamily: 'Nunito',
                                                    overflow:
                                                        TextOverflow.visible,
                                                  ),
                                                ),
                                              ),
                                              // const Divider(color: Colors.grey),
                                              const SizedBox(height: 5),
                                              Text(
                                                '    ${announcement['message']}',
                                                style:
                                                    GoogleFonts.notoSansTamil(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w500,
                                                  textStyle: const TextStyle(
                                                    overflow:
                                                        TextOverflow.visible,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: [
                                                  const Icon(Icons.access_time,
                                                      size: 14,
                                                      color: Colors.grey),
                                                  const SizedBox(width: 4),
                                                  Text(
                                                    formattedDate,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: Colors.grey[600],
                                                      fontFamily: "Nunito",
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AnnouncementBubbleClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    double curveHeight = 10.0;

    path.moveTo(curveHeight, 0);
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.lineTo(0, size.height);
    path.lineTo(0, curveHeight);
    path.quadraticBezierTo(0, 0, curveHeight, 0);
    path.close();

    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
