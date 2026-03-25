import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:comercial/models/AppTab.dart';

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

  static const TextStyle optionStyle = TextStyle(
    fontSize: 30,
    fontWeight: FontWeight.bold,
  );

  List<AppTab> _tabs = [];

  List<BottomNavigationBarItem> get _items => _tabs
      .map((tab) => BottomNavigationBarItem(
            icon: Icon(tab.icon),
            label: tab.title,
          ))
      .toList();

  List<Widget> get _pages => _tabs
      .map((tab) => Text(tab.title, style: optionStyle))
      .toList();

  @override
  void initState() {
    super.initState();
    _loadTabs();
  }

  List<AppTab> _defaultTabs() {
    return [
      AppTab(title: 'Home', icon: Icons.home),
      AppTab(title: 'Business', icon: Icons.business),
    ];
  }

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
        _isLoading = false;
      });
    } catch (e) {
      print("Error loading tabs: $e");

      await prefs.remove('tabs');

      setState(() {
        _tabs = _defaultTabs();
        _isLoading = false;
      });
    }
  }

  Future<void> _saveTabs() async {
    final prefs = await SharedPreferences.getInstance();
    final data = jsonEncode(_tabs.map((e) => e.toJson()).toList());
    await prefs.setString('tabs', data);
  }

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
                  const SizedBox(height: 10),
                  DropdownButton<IconData>(
                    value: selectedIcon,
                    items: const [
                      DropdownMenuItem(
                          value: Icons.star, child: Icon(Icons.star)),
                      DropdownMenuItem(
                          value: Icons.favorite,
                          child: Icon(Icons.favorite)),
                      DropdownMenuItem(
                          value: Icons.person, child: Icon(Icons.person)),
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
                    if (tabName.isNotEmpty) {
                      setState(() {
                        _tabs.add(
                          AppTab(title: tabName, icon: selectedIcon),
                        );
                        _selectedIndex = _tabs.length - 1;
                      });

                      _saveTabs();
                    }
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
      body: Center(child: _pages[_selectedIndex]),
      bottomNavigationBar: BottomNavigationBar(
        items: _items,
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }
}