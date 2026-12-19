import 'package:firebase_ai/firebase_ai.dart';
import 'package:material_ui/material_ui.dart';

import 'ai_helper.dart';

const Color _gold = Color(0xFFD6AD60);
const Color _lightGold = Color(0xFFFFD98A);
const Color _background = Color(0xFF090B10);
const Color _surface = Color(0xFF151922);
const Color _muted = Color(0xFF9297A3);

class TripPlannerPage extends StatefulWidget {
  final List<String> districts;
  final String? initialDistrict;

  const TripPlannerPage({
    super.key,
    required this.districts,
    this.initialDistrict,
  });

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
  String _statusText = 'Generating itinerary...';
  String? _itinerary;
  String? _modelUsed;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _selectedDistrict =
        (widget.initialDistrict != null &&
                widget.districts.contains(widget.initialDistrict))
            ? widget.initialDistrict!
            : 'Hyderabad';
  }

  Future<void> _generatePlan() async {
    setState(() {
      _loading = true;
      _statusText = 'Planning your Telangana trip...';
      _itinerary = null;
      _modelUsed = null;
      _errorMessage = null;
    });

    final selectedInterests =
        _interests.isEmpty ? 'Top sights & culture' : _interests.join(', ');

    final prompt = '''
You are a helpful Telangana travel planner.

Create a practical $_days-day trip itinerary for $_selectedDistrict district, Telangana, India.
Traveler interests: $selectedInterests.

Format the output clearly in simple English with these headings:
- OVERVIEW
- DAY-BY-DAY PLAN (Morning, Afternoon, Evening with realistic timings)
- LOCAL FOOD TO TRY
- GETTING AROUND & BUDGET TIPS
- SAFETY TIPS (including evening lighting, safe transport, and noting 112 / 181 / SHE Teams)

Keep advice realistic and do not invent fictional places.
''';

    try {
      final result = await GeminiAiHelper.generateWithFallback(
        [Content.text(prompt)],
        onStatus: (status) {
          if (mounted) setState(() => _statusText = status);
        },
      );

      if (!mounted) return;
      setState(() {
        _itinerary = result.text;
        _modelUsed = result.modelUsed;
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
        backgroundColor: _background,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF292116), Color(0xFF151922)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: _gold.withValues(alpha: 0.35)),
            ),
            child: const Row(
              children: [
                Icon(Icons.auto_awesome, color: _gold, size: 30),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Plan Any District in Seconds',
                        style: TextStyle(
                          color: _lightGold,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Day-by-day plans with timings, food, budget & safety tips.',
                        style: TextStyle(color: _muted, fontSize: 12),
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
            style: TextStyle(color: _lightGold, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: _surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: _gold.withValues(alpha: 0.25)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedDistrict,
                isExpanded: true,
                dropdownColor: _surface,
                iconEnabledColor: _gold,
                items: widget.districts
                    .map(
                      (d) => DropdownMenuItem(value: d, child: Text(d)),
                    )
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
            style: TextStyle(color: _lightGold, fontWeight: FontWeight.bold),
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
                selectedColor: _gold,
                backgroundColor: _surface,
                labelStyle: TextStyle(
                  color: selected ? Colors.black : _lightGold,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 18),
          const Text(
            'Interests',
            style: TextStyle(color: _lightGold, fontWeight: FontWeight.bold),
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
                selectedColor: _gold,
                backgroundColor: _surface,
                checkmarkColor: Colors.black,
                labelStyle: TextStyle(
                  color: selected ? Colors.black : _lightGold,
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
                backgroundColor: _gold,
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
                _loading ? _statusText : 'GENERATE ITINERARY',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(height: 20),
          if (_errorMessage != null)
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _surface,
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
                color: _surface,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _gold.withValues(alpha: 0.35)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.map, color: _gold),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '$_days-Day $_selectedDistrict Plan',
                          style: const TextStyle(
                            color: _lightGold,
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (_modelUsed != null) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Generated by $_modelUsed',
                      style: const TextStyle(color: _muted, fontSize: 11),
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
