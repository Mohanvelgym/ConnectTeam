import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl/intl.dart';

class CustomDateRangePicker extends StatefulWidget {
  const CustomDateRangePicker({super.key});

  @override
  State<CustomDateRangePicker> createState() => _CustomDateRangePickerState();
}

class _CustomDateRangePickerState extends State<CustomDateRangePicker> {
  DateTime? fromDate;
  DateTime? toDate;

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final initialDate = isFrom ? fromDate ?? now : toDate ?? now;
    final firstDate = DateTime(now.year, now.month, now.day);
    final lastDate = DateTime(2100);

    final picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (picked != null) {
      setState(() {
        if (isFrom) {
          fromDate = picked;
          if (toDate != null && picked.isAfter(toDate!)) {
            toDate = null;
          }
        } else {
          toDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: Colors.white,
      //
      title: ShaderMask(
        shaderCallback: (bounds) => const LinearGradient(
          colors: [Color.fromARGB(255, 235, 214, 29), Colors.redAccent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ).createShader(bounds),
        child: const Text(
          "Select Date Range to Abort reminder",
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: "Nunito", color: Colors.white),
        ),
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            splashColor: Colors.red.withOpacity(0.3),
            title: const Text(
              "From",
              style: TextStyle(
                  fontFamily: "Nunito",
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
            subtitle: Text(
              fromDate != null
                  ? DateFormat.yMMMd().format(fromDate!)
                  : "Select date",
              style: TextStyle(fontFamily: "Nunito"),
            ),
            trailing: SvgPicture.asset('assets/images/date_picker.svg'),
            onTap: () => _pickDate(isFrom: true),
          ),
          ListTile(
            splashColor: Colors.red.withOpacity(0.3),
            title: const Text(
              "To",
              style: TextStyle(
                  fontFamily: "Nunito",
                  color: Colors.redAccent,
                  fontWeight: FontWeight.bold,
                  fontSize: 20),
            ),
            subtitle: Text(
              toDate != null
                  ? DateFormat.yMMMd().format(toDate!)
                  : "Select date",
              style: TextStyle(fontFamily: "Nunito"),
            ),
            trailing: SvgPicture.asset('assets/images/date_picker.svg'),
            onTap: () => _pickDate(isFrom: false),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(
            "Cancel",
            style: TextStyle(fontFamily: "Nunito", color: Colors.red),
          ),
        ),
        ElevatedButton.icon(
          onPressed: () async {
            if (fromDate == null || toDate == null) {
              ToastHelper.showToast('Please select both From and To dates.',
                  isSuccess: false);
              return;
            }

            if (fromDate!.isAfter(toDate!)) {
              ToastHelper.showToast('From date must be before To date.',
                  isSuccess: false);
              return;
            }

            Navigator.of(context).pop({
              'from': fromDate,
              'to': toDate,
            });
          },
          label: const Text("Apply",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontFamily: 'Nunito',
                color: Colors.white,
              )),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.redAccent,
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }
}
