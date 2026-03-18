import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/test_data.dart';

class TestManagementScreen extends StatefulWidget {
  const TestManagementScreen({super.key});

  @override
  State<TestManagementScreen> createState() => _TestManagementScreenState();
}

class _TestManagementScreenState extends State<TestManagementScreen> {
  final ApiService _apiService = ApiService();
  List<Test> _tests = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchTests();
  }

  Future<void> _fetchTests() async {
    final tests = await _apiService.getTests();
    setState(() {
      _tests = tests;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.all(24.0),
                    child: Text('Channel Content', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  ),
                ),
                SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) => _buildTestRow(_tests[index]),
                    childCount: _tests.length,
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateTestDialog,
        icon: const Icon(Icons.video_call),
        label: const Text('CREATE'),
        backgroundColor: Colors.red,
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildTestRow(Test test) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: Colors.grey.shade200))),
      child: Row(
        children: [
          Container(
            width: 120,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(image: NetworkImage('https://picsum.photos/seed/${test.id}/120/68'), fit: BoxFit.cover),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(test.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                const SizedBox(height: 4),
                Text(test.subject, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              children: [
                const Icon(Icons.question_answer, size: 20, color: Colors.grey),
                Text('${test.questions.length} Qs', style: const TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          Expanded(
            flex: 1,
            child: Column(
              children: const [
                Icon(Icons.remove_red_eye, size: 20, color: Colors.grey),
                Text('124 Views', style: TextStyle(color: Colors.grey)),
              ],
            ),
          ),
          IconButton(icon: const Icon(Icons.edit, color: Colors.blue), onPressed: () {}),
        ],
      ),
    );
  }

  void _showCreateTestDialog() {
    final titleController = TextEditingController();
    final subjectController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload New Test'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: titleController, decoration: const InputDecoration(labelText: 'Title (Required)')),
            const SizedBox(height: 12),
            TextField(controller: subjectController, decoration: const InputDecoration(labelText: 'Subject / Category')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              final user = context.read<AuthProvider>().user;
              await _apiService.createTest({
                'title': titleController.text,
                'subject': subjectController.text,
                'teacher_id': user!.id,
                'questions': [
                  {'text': 'Sample Question?', 'options': ['Opt 1', 'Opt 2'], 'correct_index': 0}
                ],
              });
              if (mounted) Navigator.pop(context);
              _fetchTests();
            },
            child: const Text('PUBLISH'),
          ),
        ],
      ),
    );
  }
}
