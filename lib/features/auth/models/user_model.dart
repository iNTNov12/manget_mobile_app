class UserModel {
  final int? id;
  final String email;
  final String firstName;
  final String lastName;
  final String? websiteId;
  final String? storeId;

  UserModel({
    this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    this.websiteId,
    this.storeId,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      email: json['email'] as String,
      firstName: json['firstname'] as String,
      lastName: json['lastname'] as String,
      websiteId: json['website_id']?.toString(),
      storeId: json['store_id']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'firstname': firstName,
      'lastname': lastName,
      'website_id': websiteId,
      'store_id': storeId,
    };
  }

  String get fullName => '$firstName $lastName';
}
