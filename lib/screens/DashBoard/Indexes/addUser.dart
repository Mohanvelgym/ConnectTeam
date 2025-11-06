import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/services/api_config.dart';
import 'package:flutter/material.dart';
import 'package:email_validator/email_validator.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  _AddUserDialogState createState() => _AddUserDialogState();
}

class _AddUserDialogState extends State<AddUserScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _employeeIdController = TextEditingController();
  final TextEditingController _mobileController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String? _selectedUserType;

  void _clearFields() {
    _firstNameController.clear();
    _lastNameController.clear();
    _emailController.clear();
    _employeeIdController.clear();
    _mobileController.clear();
    _passwordController.clear();
    setState(() {
      _selectedUserType = null;
    });
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      final response = await ApiService.addUser(
        firstName: _firstNameController.text,
        lastName: _lastNameController.text,
        emailId: _emailController.text,
        employeeId: _employeeIdController.text,
        mobile: _mobileController.text,
        password: _passwordController.text,
        userType: _selectedUserType ?? '',
      );

      if (response != null && response.containsKey('error')) {
        ToastHelper.showToast(response['error']);
      } else {
        ToastHelper.showToast('User added successfully!');
        _clearFields();
        Navigator.pop(context, true);
      }
    }
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hintText,
    required IconData icon,
    bool isPassword = false,
    TextInputType? keyboardType,
    TextCapitalization textCapitalization =
        TextCapitalization.none, // Add this line
    String? Function(String?)? validator,
    void Function(String)? onChanged, // Add onChanged for auto-formatting
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization, // Now it's valid
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color.fromARGB(255, 49, 47, 47)),
        // labelText: label,
        hintText: hintText,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
      ),
      validator: validator,
      onChanged: onChanged, // Support auto-formatting
    );
  }

  Widget _buildDropdownField() {
    return DropdownButtonFormField<String>(
      value: _selectedUserType,
      decoration: InputDecoration(
        prefixIcon: Icon(Icons.work_outline,
            color: const Color.fromARGB(255, 31, 30, 29)),
        labelText: "User Type",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10.0)),
      ),
      items: ["CEO", "Admin", "Employee"]
          .map((type) => DropdownMenuItem(value: type, child: Text(type)))
          .toList(),
      onChanged: (value) => setState(() => _selectedUserType = value),
      validator: (value) => value == null ? "User Type is required" : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: AlertDialog(
        title: Row(
          children: [
            Icon(Icons.person_add_outlined,
                color: const Color.fromARGB(255, 85, 81, 81)),
            const SizedBox(width: 10),
            const Text(
              "Add User",
              style: TextStyle(fontFamily: "Nunito"),
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              children: [
                _buildTextField(
                  controller: _firstNameController,
                  label: "First Name",
                  hintText: "Enter first name",
                  icon: Icons.person_outline,
                  textCapitalization:
                      TextCapitalization.words, // Auto-capitalizes words
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      _firstNameController.value = TextEditingValue(
                        text: value[0].toUpperCase() + value.substring(1),
                        selection:
                            TextSelection.collapsed(offset: value.length),
                      );
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "First Name is required";
                    } else if (!RegExp(r'^[a-zA-Z]+(?: [a-zA-Z]+)*$')
                        .hasMatch(value)) {
                      return "Invalid Name (Only letters allowed)";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _lastNameController,
                  label: "Last Name",
                  hintText: "Enter last name",
                  icon: Icons.person_outline,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (value) {
                    if (value.isNotEmpty) {
                      _lastNameController.value = TextEditingValue(
                        text: value[0].toUpperCase() + value.substring(1),
                        selection:
                            TextSelection.collapsed(offset: value.length),
                      );
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Last Name is required";
                    } else if (!RegExp(r'^[a-zA-Z]+(?: [a-zA-Z]+)*$')
                        .hasMatch(value)) {
                      return "Invalid Name (Only letters allowed)";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _emailController,
                  label: "Email Address",
                  hintText: "Enter email",
                  icon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Email is required';
                    } else if (!EmailValidator.validate(value)) {
                      return 'Enter a valid email address';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _employeeIdController,
                  label: "Employee ID",
                  hintText: "Enter(e.g., SS1234)",
                  icon: Icons.badge_outlined,
                  keyboardType: TextInputType.text,
                  textCapitalization: TextCapitalization.characters,
                  onChanged: (value) {
                    if (value.length >= 2) {
                      _employeeIdController.value = TextEditingValue(
                        text: value.substring(0, 2).toUpperCase() +
                            value.substring(2),
                        selection:
                            TextSelection.collapsed(offset: value.length),
                      );
                    }
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Employee ID is required";
                    } else if (!RegExp(r'^[A-Z]{2}\d{2,4}$').hasMatch(value)) {
                      return "Invalid Employee ID (Format: 2 uppercase letters + 2-4 digits)";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _mobileController,
                  label: "Mobile Number",
                  hintText: "Enter mobile number",
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return "Mobile Number is required";
                    } else if (!RegExp(r'^[6789]\d{9}$').hasMatch(value)) {
                      return "Invalid Mobile Number ";
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 15),
                _buildTextField(
                  controller: _passwordController,
                  label: "Password",
                  hintText: "Enter password",
                  icon: Icons.lock_outline,
                  isPassword: true,
                  validator: (value) => value!.length < 6
                      ? "Password must be at least 6 characters"
                      : null,
                ),
                const SizedBox(height: 15),
                _buildDropdownField(),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel", style: TextStyle())),
          ElevatedButton(
              onPressed: _submitForm,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text("Add User")),
        ],
      ),
    );
  }
}

void showAddUserDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (BuildContext context) {
      return Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        child: FractionallySizedBox(
          widthFactor: 0.8,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: AddUserScreen(),
          ),
        ),
      );
    },
  );
}

// Button to Open Dialog
class OpenAddUserButton extends StatelessWidget {
  const OpenAddUserButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () => showAddUserDialog(context),
      icon: Icon(Icons.person_add, color: Colors.white),
      label: const Text("Add User"),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.red,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      ),
    );
  }
}
