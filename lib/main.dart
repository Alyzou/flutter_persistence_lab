// lib/main.dart

import 'package:flutter/material.dart';
import 'storage_service.dart'; // Import your new service

void main() {
  runApp(const PersistenceLabApp());
}

class PersistenceLabApp extends StatelessWidget {
  const PersistenceLabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Persistence Lab',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        cardColor: const Color(0xFF1E1E1E),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final StorageService _storageService = StorageService();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _actionController = TextEditingController();

  // State variables to hold data from storage
  Map<String, String>? _userProfile;
  List<String> _actions = [];
  List<String> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Load all data from local storage when the app starts
  Future<void> _loadData() async {
    final profile = await _storageService.getUserProfile();
    final actions = await _storageService.getUserActions();
    final notifications = await _storageService.getNotifications();
    setState(() {
      _userProfile = profile;
      _actions = actions;
      _notifications = notifications;
      _nameController.text = _userProfile?['name'] ?? '';
      _emailController.text = _userProfile?['email'] ?? '';
    });
  }

  // Save the user profile and update the state
  Future<void> _saveProfile() async {
    final profile = {
      'name': _nameController.text,
      'email': _emailController.text,
    };
    await _storageService.saveUserProfile(profile);
    await _storageService.saveNotification(
        'Profile updated at ${DateTime.now().toIso8601String()}');
    _loadData(); // Reload all data to refresh UI
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile Saved!')),
    );
  }

  // Add a new action and update the state
  Future<void> _addAction() async {
    if (_actionController.text.isEmpty) return;
    await _storageService.saveUserAction(_actionController.text);
    await _storageService.saveNotification(
        'Action added: ${_actionController.text}');
    _actionController.clear();
    _loadData(); // Reload all data
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Local Storage Lab'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Section for User Profile
          _buildSectionCard('User Profile', [
            TextField(controller: _nameController, decoration: const InputDecoration(labelText: 'Name')),
            TextField(controller: _emailController, decoration: const InputDecoration(labelText: 'Email')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _saveProfile, child: const Text('Save Profile')),
          ]),
          const SizedBox(height: 20),

          // Section for User Actions
          _buildSectionCard('User Actions', [
            TextField(
                controller: _actionController,
                decoration: const InputDecoration(labelText: 'New Action')),
            const SizedBox(height: 10),
            ElevatedButton(onPressed: _addAction, child: const Text('Add Action')),
            const SizedBox(height: 10),
            // Conditionally display actions or a 'no data' message 
            _actions.isEmpty
                ? const Text('No actions saved yet.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _actions.map((action) => Text('- $action')).toList(),
                  ),
          ]),
          const SizedBox(height: 20),

          // Section for Notifications
          _buildSectionCard('Notifications Log', [
            _notifications.isEmpty
                ? const Text('No notifications yet.')
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: _notifications.map((log) => Text(log, style: TextStyle(color: Colors.grey[400]))).toList(),
                  ),
          ]),
        ],
      ),
    );
  }

  // Helper widget to create styled cards for each section
  Widget _buildSectionCard(String title, List<Widget> children) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.headlineSmall),
            const Divider(height: 20),
            ...children,
          ],
        ),
      ),
    );
  }
}