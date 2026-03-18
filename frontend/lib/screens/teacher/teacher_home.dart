import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'test_management_screen.dart';

class TeacherHome extends StatefulWidget {
  const TeacherHome({super.key});

  @override
  State<TeacherHome> createState() => _TeacherHomeState();
}

class _TeacherHomeState extends State<TeacherHome> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);

    final List<Widget> widgetOptions = [
      _buildDashboard(user, theme),
      const TestManagementScreen(),
      _buildSchedulePlaceholder(theme),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedIndex == 0 ? 'Teacher Panel' : (_selectedIndex == 1 ? 'Tests' : 'Schedule')),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout_rounded),
            onPressed: () => context.read<AuthProvider>().logout(),
          ),
        ],
      ),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 200),
        child: widgetOptions[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) => setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.analytics_outlined), selectedIcon: Icon(Icons.analytics), label: 'Insights'),
          NavigationDestination(icon: Icon(Icons.assignment_outlined), selectedIcon: Icon(Icons.assignment), label: 'Tests'),
          NavigationDestination(icon: Icon(Icons.event_note_outlined), selectedIcon: Icon(Icons.event_note), label: 'Schedule'),
        ],
      ),
    );
  }

  Widget _buildDashboard(user, theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Welcome back, Prof. ${user?.name.split(' ').last ?? 'Teacher'}!',
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(child: _buildStatCard(theme, 'Active Tests', '12', Icons.quiz, Colors.blue)),
              const SizedBox(width: 12),
              Expanded(child: _buildStatCard(theme, 'Submissions', '48', Icons.people, Colors.green)),
            ],
          ),
          const SizedBox(height: 12),
          _buildStatCard(theme, 'Avg. Score', '78%', Icons.trending_up, Colors.orange),
          const SizedBox(height: 24),
          Text('Recent Activity', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildActivityItem(theme, 'New result submitted', 'Intro to CS - John Doe', '2 mins ago'),
          _buildActivityItem(theme, 'Medical doc pending', 'Absence: Jane Smith', '1 hour ago'),
        ],
      ),
    );
  }

  Widget _buildStatCard(theme, title, value, icon, color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(value, style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
            Text(title, style: theme.textTheme.labelMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(theme, title, sub, time) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(backgroundColor: theme.colorScheme.primaryContainer, child: const Icon(Icons.notifications_none)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(sub),
      trailing: Text(time, style: theme.textTheme.bodySmall),
    );
  }

  Widget _buildSchedulePlaceholder(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.event_busy, size: 80, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text('No classes scheduled today', style: theme.textTheme.titleLarge?.copyWith(color: Colors.grey.shade600)),
          const SizedBox(height: 8),
          Text('Take a break or prepare your upcoming tests.', style: TextStyle(color: Colors.grey.shade500)),
        ],
      ),
    );
  }
}
