import 'package:flutter/material.dart';
import '../screens/home_screen.dart';
import '../screens/login_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/add_task_screen.dart';
import '../screens/calendar_screen.dart';
import '../screens/progress_screen.dart';
import '../screens/profile_screen.dart';

class AppRoutes {
  static Map<String, WidgetBuilder> routes = {
    '/login': (context) => const LoginScreen(),
    '/': (context) => const HomeScreen(),
    '/signup': (context) => const SignupScreen(),
    '/add-task': (context) => const AddTaskScreen(),
    '/calendar': (context) => const CalendarScreen(),
    '/progress': (context) => const ProgressScreen(),
    '/profile': (context) => const ProfileScreen(),
  };
}