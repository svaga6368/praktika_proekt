import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../services/api_service.dart';
import '../../models/student_data.dart';

class MoodScreen extends StatefulWidget {
  const MoodScreen({super.key});

  @override
  State<MoodScreen> createState() => _MoodScreenState();
}

class _MoodScreenState extends State<MoodScreen> {
  final ApiService _apiService = ApiService();
  List<MoodLog> _moodLogs = [];
  bool _loading = true;
  double _currentLevel = 3;
  final _noteController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _fetchMood();
  }

  Future<void> _fetchMood() async {
    final logs = await _apiService.getMoodLogs();
    setState(() {
      _moodLogs = logs;
      _loading = false;
    });
  }

  Future<void> _logMood() async {
    setState(() => _loading = true);
    await _apiService.logMood(_currentLevel.toInt(), _noteController.text);
    _noteController.clear();
    _currentLevel = 3;
    _fetchMood();
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _moodLogs.isEmpty) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Mood Tracker', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            _buildLogCard(),
            const SizedBox(height: 32),
            const Text('Your Mood History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (_moodLogs.isNotEmpty) _buildChartCard() else const Text('No data yet. Log your mood!'),
            const SizedBox(height: 24),
            _buildHistoryList(),
          ],
        ),
      ),
    );
  }

  Widget _buildLogCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('How are you feeling today?', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Icon(Icons.sentiment_very_dissatisfied, color: Colors.red),
                Expanded(
                  child: Slider(
                    value: _currentLevel,
                    min: 1,
                    max: 5,
                    divisions: 4,
                    activeColor: Colors.red,
                    label: _getMoodLabel(_currentLevel.toInt()),
                    onChanged: (v) => setState(() => _currentLevel = v),
                  ),
                ),
                const Icon(Icons.sentiment_very_satisfied, color: Colors.green),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _noteController,
              decoration: InputDecoration(
                hintText: 'Add a note (optional)',
                filled: true,
                fillColor: Colors.grey.shade50,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _loading ? null : _logMood,
                style: FilledButton.styleFrom(backgroundColor: Colors.red, padding: const EdgeInsets.symmetric(vertical: 16)),
                child: const Text('Save Mood'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChartCard() {
    final spots = _moodLogs.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value.level.toDouble());
    }).toList();

    return Container(
      height: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: Colors.grey.shade200)),
      child: LineChart(
        LineChartData(
          gridData: const FlGridData(show: false),
          titlesData: const FlTitlesData(show: false),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: spots.length.toDouble() - 1,
          minY: 1,
          maxY: 5,
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: Colors.red,
              barWidth: 4,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: true),
              belowBarData: BarAreaData(show: true, color: Colors.red.withOpacity(0.1)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryList() {
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: _moodLogs.length,
      itemBuilder: (context, index) {
        final log = _moodLogs[index];
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: CircleAvatar(
            backgroundColor: _getMoodColor(log.level).withOpacity(0.2),
            child: Icon(_getMoodIcon(log.level), color: _getMoodColor(log.level)),
          ),
          title: Text(_getMoodLabel(log.level), style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: log.note != null && log.note!.isNotEmpty ? Text(log.note!) : null,
          trailing: Text(DateFormat('MMM dd').format(log.date), style: const TextStyle(color: Colors.grey)),
        );
      },
    );
  }

  String _getMoodLabel(int level) {
    switch (level) {
      case 1: return 'Awful';
      case 2: return 'Bad';
      case 3: return 'Okay';
      case 4: return 'Good';
      case 5: return 'Awesome';
      default: return 'Unknown';
    }
  }

  Color _getMoodColor(int level) {
    if (level <= 2) return Colors.red;
    if (level == 3) return Colors.orange;
    return Colors.green;
  }

  IconData _getMoodIcon(int level) {
    if (level == 1) return Icons.sentiment_very_dissatisfied;
    if (level == 2) return Icons.sentiment_dissatisfied;
    if (level == 3) return Icons.sentiment_neutral;
    if (level == 4) return Icons.sentiment_satisfied;
    return Icons.sentiment_very_satisfied;
  }
}
