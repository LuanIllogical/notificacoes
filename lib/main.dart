import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: BottomNavigationBarExample());
  }
}

// -------------------- MODELS --------------------

class AppTab {
  final String title;
  final IconData icon;

  AppTab({required this.title, required this.icon});

  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'icon': icon.codePoint,
    };
  }

  factory AppTab.fromJson(Map<String, dynamic> json) {
    return AppTab(
      title: json['title'],
      icon: IconData(json['icon'], fontFamily: 'MaterialIcons'),
    );
  }
}

class AppNotification {
  final String title;
  final String subtitle;
  final DateTime time;

  AppNotification({
    required this.title,
    required this.subtitle,
    required this.time,
  });
}

// -------------------- MAIN WIDGET --------------------

class BottomNavigationBarExample extends StatefulWidget {
  const BottomNavigationBarExample({super.key});

  @override
  State<BottomNavigationBarExample> createState() =>
      _BottomNavigationBarExampleState();
}

class _BottomNavigationBarExampleState
    extends State<BottomNavigationBarExample> {
  int _selectedIndex = 0;
  bool _isLoading = true;

  List<AppTab> _tabs = [];
  Map<String, List<AppNotification>> _mockNotifications = {};

  // -------------------- DEFAULT TABS --------------------

  List<AppTab> _defaultTabs() {
    return [
      AppTab(title: 'Home', icon: Icons.home),
      AppTab(title: 'Business', icon: Icons.business),
    ];
  }

  // -------------------- MOCK DATA --------------------

  void _generateMockNotifications() {
    _mockNotifications = {
      for (var tab in _tabs)
        tab.title: List.generate(
          15,
          (index) => AppNotification(
            title: "${tab.title} Notification ${index + 1}",
            subtitle: "This is a mock notification",
            time: DateTime.now().subtract(
              Duration(minutes: index * 5),
            ),
          ),
        )
    };
  }

  // -------------------- STORAGE --------------------

  Future<void> _loadTabs() async {
    final prefs = await SharedPreferences.getInstance();

    try {
      final data = prefs.getString('tabs');

      List<AppTab> loadedTabs;

      if (data != null) {
        List decoded = jsonDecode(data);
        loadedTabs =
            decoded.map((e) => AppTab.fromJson(e)).toList();
      } else {
        loadedTabs = _defaultTabs();
      }

      setState(() {
        _tabs = loadedTabs;
        _generateMockNotifications();
        _isLoading = false;
      });
    } catch (e) {
      debugPrint("Error loading tabs: $e");

      await prefs.remove('tabs');

      setState(() {
        _tabs = _defaultTabs();
        _generateMockNotifications();
        _isLoading = false;
      });
    }
  }

  Future<void> _saveTabs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_tabs.map((e) => e.toJson()).toList());
    await prefs.setString('tabs', data);
  }

  // -------------------- INIT --------------------

  @override
  void initState() {
    super.initState();
    _loadTabs();
  }

  // -------------------- UI HELPERS --------------------

  List<BottomNavigationBarItem> get _items => _tabs
      .map((tab) => BottomNavigationBarItem(
            icon: Icon(tab.icon),
            label: tab.title,
          ))
      .toList();

  List<Widget> get _pages => _tabs.map((tab) {
        final notifications = _mockNotifications[tab.title] ?? [];

        return ListView.builder(
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final notif = notifications[index];

            return Card(
              margin:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              child: ListTile(
                leading: const Icon(Icons.notifications),
                title: Text(notif.title),
                subtitle: Text(notif.subtitle),
                trailing: Text(
                  "${notif.time.hour.toString().padLeft(2, '0')}:${notif.time.minute.toString().padLeft(2, '0')}",
                ),
              ),
            );
          },
        );
      }).toList();

  // -------------------- ACTIONS --------------------

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  void _showAddTabDialog() {
    String tabName = '';
    IconData selectedIcon = Icons.star;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Tab'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration:
                        const InputDecoration(labelText: 'Tab Name'),
                    onChanged: (value) => tabName = value,
                  ),
                  const SizedBox(height: 12),
                  DropdownButton<IconData>(
                    value: selectedIcon,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                          value: Icons.star, child: Icon(Icons.star)),
                      DropdownMenuItem(
                          value: Icons.favorite,
                          child: Icon(Icons.favorite)),
                      DropdownMenuItem(
                          value: Icons.person,
                          child: Icon(Icons.person)),
                      DropdownMenuItem(
                          value: Icons.settings,
                          child: Icon(Icons.settings)),
                      DropdownMenuItem(
                          value: Icons.work, child: Icon(Icons.work)),
                    ],
                    onChanged: (icon) {
                      if (icon != null) {
                        setDialogState(() {
                          selectedIcon = icon;
                        });
                      }
                    },
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (tabName.trim().isEmpty) return;

                    setState(() {
                      final newTab = AppTab(
                        title: tabName.trim(),
                        icon: selectedIcon,
                      );

                      _tabs.add(newTab);

                      _mockNotifications[newTab.title] = List.generate(
                        10,
                        (index) => AppNotification(
                          title:
                              "${newTab.title} Notification ${index + 1}",
                          subtitle: "Mock message",
                          time: DateTime.now().subtract(
                            Duration(minutes: index * 3),
                          ),
                        ),
                      );

                      _selectedIndex = _tabs.length - 1;
                    });

                    _saveTabs();
                    Navigator.pop(context);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // -------------------- BUILD --------------------

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_tabs.isEmpty) {
      _tabs = _defaultTabs();
    }

    if (_selectedIndex >= _tabs.length) {
      _selectedIndex = _tabs.length - 1;
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notificamestre'),
        leading: IconButton(
          icon: const Icon(Icons.add),
          onPressed: _showAddTabDialog,
        ),
      ),
      body: _pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        items: _items,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}