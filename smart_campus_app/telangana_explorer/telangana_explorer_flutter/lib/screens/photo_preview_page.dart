import 'dart:convert';
import 'dart:typed_data';

// Serverpod's Flutter packages still build on package:flutter/material.dart.
// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../client.dart';
import '../data/telangana_data.dart';

class PhotoPreviewPage extends StatefulWidget {
  final Uint8List imageBytes;
  final String mimeType;

  const PhotoPreviewPage({
    super.key,
    required this.imageBytes,
    this.mimeType = 'image/jpeg',
  });

  @override
  State<PhotoPreviewPage> createState() => _PhotoPreviewPageState();
}

class _PhotoPreviewPageState extends State<PhotoPreviewPage> {
  bool _isLoading = false;
  String? _modelLabel;
  String? _aiResult;
  Map<String, String> _parsedSections = {};
  String? _errorMessage;

  Map<String, String> _parseAiResponse(String text) {
    const keys = [
      'PLACE NAME',
      'DISTRICT',
      'CATEGORY',
      'CONFIDENCE',
      'VISUAL CLUES',
      'DESCRIPTION',
      'HISTORICAL IMPORTANCE',
      'TOURISM INFORMATION',
    ];

    final sections = <String, String>{};
    String? currentKey;
    final buffer = StringBuffer();

    void flush() {
      if (currentKey != null) {
        final value = buffer.toString().trim();
        if (value.isNotEmpty) {
          sections[currentKey] = value;
        }
      }
      buffer.clear();
    }

    for (final rawLine in text.split('\n')) {
      final line = rawLine.trim();
      final normalized = line.replaceAll('**', '');
      String? matchedKey;

      for (final key in keys) {
        if (normalized.toUpperCase().startsWith('$key:')) {
          matchedKey = key;
          break;
        }
      }

      if (matchedKey != null) {
        flush();
        currentKey = matchedKey;
        final colonIndex = normalized.indexOf(':');
        final remainder = normalized.substring(colonIndex + 1).trim();
        if (remainder.isNotEmpty) {
          buffer.writeln(remainder);
        }
      } else if (currentKey != null && line.isNotEmpty) {
        buffer.writeln(line);
      }
    }

    flush();
    return sections;
  }

  Future<void> _identifyPlace() async {
    setState(() {
      _isLoading = true;
      _modelLabel = null;
      _aiResult = null;
      _parsedSections = {};
      _errorMessage = null;
    });

    try {
      final safeMime =
          widget.mimeType.isNotEmpty ? widget.mimeType : 'image/jpeg';
      final response = await client.ai.identifyPlace(
        base64Encode(widget.imageBytes),
        safeMime,
      );

      if (!mounted) return;
      setState(() {
        _modelLabel = '${response.provider} • ${response.modelUsed}';
        _aiResult = response.text;
        _parsedSections = _parseAiResponse(response.text);
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = 'AI analysis failed: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildResultSection(String label, String value, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: background.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: gold.withValues(alpha: 0.18)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: gold, size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: lightGold,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Place Recognition'),
        backgroundColor: background,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Image.memory(
                widget.imageBytes,
                height: 260,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Discover this Place',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: gold,
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            const Text(
              'Secure server-side AI identification (Gemini / Claude).',
              textAlign: TextAlign.center,
              style: TextStyle(color: muted, fontSize: 14),
            ),
            const SizedBox(height: 22),
            SizedBox(
              height: 52,
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _identifyPlace,
                style: ElevatedButton.styleFrom(
                  backgroundColor: gold,
                  foregroundColor: Colors.black,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.black,
                        ),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(
                  _isLoading ? 'Analyzing Image...' : 'IDENTIFY PLACE WITH AI',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 22),
            if (_errorMessage != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(color: Colors.redAccent),
                ),
                child: Text(
                  _errorMessage!,
                  style: const TextStyle(color: Colors.redAccent),
                ),
              ),
            if (_aiResult != null)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: gold.withValues(alpha: 0.4)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.auto_awesome, color: gold),
                        SizedBox(width: 10),
                        Text(
                          'AI Analysis Result',
                          style: TextStyle(
                            color: gold,
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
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
                    const SizedBox(height: 15),
                    if (_parsedSections.isNotEmpty) ...[
                      if (_parsedSections['PLACE NAME'] != null)
                        _buildResultSection(
                          'PLACE NAME',
                          _parsedSections['PLACE NAME']!,
                          Icons.place,
                        ),
                      if (_parsedSections['DISTRICT'] != null)
                        _buildResultSection(
                          'DISTRICT',
                          _parsedSections['DISTRICT']!,
                          Icons.location_city,
                        ),
                      if (_parsedSections['CATEGORY'] != null)
                        _buildResultSection(
                          'CATEGORY',
                          _parsedSections['CATEGORY']!,
                          Icons.category,
                        ),
                      if (_parsedSections['CONFIDENCE'] != null)
                        _buildResultSection(
                          'CONFIDENCE',
                          _parsedSections['CONFIDENCE']!,
                          Icons.verified_outlined,
                        ),
                      if (_parsedSections['VISUAL CLUES'] != null)
                        _buildResultSection(
                          'VISUAL CLUES',
                          _parsedSections['VISUAL CLUES']!,
                          Icons.visibility_outlined,
                        ),
                      if (_parsedSections['DESCRIPTION'] != null)
                        _buildResultSection(
                          'DESCRIPTION',
                          _parsedSections['DESCRIPTION']!,
                          Icons.description_outlined,
                        ),
                      if (_parsedSections['HISTORICAL IMPORTANCE'] != null)
                        _buildResultSection(
                          'HISTORICAL IMPORTANCE',
                          _parsedSections['HISTORICAL IMPORTANCE']!,
                          Icons.history_edu,
                        ),
                      if (_parsedSections['TOURISM INFORMATION'] != null)
                        _buildResultSection(
                          'TOURISM INFORMATION',
                          _parsedSections['TOURISM INFORMATION']!,
                          Icons.travel_explore,
                        ),
                    ] else
                      SelectableText(
                        _aiResult!,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          height: 1.7,
                        ),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
