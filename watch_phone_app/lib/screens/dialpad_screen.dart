import 'package:flutter/material.dart';
import '../services/phone_service.dart';
import 'save_contact_screen.dart';

class DialpadScreen extends StatefulWidget {
  final ValueNotifier<int> refreshTrigger;
  final VoidCallback onContactSaved;

  const DialpadScreen({
    super.key,
    required this.refreshTrigger,
    required this.onContactSaved,
  });

  @override
  State<DialpadScreen> createState() => _DialpadScreenState();
}

class _DialpadScreenState extends State<DialpadScreen> {
  String _number = '';
  List<WatchContact> _contacts = [];

  @override
  void initState() {
    super.initState();
    _loadContacts();
    widget.refreshTrigger.addListener(_loadContacts);
  }

  @override
  void dispose() {
    widget.refreshTrigger.removeListener(_loadContacts);
    super.dispose();
  }

  Future<void> _loadContacts() async {
    final list = await PhoneService.getAllContacts();
    if (mounted) {
      setState(() => _contacts = list);
    }
  }

  void _addDigit(String digit) {
    setState(() => _number += digit);
  }

  void _backspace() {
    if (_number.isNotEmpty) {
      setState(() => _number = _number.substring(0, _number.length - 1));
    }
  }

  void _clearAll() {
    setState(() => _number = '');
  }

  WatchContact? _findMatchingContact() {
    if (_number.length < 2) return null;
    final cleanInput = _number.replaceAll(RegExp(r'[^0-9+]'), '');
    if (cleanInput.isEmpty) return null;

    for (final c in _contacts) {
      final cleanPhone = c.phone.replaceAll(RegExp(r'[^0-9+]'), '');
      if (cleanPhone.contains(cleanInput)) {
        return c;
      }
    }
    return null;
  }

  Future<void> _openSaveScreen() async {
    if (_number.isEmpty) return;
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SaveContactScreen(initialPhone: _number),
      ),
    );
    if (saved == true) {
      widget.onContactSaved();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact saved!'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
  }

  Widget _buildKey(String mainText, {String? subText, VoidCallback? onLongPress}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(2.5),
        child: Material(
          color: const Color(0xFF1E1E1E),
          borderRadius: BorderRadius.circular(10),
          child: InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _addDigit(mainText),
            onLongPress: onLongPress,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mainText,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      height: 1.0,
                    ),
                  ),
                  if (subText != null)
                    Text(
                      subText,
                      style: const TextStyle(
                        fontSize: 8.5,
                        color: Colors.white54,
                        height: 1.1,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final matched = _findMatchingContact();

    return Padding(
      padding: const EdgeInsets.fromLTRB(6, 4, 6, 4),
      child: Column(
        children: [
          // নাম্বার দেখানোর জায়গা
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF141414),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      _number.isEmpty ? 'Enter number' : _number,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w600,
                        color: _number.isEmpty ? Colors.white38 : Colors.white,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
                if (_number.isNotEmpty)
                  GestureDetector(
                    onTap: _backspace,
                    onLongPress: _clearAll,
                    child: const Padding(
                      padding: EdgeInsets.all(6),
                      child: Icon(
                        Icons.backspace_outlined,
                        color: Colors.white70,
                        size: 19,
                      ),
                    ),
                  ),
              ],
            ),
          ),

          // ম্যাচিং কন্টাক্ট সাজেশন (থাকলে দেখাবে)
          if (matched != null)
            InkWell(
              onTap: () => PhoneService.makeCall(matched.phone),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 3),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '${matched.name} • ${matched.phone}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 11, color: Colors.lightBlueAccent),
                ),
              ),
            ),

          const SizedBox(height: 4),

          // ডায়ালপ্যাড বাটন গ্রিড
          Expanded(
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      _buildKey('1'),
                      _buildKey('2', subText: 'ABC'),
                      _buildKey('3', subText: 'DEF'),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildKey('4', subText: 'GHI'),
                      _buildKey('5', subText: 'JKL'),
                      _buildKey('6', subText: 'MNO'),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildKey('7', subText: 'PQRS'),
                      _buildKey('8', subText: 'TUV'),
                      _buildKey('9', subText: 'WXYZ'),
                    ],
                  ),
                ),
                Expanded(
                  child: Row(
                    children: [
                      _buildKey('*'),
                      _buildKey('0', subText: '+', onLongPress: () => _addDigit('+')),
                      _buildKey('#'),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // নিচের কল ও সেভ বাটন
          SizedBox(
            height: 42,
            child: Row(
              children: [
                if (_number.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: InkWell(
                      onTap: _openSaveScreen,
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 48,
                        height: 42,
                        decoration: BoxDecoration(
                          color: Colors.blueGrey.shade800,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.person_add,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _number.isEmpty
                        ? null
                        : () => PhoneService.makeCall(_number),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green.shade600,
                      disabledBackgroundColor: Colors.green.withValues(alpha: 0.25),
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(42),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: const Icon(Icons.call, size: 20),
                    label: const Text(
                      'Call',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}