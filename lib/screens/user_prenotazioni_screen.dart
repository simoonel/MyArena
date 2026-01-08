import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../model/prenotazione.dart';
import '../widget/prenotazione_widget.dart';

class UserPrenotazioniScreen extends StatefulWidget {
  const UserPrenotazioniScreen({super.key});

  @override
  State<UserPrenotazioniScreen> createState() => _UserPrenotazioniScreenState();
}

class _UserPrenotazioniScreenState extends State<UserPrenotazioniScreen> {
  int _segmentIndex = 0;

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return const Center(child: Text("Utente non loggato"));
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          const Text(
            "Le mie prenotazioni",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          
          Padding(
            padding: const EdgeInsets.all(16),
            child: AdaptiveSegmentedControl(
              labels: const ["Future", "Passate"],
              selectedIndex: _segmentIndex,
              onValueChanged: (index) {
                setState(() {
                  _segmentIndex = index;
                });
              },
            ),
          ),

          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collectionGroup('prenotazioni')
                  .where('userId', isEqualTo: user.uid)
                  .snapshots(),
              builder: (context, snapshot) {
                
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator.adaptive());
                }

                if (snapshot.hasError) {
                  return Center(child: Text("Errore: ${snapshot.error}"));
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return const Center(child: Text("Nessuna prenotazione trovata"));
                }

                final docs = snapshot.data!.docs;
                final now = DateTime.now();

                // -----------------------------------------------------------
                // 🧹 1. PULIZIA DATI (Filtro Anti-Duplicati)
                // -----------------------------------------------------------
                final cleanDocs = docs.where((doc) {
                  // Se il percorso contiene "campi", è il NUOVO sistema (Corretto).
                  // Se non lo contiene, è il VECCHIO sistema (da nascondere).
                  return doc.reference.path.contains('campi');
                }).toList();

                if (cleanDocs.isEmpty) {
                   // Se dopo aver pulito non rimane nulla, avvisa l'utente
                   // (Significa che avevi solo prenotazioni vecchie)
                   return const Center(child: Text("Nessuna prenotazione valida trovata."));
                }

                // 2. Mappatura Oggetti
                final mappedList = cleanDocs.map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final p = Prenotazione(
                    id: doc.id,
                    campoId: data['campoId'] ?? '',
                    campoNome: data['campoNome'] ?? 'Campo sconosciuto',
                    userId: data['userId'],
                    start: (data['start'] as Timestamp).toDate(),
                    end: (data['end'] as Timestamp).toDate(),
                  );
                  return {'prenotazione': p, 'docReference': doc.reference};
                }).toList();

                // 3. Ordinamento (Dalla più recente)
                mappedList.sort((a, b) {
                  final pA = a['prenotazione'] as Prenotazione;
                  final pB = b['prenotazione'] as Prenotazione;
                  return pB.start.compareTo(pA.start); 
                });

                // 4. Filtro Temporale (Future/Passate)
                final filteredList = _segmentIndex == 0
                    ? mappedList.where((item) => (item['prenotazione'] as Prenotazione).start.isAfter(now)).toList()
                    : mappedList.where((item) => (item['prenotazione'] as Prenotazione).start.isBefore(now)).toList();

                if (filteredList.isEmpty) {
                  return const Center(child: Text("Nessuna prenotazione in questa sezione"));
                }

                return ListView.builder(
                  padding: const EdgeInsets.only(bottom: 40),
                  itemCount: filteredList.length,
                  itemBuilder: (context, index) {
                    final item = filteredList[index];
                    final prenotazione = item['prenotazione'] as Prenotazione;
                    final reference = item['docReference'] as DocumentReference; 

                    return Dismissible(
                      key: ValueKey(prenotazione.id),
                      direction: DismissDirection.endToStart,
                      background: Container(
                        color: Colors.red,
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        child: const Icon(Icons.delete, color: Colors.white),
                      ),
                      confirmDismiss: (direction) async {
                        return await showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Cancellare prenotazione?"),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(false),
                                child: const Text("No"),
                              ),
                              TextButton(
                                onPressed: () => Navigator.of(ctx).pop(true),
                                child: const Text("Sì"),
                              ),
                            ],
                          ),
                        );
                      },
                      onDismissed: (_) async {
                        // Cancellazione
                        await reference.delete();
                        
                        // Cancellazione Inviti
                         final inviti = await FirebaseFirestore.instance
                            .collection('inviti')
                            .where('prenotazioneId', isEqualTo: prenotazione.id)
                            .get();
                        for (var doc in inviti.docs) {
                          await doc.reference.delete();
                        }
                      },
                      child: PrenotazioneWidget(prenotazione: prenotazione),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}