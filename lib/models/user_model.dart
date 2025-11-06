class User {
  final int userId;
  final String name;
  final String firstName;
  final String lastName;
  final String employeeId;
  final String mobileNumber;
  final String email;
  final String role;
  final String password;
  final String status;
  final String? resetPasswordToken;
  final String? otpCode;
  final bool activeStatus;
  final String description;
  final String joinedDate;

  User({
    required this.userId,
    required this.firstName,
    required this.name,
    required this.lastName,
    required this.employeeId,
    required this.mobileNumber,
    required this.email,
    required this.role,
    required this.password,
    required this.activeStatus,
    required this.description,
    required this.joinedDate,
    required this.status,
    this.resetPasswordToken,
    this.otpCode,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userId: json['userId'] ?? 0,
      firstName: json['firstName'] ?? '',
      name: json['name'] ?? '',
      lastName: json['lastName'] ?? '',
      employeeId: json['employeeId'] ?? '',
      mobileNumber: json['mobile'] ?? '',
      email: json['emailId'] ?? '',
      role: json['userType'] ?? '',
      password: json['password'] ?? '',
      description: json['description'] ?? "",
      activeStatus: json['activeStatus'] ?? false,
      joinedDate: json['joinedDate'] ?? '',
      status: json['status'] ?? 'Inactive',
      resetPasswordToken: json['resetPasswordToken'] ?? '',
      otpCode: json['otpCode'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'firstName': firstName,
      'lastName': lastName,
      'employeeId': employeeId,
      'mobile': mobileNumber,
      'emailId': email,
      'userType': role,
      'password': password,
      'status': status,
      'resetPasswordToken': resetPasswordToken,
      'otpCode': otpCode,
    };
  }
}
