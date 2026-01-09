import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prova_dart/sheets/alert_dialog.dart';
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
              labels: const ["Future", "Passate", "Inviti"],
              selectedIndex: _segmentIndex,
              onValueChanged: (index) {
                setState(() {
                  _segmentIndex = index;
                });
              },
            ),
          ),

          Expanded(
            child: _segmentIndex == 2
                ? _buildInvitiList(user.uid)
                : _buildPrenotazioniList(user.uid),
          ),
        ],
      ),
    );
  }

  //lista prenotazioni proprie (Future/Passate) + inviti passati nella sezione Passate
  Widget _buildPrenotazioniList(String userId) {
    final now = DateTime.now();

    // Per la sezione "Passate" (index 1), combiniamo prenotazioni e inviti passati
    if (_segmentIndex == 1) {
      return _buildPrenotazioniEInvitiPassati(userId, now);
    }

    // Per la sezione "Future" (index 0), solo prenotazioni future
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collectionGroup('prenotazioni')
          .where('userId', isEqualTo: userId)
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

        // Pulizia dati
        final cleanDocs = docs.where((doc) {
          return doc.reference.path.contains('campi');
        }).toList();

        if (cleanDocs.isEmpty) {
          return const Center(
            child: Text("Nessuna prenotazione valida trovata."),
          );
        }

        // Mappatura Oggetti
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
          return {
            'prenotazione': p,
            'docReference': doc.reference,
            'isInvito': false,
          };
        }).toList();

        // Filtro solo future
        final filteredList = mappedList
            .where(
              (item) =>
                  (item['prenotazione'] as Prenotazione).start.isAfter(now),
            )
            .toList();

        // Ordinamento
        filteredList.sort((a, b) {
          final pA = a['prenotazione'] as Prenotazione;
          final pB = b['prenotazione'] as Prenotazione;
          return pA.start.compareTo(pB.start);
        });

        if (filteredList.isEmpty) {
          return const Center(child: Text("Nessuna prenotazione futura"));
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
                AdaptiveCustomAlertDialog.show(
                  context: context,
                  type: AlertType.confirm,
                  message: "Cancellare prenotazione?",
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
                        await reference.delete();
                        final inviti = await FirebaseFirestore.instance
                            .collection('inviti')
                            .where('prenotazioneId', isEqualTo: prenotazione.id)
                            .get();
                        for (var doc in inviti.docs) {
                          await doc.reference.delete();
                        }
                      },
                    ),
                  ],
                );
              },
                // return await showDialog(
                //   context: context,
                //   builder: (ctx) => AlertDialog(
                //     title: const Text("Cancellare prenotazione?"),
                //     actions: [
                //       TextButton(
                //         onPressed: () => Navigator.of(ctx).pop(false),
                //         child: const Text("No"),
                //       ),
                //       TextButton(
                //         onPressed: () => Navigator.of(ctx).pop(true),
                //         child: const Text("Sì"),
                //       ),
                //     ],
                //   ),
                // );
              // },
              // onDismissed: (_) async {
              //   await reference.delete();
              //   final inviti = await FirebaseFirestore.instance
              //       .collection('inviti')
              //       .where('prenotazioneId', isEqualTo: prenotazione.id)
              //       .get();
              //   for (var doc in inviti.docs) {
              //     await doc.reference.delete();
              //   }
              // },
              child: PrenotazioneWidget(prenotazione: prenotazione),
            );
          },
        );
      },
    );
  }

  // Combina prenotazioni passate + inviti accettati passati
  Widget _buildPrenotazioniEInvitiPassati(String userId, DateTime now) {
    return StreamBuilder<List<QuerySnapshot>>(
      stream: _combineStreams(userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Errore: ${snapshot.error}"));
        }

        final prenotazioniDocs = snapshot.data?[0].docs ?? [];
        final invitiDocs = snapshot.data?[1].docs ?? [];

        // Mappa prenotazioni passate
        final prenotazioniPassate = prenotazioniDocs
            .where((doc) => doc.reference.path.contains('campi'))
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final start = (data['start'] as Timestamp).toDate();
              if (start.isAfter(now)) return null;

              return {
                'prenotazione': Prenotazione(
                  id: doc.id,
                  campoId: data['campoId'] ?? '',
                  campoNome: data['campoNome'] ?? 'Campo sconosciuto',
                  userId: data['userId'],
                  start: start,
                  end: (data['end'] as Timestamp).toDate(),
                ),
                'docReference': doc.reference,
                'isInvito': false,
              };
            })
            .whereType<Map<String, dynamic>>()
            .toList();

        // Mappa inviti accettati passati
        final invitiPassati = invitiDocs
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final startDate = _parseInvitoDate(data);
              if (startDate.isAfter(now)) return null;

              return {
                'prenotazione': Prenotazione(
                  id: data['prenotazioneId'] ?? doc.id,
                  campoId: data['campoId'] ?? '',
                  campoNome: data['campoNome'] ?? 'Campo sconosciuto',
                  userId: data['fromUserId'] ?? '',
                  start: startDate,
                  end: startDate.add(const Duration(hours: 1)),
                ),
                'docReference': null,
                'isInvito': true,
              };
            })
            .whereType<Map<String, dynamic>>()
            .toList();

        // Combina e ordina
        final allPassate = [...prenotazioniPassate, ...invitiPassati];
        allPassate.sort((a, b) {
          final pA = a['prenotazione'] as Prenotazione;
          final pB = b['prenotazione'] as Prenotazione;
          return pB.start.compareTo(pA.start);
        });

        if (allPassate.isEmpty) {
          return const Center(child: Text("Nessuna prenotazione passata"));
        }

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 40),
          itemCount: allPassate.length,
          itemBuilder: (context, index) {
            final item = allPassate[index];
            final prenotazione = item['prenotazione'] as Prenotazione;
            final isInvito = item['isInvito'] as bool;

            return PrenotazioneWidget(
              prenotazione: prenotazione,
              isInvito: isInvito,
            );
          },
        );
      },
    );
  }

  // Helper per combinare gli stream
  Stream<List<QuerySnapshot>> _combineStreams(String userId) {
    final prenotazioniStream = FirebaseFirestore.instance
        .collectionGroup('prenotazioni')
        .where('userId', isEqualTo: userId)
        .snapshots();

    final invitiStream = FirebaseFirestore.instance
        .collection('inviti')
        .where('toUserId', isEqualTo: userId)
        .where('stato', isEqualTo: 'accepted')
        .snapshots();

    return prenotazioniStream.asyncMap((prenotazioni) async {
      final inviti = await invitiStream.first;
      return [prenotazioni, inviti];
    });
  }

  //lista inviti accettati
  Widget _buildInvitiList(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('inviti')
          .where('toUserId', isEqualTo: userId)
          .where('stato', isEqualTo: 'accepted')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator.adaptive());
        }

        if (snapshot.hasError) {
          return Center(child: Text("Errore: ${snapshot.error}"));
        }

        final docs = snapshot.data?.docs ?? [];

        if (docs.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mail_outline, size: 50, color: Colors.grey),
                SizedBox(height: 10),
                Text(
                  "Nessun invito accettato",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // Mappatura inviti -> Prenotazioni (solo futuri)
        final now = DateTime.now();
        final mappedInviti = docs
            .map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final startDate = _parseInvitoDate(data);

              // Filtra solo inviti futuri (quelli passati sono in "Passate")
              if (startDate.isBefore(now)) return null;

              return Prenotazione(
                id: data['prenotazioneId'] ?? doc.id,
                campoId: data['campoId'] ?? '',
                campoNome: data['campoNome'] ?? 'Campo sconosciuto',
                userId: data['fromUserId'] ?? '',
                start: startDate,
                end: startDate.add(const Duration(hours: 1)),
              );
            })
            .whereType<Prenotazione>()
            .toList();

        if (mappedInviti.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.mail_outline, size: 50, color: Colors.grey),
                SizedBox(height: 10),
                Text(
                  "Nessun invito in programma",
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          );
        }

        // Ordina per data (più prossimi prima)
        mappedInviti.sort((a, b) => a.start.compareTo(b.start));

        return ListView.builder(
          padding: const EdgeInsets.only(bottom: 40),
          itemCount: mappedInviti.length,
          itemBuilder: (context, index) {
            final prenotazione = mappedInviti[index];
            return PrenotazioneWidget(
              prenotazione: prenotazione,
              isInvito: true,
            );
          },
        );
      },
    );
  }

  // Parsing data invito
  DateTime _parseInvitoDate(Map<String, dynamic> data) {
    try {
      final dateFormat = DateFormat('dd/MM/yyyy');
      final dataPartita = dateFormat.parse(data['dataPartita'] ?? '');
      final oraParts = (data['oraInizio'] as String? ?? '00:00').split(':');
      final oraInizio = int.tryParse(oraParts[0]) ?? 0;
      final minInizio =
          int.tryParse(oraParts.length > 1 ? oraParts[1] : '0') ?? 0;

      return DateTime(
        dataPartita.year,
        dataPartita.month,
        dataPartita.day,
        oraInizio,
        minInizio,
      );
    } catch (e) {
      return DateTime.now();
    }
  }
}
