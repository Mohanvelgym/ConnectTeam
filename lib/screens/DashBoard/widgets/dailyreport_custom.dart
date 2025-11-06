import 'package:ems/services/api_config.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../common/Snackbar.dart/common_Snackbar.dart';

class CustomBottomSheet extends StatefulWidget {
  final String userId;
  final Function(Map<String, dynamic>) onReportAdded; // Add this line

  const CustomBottomSheet(
      {super.key, required this.userId, required this.onReportAdded});

  @override
  // ignore: library_private_types_in_public_api
  _CustomBottomSheetState createState() => _CustomBottomSheetState();
}

class _CustomBottomSheetState extends State<CustomBottomSheet> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController projectTitleController = TextEditingController();
  final TextEditingController workItemController = TextEditingController();
  final TextEditingController descriptionController = TextEditingController();
  final TextEditingController workedHrsController = TextEditingController();

  String selectedDate =
      DateFormat('yyyy-MM-dd').format(DateTime.now()); // Default to today
  String? selectedStatus; // Default dropdown value

  // Function to pick a date
  Future<void> _pickDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        selectedDate = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  // Function to submit data
  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final data = {
        "userId": widget.userId,
        "dateAndTime": selectedDate,
        "projectTitle": projectTitleController.text,
        "workItem": workItemController.text,
        "description": descriptionController.text,
        "workedHrs": workedHrsController.text,
        "taskStatus": selectedStatus,
      };

      print("Sending Data: $data");
      // Call API here

      var result = await ApiService.addDailyReport(data);
      if (result.hasError) {
        ToastHelper.showToast(result.error ?? "Error in Adding report !!!",
            isSuccess: false);
      } else {
        ToastHelper.showToast("Report added Successfully");
        widget.onReportAdded(data);
      }

      Navigator.pop(context); // Close modal after submission
    }
  }

  InputDecoration _inputDecoration(String label, {IconData? icon}) {
    return InputDecoration(
      hintText: label,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
      prefixIcon: icon != null ? Icon(icon) : null,
      contentPadding: EdgeInsets.symmetric(horizontal: 15, vertical: 12),
    );
  }

  @override
  Widget build(BuildContext context) {
    // print(
    //     // "MediaQuery.of(context).viewInsets.bottom ::::: ${MediaQuery.of(context).padding.bottom }");
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
              topLeft: Radius.circular(12), topRight: Radius.circular(12))),
      child: Padding(
        padding: EdgeInsets.only(
          left: 16,
          right: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom +
              MediaQuery.of(context).padding.bottom +
              16,
        ),
        child: Wrap(
          children: [
            Container(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Add New Report",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: "Nunito",
                      ),
                    ),
                    SizedBox(height: 15),

                    // Date Picker
                    GestureDetector(
                      onTap: () => _pickDate(context),
                      child: AbsorbPointer(
                        child: TextFormField(
                          decoration: _inputDecoration("Date & Time",
                              icon: Icons.calendar_today_outlined),
                          controller: TextEditingController(text: selectedDate),
                          style: TextStyle(fontFamily: "Nunito"),
                        ),
                      ),
                    ),
                    SizedBox(height: 15),

                    // Project Title
                    TextFormField(
                      controller: projectTitleController,
                      decoration: _inputDecoration("Project Title",
                          icon: Icons.work_outline),
                      validator: (value) =>
                          value!.isEmpty ? "Project Title is required" : null,
                      style: TextStyle(fontFamily: "Nunito"),
                    ),
                    SizedBox(height: 15),

                    // Work Item
                    TextFormField(
                      controller: workItemController,
                      decoration: _inputDecoration("Work Item",
                          icon: Icons.list_outlined),
                      validator: (value) =>
                          value!.isEmpty ? "Work Item is required" : null,
                      style: TextStyle(fontFamily: "Nunito"),
                    ),
                    SizedBox(height: 15),

                    // Description
                    TextFormField(
                      controller: descriptionController,
                      decoration: _inputDecoration("Description",
                          icon: Icons.text_fields_outlined),
                      maxLines: 3,
                      validator: (value) =>
                          value!.isEmpty ? "Description is required" : null,
                      style: TextStyle(fontFamily: "Nunito"),
                    ),
                    SizedBox(height: 15),

                    // Worked Hours
                    TextFormField(
                      controller: workedHrsController,
                      decoration: _inputDecoration("Worked Hours",
                          icon: Icons.timer_outlined),
                      validator: (value) =>
                          value!.isEmpty ? "Worked Hours are required" : null,
                      style: TextStyle(fontFamily: "Nunito"),
                    ),
                    SizedBox(height: 15),

                    // Task Status Dropdown
                    DropdownButtonFormField<String>(
                      value: selectedStatus,
                      decoration: _inputDecoration("Task Status",
                          icon: Icons.checklist),
                      items: ["In-Progress", "Completed", "Testing", "On-Hold"]
                          .map((status) => DropdownMenuItem(
                                value: status,
                                child: Text(
                                  status,
                                  style: TextStyle(
                                      fontFamily: "Nunito",
                                      color:
                                          Colors.black), // Ensure visible text
                                ),
                              ))
                          .toList(),
                      onChanged: (value) =>
                          setState(() => selectedStatus = value!),
                      validator: (value) =>
                          value == null ? "Task Status is required" : null,
                      style: TextStyle(
                          fontFamily: "Nunito",
                          color: Colors.black), // Ensure text is visible
                      dropdownColor:
                          Colors.white, // Set background color for dropdown
                    ),

                    SizedBox(height: 20),

                    // Submit Button
                    SizedBox(
                      width: double.infinity,
                      child: Row(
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
                              child: Text(
                                "Cancel",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: "Nunito",
                                  color: Colors.black,
                                ),
                              ),
                            ),
                          ),
                          SizedBox(width: 5.0),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: _submitForm,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.redAccent,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                              child: Text(
                                "Submit",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontFamily: "Nunito",
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
