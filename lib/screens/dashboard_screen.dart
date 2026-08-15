import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'raise_complaint_screen.dart';
import 'track_complaint_screen.dart';
import 'rating_feedback_screen.dart';
import 'profile_screen.dart';
import 'login_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Citizen Connect Portal"),
        centerTitle: true,
        backgroundColor: Colors.blue,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: GridView.count(
          crossAxisCount: 2,
          crossAxisSpacing: 15,
          mainAxisSpacing: 15,
          children: [
            dashboardCard(
              context,
              Icons.report_problem,
              "Raise Complaint",
              Colors.red,
            ),
            dashboardCard(
              context,
              Icons.track_changes,
              "Track Complaint",
              Colors.orange,
            ),
            dashboardCard(
              context,
              Icons.star,
              "Rating & Feedback",
              Colors.green,
            ),
            dashboardCard(
              context,
              Icons.person,
              "Profile",
              Colors.blue,
            ),
            dashboardCard(
              context,
              Icons.logout,
              "Logout",
              Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  Widget dashboardCard(
    BuildContext context,
    IconData icon,
    String title,
    Color color,
  ) {
    return Card(
      elevation: 5,
      child: InkWell(
        onTap: () async {
          if (title == "Raise Complaint") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RaiseComplaintScreen(),
              ),
            );
          } else if (title == "Track Complaint") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const TrackComplaintScreen(),
              ),
            );
          } else if (title == "Rating & Feedback") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const RatingFeedbackScreen(),
              ),
            );
          } else if (title == "Profile") {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const ProfileScreen(),
              ),
            );
          } else if (title == "Logout") {
            await FirebaseAuth.instance.signOut();

            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => const LoginScreen(),
              ),
              (route) => false,
            );
          }
        },
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 55,
              color: color,
            ),
            const SizedBox(height: 10),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}