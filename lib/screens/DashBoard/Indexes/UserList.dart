import 'package:ems/common/Snackbar.dart/common_Snackbar.dart';
import 'package:ems/screens/DashBoard/Indexes/addUser.dart';
import 'package:ems/screens/DashBoard/widgets/beverage_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../common/Appbar/common_Appbar.dart';
import '../../../models/user_model.dart';
import '../../../services/api_config.dart';

class UserListScreen extends StatefulWidget {
  final String role;
  const UserListScreen({super.key, required this.role});

  @override
  // ignore: library_private_types_in_public_api
  _UserListScreenState createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  Future<List<User>>? _futureUsers;
  final Map<int, bool> _expansionState = {}; // Store expanded state per user

  @override
  void initState() {
    super.initState();
    fetchUsers();
  }

  void fetchUsers() async {
    setState(() {
      _futureUsers = null;
    });

    try {
      final users = await ApiService.fetchAllUsers() ?? [];

      const rolePriority = {'CEO': 0, 'Admin': 1, 'Employee': 2};
      users.sort((a, b) {
        int priorityA = rolePriority[a.role] ?? 3;
        int priorityB = rolePriority[b.role] ?? 3;
        return priorityA.compareTo(priorityB);
      });

      setState(() {
        _futureUsers = Future.value(users);
      });
    } catch (e) {
      print("Error fetching users: $e");
      setState(() {
        _futureUsers = Future.error(e);
      });
    }
  }

  Future<void> deleteUser(int userId) async {
    bool isDeleted = await ApiService.deleteUser(userId);
    if (isDeleted) {
      ToastHelper.showToast("User deleted successfully");
      fetchUsers();
    } else {
      ToastHelper.showToast("Failed to delete user", isSuccess: false);
    }
  }

  Future<void> _confirmDelete(BuildContext context, int userId) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          title: Text(
            'Confirm Delete',
            style: TextStyle(
              fontFamily: "Nunito",
              fontWeight: FontWeight.bold,
              fontSize: 18,
            ),
          ),
          content: Text(
            'Are you sure you want to delete this user?',
            style: TextStyle(
              fontFamily: "Nunito",
              fontSize: 16,
            ),
          ),
          actions: <Widget>[
            // Cancel button
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Cancel',
                style: TextStyle(
                  fontFamily: "Nunito",
                  fontSize: 14,
                  color: Colors.red,
                ),
              ),
            ),
            // Delete button
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                'Delete',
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

    if (confirmed == true) {
      await deleteUser(userId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: commonAppBar("User Details",
          report: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              widget.role != "Employee"
                  ? Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          var result = await showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AddUserScreen();
                            },
                          );
                          if (result == true) {
                            fetchUsers(); // Refresh the user list
                          }
                        },
                        icon: const Icon(Icons.add,
                            size: 24, color: Colors.white),
                        label: const Text("Add",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            )),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 5),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    )
                  : SizedBox.shrink(),
            ],
          )),
      body: Column(
        children: [
          Expanded(
            child: FutureBuilder<List<User>>(
              future: _futureUsers,
              builder: (context, snapshot) {
                if (_futureUsers == null) {
                  return buildShimmerUsers();
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return buildShimmerUsers();
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No users found"));
                } else {
                  return ListView.builder(
                    itemCount: snapshot.data!.length,
                    itemBuilder: (context, index) {
                      User user = snapshot.data![index];
                      bool isExpanded = _expansionState[user.userId] ?? false;

                      return Container(
                        decoration: BoxDecoration(
                            border: Border.all(width: 0.5),
                            borderRadius: BorderRadius.circular(12)),
                        margin: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        child: Theme(
                          data: Theme.of(context)
                              .copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            tilePadding:
                                const EdgeInsets.symmetric(horizontal: 10),
                            backgroundColor: Colors.transparent,
                            collapsedBackgroundColor: Colors.transparent,
                            childrenPadding: EdgeInsets.zero,
                            initiallyExpanded: isExpanded,
                            onExpansionChanged: (expanded) {
                              setState(() {
                                _expansionState[user.userId] = expanded;
                              });
                            },
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                widget.role != "Employee"
                                    ? GestureDetector(
                                        onTap: () {
                                          _confirmDelete(context, user.userId);
                                        },
                                        child: SvgPicture.asset(
                                          "assets/images/delete_icon.svg",
                                          width: 20,
                                          height: 18,
                                        ),
                                      )
                                    : SizedBox.shrink(),
                                const SizedBox(width: 8),
                                Icon(isExpanded
                                    ? Icons.expand_less
                                    : Icons.expand_more),
                              ],
                            ),
                            leading: CircleAvatar(
                              backgroundColor: Colors
                                  .primaries[index % Colors.primaries.length],
                              child: Text(user.firstName[0],
                                  style: const TextStyle(color: Colors.white)),
                            ),
                            title: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  "${user.firstName} ${user.lastName}",
                                  style: const TextStyle(
                                    fontFamily: "Nunito",
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: user.status.toLowerCase() == "active"
                                        ? Colors.green
                                        : Colors.red,
                                  ),
                                ),
                                Expanded(child: SizedBox()),
                              ],
                            ),
                            subtitle: _buildInfoRow(
                                Icons.email_outlined, "", user.email,
                                copy: true),
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _buildInfoRow(
                                              Icons.badge_outlined,
                                              "",
                                              user.employeeId),
                                        ),
                                        Expanded(
                                          child: _buildInfoRow(
                                              Icons.phone_outlined,
                                              "",
                                              user.mobileNumber,
                                              copy: true),
                                        ),
                                      ],
                                    ),
                                    _buildInfoRow(
                                        Icons.work_outline, "", user.role),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value,
      {bool copy = false}) {
    return GestureDetector(
      onLongPress: () {
        if (copy) {
          Clipboard.setData(ClipboardData(text: value));
          ToastHelper.showToast("$value is Copied to ClipBoard");
        }
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: 8.0),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Colors.black54),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                "$label$value",
                style: TextStyle(
                    fontSize: 14.0,
                    color: value == "Admin" ? Colors.blue : null,
                    fontFamily: "Nunito",
                    fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
