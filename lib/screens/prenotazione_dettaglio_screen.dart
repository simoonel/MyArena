import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/prenotazione.dart';

class PrenotazioneDettaglioScreen extends StatefulWidget {
  final Prenotazione prenotazione;

  const PrenotazioneDettaglioScreen({super.key, required this.prenotazione});

  @override
  State<PrenotazioneDettaglioScreen> createState() =>
      _PrenotazioneDettaglioScreenState();
}

class _PrenotazioneDettaglioScreenState
    extends State<PrenotazioneDettaglioScreen> {
  // Non serve più inizializzare _currentPrenotazione in initState
  // La prenderemo in tempo reale dallo Stream.

  @override
  Widget build(BuildContext context) {
    // 🔥 STREAMBUILDER: Ascolta le modifiche al documento in tempo reale
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('campi')
          .doc(widget.prenotazione.campoId)
          .collection('prenotazioni')
          .doc(widget.prenotazione.id)
          .snapshots(),
      builder: (context, snapshot) {
        // 1. Gestione Caricamento o Errori
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const AdaptiveScaffold(
            body: Center(child: CircularProgressIndicator.adaptive()),
          );
        }

        if (snapshot.hasError || !snapshot.hasData || !snapshot.data!.exists) {
          return const AdaptiveScaffold(
            body: Center(child: Text("Errore: Prenotazione non trovata.")),
          );
        }

        // 2. Ricostruiamo l'oggetto Prenotazione dai dati freschi del DB
        final data = snapshot.data!.data() as Map<String, dynamic>;

        // Creiamo una prenotazione "live" usando i dati dello stream
        // Manteniamo i dati fissi dal widget (id, campoId) e aggiorniamo quelli dinamici (start, end)
        final livePrenotazione = Prenotazione(
          id: widget.prenotazione.id,
          campoId: widget.prenotazione.campoId,
          campoNome: data['campoNome'] ?? widget.prenotazione.campoNome,
          userId: data['userId'] ?? widget.prenotazione.userId,
          start: (data['start'] as Timestamp).toDate(),
          end: (data['end'] as Timestamp).toDate(),
        );

        // Formattazione Date e Orari per la visualizzazione
        final dataStr = DateFormat('dd/MM/yyyy').format(livePrenotazione.start);
        final oraInizioStr = DateFormat('HH:mm').format(livePrenotazione.start);
        final oraFineStr = DateFormat('HH:mm').format(livePrenotazione.end);

        return AdaptiveScaffold(
          appBar: AdaptiveAppBar(
            title: "Dettaglio Partita",
            actions: [
              AdaptiveAppBarAction(
                onPressed: () =>
                    _mostraDialogoModifica(context, livePrenotazione),
                iosSymbol: 'pencil',
              ),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Padding(padding: const EdgeInsets.all(20.0)),
                SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- CARD DETTAGLI ---
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            children: [
                              ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.stadium,
                                    size: 30,
                                    color: Colors.green,
                                  ),
                                ),
                                title: Text(
                                  livePrenotazione.campoNome,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                                subtitle: const Text("Campo prenotato"),
                              ),
                              const Divider(),
                              const SizedBox(height: 10),
                              _infoRow(Icons.calendar_today, "Data", dataStr),
                              const SizedBox(height: 10),
                              _infoRow(
                                Icons.access_time,
                                "Orario",
                                "$oraInizioStr - $oraFineStr",
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 30),

                      // --- SEZIONE MATCHMAKING ---
                      const Text(
                        "Gestione Squadra",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Text(
                        "Invita giocatori o chiudi le iscrizioni.",
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 15),

                      // 1. TASTO TROVA GIOCATORI
                      SizedBox(
                        width: double.infinity,
                        child: AdaptiveButton.child(
                          // Passiamo la prenotazione aggiornata
                          onPressed: () => _mostraGiocatoriDisponibili(
                            context,
                            livePrenotazione,
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.person_search),
                              SizedBox(width: 10),
                              Text("Trova Giocatori Disponibili"),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),

                      // 2. TASTO CHIUDI ISCRIZIONI
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.red.shade50,
                            foregroundColor: Colors.red,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () =>
                              _confermaChiusura(context, livePrenotazione),
                          icon: const Icon(Icons.block),
                          label: const Text(
                            "Partita al Completo (Chiudi Inviti)",
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // Widget helper
  Widget _infoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Colors.grey),
        const SizedBox(width: 10),
        Text("$label: ", style: const TextStyle(fontWeight: FontWeight.bold)),
        Text(value),
      ],
    );
  }

  // --------------------------------------------------------------------------
  // 🔥 LOGICA DI MODIFICA 🔥
  // --------------------------------------------------------------------------

  Future<void> _mostraDialogoModifica(
    BuildContext context,
    Prenotazione current,
  ) async {
    DateTime tempDate = current.start;
    TimeOfDay tempStart = TimeOfDay.fromDateTime(current.start);
    TimeOfDay tempEnd = TimeOfDay.fromDateTime(current.end);

    // Calcoliamo la durata attuale della partita
    final Duration durataPartita = current.end.difference(current.start);

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Modifica Prenotazione"),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Puoi modificare solo data e ora di inizio. La durata rimane invariata.",
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    "Attenzione: Modificando, gli inviti inviati verranno eliminati.",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.orange,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),

                  // 1. Scelta Data
                  ListTile(
                    title: const Text("Data"),
                    subtitle: Text(DateFormat('dd/MM/yyyy').format(tempDate)),
                    trailing: const Icon(
                      Icons.calendar_today,
                      color: Colors.blue,
                    ),
                    onTap: () async {
                      final d = await showDatePicker(
                        context: context,
                        initialDate: tempDate,
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (d != null) setStateDialog(() => tempDate = d);
                    },
                  ),

                  // 2. Scelta Ora Inizio (Aggiorna automaticamente la fine)
                  ListTile(
                    title: const Text("Ora Inizio"),
                    subtitle: Text(tempStart.format(context)),
                    trailing: const Icon(
                      Icons.access_time,
                      color: Colors.green,
                    ),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: tempStart,
                      );

                      if (t != null) {
                        setStateDialog(() {
                          tempStart = t;

                          // 🔥 CALCOLO AUTOMATICO ORA FINE
                          final tempStartDT = DateTime(
                            2022,
                            1,
                            1,
                            t.hour,
                            t.minute,
                          );
                          final tempEndDT = tempStartDT.add(durataPartita);
                          tempEnd = TimeOfDay.fromDateTime(tempEndDT);
                        });
                      }
                    },
                  ),

                  // 3. Ora Fine (SOLO LETTURA)
                  ListTile(
                    enabled: false,
                    title: const Text("Ora Fine (Automatico)"),
                    subtitle: Text(tempEnd.format(context)),
                    trailing: const Icon(Icons.lock_clock, color: Colors.grey),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Annulla"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    Navigator.pop(context); // Chiudi dialog
                    await _eseguiModifica(
                      current,
                      tempDate,
                      tempStart,
                      tempEnd,
                    );
                  },
                  child: const Text("Salva Modifiche"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Future<void> _eseguiModifica(
    Prenotazione current,
    DateTime date,
    TimeOfDay start,
    TimeOfDay end,
  ) async {
    final newStart = DateTime(
      date.year,
      date.month,
      date.day,
      start.hour,
      start.minute,
    );
    final newEnd = DateTime(
      date.year,
      date.month,
      date.day,
      end.hour,
      end.minute,
    );

    if (newEnd.isBefore(newStart)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("L'orario di fine deve essere dopo l'inizio!"),
        ),
      );
      return;
    }

    try {
      // 2. CONTROLLO CONFLITTI (Sotto-Collezione Corretta)
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await FirebaseFirestore.instance
          .collection('campi')
          .doc(current.campoId)
          .collection('prenotazioni')
          .where(
            'start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
          )
          .where('start', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      bool conflict = false;
      for (var doc in snapshot.docs) {
        if (doc.id == current.id) continue; // Salta se stessa

        final data = doc.data();
        final existingStart = (data['start'] as Timestamp).toDate();
        final existingEnd = (data['end'] as Timestamp).toDate();

        if (newStart.isBefore(existingEnd) && newEnd.isAfter(existingStart)) {
          conflict = true;
          break;
        }
      }

      if (conflict) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Impossibile modificare: Orario già occupato da un'altra partita.",
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }

      // 3. AGGIORNAMENTO SU FIREBASE
      await FirebaseFirestore.instance
          .collection('campi')
          .doc(current.campoId)
          .collection('prenotazioni')
          .doc(current.id)
          .update({
            'start': Timestamp.fromDate(newStart),
            'end': Timestamp.fromDate(newEnd),
          });

      // 3.1 PULIZIA INVITI VECCHI
      final invitiSnapshot = await FirebaseFirestore.instance
          .collection('inviti')
          .where('prenotazioneId', isEqualTo: current.id)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (var doc in invitiSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();

      // ✅ NON SERVE PIÙ SETSTATE MANUALE!
      // Lo StreamBuilder rileverà la modifica al DB e aggiornerà la UI automaticamente.

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Orario modificato e vecchi inviti eliminati."),
          ),
        );
      }
    } catch (e) {
      print("ERRORE MODIFICA: $e");
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Errore: $e")));
      }
    }
  }

  // --------------------------------------------------------------------------
  // LOGICA CHIUSURA & MATCHMAKING
  // --------------------------------------------------------------------------

  void _confermaChiusura(BuildContext context, Prenotazione current) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Chiudere le iscrizioni?"),
        content: const Text("Tutti gli inviti in attesa verranno annullati."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annulla"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _chiudiInviti(context, current);
            },
            child: const Text(
              "Sì, Chiudi",
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _chiudiInviti(BuildContext context, Prenotazione current) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('inviti')
          .where('prenotazioneId', isEqualTo: current.id)
          .where('stato', isEqualTo: 'pending')
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (var doc in snapshot.docs) {
        batch.update(doc.reference, {'stato': 'closed'});
      }
      await batch.commit();

      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Iscrizioni chiuse!")));
      }
    } catch (e) {
      print("Errore chiusura: $e");
    }
  }

  void _mostraGiocatoriDisponibili(BuildContext context, Prenotazione current) {
    final currentUser = FirebaseAuth.instance.currentUser?.uid;
    final matchStart = DateFormat('HH:mm').format(current.start);
    final matchEnd = DateFormat('HH:mm').format(current.end);

    final startOfDay = DateTime(
      current.start.year,
      current.start.month,
      current.start.day,
    );
    final endOfDay = startOfDay.add(const Duration(days: 1));

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(16),
          height: MediaQuery.of(context).size.height * 0.7,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Giocatori Disponibili",
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              Text(
                "Per la partita del ${DateFormat('dd/MM').format(current.start)} alle $matchStart",
                style: const TextStyle(color: Colors.grey),
              ),
              const Divider(),
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: FirebaseFirestore.instance
                      .collectionGroup('disponibilita')
                      .where(
                        'data',
                        isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
                      )
                      .where('data', isLessThan: Timestamp.fromDate(endOfDay))
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (!snapshot.hasData)
                      return const Center(
                        child: CircularProgressIndicator.adaptive(),
                      );

                    final docs = snapshot.data!.docs;

                    final validi = docs.where((doc) {
                      final data = doc.data() as Map<String, dynamic>;
                      final uid = doc.reference.parent.parent!.id;
                      if (uid == currentUser) return false;
                      final dStart = data['oraInizio'].toString();
                      final dEnd = data['oraFine'].toString();
                      return (dStart.compareTo(matchStart) <= 0) &&
                          (dEnd.compareTo(matchEnd) >= 0);
                    }).toList();

                    if (validi.isEmpty)
                      return const Center(
                        child: Text("Nessun giocatore disponibile."),
                      );

                    return ListView.builder(
                      itemCount: validi.length,
                      itemBuilder: (context, index) {
                        final doc = validi[index];
                        final data = doc.data() as Map<String, dynamic>;
                        final uid = doc.reference.parent.parent!.id;

                        return ListTile(
                          leading: const CircleAvatar(
                            child: Icon(Icons.person),
                          ),
                          title: Text("Giocatore (${data['sport']})"),
                          subtitle: Text(
                            "${data['oraInizio']} - ${data['oraFine']}",
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.send),
                            onPressed: () =>
                                _mostraSceltaDurataEInvia(context, uid, {
                                  'prenotazioneId': current.id,
                                  'campoNome': current.campoNome,
                                  'dataPartita': DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(current.start),
                                  'oraInizio': matchStart,
                                }),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _mostraSceltaDurataEInvia(
    BuildContext context,
    String giocatoreId,
    Map<String, dynamic> dati,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text("Scadenza invito"),
        children: [
          _opzioneDurata(ctx, "15 Minuti", 15, giocatoreId, dati),
          _opzioneDurata(ctx, "30 Minuti", 30, giocatoreId, dati),
          _opzioneDurata(ctx, "1 Ora", 60, giocatoreId, dati),
        ],
      ),
    );
  }

  Widget _opzioneDurata(
    BuildContext ctx,
    String text,
    int min,
    String uid,
    Map<String, dynamic> dati,
  ) {
    return SimpleDialogOption(
      onPressed: () async {
        Navigator.pop(ctx);
        final scadenza = DateTime.now().add(Duration(minutes: min));
        try {
          await FirebaseFirestore.instance.collection('inviti').add({
            'fromUserId': FirebaseAuth.instance.currentUser!.uid,
            'toUserId': uid,
            'prenotazioneId': dati['prenotazioneId'],
            'campoNome': dati['campoNome'],
            'dataPartita': dati['dataPartita'],
            'oraInizio': dati['oraInizio'],
            'scadenza': Timestamp.fromDate(scadenza),
            'stato': 'pending',
            'timestamp': FieldValue.serverTimestamp(),
          });
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text("Invito inviato (Scade tra $min min)")),
            );
          }
        } catch (e) {
          print("Errore invio: $e");
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        child: Text(text, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
