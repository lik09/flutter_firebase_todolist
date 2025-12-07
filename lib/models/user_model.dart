
class UserModel {
  String uid;
  String fullname;
  String email;
  String address;
  int age;
  String phone;
  String role;
  bool isActive;

  UserModel({
    required this.uid,
    required this.fullname,
    required this.email,
    this.address = '',
    this.age = 0,
    this.phone = '',
    this.role = 'user',
    this.isActive = true,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      uid: map['uid'] ?? '',
      fullname: map['fullname'] ?? '',
      email: map['email'] ?? '',
      address: map['address'] ?? '',
      age: map['age'] ?? 0,
      phone: map['phone'] ?? '',
      role: map['role'] ?? 'user',
      isActive: map['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'fullname': fullname,
      'email': email,
      'address': address,
      'age': age,
      'phone': phone,
      'role': role,
      'isActive': isActive,
    };
  }
}
