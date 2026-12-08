import 'package:flutter/material.dart';
import 'screens/call_log_screen.dart';
import 'screens/contacts_screen.dart';
import 'screens/dialpad_screen.dart';
import 'services/phone_service.dart';

void main() {
  runApp(const WatchPhoneApp());
}

class WatchPhoneApp extends StatelessWidget {
  const WatchPhoneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Watch Phone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.green,
          secondary: Colors.lightBlueAccent,
        ),
      ),
      home: const WatchHomePage(),
    );
  }
}

class WatchHomePage extends StatefulWidget {
  const WatchHomePage({super.key});

  @override
  State<WatchHomePage> createState() => _WatchHomePageState();
}

class _WatchHomePageState extends State<WatchHomePage> {
  int _tabIndex = 0;
  final ValueNotifier<int> _refreshTrigger = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _initPermissions();
  }

  @override
  void dispose() {
    _refreshTrigger.dispose();
    super.dispose();
  }

  Future<void> _initPermissions() async {
    await PhoneService.requestAllPermissions();
    _triggerRefresh();
  }

  void _triggerRefresh() {
    _refreshTrigger.value++;
  }

  Widget _navItem(int index, IconData icon, String label) {
    final selected = _tabIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() => _tabIndex = index);
          if (index != 0) {
            _triggerRefresh();
          }
        },
        child: Container(
          color: selected ? const Color(0xFF1C1C1C) : Colors.black,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 19,
                color: selected ? Colors.greenAccent : Colors.white54,
              ),
              Text(
                label,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                  color: selected ? Colors.greenAccent : Colors.white54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: _tabIndex,
          children: [
            DialpadScreen(
              refreshTrigger: _refreshTrigger,
              onContactSaved: _triggerRefresh,
            ),
            CallLogScreen(
              refreshTrigger: _refreshTrigger,
              onContactSaved: _triggerRefresh,
            ),
            ContactsScreen(
              refreshTrigger: _refreshTrigger,
              onContactChanged: _triggerRefresh,
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          height: 46,
          decoration: const BoxDecoration(
            border: Border(top: BorderSide(color: Colors.white12)),
          ),
          child: Row(
            children: [
              _navItem(0, Icons.dialpad, 'Dial'),
              _navItem(1, Icons.history, 'Recents'),
              _navItem(2, Icons.contacts, 'Contacts'),
            ],
          ),
        ),
      ),
    );
  }
}