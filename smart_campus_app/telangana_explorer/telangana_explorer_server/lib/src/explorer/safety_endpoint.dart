import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Manages trusted emergency contacts and SOS alert logs in Postgres.
class SafetyEndpoint extends Endpoint {
  @override
  bool get requireLogin => true;

  String _requireUserId(Session session) {
    final userId = session.authenticated?.userIdentifier;
    if (userId == null || userId.isEmpty) {
      throw Exception('Authentication required.');
    }
    return userId;
  }

  Future<List<EmergencyContact>> listContacts(Session session) async {
    final userId = _requireUserId(session);
    return EmergencyContact.db.find(
      session,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.createdAt,
    );
  }

  Future<EmergencyContact> addContact(
    Session session,
    String name,
    String relation,
    String phone,
  ) async {
    final userId = _requireUserId(session);
    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty || cleanPhone.isEmpty) {
      throw ArgumentError('Name and phone number are required.');
    }

    return EmergencyContact.db.insertRow(
      session,
      EmergencyContact(
        userId: userId,
        name: cleanName,
        relation: relation.trim(),
        phone: cleanPhone,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<EmergencyContact> updateContact(
    Session session,
    int id,
    String name,
    String relation,
    String phone,
  ) async {
    final userId = _requireUserId(session);
    final existing = await EmergencyContact.db.findById(session, id);
    if (existing == null || existing.userId != userId) {
      throw Exception('Contact not found.');
    }

    final cleanName = name.trim();
    final cleanPhone = phone.trim();
    if (cleanName.isEmpty || cleanPhone.isEmpty) {
      throw ArgumentError('Name and phone number are required.');
    }

    return EmergencyContact.db.updateRow(
      session,
      existing.copyWith(
        name: cleanName,
        relation: relation.trim(),
        phone: cleanPhone,
      ),
    );
  }

  Future<bool> deleteContact(Session session, int id) async {
    final userId = _requireUserId(session);
    final deleted = await EmergencyContact.db.deleteWhere(
      session,
      where: (t) => t.id.equals(id) & t.userId.equals(userId),
    );
    return deleted.isNotEmpty;
  }

  Future<SosAlert> logSosAlert(
    Session session,
    String message,
    double? latitude,
    double? longitude,
    String? mapsUrl,
  ) async {
    final userId = _requireUserId(session);
    return SosAlert.db.insertRow(
      session,
      SosAlert(
        userId: userId,
        message: message.trim(),
        latitude: latitude,
        longitude: longitude,
        mapsUrl: mapsUrl,
        createdAt: DateTime.now(),
      ),
    );
  }

  Future<List<SosAlert>> listRecentAlerts(Session session) async {
    final userId = _requireUserId(session);
    return SosAlert.db.find(
      session,
      where: (t) => t.userId.equals(userId),
      orderBy: (t) => t.createdAt.desc(),
      limit: 10,
    );
  }
}
