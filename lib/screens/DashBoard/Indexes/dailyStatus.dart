import 'dart:math';

import 'package:ems/common/Appbar/common_Appbar.dart';
import 'package:ems/models/dailyReport_model.dart';
import 'package:ems/screens/DashBoard/widgets/dailyreport_custom.dart';
import 'package:ems/services/api_config.dart';
import 'package:ems/utils/sharedpreferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';
import '../../../common/Snackbar.dart/common_Snackbar.dart';

class DailyStatusScreen extends StatefulWidget {
  const DailyStatusScreen({super.key});

  @override
  // ignore: library_private_types_in_public_api
  _DailyStatusScreenState createState() => _DailyStatusScreenState();
}

class _DailyStatusScreenState extends State<DailyStatusScreen> {
  List<DailyReport> dailyReports = [];
  String errorMsg = "";
  String? userId;
  DateTime? selectedDate;
  TextEditingController _dateController = TextEditingController();
  List<DailyReport> filteredReports = [];

  @override
  void initState() {
    super.initState();
    fetchDailyReport();
  }

  Future<void> fetchDailyReport() async {
    var shared = await SharedPreferencesUtility.getUserData();
    userId = shared["userId"].toString();

    try {
      Result<List<DailyReport>> result =
          await ApiService.dailyWorkReport(userId!);

      if (result.hasError) {
        setState(() {
          dailyReports = [];
          filteredReports = [];
          errorMsg = result.error!;
        });

        ToastHelper.showToast(result.error!, isSuccess: false);
      } else {
        if (mounted) {
          setState(() {
            dailyReports = result.data ?? [];
            filteredReports = List.from(dailyReports);

            // Sorting by date (latest first)
            filteredReports.sort((a, b) => DateTime.parse(b.dateAndTime)
                .compareTo(DateTime.parse(a.dateAndTime)));

            errorMsg = dailyReports.isEmpty ? "No data found" : "";
          });
        }
      }
    } catch (error) {
      setState(() {
        dailyReports = [];
        filteredReports = [];
        errorMsg = "Unexpected error occurred: $error";
      });
      ToastHelper.showToast("Unexpected error: $error", isSuccess: false);
    }
  }

  void _editReport(DailyReport report1) {
    DailyReport report = report1;

    print("report : ${report.projectTitle}");

    final formKey = GlobalKey<FormState>();

    TextEditingController dateController =
        TextEditingController(text: report.dateAndTime);
    TextEditingController projectController =
        TextEditingController(text: report.projectTitle);
    TextEditingController workController =
        TextEditingController(text: report.workItem);
    TextEditingController descriptionController =
        TextEditingController(text: report.description);
    TextEditingController hoursController =
        TextEditingController(text: report.workedHrs);

    String selectedStatus = report.taskStatus ?? "In-Progress";

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        bool apicall = false; // Move apicall inside the builder
        return SafeArea(
          child: Container(
            decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(12),
                    topRight: Radius.circular(12))),
            child: StatefulBuilder(
              builder: (context, setModalState) {
                return Padding(
                  padding: EdgeInsets.only(
                    left: 16,
                    right: 16,
                    top: 16,
                    bottom: MediaQuery.of(context).viewInsets.bottom + 16,
                  ),
                  child: Form(
                    key: formKey,
                    child: Wrap(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(bottom: 12.0),
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  "Edit Report ",
                                  style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Nunito",
                                  ),
                                ),
                                Text(
                                  "(${dateController.text})",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Nunito",
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: 16),
                        // _buildDatePickerField("Date & Time", dateController),
                        _buildTextField("Project Title", projectController),
                        _buildTextField("Work Item", workController),
                        _buildTextField("Description", descriptionController,
                            maxLines: 3),
                        _buildTextField("Worked Hours", hoursController),
                        _buildDropdownField("Task Status", selectedStatus,
                            (newValue) {
                          setModalState(() {
                            selectedStatus = newValue!;
                          });
                        }),
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () => Navigator.pop(context),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.grey[300],
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: const Text(
                                  "Cancel",
                                  style: TextStyle(fontFamily: "Nunito"),
                                ),
                              ),
                            ),
                            SizedBox(width: 10),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () async {
                                  if (formKey.currentState!.validate()) {
                                    setModalState(() {
                                      apicall =
                                          true; // Update the state inside the modal
                                    });

                                    var reqMap = {
                                      'reportId': report.reportId,
                                      'userId': report.userId,
                                      'dateAndTime': dateController.text,
                                      'projectTitle': projectController.text,
                                      'workItem': workController.text,
                                      'description': descriptionController.text,
                                      'workedHrs': hoursController.text,
                                      'taskStatus': selectedStatus,
                                    };

                                    Result result =
                                        await ApiService.updateDailyReport(
                                            report.reportId, reqMap);

                                    if (result.hasError) {
                                      ToastHelper.showToast(
                                          result.error ??
                                              "An unexpected error occurred",
                                          isSuccess: false);
                                      setModalState(() {
                                        apicall =
                                            false; // Reset state in case of an error
                                      });
                                    } else {
                                      ToastHelper.showToast(
                                        "Report ${dateController.text} updated successfully",
                                        isSuccess: true,
                                      );
                                      Navigator.pop(context);
                                      await fetchDailyReport(); // Refresh the list
                                    }
                                  }
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.redAccent,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                                child: apicall
                                    ? Center(
                                        child: SizedBox(
                                          width: 16.0,
                                          height: 16.0,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2.0,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                    Colors.white),
                                          ),
                                        ),
                                      )
                                    : const Text(
                                        "Save",
                                        style: TextStyle(fontFamily: "Nunito"),
                                      ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 10),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField(String label, TextEditingController controller,
      {int maxLines = 1, TextInputType keyboardType = TextInputType.text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(fontFamily: "Nunito"),
          border: OutlineInputBorder(),
        ),
        style: const TextStyle(fontFamily: "Nunito"),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return "$label cannot be empty";
          }
          if (keyboardType == TextInputType.number &&
              !RegExp(r'^\d+(\.\d+)?$').hasMatch(value)) {
            return "Enter a valid number";
          }
          return null;
        },
      ),
    );
  }

  /// Custom Date Picker Field with Validation
  // Widget _buildDatePickerField(String label, TextEditingController controller) {
  //   return Padding(
  //     padding: const EdgeInsets.only(bottom: 12),
  //     child: GestureDetector(
  //       onTap: () async {
  //         DateTime? pickedDate = await showDatePicker(
  //           context: context,
  //           initialDate: DateTime.now(),
  //           firstDate: DateTime(2000),
  //           lastDate: DateTime(2100),
  //         );

  //         if (pickedDate != null) {
  //           String formattedDate =
  //               "${pickedDate.day.toString().padLeft(2, '0')}/"
  //               "${pickedDate.month.toString().padLeft(2, '0')}/"
  //               "${pickedDate.year}";

  //           controller.text = formattedDate;
  //         }
  //       },
  //       child: AbsorbPointer(
  //         child: TextFormField(
  //           controller: controller,
  //           decoration: InputDecoration(
  //             labelText: label,
  //             labelStyle: const TextStyle(fontFamily: "Nunito"),
  //             border: OutlineInputBorder(),
  //             suffixIcon: Padding(
  //               padding: EdgeInsets.all(12),
  //               child: SvgPicture.asset(
  //                 "assets/images/date_picker.svg",
  //                 width: 18,
  //                 height: 15,
  //               ),
  //             ),
  //           ),
  //           style: const TextStyle(
  //               fontFamily: "Nunito"), // Apply font to input text
  //           validator: (value) {
  //             if (value == null || value.trim().isEmpty) {
  //               return "Date & Time cannot be empty";
  //             }
  //             return null;
  //           },
  //         ),
  //       ),
  //     ),
  //   );
  // }

  Widget _buildDropdownField(
      String label, String selectedValue, Function(String?) onChanged) {
    List<String> dropdownItems = [
      "In-Progress",
      "Completed",
      "Testing",
      "On-Hold"
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: DropdownButtonFormField<String>(
        value: dropdownItems.contains(selectedValue) ? selectedValue : null,
        items: dropdownItems.map<DropdownMenuItem<String>>((String value) {
          return DropdownMenuItem<String>(
            value: value,
            child: Text(value),
          );
        }).toList(),
        onChanged: onChanged,
        style: TextStyle(fontFamily: "Nunito", color: Colors.black),
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  void _deleteReport(DailyReport index) {
    DailyReport report = index;
    String date = report.dateAndTime ?? "N/A";

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12), // Rounded corners
        ),
        title: Text(
          "Confirm Delete",
          style: const TextStyle(
            fontFamily: "Nunito",
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        content: Text(
          "Do you want to delete this Work Report for \"$date\"?",
          style: const TextStyle(
            fontFamily: "Nunito",
            fontSize: 16,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              "Cancel",
              style: TextStyle(
                fontFamily: "Nunito",
                fontSize: 14,
                color: Colors.blue,
              ),
            ),
          ),
          TextButton(
            onPressed: () async {
              setState(() {
                dailyReports.remove(index);
              });
              var result = await ApiService.deleteWorkReport(report.reportId);

              if (result.hasError) {
                ToastHelper.showToast(
                    "Work Report for \"${result.error}\" Error ",
                    isSuccess: false);
              } else {
                ToastHelper.showToast(
                    "Work Report for \"$date\" deleted successfully");
                await fetchDailyReport();
              }
              Navigator.pop(context);
            },
            child: const Text(
              "Delete",
              style: TextStyle(
                fontFamily: "Nunito",
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _pickDate() async {
    DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (pickedDate != null) {
      setState(() {
        selectedDate = pickedDate;
        _dateController.text = DateFormat("yyyy-MM-dd").format(pickedDate);
        _filterReports();
      });
    }
  }

  void _clearDate() {
    setState(() {
      selectedDate = null;
      _dateController.clear();
      filteredReports = List.from(dailyReports);
      filteredReports.sort((a, b) => DateTime.parse(b.dateAndTime)
          .compareTo(DateTime.parse(a.dateAndTime)));
    });
  }

  void _filterReports() {
    if (selectedDate == null) {
      filteredReports = List.from(dailyReports);
      filteredReports.sort((a, b) => DateTime.parse(b.dateAndTime)
          .compareTo(DateTime.parse(a.dateAndTime)));
    } else {
      String formattedDate = DateFormat("yyyy-MM-dd").format(selectedDate!);
      filteredReports = dailyReports
          .where((report) => report.dateAndTime == formattedDate)
          .toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: commonAppBar(
        "Daily work report",
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            // const SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 4.0),
                  child: Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      GestureDetector(
                        onTap: _pickDate,
                        child: Container(
                          width: 150,
                          height: 40,
                          padding: const EdgeInsets.symmetric(horizontal: 40),
                          decoration: BoxDecoration(
                            border: Border(
                              top: BorderSide(color: Colors.grey),
                              left: BorderSide(color: Colors.grey),
                              right: BorderSide(color: Colors.grey),
                              bottom: BorderSide(color: Colors.grey),
                            ),
                            borderRadius: BorderRadius.circular(8).copyWith(
                                // bottomLeft: Radius.zero,
                                // bottomRight: Radius.zero,
                                ),
                          ),
                          alignment: Alignment.centerLeft,
                          child: Center(
                            child: Text(
                              selectedDate != null
                                  ? DateFormat('yyyy-MM-dd')
                                      .format(selectedDate!)
                                  : "Select Date",
                              style: TextStyle(
                                fontSize: 12,
                                color: selectedDate != null
                                    ? Colors.black
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 10,
                        child: SvgPicture.asset(
                          "assets/images/date_picker.svg",
                          colorFilter: ColorFilter.mode(
                              Color.fromRGBO(249, 49, 6, 1), BlendMode.srcIn),
                          width: 18,
                          height: 18,
                        ),
                      ),
                      if (selectedDate != null)
                        Positioned(
                          right: 8,
                          child: GestureDetector(
                            onTap: _clearDate,
                            child:
                                Icon(Icons.clear, color: Colors.red, size: 20),
                          ),
                        ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Container(
                    constraints: BoxConstraints(
                        minHeight:
                            0), // Ensures it doesn't affect other widgets
                    child: ElevatedButton.icon(
                      onPressed: () {
                        showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          shape: RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.vertical(top: Radius.circular(20)),
                          ),
                          builder: (context) => CustomBottomSheet(
                            userId: userId ?? "",
                            onReportAdded: (data) async {
                              if (data.isNotEmpty) {
                                await fetchDailyReport();
                              }
                            },
                          ),
                        );
                      },
                      icon:
                          const Icon(Icons.add, size: 24, color: Colors.white),
                      label: const Text(
                        "Add",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.redAccent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 2),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            SizedBox(height: 10),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  print(constraints.maxWidth);
                  return SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minWidth: constraints.maxWidth,
                        maxWidth: double.infinity,
                      ),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.vertical,
                        child: SizedBox(
                          width: max(constraints.maxWidth, 394),
                          child: Container(
                            decoration: BoxDecoration(
                              border:
                                  Border.all(color: Colors.black, width: 0.5),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: DataTable(
                                columnSpacing: 10,
                                horizontalMargin: 8.0,
                                headingRowHeight: 45.0,
                                dataRowMinHeight: 35.0,
                                dataRowMaxHeight: 60.0,
                                dividerThickness: 1,
                                headingTextStyle: const TextStyle(
                                  color: Colors.black,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: "Nunito",
                                ),
                                dataTextStyle: const TextStyle(
                                  fontSize: 14,
                                  fontFamily: "Nunito",
                                ),
                                columns: const [
                                  DataColumn(
                                    label: SizedBox(
                                      width: 80,
                                      child: Text("Date",
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 100,
                                      child: Text("Project",
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 70,
                                      child: Text("Status",
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ),
                                  DataColumn(
                                    label: SizedBox(
                                      width: 80,
                                      child: Text("Actions",
                                          style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.bold),
                                          overflow: TextOverflow.ellipsis),
                                    ),
                                  ),
                                ],
                                rows: filteredReports.isEmpty
                                    ? []
                                    : List.generate(filteredReports.length,
                                        (index) {
                                        final report = filteredReports[index];
                                        return DataRow(
                                          color: WidgetStateProperty
                                              .resolveWith<Color?>(
                                            (Set<WidgetState> states) {
                                              return index.isEven
                                                  ? Colors.grey[200]
                                                  : Colors.white;
                                            },
                                          ),
                                          cells: [
                                            DataCell(
                                              SizedBox(
                                                width: 60,
                                                child: Text(
                                                  report.dateAndTime != null
                                                      ? DateFormat("dd-MM-yyyy")
                                                          .format(DateTime
                                                              .parse(report
                                                                  .dateAndTime))
                                                      : "N/A",
                                                  style: const TextStyle(
                                                      fontSize: 10),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              ),
                                              onTap: () => _showReportDetails(
                                                  context, report),
                                            ),
                                            DataCell(
                                              SizedBox(
                                                width: 80,
                                                child: Text(
                                                    report.projectTitle ??
                                                        "N/A",
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              ),
                                              onTap: () => _showReportDetails(
                                                  context, report),
                                            ),
                                            DataCell(
                                              SizedBox(
                                                width: 70,
                                                child: Text(
                                                    report.taskStatus ?? "N/A",
                                                    style: const TextStyle(
                                                        fontSize: 12),
                                                    overflow:
                                                        TextOverflow.ellipsis),
                                              ),
                                              onTap: () => _showReportDetails(
                                                  context, report),
                                            ),
                                            DataCell(
                                              SizedBox(
                                                width: 80,
                                                child: FittedBox(
                                                  child: Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceAround,
                                                    children: [
                                                      IconButton(
                                                        icon: const Icon(
                                                            Icons.edit_outlined,
                                                            color: Colors.grey,
                                                            size: 18),
                                                        padding:
                                                            EdgeInsets.zero,
                                                        constraints:
                                                            const BoxConstraints(),
                                                        onPressed: () =>
                                                            _editReport(report),
                                                      ),
                                                      GestureDetector(
                                                        onTap: () =>
                                                            _deleteReport(
                                                                report),
                                                        child: SvgPicture.asset(
                                                          "assets/images/delete_icon.svg",
                                                          colorFilter:
                                                              const ColorFilter
                                                                  .mode(
                                                                  Color
                                                                      .fromRGBO(
                                                                          249,
                                                                          49,
                                                                          6,
                                                                          1),
                                                                  BlendMode
                                                                      .srcIn),
                                                          width: 16,
                                                          height: 16,
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        );
                                      }),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void _showReportDetails(BuildContext context, DailyReport report) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                // Header Title
                Center(
                  child: Text(
                    "Work Report",
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                      fontFamily: "Nunito",
                    ),
                  ),
                ),
                const SizedBox(height: 15),
                const Divider(thickness: 1),

                // User Name & Date
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.calendar_today,
                            size: 14, color: Colors.grey),
                        const SizedBox(width: 5),
                        Text(
                          DateFormat('dd-MM-yyyy')
                                  .format(DateTime.parse(report.dateAndTime)) ??
                              "N/A",
                          style: const TextStyle(
                              fontSize: 14, fontFamily: "Nunito"),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Divider(thickness: 1, color: Colors.grey),

                // Work Details Table
                Table(
                  border: TableBorder.all(color: Colors.grey.shade400),
                  columnWidths: const {
                    0: FlexColumnWidth(2),
                    1: FlexColumnWidth(3),
                  },
                  children: [
                    _buildTableRow("Project", report.projectTitle),
                    _buildTableRow("Work Item", report.workItem),
                    _buildTableRow("Description", report.description),
                    _buildTableRow("Hours", report.workedHrs),
                    _buildTableRow("Status", report.taskStatus),
                  ],
                ),
                const SizedBox(height: 20),

                // Close Button
                Align(
                  alignment: Alignment.center,
                  child: SizedBox(
                    width: double.infinity,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        backgroundColor: Colors.redAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        "Close",
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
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

// Helper Function for Table Rows
TableRow _buildTableRow(String label, String? value) {
  return TableRow(
    children: [
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            fontFamily: "Nunito",
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: Text(
          value ?? "N/A",
          style: const TextStyle(fontSize: 14, fontFamily: "Nunito"),
        ),
      ),
    ],
  );
}
