import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../models/medical_data.dart';
import 'package:intl/intl.dart';

class MedicalScreen extends StatefulWidget {
  const MedicalScreen({super.key});

  @override
  State<MedicalScreen> createState() => _MedicalScreenState();
}

class _MedicalScreenState extends State<MedicalScreen> {
  final ApiService _apiService = ApiService();
  List<MedicalDocument> _docs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchDocs();
  }

  Future<void> _fetchDocs() async {
    final docs = await _apiService.getMedicalDocuments();
    setState(() {
      _docs = docs;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('My Requests', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(backgroundColor: Colors.black87),
                    onPressed: _showSubmitDialog,
                    icon: const Icon(Icons.upload_file),
                    label: const Text('UPLOAD NEW'),
                  ),
                ],
              ),
            ),
          ),
          if (_loading)
            const SliverFillRemaining(child: Center(child: CircularProgressIndicator()))
          else if (_docs.isEmpty)
            const SliverFillRemaining(child: Center(child: Text('No requests submitted yet.', style: TextStyle(color: Colors.grey))))
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final doc = _docs[index];
                    return _buildDocCard(doc);
                  },
                  childCount: _docs.length,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDocCard(MedicalDocument doc) {
    Color statusColor = doc.status == 'approved' ? Colors.green : (doc.status == 'rejected' ? Colors.red : Colors.orange);
    IconData statusIcon = doc.status == 'approved' ? Icons.check_circle : (doc.status == 'rejected' ? Icons.cancel : Icons.pending);

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: const Icon(Icons.description, color: Colors.black54, size: 32),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(doc.type.toUpperCase(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 4),
                  Text(doc.reason, style: TextStyle(color: Colors.grey.shade700)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(Icons.calendar_today, size: 14, color: Colors.grey.shade500),
                      const SizedBox(width: 4),
                      Text(DateFormat('MMM dd, yyyy').format(doc.startDate), style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(20)),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, size: 14, color: statusColor),
                      const SizedBox(width: 4),
                      Text(doc.status.toUpperCase(), style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 12)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showSubmitDialog() {
    final typeController = TextEditingController();
    final reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Submit Document'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: typeController, decoration: const InputDecoration(labelText: 'Document Type (e.g. Medical, Absence)')),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController, 
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Reason for absence'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('CANCEL', style: TextStyle(color: Colors.grey))),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              if (typeController.text.isEmpty || reasonController.text.isEmpty) return;
              await _apiService.submitMedicalDocument({
                'type': typeController.text,
                'reason': reasonController.text,
                'start_date': DateTime.now().toIso8601String(),
                'end_date': DateTime.now().add(const Duration(days: 1)).toIso8601String(),
              });
              if (mounted) Navigator.pop(context);
              _fetchDocs();
            },
            child: const Text('SUBMIT'),
          ),
        ],
      ),
    );
  }
}
