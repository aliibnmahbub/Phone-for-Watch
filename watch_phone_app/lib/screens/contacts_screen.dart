import 'package:flutter/material.dart';
import '../services/phone_service.dart';
import 'save_contact_screen.dart';

class ContactsScreen extends StatefulWidget {
  final ValueNotifier<int> refreshTrigger;
  final VoidCallback onContactChanged;

  const ContactsScreen({
    super.key,
    required this.refreshTrigger,
    required this.onContactChanged,
  });

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> {
  List<WatchContact> _contacts = [];
  List<String> _favorites = [];
  String _query = '';
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    widget.refreshTrigger.addListener(_loadData);
  }

  @override
  void dispose() {
    widget.refreshTrigger.removeListener(_loadData);
    super.dispose();
  }

  Future<void> _loadData() async {
    final contacts = await PhoneService.getAllContacts();
    final favs = await PhoneService.getFavoriteNumbers();
    if (mounted) {
      setState(() {
        _contacts = contacts;
        _favorites = favs;
        _loading = false;
      });
    }
  }

  Future<void> _openAddOrEdit([WatchContact? contact]) async {
    final changed = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => SaveContactScreen(existingContact: contact),
      ),
    );
    if (changed == true) {
      widget.onContactChanged();
    }
  }

  void _showContactOptions(WatchContact contact) {
    final isFav = _favorites.contains(contact.phone);

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(14)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                child: Text(
                  '${contact.name}\n${contact.phone}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
              const Divider(color: Colors.white12),
              ListTile(
                dense: true,
                leading: const Icon(Icons.call, color: Colors.green),
                title: const Text('Call', style: TextStyle(fontSize: 13)),
                onTap: () {
                  Navigator.pop(ctx);
                  PhoneService.makeCall(contact.phone);
                },
              ),
              ListTile(
                dense: true,
                leading: Icon(
                  isFav ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
                title: Text(
                  isFav ? 'Remove Speed Dial' : 'Add to Speed Dial',
                  style: const TextStyle(fontSize: 13),
                ),
                onTap: () async {
                  Navigator.pop(ctx);
                  await PhoneService.toggleFavorite(contact.phone);
                  _loadData();
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.edit, color: Colors.lightBlueAccent),
                title: const Text('Edit', style: TextStyle(fontSize: 13)),
                onTap: () {
                  Navigator.pop(ctx);
                  _openAddOrEdit(contact);
                },
              ),
              ListTile(
                dense: true,
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text('Delete', style: TextStyle(fontSize: 13)),
                onTap: () async {
                  Navigator.pop(ctx);
                  await PhoneService.deleteContact(contact);
                  widget.onContactChanged();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? _contacts
        : _contacts
            .where((c) =>
                c.name.toLowerCase().contains(q) || c.phone.contains(q))
            .toList();

    final favContacts =
        _contacts.where((c) => _favorites.contains(c.phone)).toList();

    return Column(
      children: [
        // সার্চ বার ও নতুন কন্টাক্ট যোগ করার বাটন
        Padding(
          padding: const EdgeInsets.fromLTRB(6, 6, 6, 4),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 36,
                  child: TextField(
                    onChanged: (val) => setState(() => _query = val),
                    style: const TextStyle(fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Search...',
                      hintStyle: const TextStyle(fontSize: 12),
                      prefixIcon: const Icon(Icons.search, size: 17),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      filled: true,
                      fillColor: const Color(0xFF1A1A1A),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              InkWell(
                onTap: () => _openAddOrEdit(),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.blue.shade700,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.person_add, size: 18, color: Colors.white),
                ),
              ),
            ],
          ),
        ),

        // স্পিড ডায়াল (Favorites)
        if (favContacts.isNotEmpty)
          SizedBox(
            height: 36,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 6),
              itemCount: favContacts.length,
              itemBuilder: (context, i) {
                final fav = favContacts[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ActionChip(
                    avatar: const Icon(Icons.star, size: 14, color: Colors.amber),
                    label: Text(
                      fav.name,
                      style: const TextStyle(fontSize: 11),
                    ),
                    backgroundColor: const Color(0xFF222222),
                    side: BorderSide.none,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    onPressed: () => PhoneService.makeCall(fav.phone),
                  ),
                );
              },
            ),
          ),

        // কন্টাক্ট লিস্ট
        Expanded(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : filtered.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text(
                            'No contacts found',
                            style: TextStyle(color: Colors.white54, fontSize: 13),
                          ),
                          const SizedBox(height: 8),
                          ElevatedButton.icon(
                            onPressed: () => _openAddOrEdit(),
                            icon: const Icon(Icons.add, size: 16),
                            label: const Text('Add Contact', style: TextStyle(fontSize: 12)),
                          ),
                        ],
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: _loadData,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        itemCount: filtered.length,
                        separatorBuilder: (context, index) =>
                            const Divider(height: 1, color: Colors.white10),
                        itemBuilder: (context, index) {
                          final contact = filtered[index];
                          final letter = contact.name.isNotEmpty
                              ? contact.name[0].toUpperCase()
                              : '?';

                          return InkWell(
                            onTap: () => _showContactOptions(contact),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                  vertical: 6, horizontal: 4),
                              child: Row(
                                children: [
                                  CircleAvatar(
                                    radius: 15,
                                    backgroundColor: Colors.blueGrey.shade700,
                                    child: Text(
                                      letter,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          contact.name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        Text(
                                          contact.phone,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.white60,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.call,
                                      color: Colors.green,
                                      size: 20,
                                    ),
                                    constraints: const BoxConstraints(),
                                    padding: const EdgeInsets.all(6),
                                    onPressed: () =>
                                        PhoneService.makeCall(contact.phone),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ),
      ],
    );
  }
}
