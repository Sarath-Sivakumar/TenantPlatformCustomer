import 'dart:convert';

import 'customer_profile.dart';

/// Represents an authenticated customer session persisted in secure storage.
///
/// The shared backend validates the identity provider token, resolves user
/// roles, and enforces customer, merchant, branch, and platform-owner
/// permissions. [resolvedRoles] is informational only; authorization is never
/// enforced solely on the client.
class AuthSession {
  const AuthSession({
    required this.accessToken,
    required this.customer,
    this.refreshToken,
    this.expiresAt,
    this.resolvedRoles = const ['customer'],
    this.isMockSession = false,
  });

  final String accessToken;
  final String? refreshToken;
  final DateTime? expiresAt;
  final CustomerProfile customer;
  final List<String> resolvedRoles;

  /// Explicitly flags sessions created by the Phase 1 mock repository so they
  /// are never mistaken for production backend sessions.
  final bool isMockSession;

  bool get isExpired {
    if (expiresAt == null) return false;
    return DateTime.now().toUtc().isAfter(expiresAt!.toUtc());
  }

  Map<String, dynamic> toJson() {
    return {
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'expiresAt': expiresAt?.toIso8601String(),
      'customer': customer.toJson(),
      'resolvedRoles': resolvedRoles,
      'isMockSession': isMockSession,
    };
  }

  factory AuthSession.fromJson(Map<String, dynamic> json) {
    return AuthSession(
      accessToken: json['accessToken'] as String,
      refreshToken: json['refreshToken'] as String?,
      expiresAt: json['expiresAt'] != null
          ? DateTime.tryParse(json['expiresAt'] as String)
          : null,
      customer: CustomerProfile.fromJson(
        json['customer'] as Map<String, dynamic>,
      ),
      resolvedRoles: (json['resolvedRoles'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const ['customer'],
      isMockSession: json['isMockSession'] as bool? ?? false,
    );
  }

  String toRawJson() => jsonEncode(toJson());

  factory AuthSession.fromRawJson(String raw) =>
      AuthSession.fromJson(jsonDecode(raw) as Map<String, dynamic>);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AuthSession &&
        other.accessToken == accessToken &&
        other.refreshToken == refreshToken &&
        other.expiresAt == expiresAt &&
        other.customer == customer &&
        other.isMockSession == isMockSession;
  }

  @override
  int get hashCode => Object.hash(
        accessToken,
        refreshToken,
        expiresAt,
        customer,
        isMockSession,
      );
}
