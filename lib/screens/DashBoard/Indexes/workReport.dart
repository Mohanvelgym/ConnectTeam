import 'package:flutter/material.dart';
import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/services/api_config.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

import '../../../common/Appbar/common_Appbar.dart';

class WorkReportScreen extends StatefulWidget {
  const WorkReportScreen({super.key});

  @override
  _WorkReportScreenState createState() => _WorkReportScreenState();
}

class _WorkReportScreenState extends State<WorkReportScreen> {
  List<Map<String, dynamic>> employees = [];
  List<Map<String, dynamic>> workReports = [];
  List<Map<String, dynamic>> filteredReports = [];
  int? selectedUserId;
  String? selectedUserName;
  // TextEditingController searchController = TextEditingController();
  TextEditingController dateController = TextEditingController();
  bool loader = true;
  Map<String, List<Map<String, dynamic>>> groupedReportsByDate = {};
  TextEditingController fromDateController = TextEditingController();
  TextEditingController toDateController = TextEditingController();
  DateTime? selectedFromDate;
  DateTime? selectedToDate;
  @override
  void initState() {
    super.initState();
    fetchEmployees();
  }

  Future<void> fetchEmployees() async {
    final response = await ApiService.workReportall();
    if (response.hasError) {
      ToastHelper.showToast(response.error ?? "", isSuccess: false);
      return;
    }

    final data = response.data;
    if (data == null || !mounted) return;

    employees = data;

    // List<Map<String, dynamic>> allReports = [];

    for (var e in employees) {
      final response1 =
          await ApiService.userWiseworkReportall(e['userId'].toString());

      final userReports = response1.data ?? [];
      if (userReports.isEmpty) continue;

      final fullName = "${e['firstName']} ${e['lastName']}";

      for (var report in userReports) {
        final dateKey =
            report['dateAndTime'].split(" ")[0]; // e.g., "2025-06-20"

        groupedReportsByDate.putIfAbsent(dateKey, () => []);

        groupedReportsByDate[dateKey]!.add({
          'name': fullName,
          'project': report['projectTitle'],
          'workItem': report['workItem'],
          'hours': report['workedHrs'],
          'status': report['taskStatus'],
        });
      }
      final today = DateTime.now();

      // selectedFromDate = today;
      // selectedToDate = today;

      // fromDateController.text = DateFormat("yyyy-MM-dd").format(today);
      // toDateController.text = DateFormat("yyyy-MM-dd").format(today);
    }

// ✅ Sort groupedReportsByDate by date DESCENDING
    Map<String, List<Map<String, dynamic>>> sortedGroupedReportsByDate =
        Map.fromEntries(
      groupedReportsByDate.entries.toList()
        ..sort((a, b) {
          DateTime dateA = DateTime.parse(a.key);
          DateTime dateB = DateTime.parse(b.key);
          return dateB.compareTo(dateA); // Latest date first
        }),
    );

    setState(() {
      groupedReportsByDate = sortedGroupedReportsByDate;
    });

    if (!mounted) return;

    setState(() {
      // trigger UI update
    });
  }

  Future<void> fetchWorkReports(int userId, String name) async {
    if (!mounted) return; // ✅ Ensure widget is still active

    setState(() {
      loader = true;
      workReports.clear();
      dateController.clear();
      filteredReports.clear();
      selectedUserId = userId;
      selectedUserName = name;
    });

    final response = await ApiService.userWiseworkReportall(userId.toString());

    if (!response.hasError) {
      if (!mounted) return;

      setState(() {
        workReports = response.data!;
        filteredReports = List.from(workReports);
        filteredReports.sort((a, b) => DateTime.parse(b["dateAndTime"])
            .compareTo(DateTime.parse(a["dateAndTime"])));
      });
    } else {
      ToastHelper.showToast(response.error ?? "", isSuccess: false);
    }

    if (!mounted) return;
    setState(() {
      loader = false;
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? selectedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (selectedDate != null) {
      String formattedDate = "${selectedDate.toLocal()}".split(' ')[0];
      setState(() {
        dateController.text =
            DateFormat("dd-MM-yyyy").format(DateTime.parse(formattedDate));
        _filterReportsByDate(formattedDate);
      });
    }
  }

  void _filterReportsByDate(String date) async {
    if (date.isEmpty) {
      setState(() {
        loader = true;
        filteredReports = List.from(workReports);
        filteredReports.sort((a, b) => DateTime.parse(b["dateAndTime"])
            .compareTo(DateTime.parse(a["dateAndTime"])));
      });
      // await Future.delayed(Duration(seconds: 1));
      setState(() {
        loader = false;
      });
    } else {
      setState(() {
        loader = true;
        filteredReports = workReports
            .where((report) => report['dateAndTime'].split(' ')[0] == date)
            .toList();
      });
      // await Future.delayed(Duration(milliseconds: 500));

      setState(() {
        loader = false;
      });
    }
  }

  // FocusNode focusNode = FocusNode();
  @override
  void dispose() {
    // Ensure the widget is still mounted before disposing of the controller
    if (mounted) {
      // searchController.dispose();
    }
    super.dispose();
  }

  Map<String, List<Map<String, dynamic>>> get filteredGroupedReports {
    if (selectedFromDate == null || selectedToDate == null) {
      return groupedReportsByDate;
    }

    return Map.fromEntries(
      groupedReportsByDate.entries.where((entry) {
        final entryDate = DateTime.parse(entry.key); // "yyyy-MM-dd"
        return entryDate
                .isAfter(selectedFromDate!.subtract(Duration(days: 1))) &&
            entryDate.isBefore(selectedToDate!.add(Duration(days: 1)));
      }),
    );
  }

  Widget buildDatePickerField({
    required String label,
    required TextEditingController controller,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.4,
      height: 45,
      child: TextField(
        controller: controller,
        readOnly: true,
        onTap: onTap,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          suffixIcon: controller.text.isNotEmpty
              ? GestureDetector(
                  onTap: () {
                    setState(() {
                      controller.clear();
                      if (label == "From Date") selectedFromDate = null;
                      if (label == "To Date") selectedToDate = null;
                    });
                  },
                  child: const Icon(Icons.clear, color: Colors.red),
                )
              : null,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        backgroundColor: Colors.white,
        appBar: commonAppBar("Work Report"),
        body: LayoutBuilder(
          builder: (context, constraints) {
            return Padding(
              padding:
                  const EdgeInsets.symmetric(horizontal: 15.0, vertical: 5),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search bar label
                  // const Text(
                  //   "Search Employee",
                  //   style: TextStyle(
                  //       fontSize: 16,
                  //       fontWeight: FontWeight.bold,
                  //       fontFamily: "Nunito"),
                  // ),
                  // const SizedBox(height: 8),

                  // StatefulBuilder(
                  //   builder: (context, setState) {
                  //     return Autocomplete<Map<String, dynamic>>(
                  //       optionsBuilder: (TextEditingValue textEditingValue) {
                  //         List<Map<String, dynamic>> filteredList;

                  //         if (textEditingValue.text.isEmpty) {
                  //           // Copy and sort full list
                  //           filteredList =
                  //               List<Map<String, dynamic>>.from(employees);
                  //         } else {
                  //           // Filter based on input
                  //           filteredList = employees.where((employee) {
                  //             String fullName =
                  //                 "${employee['firstName']} ${employee['lastName']}";
                  //             return fullName.toLowerCase().contains(
                  //                 textEditingValue.text.toLowerCase());
                  //           }).toList();
                  //         }

                  //         // Sort the filtered list
                  //         filteredList.sort((a, b) {
                  //           String nameA = "${a['firstName']} ${a['lastName']}"
                  //               .toLowerCase();
                  //           String nameB = "${b['firstName']} ${b['lastName']}"
                  //               .toLowerCase();
                  //           return nameA.compareTo(nameB);
                  //         });

                  //         return filteredList;
                  //       },
                  //       displayStringForOption: (option) =>
                  //           "${option['firstName']} ${option['lastName']}",
                  //       fieldViewBuilder: (context, controller, focusNode,
                  //           onEditingComplete) {
                  //         return TextField(
                  //           controller: controller,
                  //           focusNode: focusNode,
                  //           decoration: InputDecoration(
                  //             border: OutlineInputBorder(
                  //                 borderRadius: BorderRadius.circular(10)),
                  //             hintText: "Search Employee",
                  //             suffixIcon: controller.text.isNotEmpty
                  //                 ? GestureDetector(
                  //                     onTap: () {
                  //                       setState(() {
                  //                         controller.clear();
                  //                       });

                  //                       Future.microtask(() {
                  //                         _filterReportsByDate("");
                  //                         filteredReports.clear();
                  //                         selectedUserName = null;
                  //                         loader = true;
                  //                       });
                  //                       onEditingComplete();
                  //                     },
                  //                     child: const Icon(Icons.close),
                  //                   )
                  //                 : null,
                  //           ),
                  //           onChanged: (text) {
                  //             // onEditingComplete();
                  //           },
                  //           onTap: () {
                  //             if (!focusNode.hasFocus) {
                  //               FocusScope.of(context).requestFocus(focusNode);
                  //             }
                  //           },
                  //         );
                  //       },
                  //       onSelected: (Map<String, dynamic> employee) {
                  //         fetchWorkReports(employee['userId'],
                  //             "${employee['firstName']} ${employee['lastName']}");
                  //         FocusScope.of(context).unfocus();
                  //       },
                  //     );
                  //   },
                  // ),

                  // const SizedBox(height: 20),

                  // if (selectedUserName != null)
                  //   Row(
                  //     mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  //     children: [
                  //       Flexible(
                  //         child: Row(
                  //           children: [
                  //             const Icon(Icons.person_outline),
                  //             const SizedBox(width: 10.0),
                  //             Text(
                  //               "$selectedUserName",
                  //               style: const TextStyle(
                  //                   fontSize: 18,
                  //                   fontWeight: FontWeight.bold,
                  //                   color: Colors.black),
                  //             ),
                  //           ],
                  //         ),
                  //       ),
                  //       workReports.isEmpty
                  //           ? SizedBox()
                  //           : SizedBox(
                  //               width: MediaQuery.of(context).size.width * .353,
                  //               height: 35.0,
                  //               child: TextField(
                  //                 controller: dateController,
                  //                 readOnly: true,
                  //                 onTap: () => _selectDate(context),
                  //                 decoration: InputDecoration(
                  //                   border: OutlineInputBorder(
                  //                       borderRadius: BorderRadius.circular(10),
                  //                       borderSide:
                  //                           BorderSide(color: Colors.grey)),
                  //                   hintText: "Date",
                  //                   hintStyle: TextStyle(
                  //                     fontWeight: FontWeight.bold,
                  //                     fontSize: 15.0,
                  //                   ),
                  //                   // hintTextDirection: TextDirection.ltr,
                  //                   contentPadding: EdgeInsets.all(5),
                  //                   prefixIcon: Padding(
                  //                     padding: EdgeInsets.all(10),
                  //                     child: SizedBox(
                  //                       width: 16,
                  //                       height: 16,
                  //                       child: SvgPicture.asset(
                  //                         "assets/images/date_picker.svg",
                  //                         colorFilter: ColorFilter.mode(
                  //                           Color.fromRGBO(249, 49, 6, 1),
                  //                           BlendMode.srcIn,
                  //                         ),
                  //                       ),
                  //                     ),
                  //                   ),
                  //                   prefixIconConstraints: BoxConstraints(
                  //                     minWidth: 20,
                  //                     minHeight: 20,
                  //                   ),
                  //                   suffixIconConstraints: BoxConstraints(
                  //                     minWidth: 20,
                  //                     minHeight: 20,
                  //                   ),
                  //                   suffixIcon: dateController.text.isEmpty
                  //                       ? null
                  //                       : GestureDetector(
                  //                           onTap: () {
                  //                             setState(() {
                  //                               dateController.clear();
                  //                               _filterReportsByDate("");
                  //                             });
                  //                           },
                  //                           child: Padding(
                  //                             padding:
                  //                                 const EdgeInsets.all(8.0),
                  //                             child: const Icon(
                  //                               Icons.clear,
                  //                               color: Colors.red,
                  //                             ),
                  //                           ),
                  //                         ),
                  //                 ),
                  //                 textAlign: TextAlign.center,
                  //                 style: TextStyle(
                  //                     fontWeight: FontWeight.bold,
                  //                     fontSize: 12.0),
                  //               ),
                  //             ),
                  //     ],
                  //   ),

                  // const SizedBox(height: 8.0),
                  const Text(
                    "Filter by Date",
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: "Nunito"),
                  ),
                  const SizedBox(height: 8),
                  // 🔼 Grouped Reports by Date
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      buildDatePickerField(
                        label: "From Date",
                        controller: fromDateController,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedFromDate = picked;
                              fromDateController.text =
                                  DateFormat("yyyy-MM-dd").format(picked);
                            });
                          }
                        },
                      ),
                      buildDatePickerField(
                        label: "To Date",
                        controller: toDateController,
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2000),
                            lastDate: DateTime(2100),
                          );
                          if (picked != null) {
                            setState(() {
                              selectedToDate = picked;
                              toDateController.text =
                                  DateFormat("yyyy-MM-dd").format(picked);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          filteredGroupedReports.isEmpty
                              ? Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: const Center(
                                      child: CircularProgressIndicator(
                                    color: Colors.amber,
                                  )),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: filteredGroupedReports.entries
                                      .map((entry) {
                                    final date = entry.key;
                                    final reports = entry.value;

                                    return Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "🗓️ $date",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 18,
                                            fontFamily: "Nunito",
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(8),
                                          child: Table(
                                            columnWidths: const {
                                              0: FlexColumnWidth(2),
                                              1: FlexColumnWidth(2),
                                              2: FlexColumnWidth(3),
                                              3: FlexColumnWidth(1),
                                              4: FlexColumnWidth(2),
                                            },
                                            border: TableBorder.symmetric(
                                              inside: BorderSide(
                                                  color: Colors.grey.shade300,
                                                  width: 0.5),
                                              outside: const BorderSide(
                                                  color: Colors.black,
                                                  width: 0.8),
                                            ),
                                            defaultVerticalAlignment:
                                                TableCellVerticalAlignment
                                                    .middle,
                                            children: [
                                              TableRow(
                                                decoration: BoxDecoration(
                                                    color:
                                                        Colors.grey.shade300),
                                                children: const [
                                                  Padding(
                                                    padding: EdgeInsets.all(10),
                                                    child: Text("Name",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontFamily: "Nunito",
                                                        )),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.all(10),
                                                    child: Text("Project",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontFamily: "Nunito",
                                                        )),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.all(10),
                                                    child: Text("Work",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontFamily: "Nunito",
                                                        )),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.all(10),
                                                    child: Text("Hrs",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontFamily: "Nunito",
                                                        )),
                                                  ),
                                                  Padding(
                                                    padding: EdgeInsets.all(10),
                                                    child: Text("Status",
                                                        style: TextStyle(
                                                          fontWeight:
                                                              FontWeight.bold,
                                                          fontFamily: "Nunito",
                                                        )),
                                                  ),
                                                ],
                                              ),
                                              for (var r in reports)
                                                TableRow(
                                                  decoration: BoxDecoration(
                                                    color: reports
                                                            .indexOf(r)
                                                            .isEven
                                                        ? Colors.grey[100]
                                                        : Colors.white,
                                                  ),
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      child: Text(
                                                        r['name'] ?? '',
                                                        style: const TextStyle(
                                                            fontFamily:
                                                                "Nunito"),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      child: Text(
                                                        r['project'] ?? '',
                                                        style: const TextStyle(
                                                            fontFamily:
                                                                "Nunito"),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      child: Text(
                                                        r['workItem'] ?? '',
                                                        style: const TextStyle(
                                                            fontFamily:
                                                                "Nunito"),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      child: Text(
                                                        '${r['hours']}',
                                                        style: const TextStyle(
                                                            fontFamily:
                                                                "Nunito"),
                                                      ),
                                                    ),
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.all(
                                                              10),
                                                      child: Text(
                                                        r['status'] ?? '',
                                                        style: const TextStyle(
                                                            fontFamily:
                                                                "Nunito"),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(height: 20),
                                      ],
                                    );
                                  }).toList(),
                                ),

                          // 🔽 Filterable Scrollable DataTable
                          // if (filteredReports.isNotEmpty || loader)
                          //   LayoutBuilder(
                          //     builder: (context, constraints) {
                          //       return SingleChildScrollView(
                          //         scrollDirection: Axis.horizontal,
                          //         child: ConstrainedBox(
                          //           constraints: BoxConstraints(
                          //               minWidth: constraints.maxWidth),
                          //           child: Container(
                          //             decoration: BoxDecoration(
                          //               border: Border.all(
                          //                   color: Colors.black, width: 0.5),
                          //               borderRadius: BorderRadius.circular(8),
                          //             ),
                          //             child: ClipRRect(
                          //               borderRadius: BorderRadius.circular(8),
                          //               child: SingleChildScrollView(
                          //                 scrollDirection: Axis.vertical,
                          //                 child: DataTable(
                          //                   showCheckboxColumn: false,
                          //                   columnSpacing:
                          //                       constraints.maxWidth * 0.03,
                          //                   horizontalMargin: 8.0,
                          //                   headingRowHeight: 45.0,
                          //                   dataRowMinHeight: 35.0,
                          //                   dataRowMaxHeight: 50.0,
                          //                   border: TableBorder(
                          //                     horizontalInside: BorderSide(
                          //                         color: Colors.grey,
                          //                         width: 0.5),
                          //                   ),
                          //                   columns: const [
                          //                     DataColumn(
                          //                       label: Text("Date",
                          //                           style: TextStyle(
                          //                               fontSize: 15,
                          //                               fontWeight:
                          //                                   FontWeight.bold,
                          //                               fontFamily: "Nunito")),
                          //                     ),
                          //                     DataColumn(
                          //                       label: Text("Project",
                          //                           style: TextStyle(
                          //                               fontSize: 15,
                          //                               fontWeight:
                          //                                   FontWeight.bold,
                          //                               fontFamily: "Nunito")),
                          //                     ),
                          //                     DataColumn(
                          //                       label: Text("Status",
                          //                           style: TextStyle(
                          //                               fontSize: 15,
                          //                               fontWeight:
                          //                                   FontWeight.bold,
                          //                               fontFamily: "Nunito")),
                          //                     ),
                          //                   ],
                          //                   rows: filteredReports.map((report) {
                          //                     return DataRow(
                          //                       onSelectChanged: (_) =>
                          //                           _showReportDetails(report),
                          //                       cells: [
                          //                         DataCell(SizedBox(
                          //                           width: 80,
                          //                           child: Text(
                          //                             DateFormat("dd-MM-yyyy")
                          //                                 .format(
                          //                               DateTime.parse(report[
                          //                                   'dateAndTime']),
                          //                             ),
                          //                             overflow:
                          //                                 TextOverflow.ellipsis,
                          //                             style: const TextStyle(
                          //                                 fontSize: 12),
                          //                           ),
                          //                         )),
                          //                         DataCell(SizedBox(
                          //                           width: 55,
                          //                           child: Text(
                          //                             report['projectTitle'],
                          //                             overflow:
                          //                                 TextOverflow.ellipsis,
                          //                           ),
                          //                         )),
                          //                         DataCell(SizedBox(
                          //                           width: 80,
                          //                           child: Text(
                          //                             report['taskStatus'],
                          //                             overflow:
                          //                                 TextOverflow.ellipsis,
                          //                           ),
                          //                         )),
                          //                       ],
                          //                     );
                          //                   }).toList(),
                          //                 ),
                          //               ),
                          //             ),
                          //           ),
                          //         ),
                          //       );
                          //     },
                          //   ),

                          // // 🔸 Loader / No Data
                          // if (loader)
                          //   const Padding(
                          //     padding: EdgeInsets.symmetric(vertical: 24.0),
                          //     child: Center(
                          //       child: Text(
                          //         "Search for details",
                          //         style: TextStyle(
                          //             fontSize: 16,
                          //             fontFamily: "Nunito",
                          //             fontWeight: FontWeight.w600,
                          //             color: Colors.grey),
                          //       ),
                          //     ),
                          //   )
                          // else if (filteredReports.isEmpty)
                          //   const Padding(
                          //     padding: EdgeInsets.symmetric(vertical: 24.0),
                          //     child: Center(
                          //       child: Text(
                          //         "No Data Available",
                          //         style: TextStyle(
                          //             fontSize: 16,
                          //             fontFamily: "Nunito",
                          //             fontWeight: FontWeight.w600,
                          //             color: Colors.grey),
                          //       ),
                          //     ),
                          //   ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  clearText() {
    // searchController.clear();
  }

  void _showReportDetails(Map<String, dynamic> report) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          child: Container(
            width: MediaQuery.of(context).size.width,
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ATTRACTIVE HEADING
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ShaderMask(
                        shaderCallback: (bounds) => const LinearGradient(
                          colors: [Colors.redAccent, Colors.redAccent],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ).createShader(bounds),
                        child: Text(
                          "Work Report",
                          style: const TextStyle(
                            fontSize: 25.0,
                            fontWeight: FontWeight.bold,
                            color: Colors.white, // Required for ShaderMask
                            fontFamily: "Nunito",
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // USER NAME & DATE
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "$selectedUserName",
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            fontFamily: "Nunito"),
                      ),
                      Row(
                        children: [
                          // SvgPicture.asset(
                          //   "assets/images/date_picker.svg",
                          //   width: 14,
                          // ),
                          SizedBox(
                            width: 3,
                          ),
                          Text(
                            "${DateFormat("dd-MM-yyyy").format(DateTime.parse(report['dateAndTime']))}",
                            style: const TextStyle(
                                fontSize: 13,
                                fontStyle: FontStyle.normal,
                                fontFamily: "Nunito"),
                          ),
                        ],
                      )
                    ],
                  ),
                  const Divider(thickness: 1, color: Colors.grey),
                  const SizedBox(height: 10),

                  // WORK DETAILS TABLE
                  Table(
                    border: TableBorder.all(color: Colors.grey.shade400),
                    columnWidths: const {
                      0: FlexColumnWidth(2),
                      1: FlexColumnWidth(3),
                    },
                    children: [
                      _buildTableRow("Project", report['projectTitle']),
                      _buildTableRow("Work Item", report['workItem']),
                      _buildTableRow("Description", report['description']),
                      _buildTableRow("Hours", report['workedHrs']),
                      _buildTableRow("Status", report['taskStatus']),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // CLOSE BUTTON
                  Align(
                    alignment: Alignment.center,
                    child: SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                          FocusScope.of(context)
                              .unfocus(); // Dismiss the keyboard
                        },
                        style: TextButton.styleFrom(
                          maximumSize: Size(double.infinity, 50),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 8),
                          backgroundColor: Colors.redAccent,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text("Close",
                            style:
                                TextStyle(color: Colors.white, fontSize: 16)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  TableRow _buildTableRow(String label, String value) {
    return TableRow(
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(label,
              style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Nunito")),
        ),
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(value,
              style: const TextStyle(fontSize: 14, fontFamily: "Nunito")),
        ),
      ],
    );
  }
}
