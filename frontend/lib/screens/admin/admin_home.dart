import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/api_service.dart';
import '../../models/medical_data.dart';
import '../../models/user.dart';
import 'package:intl/intl.dart';

class AdminHome extends StatefulWidget {
  const AdminHome({super.key});

  @override
  State<AdminHome> createState() => _AdminHomeState();
}

class _AdminHomeState extends State<AdminHome> {
  int _selectedIndex = 0;
  bool _isSidebarOpen = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    final pages = [
      const AdminDashboardScreen(),
      const AdminDocsScreen(),
      const AdminUsersScreen(),
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: AppBar(
        leading: IconButton(icon: const Icon(Icons.menu), onPressed: () => setState(() => _isSidebarOpen = !_isSidebarOpen)),
        title: Row(
          children: [
            Icon(Icons.admin_panel_settings, color: theme.primaryColor),
            const SizedBox(width: 8),
            const Text('Admin Studio', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: -0.5)),
          ],
        ),
        actions: [
          IconButton(icon: const Icon(Icons.logout), onPressed: () => context.read<AuthProvider>().logout()),
          const SizedBox(width: 16),
        ],
      ),
      body: Row(
        children: [
          if (isDesktop && _isSidebarOpen)
            Container(
              width: 240,
              color: Colors.white,
              child: ListView(
                children: [
                  _sidebarItem(0, 'Dashboard', Icons.dashboard_outlined, Icons.dashboard),
                  _sidebarItem(1, 'Approvals', Icons.fact_check_outlined, Icons.fact_check),
                  _sidebarItem(2, 'Users', Icons.people_outline, Icons.people),
                ],
              ),
            ),
          Expanded(child: pages[_selectedIndex]),
        ],
      ),
      bottomNavigationBar: !isDesktop
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (i) => setState(() => _selectedIndex = i),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Stats'),
                NavigationDestination(icon: Icon(Icons.fact_check_outlined), label: 'Approvals'),
                NavigationDestination(icon: Icon(Icons.people_outline), label: 'Users'),
              ],
            )
          : null,
    );
  }

  Widget _sidebarItem(int index, String label, IconData icon, IconData activeIcon) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      selected: isSelected,
      leading: Icon(isSelected ? activeIcon : icon, color: isSelected ? Colors.red : Colors.black87),
      title: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
      onTap: () => setState(() => _selectedIndex = index),
    );
  }
}

// --- Sub-screens for Admin ---

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Channel Analytics', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _statCard('Total Views', '14.2K', Icons.visibility, Colors.blue)),
              const SizedBox(width: 16),
              Expanded(child: _statCard('Watch Time', '840 hrs', Icons.access_time, Colors.orange)),
              const SizedBox(width: 16),
              Expanded(child: _statCard('Active Students', '240', Icons.people, Colors.green)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statCard(String title, String val, IconData icon, Color color) {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: Colors.grey.shade200)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const SizedBox(height: 12),
            Text(title, style: const TextStyle(color: Colors.grey)),
            Text(val, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}

class AdminDocsScreen extends StatefulWidget {
  const AdminDocsScreen({super.key});

  @override
  State<AdminDocsScreen> createState() => _AdminDocsScreenState();
}

class _AdminDocsScreenState extends State<AdminDocsScreen> {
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
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _docs.length,
      itemBuilder: (context, index) {
        final doc = _docs[index];
        return Card(
          elevation: 0,
          margin: const EdgeInsets.only(bottom: 12),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8), side: BorderSide(color: Colors.grey.shade200)),
          child: ListTile(
            leading: Icon(Icons.file_present, color: doc.status == 'pending' ? Colors.orange : (doc.status == 'approved' ? Colors.green : Colors.red)),
            title: Text('${doc.type} - ${doc.reason}'),
            subtitle: Text('Status: ${doc.status.toUpperCase()}'),
            trailing: doc.status == 'pending' ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(onPressed: () => _update(doc.id, 'approved'), child: const Text('APPROVE', style: TextStyle(color: Colors.green))),
                TextButton(onPressed: () => _update(doc.id, 'rejected'), child: const Text('REJECT', style: TextStyle(color: Colors.red))),
              ],
            ) : null,
          ),
        );
      },
    );
  }

  Future<void> _update(int id, String status) async {
    await _apiService.updateMedicalDocument(id, status);
    _fetchDocs();
  }
}

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final ApiService _apiService = ApiService();
  List<User> _users = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _fetchUsers();
  }

  Future<void> _fetchUsers() async {
    final users = await _apiService.getAllUsers();
    setState(() {
      _users = users;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    return ListView.builder(
      padding: const EdgeInsets.all(24),
      itemCount: _users.length,
      itemBuilder: (context, index) {
        final u = _users[index];
        return ListTile(
          leading: CircleAvatar(child: Text(u.name[0])),
          title: Text(u.name),
          subtitle: Text(u.email),
          trailing: DropdownButton<UserRole>(
            value: u.role,
            items: UserRole.values.map((r) => DropdownMenuItem(value: r, child: Text(r.name.toUpperCase()))).toList(),
            onChanged: (val) async {
              if (val != null) {
                await _apiService.changeUserRole(u.id, val.name);
                _fetchUsers();
              }
            },
          ),
        );
      },
    );
  }
}
