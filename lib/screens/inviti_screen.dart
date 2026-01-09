import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prova_dart/controllers/app_theme.dart';
import 'package:prova_dart/sheets/alert_dialog.dart';

class InvitiScreen extends StatelessWidget {
  const InvitiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser?.uid;

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(title: "I miei Inviti"),
      body: Padding(
        padding: const EdgeInsets.only(top: 50),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection('inviti')
              .where('toUserId', isEqualTo: currentUser)
              .where('stato', isEqualTo: 'pending')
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
                    Icon(Icons.mail_outline, size: 60, color: Colors.grey),
                    SizedBox(height: 10),
                    Text(
                      "Nessun invito in attesa.",
                      style: TextStyle(color: Colors.grey),
                    ),
                  ],
                ),
              );
            }

            return ListView.builder(
              itemCount: docs.length,
              itemBuilder: (context, index) {
                final invito = docs[index];
                final data = invito.data() as Map<String, dynamic>;

                //LOGICA SCADENZA
                bool isScaduto = false;
                String tempoRimanente = "";

                if (data['scadenza'] != null) {
                  final scadenza = (data['scadenza'] as Timestamp).toDate();
                  final now = DateTime.now();

                  if (now.isAfter(scadenza)) {
                    isScaduto = true;
                  } else {
                    final diff = scadenza.difference(now);
                    tempoRimanente = "Scade tra ${diff.inMinutes + 1} min";
                  }
                }

                return Card(
                  color: isScaduto
                      ? Colors.grey.shade200
                      : AppTheme.CardColor(context),
                  margin: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  elevation: 2,
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: isScaduto ? Colors.grey : Colors.orange,
                      child: Icon(
                        isScaduto
                            ? Icons.timer_off
                            : Icons.notifications_active,
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      isScaduto
                          ? "Invito Scaduto"
                          : "Partita a ${data['campoNome']}",
                      style: TextStyle(
                        color: isScaduto
                            ? Colors.grey
                            : AppTheme.sheetTextColor(context),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("${data['dataPartita']} ore ${data['oraInizio']}"),
                        if (!isScaduto && tempoRimanente.isNotEmpty)
                          Text(
                            tempoRimanente,
                            style: const TextStyle(
                              color: Colors.red,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.red),
                          onPressed: () {
                            invito.reference.update({'stato': 'declined'});
                          },
                        ),

                        //ACCETTA
                        if (!isScaduto)
                          IconButton(
                            icon: const Icon(Icons.check, color: Colors.green),
                            onPressed: () async {
                              //CONTROLLO SICUREZZA STATO E SCADENZA
                              final freshDoc = await invito.reference.get();
                              final freshData =
                                  freshDoc.data() as Map<String, dynamic>;

                              //Controllo se l'organizzatore ha chiuso l'invito nel frattempo
                              if (freshData['stato'] != 'pending') {
                                if (context.mounted) {
                                  //Feedback diverso se è scaduto o chiuso
                                  String msg = "L'invito non è più valido.";
                                  if (freshData['stato'] == 'closed') {
                                    msg =
                                        "Iscrizioni chiuse dall'organizzatore! Partita completa.";
                                  }
                                  if (freshData['stato'] == 'expired')
                                    msg = "Tempo scaduto!";
                                  AdaptiveCustomAlertDialog.show(
                                    context: context,
                                    type: AlertType.error,
                                    message: msg,
                                  );
                                }
                                return;
                              }

                              //Controllo Scadenza Tempo
                              if (freshData['scadenza'] != null) {
                                final serverScadenza =
                                    (freshData['scadenza'] as Timestamp)
                                        .toDate();
                                if (DateTime.now().isAfter(serverScadenza)) {
                                  if (context.mounted) {
                                    AdaptiveCustomAlertDialog.show(
                                      context: context,
                                      type: AlertType.error,
                                      message: "Tempo scaduto proprio ora!",
                                    );
                                  }
                                  invito.reference.update({'stato': 'expired'});
                                  return;
                                }
                              }

                              //Procedi
                              await _accettaErimuoviDisponibilita(
                                context,
                                invito,
                                currentUser!,
                              );
                            },
                          ),
                      ],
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

  Future<void> _accettaErimuoviDisponibilita(
    BuildContext context,
    DocumentSnapshot invitoDoc,
    String userId,
  ) async {
    final dataInvito = invitoDoc.data() as Map<String, dynamic>;
    final dataPartitaStr = dataInvito['dataPartita'];
    final organizerId = dataInvito['fromUserId'];
    final campoNome = dataInvito['campoNome'];
    final userEmail =
        FirebaseAuth.instance.currentUser?.email ?? "Un giocatore";

    try {
      await invitoDoc.reference.update({'stato': 'accepted'});

      final format = DateFormat("dd/MM/yyyy");
      final datePartita = format.parse(dataPartitaStr);
      final startOfDay = DateTime(
        datePartita.year,
        datePartita.month,
        datePartita.day,
      );
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final querySnapshot = await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('disponibilita')
          .where('data', isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay))
          .where('data', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      for (var doc in querySnapshot.docs) {
        await doc.reference.delete();
      }

      await FirebaseFirestore.instance
          .collection('users')
          .doc(organizerId)
          .collection('notifiche')
          .add({
            'titolo': 'Invito Accettato! ⚽',
            'messaggio':
                '$userEmail ha accettato il tuo invito per la partita al $campoNome.',
            'data': FieldValue.serverTimestamp(),
            'letta': false,
            'tipo': 'invito_accettato',
          });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Invito accettato e notifica inviata all'organizzatore!",
            ),
          ),
        );
      }
    } catch (e) {
      print("Errore: $e");
    }
  }
}
