import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import 'schedule_screen.dart';
import 'mood_screen.dart';
import 'medical_screen.dart';
import 'test_list_screen.dart';

class StudentHome extends StatefulWidget {
  const StudentHome({super.key});

  @override
  State<StudentHome> createState() => _StudentHomeState();
}

class _StudentHomeState extends State<StudentHome> {
  int _selectedIndex = 0;
  bool _isSidebarOpen = true;

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().user;
    final theme = Theme.of(context);
    final isDesktop = MediaQuery.of(context).size.width > 900;

    final List<Widget> pages = [
      _buildHomeFeed(user, theme),
      const ScheduleScreen(),
      const TestListScreen(),
      const MoodScreen(),
      const MedicalScreen(),
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.background,
      appBar: _buildYoutubeAppBar(user),
      body: Row(
        children: [
          if (isDesktop && _isSidebarOpen) _buildYoutubeSidebar(theme),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: pages[_selectedIndex],
            ),
          ),
        ],
      ),
      bottomNavigationBar: (!isDesktop)
          ? NavigationBar(
              selectedIndex: _selectedIndex,
              onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
              destinations: const [
                NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Home'),
                NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Schedule'),
                NavigationDestination(icon: Icon(Icons.quiz_outlined), label: 'Tests'),
                NavigationDestination(icon: Icon(Icons.history_outlined), label: 'Mood'),
              ],
            )
          : null,
    );
  }

  PreferredSizeWidget _buildYoutubeAppBar(user) {
    return AppBar(
      leading: IconButton(
        icon: const Icon(Icons.menu),
        onPressed: () => setState(() => _isSidebarOpen = !_isSidebarOpen),
      ),
      title: Row(
        children: [
          Icon(Icons.school, color: Theme.of(context).primaryColor, size: 28),
          const SizedBox(width: 4),
          const Text('College', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 20)),
          const Text('Tube', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: -1, fontSize: 20)),
        ],
      ),
      centerTitle: false,
      actions: [
        if (MediaQuery.of(context).size.width > 600)
          Expanded(
            child: Center(
              child: Container(
                constraints: const BoxConstraints(maxWidth: 600),
                height: 40,
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search classes, tests...',
                    prefixIcon: const Icon(Icons.search),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 8),
                  ),
                ),
              ),
            ),
          ),
        IconButton(icon: const Icon(Icons.video_call_outlined), onPressed: () {}),
        IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        CircleAvatar(
          radius: 16,
          backgroundColor: Colors.blue.shade100,
          child: Text(user?.name[0] ?? 'U', style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(width: 16),
      ],
    );
  }

  Widget _buildYoutubeSidebar(theme) {
    return Container(
      width: 240,
      color: Colors.white,
      child: ListView(
        children: [
          _sidebarItem(0, 'Home', Icons.home_outlined, Icons.home),
          _sidebarItem(1, 'Schedule', Icons.calendar_today_outlined, Icons.calendar_today),
          _sidebarItem(2, 'Tests & Quizzes', Icons.quiz_outlined, Icons.quiz),
          _sidebarItem(3, 'Mood Tracker', Icons.mood_outlined, Icons.mood),
          _sidebarItem(4, 'Medical Documents', Icons.medical_services_outlined, Icons.medical_services),
          const Divider(),
          const Padding(
            padding: EdgeInsets.only(left: 24, top: 16, bottom: 8),
            child: Text('SUBSCRIPTIONS', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey)),
          ),
          _sidebarItem(10, 'Mathematics 101', Icons.class_outlined, Icons.class_),
          _sidebarItem(11, 'Computer Science', Icons.computer, Icons.computer),
          const Divider(),
          _sidebarItem(99, 'Sign Out', Icons.logout, Icons.logout, isSignOut: true),
        ],
      ),
    );
  }

  Widget _sidebarItem(int index, String label, IconData icon, IconData activeIcon, {bool isSignOut = false}) {
    final isSelected = _selectedIndex == index;
    return ListTile(
      selected: isSelected,
      leading: Icon(isSelected ? activeIcon : icon, color: isSelected ? Colors.red : Colors.black),
      title: Text(label, style: TextStyle(fontWeight: isSelected ? FontWeight.bold : FontWeight.normal, fontSize: 14)),
      onTap: () {
        if (isSignOut) {
          context.read<AuthProvider>().logout();
        } else if (index < 5) {
          setState(() => _selectedIndex = index);
        }
      },
    );
  }

  Widget _buildHomeFeed(user, theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Recommended for you', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: MediaQuery.of(context).size.width > 1200 ? 4 : (MediaQuery.of(context).size.width > 800 ? 3 : 1),
              crossAxisSpacing: 16,
              mainAxisSpacing: 24,
              childAspectRatio: 1.2,
            ),
            itemCount: 8,
            itemBuilder: (context, index) => _buildVideoCard(index),
          ),
        ],
      ),
    );
  }

  Widget _buildVideoCard(int index) {
    final titles = ["Math: Advanced Calculus", "C++ Programming 101", "Biology: Human DNA", "Chemistry Lab", "English Literature", "History of Arts", "Web Development", "AI Basics"];
    final teachers = ["Dr. Smith", "Prof. Doe", "Dr. Jane", "Mr. White", "Ms. Green", "Dr. Brown", "Prof. Lee", "Dr. Kim"];
    
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 160,
          decoration: BoxDecoration(
            color: Colors.grey.shade300,
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: NetworkImage('https://picsum.photos/seed/${index+20}/400/225'),
              fit: BoxFit.cover,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(radius: 18, backgroundImage: NetworkImage('https://i.pravatar.cc/150?u=$index')),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titles[index % 8], style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 4),
                  Text('${teachers[index % 8]} • 12K students', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                  Text('Scheduled for 10:30 AM', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                ],
              ),
            ),
            IconButton(icon: const Icon(Icons.more_vert, size: 20), onPressed: () {}),
          ],
        ),
      ],
    );
  }
}
