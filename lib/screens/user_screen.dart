import 'dart:convert'; // Import per base64Decode
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prova_dart/screens/InfoUserScreen.dart';
import '../services/auth_service.dart';
import 'inserisci_campo_screen.dart';
import 'inviti_screen.dart';
import 'notifiche_screen.dart';
import '../sheets/alert_dialog.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    AdaptiveCustomAlertDialog.show(
      context: context,
      type: AlertType.confirm,
      message: "Stai effettuando il logout, continuare?",
      actions: [
        AlertAction(
          title: "No",
          style: AlertActionStyle.cancel,
          onPressed: () {},
        ),
        AlertAction(
          title: "Si",
          style: AlertActionStyle.cancel,
          onPressed: () async {
            await AuthService.instance.logout();
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('users')
          .doc(user?.uid)
          .snapshots(),
      builder: (context, userSnap) {
        final userData = userSnap.data?.data() as Map<String, dynamic>?;
        final base64Image = userData?['base64Image'] as String?;

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Column(
            children: [
              const Text(
                "Profilo Utente",
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              StreamBuilder<bool>(
                stream: AuthService.instance.isAdminStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator.adaptive(),
                    );
                  }

                  final isAmmininistratore = snapshot.data ?? false;

                  return SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // 1. INFO UTENTE
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: Colors.grey,
                          backgroundImage: base64Image != null
                              ? MemoryImage(base64Decode(base64Image))
                              : null,
                          child: base64Image == null
                              ? const Icon(
                                  Icons.person,
                                  size: 40,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          user?.email ?? "Utente",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 30),

                        // 2. LOGICA AMMINISTRATORE
                        if (isAmmininistratore)
                          _buildAdminPanel(context)
                        else
                          _buildBecomeAdminCard(context),

                        const SizedBox(height: 20),
                        // 3. TASTO MODIFICA DATI UTENTE
                        _buildInfoUserCard(context),

                        const SizedBox(height: 20),

                        // 4. TASTO INVITI
                        _buildInvitiCard(context),

                        const SizedBox(height: 20), // Spazio tra i tasti
                        // 5. NUOVO TASTO NOTIFICHE (Aggiunto qui)
                        _buildNotificheCard(context),

                        const SizedBox(height: 20),

                        AdaptiveButton(
                          onPressed: () => _logout(context),
                          label: "Esci",
                          style: AdaptiveButtonStyle.filled,
                          color: Colors.red,
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  // --- WIDGET ESISTENTI ---

  Widget _buildAdminPanel(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.green.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified, color: Colors.green),
              SizedBox(width: 8),
              Text(
                "Sei un amministratore",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AdaptiveButton.child(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InserisciCampo()),
              );
            },
            child: const Text("Inserisci Nuovo Campo"),
          ),
        ],
      ),
    );
  }

  Widget _buildBecomeAdminCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Column(
        children: [
          const Text(
            "Hai un centro sportivo?",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            "Diventa amministratore per inserire i tuoi campi!",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),
          AdaptiveButton.child(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InserisciCampo()),
              );
            },
            child: const Text("Inserisci un campo e diventa admin!"),
          ),
        ],
      ),
    );
  }

  // --- WIDGET INFO DATI UTENTE ---

  Widget _buildInfoUserCard(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InfoUserScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                const Icon(Icons.account_circle, color: Colors.blue, size: 28),
                const SizedBox(width: 20),
                const Expanded(
                  child: Text(
                    "Dati Utente",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.grey),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- WIDGET INVITI CON BADGE (AGGIORNATO) ---
  Widget _buildInvitiCard(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const InvitiScreen()),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            child: Row(
              children: [
                const Icon(Icons.mail, color: Colors.blue, size: 28),
                const SizedBox(width: 20),
                const Expanded(
                  child: Text(
                    "Inviti Partite",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),

                // STREAM PER IL PALLINO ROSSO (BADGE INVITI)
                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection(
                        'inviti',
                      ) // La collezione dove sono gli inviti
                      .where('toUserId', isEqualTo: uid) // Solo quelli per me
                      .where(
                        'stato',
                        isEqualTo: 'pending',
                      ) // Solo quelli in attesa
                      .snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;

                    // Se non ci sono inviti in attesa, mostra la freccia
                    if (count == 0) {
                      return const Icon(
                        Icons.chevron_right,
                        color: Colors.grey,
                      );
                    }

                    // Se ci sono inviti, mostra il pallino rosso
                    return Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        "$count",
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- NUOVO WIDGET NOTIFICHE CON BADGE ---
  Widget _buildNotificheCard(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser?.uid;

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificheScreen()),
            );
          },
          child: StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('users')
                .doc(uid)
                .collection('notifiche')
                .where('letta', isEqualTo: false)
                .snapshots(),
            builder: (context, snapshot) {
              final count = snapshot.data?.docs.length ?? 0;
              final hasNotifications = count > 0;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 15,
                ),
                child: Row(
                  children: [
                    Icon(
                      hasNotifications
                          ? Icons.notifications_active
                          : Icons.notifications,
                      color: Colors.orange,
                      size: 28,
                    ),
                    const SizedBox(width: 20),
                    const Expanded(
                      child: Text(
                        "Le mie Notifiche",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),

                    if (!hasNotifications)
                      const Icon(Icons.chevron_right, color: Colors.grey)
                    else
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          "$count",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
