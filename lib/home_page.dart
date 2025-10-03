import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'screens/classrooms/classroom_screens.dart';
import 'screens/calendar_screen.dart';
import 'screens/announcements_screen.dart';
import 'screens/recurring_tasks_screen.dart';
import 'screens/notifications_screen.dart';
import 'screens/mobile_optimized_screen.dart';
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FF),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        centerTitle: true,
        title: Text(
          "TaskTeka",
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.bold,
            color: Colors.deepPurple,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.person, color: Colors.deepPurple),
            onPressed: () => _showProfile(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Powerful Features for\nAcademic Success",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              "Everything you need to stay organized, meet deadlines, "
              "and excel in your studies.",
              style: TextStyle(fontSize: 14, color: Colors.black54),
            ),
            const SizedBox(height: 20),

            /// Tips Slider
            const TipsSlider(),
            const SizedBox(height: 24),

            /// Features Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 1.1,
              children: [
                FeatureCard(
                  color: const Color(0xFFE8F0FF),
                  icon: Icons.class_,
                  iconColor: Colors.blue,
                  title: "Classrooms & Assignments",
                  description:
                      "Teachers can create classroom.",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => ClassroomListScreen()),
                  ),
                ),
                FeatureCard(
                  color: const Color(0xFFF1E8FF),
                  icon: Icons.calendar_today,
                  iconColor: Colors.purple,
                  title: "Set Deadlines & Reminders",
                  description:
                      "Advance scheduling and alerts.",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CalendarScreen()),
                  ),
                ),
                FeatureCard(
                  color: const Color(0xFFE8FFE9),
                  icon: Icons.campaign,
                  iconColor: Colors.green,
                  title: "Teacher Announcements",
                  description:
                      "Direct task sharing for seamless communication.",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const AnnouncementsScreen()),
                  ),

                ),
                FeatureCard(
                  color: const Color(0xFFFFF0E8),
                  icon: Icons.autorenew,
                  iconColor: Colors.orange,
                  title: "Recurring Tasks",
                  description:
                      "Automate weekly homework and regular assignments",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RecurringTasksScreen()),
                  ),
                ),
                FeatureCard(
                  color: const Color(0xFFE8FFF8),
                  icon: Icons.calendar_month,
                  iconColor: Colors.teal,
                  title: "Calendar View",
                  description:
                      "Beautiful, intuitive calendar interface to visualize all your tasks.",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CalendarScreen()),
                  ),
                ),
                FeatureCard(
                  color: const Color(0xFFFFE8E8),
                  icon: Icons.notifications,
                  iconColor: Colors.red,
                  title: "Push Notifications",
                  description:
                      "Smart alerts keep you updated on urgent tasks and deadlines.",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotificationsScreen()),
                  ),

                ),
                FeatureCard(
                  color: const Color(0xFFEDE8FF),
                  icon: Icons.phone_android,
                  iconColor: Colors.indigo,
                  title: "Mobile Optimized",
                  description:
                      "Access your tasks anywhere with our responsive, mobile-first design.",
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const MobileOptimizedScreen()),
                  ),
                ),
                const FeatureCard(
                  color: Color(0xFFFFE8F6),
                  icon: Icons.group,
                  iconColor: Colors.pink,
                  title: "Collaborative Boards",
                  description:
                      "Future upgrade: Group project boards for seamless teamwork.",
                  comingSoon: true,
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color.fromARGB(255, 229, 222, 241),
        icon: const Icon(Icons.add),
        label: Text('Join Classroom', style: GoogleFonts.poppins()),
        onPressed: () => _showJoinDialog(context),
      ),
    );
  }

  void _showProfile(BuildContext context) {
  final nameController = TextEditingController(text: 'John Doe');
  final sectionController = TextEditingController(text: 'BSIT 4-A');
  final genderController = TextEditingController(text: 'Male');
  final statusController = TextEditingController(text: 'Student');
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Profile', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Stack(
              children: [
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.deepPurple,
                  child: Icon(Icons.person, size: 40, color: Colors.white),
                ),
                Positioned(
                  bottom: -10,
                  right: -10,
                  child: IconButton(
                    icon: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.camera_alt, size: 20, color: Colors.deepPurple),
                    ),
                    onPressed: () async {
                      // TODO: Implement image picker
                      // You'll need to add image_picker package to pubspec.yaml
                      // final image = await ImagePicker().pickImage(source: ImageSource.gallery);
                      // Handle the selected image
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            _editableProfileItem('Full Name', nameController),
            _editableProfileItem('Section', sectionController),
            _editableProfileItem('Gender', genderController),
            _editableProfileItem('Status', statusController),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: GoogleFonts.poppins()),
        ),
        ElevatedButton(
          onPressed: () {
            // TODO: Save profile changes to backend/storage
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Profile updated!', style: GoogleFonts.poppins()),
              ),
            );
          },
          child: Text('Save', style: GoogleFonts.poppins()),
        ),
      ],
    ),
  );
}

Widget _editableProfileItem(String label, TextEditingController controller) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: TextField(
      controller: controller,
      style: GoogleFonts.poppins(),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: Colors.grey),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
    ),
  );
}

  void _showJoinDialog(BuildContext context) {
  final codeController = TextEditingController();
  
  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text('Join Classroom', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: codeController,
            style: GoogleFonts.poppins(),
            decoration: InputDecoration(
              hintText: 'Enter classroom code',
              hintStyle: GoogleFonts.poppins(),
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.class_),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Ask your teacher for the classroom code',
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Colors.grey,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text('Cancel', style: GoogleFonts.poppins()),
        ),
        ElevatedButton(
          onPressed: () {
            if (codeController.text.isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Please enter a classroom code', style: GoogleFonts.poppins())),
              );
              return;
            }
            // TODO: Implement classroom joining logic
            Navigator.pop(context);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Joining classroom...', style: GoogleFonts.poppins())),
            );
          },
          child: Text('Join', style: GoogleFonts.poppins()),
        ),
      ],
    ),
  );
}
}

/// Feature Card Widget
class FeatureCard extends StatelessWidget {
  final Color color;
  final IconData icon;
  final Color iconColor;
  final String title;
  final String description;
  final bool comingSoon;
  final VoidCallback? onTap;

  const FeatureCard({
    super.key,
    required this.color,
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
    this.comingSoon = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: comingSoon ? () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Coming soon!', style: GoogleFonts.poppins())),
        );
      } : onTap,
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(color: Colors.black12, blurRadius: 8),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Add this to prevent overflow
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: iconColor),
                ),
                if (comingSoon) ...[
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.purple.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      'Coming Soon',
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.purple,
                      ),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.poppins(fontWeight: FontWeight.bold),
              maxLines: 2, // Limit lines to prevent overflow
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              description,
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: Colors.black54,
              ),
              maxLines: 3, // Limit lines to prevent overflow
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tips Slider Widget
class TipsSlider extends StatelessWidget {
  const TipsSlider({super.key});

  @override
  Widget build(BuildContext context) {
    final tips = [
      {
        'icon': Icons.timer,
        'title': 'Time Management',
        'tip': 'Break large tasks into smaller, manageable chunks'
      },
      {
        'icon': Icons.checklist,
        'title': 'Stay Organized',
        'tip': 'Review your upcoming assignments daily'
      },
      {
        'icon': Icons.priority_high,
        'title': 'Set Priorities',
        'tip': 'Focus on urgent and important tasks first'
      },
      {
        'icon': Icons.psychology,
        'title': 'Stay Focused',
        'tip': 'Use the Pomodoro technique: 25min work, 5min break'
      },
    ];

    return SizedBox(
      height: 150,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: tips.length,
        itemBuilder: (context, index) {
          return Container(
            width: 280,
            margin: EdgeInsets.only(
              left: index == 0 ? 16 : 8,
              right: index == tips.length - 1 ? 16 : 8,
            ),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.deepPurple.withOpacity(0.8),
                  Colors.blue.withOpacity(0.8),
                ],
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.deepPurple.withOpacity(0.1),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  tips[index]['icon'] as IconData,
                  color: Colors.white,
                  size: 28,
                ),
                const SizedBox(height: 12),
                Text(
                  tips[index]['title'] as String,
                  style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  tips[index]['tip'] as String,
                  style: GoogleFonts.poppins(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
