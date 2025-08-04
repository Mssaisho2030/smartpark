class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String rfidCardId;
  final String packageId;
  final String subscriptionStatus; // active, expired, pending
  final DateTime? subscriptionStart;
  final DateTime? subscriptionEnd;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.rfidCardId,
    required this.packageId,
    required this.subscriptionStatus,
    this.subscriptionStart,
    this.subscriptionEnd,
  });

  factory UserModel.fromMap(String id, Map<String, dynamic> data) {
    return UserModel(
      id: id,
      name: data['name'] ?? '',
      email: data['email'] ?? '',
      phone: data['phone'] ?? '',
      rfidCardId: data['rfidCardId'] ?? '',
      packageId: data['packageId'] ?? '',
      subscriptionStatus: data['subscriptionStatus'] ?? 'pending',
      subscriptionStart: data['subscriptionStart'] != null
          ? DateTime.tryParse(data['subscriptionStart'])
          : null,
      subscriptionEnd: data['subscriptionEnd'] != null
          ? DateTime.tryParse(data['subscriptionEnd'])
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      'rfidCardId': rfidCardId,
      'packageId': packageId,
      'subscriptionStatus': subscriptionStatus,
      'subscriptionStart': subscriptionStart?.toIso8601String(),
      'subscriptionEnd': subscriptionEnd?.toIso8601String(),
    };
  }
}
