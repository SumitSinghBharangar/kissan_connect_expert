import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'expert_chat_screen.dart';

class ExpertInboxScreen extends StatefulWidget {
  const ExpertInboxScreen({super.key});

  @override
  State<ExpertInboxScreen> createState() => _ExpertInboxScreenState();
}

class _ExpertInboxScreenState extends State<ExpertInboxScreen> {
  final String _uid = FirebaseAuth.instance.currentUser!.uid;
  bool _isOnline = false;

  @override
  void initState() {
    super.initState();
    _loadOnlineStatus();
  }

  Future<void> _loadOnlineStatus() async {
    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(_uid)
        .get();
    if (mounted) {
      setState(() => _isOnline = (doc.data()?['isOnline'] ?? false) as bool);
    }
  }

  Future<void> _toggleOnline(bool value) async {
    setState(() => _isOnline = value);
    await FirebaseFirestore.instance.collection('users').doc(_uid).update({
      'isOnline': value,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Farmer Chats'),
        actions: [
          Row(
            children: [
              Text(
                _isOnline ? 'Online' : 'Offline',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _isOnline ? const Color(0xFF2E7D32) : Colors.grey,
                ),
              ),
              Switch(
                value: _isOnline,
                activeColor: const Color(0xFF2E7D32),
                onChanged: _toggleOnline,
              ),
            ],
          ),
          IconButton(
            tooltip: 'Logout',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseFirestore.instance
                  .collection('users')
                  .doc(_uid)
                  .update({'isOnline': false});
              await FirebaseAuth.instance.signOut();
            },
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('chat_rooms')
            .where('expertId', isEqualTo: _uid)
            .where('type', isEqualTo: 'expert_advice')
            .orderBy('lastMessageTime', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          final rooms = snapshot.data?.docs ?? [];
          if (rooms.isEmpty) {
            return Center(
              child: Text(
                'No farmer messages yet.',
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),
            );
          }

          return ListView.separated(
            itemCount: rooms.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final data = rooms[index].data() as Map<String, dynamic>;
              final roomId = rooms[index].id;
              final farmerName = data['farmerName'] ?? 'Farmer';
              final lastMessage = (data['lastMessage'] ?? '').toString();

              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: const Color(0xFF2E7D32).withOpacity(0.12),
                  child: const Icon(Icons.person, color: Color(0xFF2E7D32)),
                ),
                title: Text(
                  farmerName,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(
                  lastMessage.isEmpty ? 'Tap to start replying' : lastMessage,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ExpertChatScreen(
                        chatRoomId: roomId,
                        farmerName: farmerName,
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
