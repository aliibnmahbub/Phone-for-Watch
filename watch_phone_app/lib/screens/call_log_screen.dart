import 'package:call_log/call_log.dart';
import 'package:flutter/material.dart';
import '../services/phone_service.dart';
import 'save_contact_screen.dart';

class CallLogScreen extends StatefulWidget {
  final ValueNotifier<int> refreshTrigger;
  final VoidCallback onContactSaved;

  const CallLogScreen({
    super.key,
    required this.refreshTrigger,
    required this.onContactSaved,
  });

  @override
  State<CallLogScreen> createState() => _CallLogScreenState();
}

class _CallLogScreenState extends State<CallLogScreen> {
  List<CallLogEntry> _logs = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadLogs();
    widget.refreshTrigger.addListener(_loadLogs);
  }

  @override
  void dispose() {
    widget.refreshTrigger.removeListener(_loadLogs);
    super.dispose();
  }

  Future<void> _loadLogs() async {
    final entries = await PhoneService.getCallLogs();
    if (mounted) {
      setState(() {
        _logs = entries;
        _loading = false;
      });
    }
  }

  String _formatTime(int? millis) {
    if (millis == null) return '';
    final dt = DateTime.fromMillisecondsSinceEpoch(millis);
    final now = DateTime.now();
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
      return 'Today $hh:$mm';
    }
    return '${dt.day}/${dt.month} $hh:$mm';
  }

  Icon _callIcon(CallType? type) {
    switch (type) {
      case CallType.incoming:
        return const Icon(Icons.call_received, color: Colors.green, size: 17);
      case CallType.outgoing:
        return const Icon(Icons.call_made, color: Colors.lightBlueAccent, size: 17);
      case CallType.missed:
      case CallType.rejected:
        return const Icon(Icons.call_missed, color: Colors.redAccent, size: 17);
      default:
        return const Icon(Icons.phone, color: Colors.white54, size: 17);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_logs.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'No recent calls',
              style: TextStyle(color: Colors.white54, fontSize: 13),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: _loadLogs,
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('Refresh', style: TextStyle(fontSize: 12)),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadLogs,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        itemCount: _logs.length,
       separatorBuilder: (context, index) =>
            const Divider(height: 1, color: Colors.white10),
        itemBuilder: (context, index) {
          final entry = _logs[index];
          final number = entry.number ?? '';
          final hasName = entry.name != null && entry.name!.trim().isNotEmpty;
          final title = hasName ? entry.name! : (number.isNotEmpty ? number : 'Unknown');
          final timeText = _formatTime(entry.timestamp);
          final dur = entry.duration ?? 0;

          return InkWell(
            onTap: number.isNotEmpty ? () => PhoneService.makeCall(number) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  _callIcon(entry.callType),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: entry.callType == CallType.missed
                                ? Colors.redAccent
                                : Colors.white,
                          ),
                        ),
                        Text(
                          '$timeText${dur > 0 ? ' • ${dur}s' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 10.5, color: Colors.white54),
                        ),
                      ],
                    ),
                  ),
                  if (!hasName && number.isNotEmpty)
                    IconButton(
                      icon: const Icon(
                        Icons.person_add_alt_1,
                        color: Colors.lightBlueAccent,
                        size: 18,
                      ),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () async {
                        final saved = await Navigator.push<bool>(
                          context,
                          MaterialPageRoute(
                            builder: (_) => SaveContactScreen(initialPhone: number),
                          ),
                        );
                        if (saved == true) {
                          widget.onContactSaved();
                        }
                      },
                    ),
                  if (number.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.call, color: Colors.green, size: 19),
                      constraints: const BoxConstraints(),
                      padding: const EdgeInsets.all(6),
                      onPressed: () => PhoneService.makeCall(number),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
