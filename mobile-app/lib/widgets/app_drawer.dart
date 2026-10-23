import 'package:flutter/material.dart';
import '../constants/colors.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../screens/plans_screen.dart';
import '../screens/dashboard_screen.dart';
import '../screens/account/login_screen.dart';
import '../screens/home_screen.dart';
import '../screens/faq_screen.dart';
import '../screens/analysis_history_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/profile_screen.dart';
import '../services/auth_service.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  final AuthService _authService = AuthService();
  bool _isLoading = true;
  String _userName = 'User';
  String _userEmail = '';

  @override
  void initState() {
    super.initState();
    _loadUserProfile();
  }

  Future<void> _loadUserProfile() async {
    try {
      final result = await _authService.getProfile();
      if (result['success'] == true && mounted) {
        setState(() {
          _userName = result['data']['name'] ?? 'User';
          _userEmail = result['data']['email'] ?? '';
          _isLoading = false;
        });
      } else {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: Container(
        color: Colors.white,
        child: Column(
          children: [
            // App logo and name section
            Container(
              color: Color(0xFFE6F2FF),
              padding: EdgeInsets.symmetric(vertical: 30),
              width: double.infinity,
              child: Column(
                children: [
                  // App logo
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Color(0xFF64A5F1),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.front_hand_outlined,
                      color: Colors.white,
                      size: 36,
                    ),
                  ),
                  SizedBox(height: 10),
                  // App name
                  Text(
                    'GlowAI',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
            ),

            // User profile section
            Container(
              padding: EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(color: Colors.grey.shade300, width: 1),
                ),
              ),
              child: Row(
                children: [
                  // User avatar
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.person,
                      color: Colors.grey.shade600,
                      size: 30,
                    ),
                  ),
                  SizedBox(width: 16),
                  // User info and view profile link
                  Expanded(
                    child: _isLoading
                        ? Center(
                            child: CircularProgressIndicator(strokeWidth: 2))
                        : Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _userName,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black87,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                _userEmail,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 4),
                              GestureDetector(
                                onTap: () {
                                  Navigator.pop(context); // Close the drawer
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const ProfileScreen(),
                                      settings: RouteSettings(name: '/profile'),
                                    ),
                                  );
                                },
                                child: Text(
                                  'View Profile',
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: Colors.blue,
                                  ),
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              ),
            ),

            // Menu items (rest of the drawer remains the same)
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  // Home
                  ListTile(
                    leading: Icon(Icons.person, color: Colors.black87),
                    title: Text(
                      'Home',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      if (ModalRoute.of(context)?.settings.name != '/home') {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const HomeScreen(),
                            settings: RouteSettings(name: '/home'),
                          ),
                        );
                      }
                    },
                  ),

                  // Dashboard
                  ListTile(
                    leading: Icon(Icons.dashboard, color: Colors.black87),
                    title: Text(
                      'Dashboard',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    trailing: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color(0xFFE6F2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'PRO',
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      if (ModalRoute.of(context)?.settings.name !=
                          '/dashboard') {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const DashboardScreen(),
                            settings: RouteSettings(name: '/dashboard'),
                          ),
                        );
                      }
                    },
                  ),

                  // Plans
                  ListTile(
                    leading: Icon(Icons.star, color: Colors.black87),
                    title: Text(
                      'Plans',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    trailing: Container(
                      padding:
                          EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Color(0xFFE6F2FF),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'PRO',
                        style: TextStyle(
                          color: AppColors.darkBlue,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const PlansScreen(),
                          settings: RouteSettings(name: '/plans'),
                        ),
                      );
                    },
                  ),

                  // FAQ
                  ListTile(
                    leading: Icon(Icons.help_outline, color: Colors.black87),
                    title: Text(
                      'FAQ',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const FaqScreen(),
                          settings: RouteSettings(name: '/faq'),
                        ),
                      );
                    },
                  ),

                  // Analysis History
                  ListTile(
                    leading: Icon(Icons.history, color: Colors.black87),
                    title: Text(
                      'Analysis History',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AnalysisHistoryScreen(),
                          settings: RouteSettings(name: '/analysis-history'),
                        ),
                      );
                    },
                  ),

                  // Border separator
                  Container(
                    height: 1,
                    color: Colors.grey.shade300,
                    margin: EdgeInsets.symmetric(vertical: 8),
                  ),

                  // Settings
                  ListTile(
                    leading: Icon(Icons.settings, color: Colors.black87),
                    title: Text(
                      'Settings',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
                    onTap: () {
                      Navigator.pop(context); // Close the drawer
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const SettingsScreen(),
                          settings: RouteSettings(name: '/settings'),
                        ),
                      );
                    },
                  ),

                  // Logout
                  ListTile(
                    leading: Icon(Icons.logout, color: Colors.red),
                    title: Text(
                      'Logout',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                        color: Colors.red,
                      ),
                    ),
                    onTap: () {
                      Navigator.pop(context);

                      // Show a confirmation dialog
                      showDialog(
                        context: context,
                        builder: (BuildContext context) {
                          return AlertDialog(
                            title: Text('Logout'),
                            content: Text('Are you sure you want to logout?'),
                            actions: [
                              TextButton(
                                onPressed: () {
                                  Navigator.pop(context); // Close the dialog
                                },
                                child: Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () async {
                                  Navigator.pop(context); // Close the dialog

                                  // Show loading indicator
                                  showDialog(
                                    context: context,
                                    barrierDismissible: false,
                                    builder: (context) => Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );

                                  try {
                                    // Clear the token from secure storage
                                    await _authService.logout();

                                    // For debugging - verify token is removed
                                    final token = await _authService.getToken();
                                    print(
                                        'Token after logout: $token'); // Should print null

                                    // Close loading indicator
                                    Navigator.of(context).pop();

                                    // Navigate to login screen and clear the stack
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) => LoginScreen(),
                                      ),
                                      (Route<dynamic> route) => false,
                                    );
                                  } catch (e) {
                                    // Close loading indicator
                                    Navigator.of(context).pop();

                                    // Show error message
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content:
                                            Text('Error during logout: $e'),
                                        backgroundColor: Colors.red,
                                      ),
                                    );
                                  }
                                },
                                child: Text(
                                  'Logout',
                                  style: TextStyle(color: Colors.red),
                                ),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
