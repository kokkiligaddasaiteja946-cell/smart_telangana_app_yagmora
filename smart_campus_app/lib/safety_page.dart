import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

const Color _gold = Color(0xFFD6AD60);
const Color _lightGold = Color(0xFFFFD98A);
const Color _background = Color(0xFF090B10);
const Color _surface = Color(0xFF151922);
const Color _muted = Color(0xFF9297A3);
const Color _alertRed = Color(0xFFE53935);

class _Helpline {
  final String name;
  final String subtitle;
  final String number;
  final IconData icon;
  final bool isWhatsApp;

  const _Helpline({
    required this.name,
    required this.subtitle,
    required this.number,
    required this.icon,
    this.isWhatsApp = false,
  });
}

const List<_Helpline> _telanganaHelplines = [
  _Helpline(
    name: 'Emergency Response (ERSS)',
    subtitle: '24/7 Police, Fire & Ambulance',
    number: '112',
    icon: Icons.emergency,
  ),
  _Helpline(
    name: 'Telangana Police',
    subtitle: '24/7 Immediate Police Help',
    number: '100',
    icon: Icons.local_police,
  ),
  _Helpline(
    name: 'Women Helpline',
    subtitle: '24/7 Support for Women in Distress',
    number: '181',
    icon: Icons.support_agent,
  ),
  _Helpline(
    name: 'Child Helpline',
    subtitle: '24/7 Emergency Support for Children',
    number: '1098',
    icon: Icons.child_care,
  ),
  _Helpline(
    name: 'SHE Teams WhatsApp',
    subtitle: 'Report harassment or safety issues',
    number: '+918712656856',
    icon: Icons.chat,
    isWhatsApp: true,
  ),
  _Helpline(
    name: 'Hyderabad SHE Team',
    subtitle: 'City Police Control Room',
    number: '+919490616555',
    icon: Icons.shield,
  ),
  _Helpline(
    name: 'Cyberabad SHE Team',
    subtitle: 'Cyberabad Police Control Room',
    number: '+919490617444',
    icon: Icons.shield_outlined,
  ),
];

/// Launches an external URL/phone/SMS link with a friendly error SnackBar.
Future<void> launchExternalUri(
  BuildContext context,
  Uri uri, {
  String fallbackLabel = 'action',
}) async {
  try {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not open $fallbackLabel on this device.'),
          backgroundColor: _surface,
        ),
      );
    }
  } catch (e) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to open $fallbackLabel: $e'),
          backgroundColor: _surface,
        ),
      );
    }
  }
}

class SafetyPage extends StatefulWidget {
  const SafetyPage({super.key});

  @override
  State<SafetyPage> createState() => _SafetyPageState();
}

class _SafetyPageState extends State<SafetyPage>
    with SingleTickerProviderStateMixin {
  late final AnimationController _holdController;
  bool _sendingSos = false;
  bool _holdingSos = false;

  CollectionReference<Map<String, dynamic>>? _contactsRef() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('emergency_contacts');
  }

  CollectionReference<Map<String, dynamic>>? _alertsRef() {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return null;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('sos_alerts');
  }

  @override
  void initState() {
    super.initState();
    _holdController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          _holdController.reset();
          setState(() => _holdingSos = false);
          _triggerSos();
        }
      });
  }

  @override
  void dispose() {
    _holdController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: _surface),
    );
  }

  Future<({double? lat, double? lng, String? note})> _getLocation() async {
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        return (
          lat: null,
          lng: null,
          note: 'Location services are turned off.',
        );
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return (
          lat: null,
          lng: null,
          note: 'Location permission denied.',
        );
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      return (lat: pos.latitude, lng: pos.longitude, note: null);
    } catch (_) {
      return (
        lat: null,
        lng: null,
        note: 'Unable to fetch GPS location right now.',
      );
    }
  }

  Future<void> _triggerSos() async {
    if (_sendingSos) return;
    setState(() => _sendingSos = true);

    final loc = await _getLocation();
    final user = FirebaseAuth.instance.currentUser;
    final senderName =
        user?.displayName?.isNotEmpty == true ? user!.displayName! : 'I';

    final mapsUrl = (loc.lat != null && loc.lng != null)
        ? 'https://www.google.com/maps/search/?api=1&query=${loc.lat},${loc.lng}'
        : null;

    final message = mapsUrl != null
        ? 'SOS EMERGENCY! $senderName need help right now. My current location: $mapsUrl'
        : 'SOS EMERGENCY! $senderName need help right now. Please call or reach me immediately.';

    // Log the alert in Firestore (best effort).
    try {
      await _alertsRef()?.add({
        'message': message,
        'latitude': loc.lat,
        'longitude': loc.lng,
        'mapsUrl': mapsUrl,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (_) {
      // Do not block the SOS sheet if Firestore is unreachable.
    }

    // Load saved trusted contacts (best effort).
    var contacts = <Map<String, dynamic>>[];
    try {
      final snap = await _contactsRef()?.get();
      if (snap != null) {
        contacts = snap.docs.map((doc) => doc.data()).toList();
      }
    } catch (_) {
      // Continue with helplines and copy option even if contacts fail to load.
    }

    if (!mounted) return;
    setState(() => _sendingSos = false);

    _showSosSheet(
      message: message,
      mapsUrl: mapsUrl,
      locationNote: loc.note,
      contacts: contacts,
    );
  }

  void _showSosSheet({
    required String message,
    required String? mapsUrl,
    required String? locationNote,
    required List<Map<String, dynamic>> contacts,
  }) {
    final phones = contacts
        .map((c) => (c['phone'] as String? ?? '').trim())
        .where((p) => p.isNotEmpty)
        .toList();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: _surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.emergency, color: _alertRed, size: 28),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Emergency SOS Ready',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: _alertRed.withValues(alpha: 0.45),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SelectableText(
                          message,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.45,
                          ),
                        ),
                        if (locationNote != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            'Note: $locationNote',
                            style: const TextStyle(
                              color: Colors.amberAccent,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: () {
                      launchExternalUri(
                        context,
                        Uri(scheme: 'tel', path: '112'),
                        fallbackLabel: '112',
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _alertRed,
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(48),
                    ),
                    icon: const Icon(Icons.call),
                    label: const Text('CALL 112 (EMERGENCY)'),
                  ),
                  const SizedBox(height: 10),
                  if (phones.isNotEmpty) ...[
                    ElevatedButton.icon(
                      onPressed: () {
                        final uri = Uri(
                          scheme: 'sms',
                          path: phones.join(','),
                          queryParameters: {'body': message},
                        );
                        launchExternalUri(
                          context,
                          uri,
                          fallbackLabel: 'SMS app',
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: _gold,
                        foregroundColor: Colors.black,
                        minimumSize: const Size.fromHeight(46),
                      ),
                      icon: const Icon(Icons.sms),
                      label: Text(
                        'SMS ${phones.length} Trusted Contact${phones.length == 1 ? '' : 's'}',
                      ),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton.icon(
                      onPressed: () {
                        final cleaned = phones.first.replaceAll(
                          RegExp(r'[^0-9]'),
                          '',
                        );
                        final uri = Uri.https('wa.me', '/$cleaned', {
                          'text': message,
                        });
                        launchExternalUri(
                          context,
                          uri,
                          fallbackLabel: 'WhatsApp',
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: _lightGold,
                        side: const BorderSide(color: _gold),
                        minimumSize: const Size.fromHeight(46),
                      ),
                      icon: const Icon(Icons.chat),
                      label: Text(
                        'WhatsApp ${contacts.first['name'] ?? 'Contact'}',
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],
                  OutlinedButton.icon(
                    onPressed: () async {
                      await Clipboard.setData(ClipboardData(text: message));
                      if (sheetContext.mounted) Navigator.pop(sheetContext);
                      _showMessage('Emergency message copied to clipboard.');
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: BorderSide(color: _gold.withValues(alpha: 0.4)),
                      minimumSize: const Size.fromHeight(44),
                    ),
                    icon: const Icon(Icons.copy),
                    label: const Text('Copy Emergency Message & Link'),
                  ),
                  if (mapsUrl != null) ...[
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () {
                        launchExternalUri(
                          context,
                          Uri.parse(mapsUrl),
                          fallbackLabel: 'Google Maps',
                        );
                      },
                      icon: const Icon(Icons.map, color: _gold),
                      label: const Text(
                        'Open My Location in Maps',
                        style: TextStyle(color: _lightGold),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _addOrEditContact({
    String? docId,
    Map<String, dynamic>? existing,
  }) async {
    final result = await showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _ContactDialog(
        initialName: existing?['name'] as String? ?? '',
        initialRelation: existing?['relation'] as String? ?? '',
        initialPhone: existing?['phone'] as String? ?? '',
        isEditing: docId != null,
      ),
    );

    if (result == null) return;

    final ref = _contactsRef();
    if (ref == null) return;

    try {
      if (docId == null) {
        await ref.add({
          ...result,
          'createdAt': FieldValue.serverTimestamp(),
        });
        _showMessage('Trusted contact saved.');
      } else {
        await ref.doc(docId).update(result);
        _showMessage('Trusted contact updated.');
      }
    } catch (e) {
      _showMessage('Unable to save contact: $e');
    }
  }

  Future<void> _deleteContact(String docId) async {
    try {
      await _contactsRef()?.doc(docId).delete();
      _showMessage('Trusted contact removed.');
    } catch (e) {
      _showMessage('Unable to remove contact: $e');
    }
  }

  Widget _buildSosButton() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF3A1416), Color(0xFF1A1115)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: _alertRed.withValues(alpha: 0.55)),
      ),
      child: Column(
        children: [
          const Text(
            'WOMEN SAFETY & EMERGENCY SOS',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.redAccent,
              fontSize: 11,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTapDown: (_) {
              if (_sendingSos) return;
              setState(() => _holdingSos = true);
              _holdController.forward(from: 0);
            },
            onTapUp: (_) {
              if (_holdController.status == AnimationStatus.forward) {
                _holdController.reset();
                setState(() => _holdingSos = false);
                _showMessage('Press and hold SOS for 1.5s to trigger alert.');
              }
            },
            onTapCancel: () {
              if (_holdController.status == AnimationStatus.forward) {
                _holdController.reset();
                setState(() => _holdingSos = false);
              }
            },
            child: SizedBox(
              width: 148,
              height: 148,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  AnimatedBuilder(
                    animation: _holdController,
                    builder: (context, _) {
                      return SizedBox(
                        width: 148,
                        height: 148,
                        child: CircularProgressIndicator(
                          value: _sendingSos ? null : _holdController.value,
                          strokeWidth: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.12),
                          color: _holdingSos || _sendingSos
                              ? Colors.amberAccent
                              : _alertRed,
                        ),
                      );
                    },
                  ),
                  Container(
                    width: 122,
                    height: 122,
                    decoration: BoxDecoration(
                      color: _alertRed,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _alertRed.withValues(alpha: 0.45),
                          blurRadius: 22,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.sos,
                          color: Colors.white,
                          size: 42,
                        ),
                        Text(
                          _sendingSos
                              ? 'LOCATING...'
                              : (_holdingSos ? 'KEEP HOLDING' : 'HOLD FOR SOS'),
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.8,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Press and hold to share your GPS location with trusted contacts and quick-dial 112 / 100 / 181.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _muted, fontSize: 12, height: 1.45),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () {
              launchExternalUri(
                context,
                Uri.https('www.google.com', '/maps/search/', {
                  'api': '1',
                  'query': 'police station near me',
                }),
                fallbackLabel: 'Google Maps',
              );
            },
            icon: const Icon(Icons.local_police, color: _lightGold, size: 18),
            label: const Text(
              'Find Nearest Police Station',
              style: TextStyle(color: _lightGold),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHelplineTile(_Helpline line) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: _gold.withValues(alpha: 0.2)),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(15),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          leading: CircleAvatar(
            backgroundColor: line.isWhatsApp
                ? const Color(0xFF1E3A2A)
                : const Color(0xFF3A1E1E),
            child: Icon(
              line.icon,
              color: line.isWhatsApp ? Colors.greenAccent : Colors.redAccent,
              size: 20,
            ),
          ),
          title: Text(
            line.name,
            style: const TextStyle(
              color: _lightGold,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          subtitle: Text(
            '${line.subtitle} • ${line.number}',
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
          trailing: Icon(
            line.isWhatsApp ? Icons.open_in_new : Icons.call,
            color: _gold,
            size: 20,
          ),
          onTap: () {
            final uri = line.isWhatsApp
                ? Uri.https(
                    'wa.me',
                    '/${line.number.replaceAll(RegExp(r'[^0-9]'), '')}',
                  )
                : Uri(scheme: 'tel', path: line.number);
            launchExternalUri(context, uri, fallbackLabel: line.name);
          },
        ),
      ),
    );
  }

  Widget _buildTrustedContactsSection() {
    final ref = _contactsRef();
    if (ref == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Trusted Contacts',
              style: TextStyle(
                color: _lightGold,
                fontSize: 19,
                fontWeight: FontWeight.bold,
              ),
            ),
            TextButton.icon(
              onPressed: () => _addOrEditContact(),
              icon: const Icon(Icons.person_add, color: _gold, size: 18),
              label: const Text('Add', style: TextStyle(color: _lightGold)),
            ),
          ],
        ),
        const SizedBox(height: 6),
        StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: ref.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Text(
                'Unable to load contacts: ${snapshot.error}',
                style: const TextStyle(color: Colors.redAccent, fontSize: 12),
              );
            }
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.all(12),
                child: Center(
                  child: CircularProgressIndicator(color: _gold),
                ),
              );
            }

            final docs = snapshot.data?.docs ?? [];
            if (docs.isEmpty) {
              return Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: _gold.withValues(alpha: 0.18)),
                ),
                child: const Text(
                  'Add family or friends to quickly send them your SOS location alert.',
                  style: TextStyle(color: _muted, fontSize: 13),
                ),
              );
            }

            return Column(
              children: docs.map((doc) {
                final data = doc.data();
                final name = data['name'] as String? ?? 'Contact';
                final relation = data['relation'] as String? ?? '';
                final phone = data['phone'] as String? ?? '';

                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: _surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _gold.withValues(alpha: 0.2)),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    clipBehavior: Clip.antiAlias,
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF302719),
                        child: Text(
                          name.isNotEmpty ? name[0].toUpperCase() : 'C',
                          style: const TextStyle(
                            color: _gold,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      title: Text(
                        name,
                        style: const TextStyle(
                          color: _lightGold,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        relation.isNotEmpty ? '$relation • $phone' : phone,
                        style: const TextStyle(color: _muted, fontSize: 12),
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Call',
                            icon: const Icon(Icons.call, color: _gold, size: 20),
                            onPressed: phone.isEmpty
                                ? null
                                : () => launchExternalUri(
                                      context,
                                      Uri(scheme: 'tel', path: phone),
                                      fallbackLabel: name,
                                    ),
                          ),
                          PopupMenuButton<String>(
                            icon: const Icon(
                              Icons.more_vert,
                              color: _muted,
                              size: 20,
                            ),
                            color: _surface,
                            onSelected: (value) {
                              if (value == 'edit') {
                                _addOrEditContact(
                                  docId: doc.id,
                                  existing: data,
                                );
                              } else if (value == 'delete') {
                                _deleteContact(doc.id);
                              }
                            },
                            itemBuilder: (_) => const [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text('Edit'),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRecentAlertsSection() {
    final ref = _alertsRef();
    if (ref == null) return const SizedBox.shrink();

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: ref.orderBy('createdAt', descending: true).limit(3).snapshots(),
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 18),
            const Text(
              'Recent SOS Logs',
              style: TextStyle(
                color: _lightGold,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ...docs.map((doc) {
              final data = doc.data();
              final mapsUrl = data['mapsUrl'] as String?;
              final ts = data['createdAt'] as Timestamp?;
              final timeText = ts != null
                  ? ts.toDate().toLocal().toString().substring(0, 16)
                  : 'Just now';

              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: _surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _gold.withValues(alpha: 0.15)),
                ),
                child: Material(
                  color: Colors.transparent,
                  borderRadius: BorderRadius.circular(12),
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.history,
                      color: _alertRed,
                      size: 18,
                    ),
                    title: Text(
                      timeText,
                      style: const TextStyle(color: Colors.white, fontSize: 13),
                    ),
                    subtitle: Text(
                      mapsUrl != null
                          ? 'GPS location attached'
                          : 'No GPS coordinates captured',
                      style: const TextStyle(color: _muted, fontSize: 11),
                    ),
                    trailing: mapsUrl != null
                        ? IconButton(
                            icon: const Icon(
                              Icons.map,
                              color: _gold,
                              size: 18,
                            ),
                            onPressed: () => launchExternalUri(
                              context,
                              Uri.parse(mapsUrl),
                              fallbackLabel: 'Google Maps',
                            ),
                          )
                        : null,
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Safety & Emergency',
            style: TextStyle(
              color: _lightGold,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          _buildSosButton(),
          const SizedBox(height: 22),
          _buildTrustedContactsSection(),
          const SizedBox(height: 20),
          const Text(
            'Telangana Helplines (24/7)',
            style: TextStyle(
              color: _lightGold,
              fontSize: 19,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          ..._telanganaHelplines.map(_buildHelplineTile),
          _buildRecentAlertsSection(),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF292116),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: _gold.withValues(alpha: 0.25)),
            ),
            child: const Text(
              'This feature provides quick access to helplines and location sharing. In an immediate life-threatening emergency, always call 112 or 100 directly.',
              style: TextStyle(color: _lightGold, fontSize: 11, height: 1.45),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}

class _ContactDialog extends StatefulWidget {
  final String initialName;
  final String initialRelation;
  final String initialPhone;
  final bool isEditing;

  const _ContactDialog({
    required this.initialName,
    required this.initialRelation,
    required this.initialPhone,
    required this.isEditing,
  });

  @override
  State<_ContactDialog> createState() => _ContactDialogState();
}

class _ContactDialogState extends State<_ContactDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _relationController;
  late final TextEditingController _phoneController;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.initialName);
    _relationController = TextEditingController(text: widget.initialRelation);
    _phoneController = TextEditingController(text: widget.initialPhone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _save() {
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final relation = _relationController.text.trim();

    if (name.isEmpty || phone.isEmpty) {
      setState(() => _errorText = 'Name and phone number are required.');
      return;
    }

    Navigator.pop(context, {
      'name': name,
      'relation': relation,
      'phone': phone,
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: _surface,
      title: Text(
        widget.isEditing ? 'Edit Trusted Contact' : 'Add Trusted Contact',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              prefixIcon: Icon(Icons.person, color: _gold),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _relationController,
            decoration: const InputDecoration(
              labelText: 'Relation (e.g. Mother, Friend)',
              prefixIcon: Icon(Icons.people, color: _gold),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Phone Number (with +91)',
              prefixIcon: Icon(Icons.phone, color: _gold),
            ),
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorText!,
              style: const TextStyle(color: Colors.redAccent, fontSize: 12),
            ),
          ],
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('CANCEL'),
        ),
        ElevatedButton(
          onPressed: _save,
          style: ElevatedButton.styleFrom(
            backgroundColor: _gold,
            foregroundColor: Colors.black,
          ),
          child: const Text('SAVE'),
        ),
      ],
    );
  }
}
