// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import '../data/telangana_data.dart';

class TripPlannerPage extends StatefulWidget {
  final String? initialDistrict;

  const TripPlannerPage({super.key, this.initialDistrict});

  @override
  State<TripPlannerPage> createState() => _TripPlannerPageState();
}

class _TripPlannerPageState extends State<TripPlannerPage> {
  late String _selectedDistrict;
  int _days = 1;
  final Set<String> _interests = {'Historical', 'Temples'};

  static const _allInterests = [
    'Historical',
    'Temples',
    'Nature',
    'Food',
    'Colleges',
    'Shopping',
  ];

  bool _loading = false;
  String? _itinerary;
  String? _modelLabel;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedDistrict = (widget.initialDistrict != null &&
            districts.contains(widget.initialDistrict))
        ? widget.initialDistrict!
        : 'Hyderabad';
  }

  Future<void> _generatePlan() async {
    setState(() {
      _loading = true;
      _itinerary = null;
      _modelLabel = null;
      _errorMessage = null;
    });

    try {
      final response = await client.ai.planTrip(
        _selectedDistrict,
        _days,
        _interests.toList(),
      );
      if (!mounted) return;
      setState(() {
        _itinerary = response.text;
        _modelLabel = '${response.provider} • ${response.modelUsed}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'Trip planning failed: $e');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Trip Planner'),
        backgroundColor: background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF292116), surface],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: gold.withValues(alpha: 0.35)),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: gold, size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plan Any District in Seconds',
                        style: TextStyle(
                          color: lightGold,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Powered by Serverpod AI (Gemini / Claude) with timings, food & safety tips.',
                        style: TextStyle(color: muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Select District',
            style: TextStyle(color: lightGold, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: gold.withValues(alpha: 0.25)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedDistrict,
                isExpanded: true,
                dropdownColor: surface,
                iconEnabledColor: gold,
                items: districts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedDistrict = value);
                  }
                },
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Duration',
            style: TextStyle(color: lightGold, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            children: [1, 2, 3].map((d) {
              final selected = _days == d;
              return ChoiceChip(
                label: Text('$d Day${d == 1 ? '' : 's'}'),
                selected: selected,
                onSelected: (_) => setState(() => _days = d),
                selectedColor: gold,
                backgroundColor: surface,
                labelStyle: TextStyle(
                  color: selected ? Colors.black : lightGold,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text(
            'Interests',
            style: TextStyle(color: lightGold, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allInterests.map((interest) {
              final selected = _interests.contains(interest);
              return FilterChip(
                label: Text(interest),
                selected: selected,
                onSelected: (value) {
                  setState(() {
                    if (value) {
                      _interests.add(interest);
                    } else {
                      _interests.remove(interest);
                    }
                  });
                },
                selectedColor: gold,
                backgroundColor: surface,
                checkmarkColor: Colors.black,
                labelStyle: TextStyle(
                  color: selected ? Colors.black : lightGold,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _loading ? null : _generatePlan,
              style: ElevatedButton.styleFrom(
                backgroundColor: gold,
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: _loading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.black,
                      ),
                    )
                  : const Icon(Icons.route),
              label: Text(
                _loading ? 'Planning your trip...' : 'GENERATE ITINERARY',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.redAccent),
              ),
              child: Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 13),
              ),
            ),
          if (_itinerary != null)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: gold.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.map, color: gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$_days-Day $_selectedDistrict Plan',
                          style: const TextStyle(
                            color: lightGold,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_modelLabel != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      _modelLabel!,
                      style: const TextStyle(color: muted, fontSize: 11),
                    ),
                  ],
                  const SizedBox(height: 12),
                  SelectableText(
                    _itinerary!,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      height: 1.6,
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }
}
