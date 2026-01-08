import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class NotificheScreen extends StatelessWidget {
  const NotificheScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "Notifiche"),
      body: Padding(
        padding: const EdgeInsets.only(top:50),
        child: StreamBuilder<QuerySnapshot>(
          
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user?.uid)
              .collection('notifiche')
              .orderBy('data', descending: true) // Le più recenti in alto
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator.adaptive());
            }
        
            final docs = snapshot.data?.docs ?? [];
        
            if (docs.isEmpty) {
              return const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Padding(padding: EdgeInsets.only(top: 50)),
                    Icon(Icons.notifications_off, size: 60, color: Colors.grey),
                    SizedBox(height: 10),
                    Text("Nessuna notifica.", style: TextStyle(color: Colors.grey)),
                  ],
                ),
              );
            }
        
            return ListView.builder(
              
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final notifica = docs[index];
                final data = notifica.data() as Map<String, dynamic>;
                final isLetta = data['letta'] ?? false;
        
                // Formattazione data (se presente)
                String dataStr = "";
                if (data['data'] != null) {
                  final dt = (data['data'] as Timestamp).toDate();
                  dataStr = DateFormat('dd/MM HH:mm').format(dt);
                }
        
                return Dismissible(
                  key: Key(notifica.id),
                  onDismissed: (_) {
                    notifica.reference.delete(); // Swipe per cancellare
                  },
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  child: Card(
                    color: isLetta ? const Color.fromARGB(71, 132, 132, 132) : const Color.fromARGB(129, 123, 46, 46), // Evidenzia se non letta
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                    child: ListTile(
                      leading: Icon(
                        Icons.notifications, 
                        color: isLetta ? Colors.grey : const Color.fromARGB(255, 243, 33, 33)
                      ),
                      title: Text(data['titolo'] ?? "Nuova notifica", 
                          style: TextStyle(fontWeight: isLetta ? FontWeight.normal : FontWeight.bold)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(data['messaggio'] ?? ""),
                          const SizedBox(height: 4),
                          Text(dataStr, style: const TextStyle(fontSize: 10, color: Colors.grey)),
                        ],
                      ),
                      onTap: () {
                        // Segna come letta quando ci clicchi
                        if (!isLetta) {
                          notifica.reference.update({'letta': true});
                        }
                      },
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}