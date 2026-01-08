import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:prova_dart/screens/InfoUserScreen.dart';
import 'package:prova_dart/screens/gestione_campi_screen.dart';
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
          style: AlertActionStyle.destructive,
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
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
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
            
                          const SizedBox(height: 20),
                          // 5. TASTO NOTIFICHE
                          _buildNotificheCard(context),
            
                          const SizedBox(height: 20),
                          
            
                          AdaptiveButton(
                            onPressed: () => _logout(context),
                            label: "Esci",
                            style: AdaptiveButtonStyle.filled,
                            color: Colors.red,
                          ),
                          Padding(padding: EdgeInsets.only(bottom: 40)),
                        ],
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- WIDGET AMMINISTRATORE (CORRETTO) ---

  Widget _buildAdminPanel(BuildContext context) {
    return Container(
      // clipBehavior serve a non far uscire l'effetto onda dai bordi arrotondati
      clipBehavior: Clip.hardEdge,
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
                "Pannello Amministratore",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                  fontSize: 16,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Tasto 1: Inserisci
          _buildAdminOptionRow(
            context,
            icon: Icons.add_circle_outline,
            title: "Inserisci Nuovo Campo",
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InserisciCampo()),
              );
            },
          ),
          
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),

          // Tasto 2: Gestisci (Modifica/Elimina)
          _buildAdminOptionRow(
            context,
            icon: Icons.edit_location_alt_outlined,
            title: "I miei campi",
            subtitle: "Modifica o elimina i tuoi centri",
            onTap: () {
               Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const GestioneCampiScreen()),
              );
            },
          ),
        ],
      ),
    );
  }
  
  // Helper per le righe del pannello admin (CORRETTO CON MATERIAL)
  Widget _buildAdminOptionRow(BuildContext context, {required IconData icon, required String title, String? subtitle, required VoidCallback onTap}) {
    // FIX: InkWell deve stare dentro un Material widget per funzionare
    return Material(
      color: Colors.transparent, 
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: Colors.green),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    if(subtitle != null)
                       Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }

  // --- ALTRI WIDGET ---
  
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

                StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collection('inviti')
                      .where('toUserId', isEqualTo: uid)
                      .where('stato', isEqualTo: 'pending')
                      .snapshots(),
                  builder: (context, snapshot) {
                    final count = snapshot.data?.docs.length ?? 0;
                    if (count == 0) {
                      return const Icon(Icons.chevron_right, color: Colors.grey);
                    }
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
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                child: Row(
                  children: [
                    Icon(
                      hasNotifications ? Icons.notifications_active : Icons.notifications,
                      color: Colors.orange,
                      size: 28,
                    ),
                    const SizedBox(width: 20),
                    const Expanded(
                      child: Text(
                        "Le mie Notifiche",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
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