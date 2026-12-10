/// Authenticated customer profile initialized on sign-in or registration.
///
/// Only exposes information belonging to the authenticated customer.
class CustomerProfile {
  const CustomerProfile({
    required this.id,
    required this.fullName,
    required this.mobileNumber,
    required this.isMobileVerified,
    this.email,
    this.createdAt,
  });

  final String id;
  final String fullName;
  final String mobileNumber;
  final bool isMobileVerified;
  final String? email;
  final DateTime? createdAt;

  CustomerProfile copyWith({
    String? id,
    String? fullName,
    String? mobileNumber,
    bool? isMobileVerified,
    String? email,
    DateTime? createdAt,
  }) {
    return CustomerProfile(
      id: id ?? this.id,
      fullName: fullName ?? this.fullName,
      mobileNumber: mobileNumber ?? this.mobileNumber,
      isMobileVerified: isMobileVerified ?? this.isMobileVerified,
      email: email ?? this.email,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      'mobileNumber': mobileNumber,
      'isMobileVerified': isMobileVerified,
      'email': email,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory CustomerProfile.fromJson(Map<String, dynamic> json) {
    return CustomerProfile(
      id: json['id'] as String,
      fullName: json['fullName'] as String,
      mobileNumber: json['mobileNumber'] as String,
      isMobileVerified: json['isMobileVerified'] as bool? ?? false,
      email: json['email'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CustomerProfile &&
        other.id == id &&
        other.fullName == fullName &&
        other.mobileNumber == mobileNumber &&
        other.isMobileVerified == isMobileVerified &&
        other.email == email &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
        id,
        fullName,
        mobileNumber,
        isMobileVerified,
        email,
        createdAt,
      );
}
