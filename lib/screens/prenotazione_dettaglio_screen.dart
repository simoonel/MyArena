import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  late Prenotazione _currentPrenotazione;

  @override
  void initState() {
    super.initState();
    _currentPrenotazione = widget.prenotazione;
  }

  @override
  Widget build(BuildContext context) {
    // Formattazione Date e Orari per la visualizzazione
    final dataStr = DateFormat('dd/MM/yyyy').format(_currentPrenotazione.start);
    final oraInizioStr = DateFormat('HH:mm').format(_currentPrenotazione.start);
    final oraFineStr = DateFormat('HH:mm').format(_currentPrenotazione.end);

    return AdaptiveScaffold(
      // appBar: AdaptiveAppBar(
      //   // title: "Dettaglio Partita",
      //   actions: [
      //     // ✏️ TASTO MODIFICA
      //     AdaptiveAppBarAction(
      //       icon: Icons.edit,
      //       onPressed: () => _mostraDialogoModifica(context),
      //     ),
      //   ],
      // ),
      appBar: const AdaptiveAppBar(title: "Dettaglio Partita",useNativeToolbar: true),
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
                              _currentPrenotazione.campoNome,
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
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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
                      onPressed: () => _mostraGiocatoriDisponibili(context),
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
                      onPressed: () => _confermaChiusura(context),
                      icon: const Icon(Icons.block),
                      label: const Text("Partita al Completo (Chiudi Inviti)"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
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
  // 🔥 LOGICA DI MODIFICA (NUOVA) 🔥
  // --------------------------------------------------------------------------

  Future<void> _mostraDialogoModifica(BuildContext context) async {
    DateTime tempDate = _currentPrenotazione.start;
    TimeOfDay tempStart = TimeOfDay.fromDateTime(_currentPrenotazione.start);
    TimeOfDay tempEnd = TimeOfDay.fromDateTime(_currentPrenotazione.end);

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
                    "Attenzione: Modificando l'orario, gli inviti già inviati verranno eliminati.",
                    style: TextStyle(fontSize: 12, color: Colors.orange),
                  ),
                  const SizedBox(height: 15),

                  // Scelta Data
                  ListTile(
                    title: const Text("Data"),
                    subtitle: Text(DateFormat('dd/MM/yyyy').format(tempDate)),
                    trailing: const Icon(Icons.calendar_today),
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

                  // Scelta Ora Inizio
                  ListTile(
                    title: const Text("Ora Inizio"),
                    subtitle: Text(tempStart.format(context)),
                    trailing: const Icon(Icons.access_time),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: tempStart,
                      );
                      if (t != null) setStateDialog(() => tempStart = t);
                    },
                  ),

                  // Scelta Ora Fine
                  ListTile(
                    title: const Text("Ora Fine"),
                    subtitle: Text(tempEnd.format(context)),
                    trailing: const Icon(Icons.access_time_filled),
                    onTap: () async {
                      final t = await showTimePicker(
                        context: context,
                        initialTime: tempEnd,
                      );
                      if (t != null) setStateDialog(() => tempEnd = t);
                    },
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
                    await _eseguiModifica(tempDate, tempStart, tempEnd);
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
    DateTime date,
    TimeOfDay start,
    TimeOfDay end,
  ) async {
    // 1. Creiamo i nuovi oggetti DateTime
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
      // 2. CONTROLLO CONFLITTI (Garantito!)
      // Scarichiamo le prenotazioni di quel campo per quel giorno
      final startOfDay = DateTime(date.year, date.month, date.day);
      final endOfDay = startOfDay.add(const Duration(days: 1));

      final snapshot = await FirebaseFirestore.instance
          .collection('prenotazioni')
          .where('campoId', isEqualTo: _currentPrenotazione.campoId)
          .where(
            'start',
            isGreaterThanOrEqualTo: Timestamp.fromDate(startOfDay),
          )
          .where('start', isLessThan: Timestamp.fromDate(endOfDay))
          .get();

      bool conflict = false;
      for (var doc in snapshot.docs) {
        if (doc.id == _currentPrenotazione.id)
          continue; // Salta se stessa (sto modificando questa!)

        final data = doc.data();
        final existingStart = (data['start'] as Timestamp).toDate();
        final existingEnd = (data['end'] as Timestamp).toDate();

        // Logica sovrapposizione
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
          .collection('prenotazioni')
          .doc(_currentPrenotazione.id)
          .update({
            'start': Timestamp.fromDate(newStart),
            'end': Timestamp.fromDate(newEnd),
          });

      // 3.1 🔥 PULIZIA INVITI VECCHI (Nuova parte) 🔥
      // Cerchiamo tutti gli inviti collegati a questa prenotazione e li eliminiamo
      final invitiSnapshot = await FirebaseFirestore.instance
          .collection('inviti')
          .where('prenotazioneId', isEqualTo: _currentPrenotazione.id)
          .get();

      final batch = FirebaseFirestore.instance.batch();
      for (var doc in invitiSnapshot.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit(); // Esegue tutte le cancellazioni in un colpo solo

      // 4. Aggiorna UI Locale
      setState(() {
        _currentPrenotazione = Prenotazione(
          id: _currentPrenotazione.id,
          campoId: _currentPrenotazione.campoId,
          campoNome: _currentPrenotazione.campoNome,
          userId: _currentPrenotazione.userId,
          start: newStart,
          end: newEnd,
        );
      });

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Orario modificato e vecchi inviti eliminati."),
          ),
        );
      }
    } catch (e) {
      print(e);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Errore: $e")));
      }
    }
  }

  // --------------------------------------------------------------------------
  // CODICE ESISTENTE (Chiusura Inviti e Matchmaking) - Lascialo uguale
  // --------------------------------------------------------------------------

  void _confermaChiusura(BuildContext context) {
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
              _chiudiInviti(context);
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

  Future<void> _chiudiInviti(BuildContext context) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('inviti')
          .where('prenotazioneId', isEqualTo: _currentPrenotazione.id)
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

  void _mostraGiocatoriDisponibili(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser?.uid;
    final matchStart = DateFormat('HH:mm').format(_currentPrenotazione.start);
    final matchEnd = DateFormat('HH:mm').format(_currentPrenotazione.end);

    final startOfDay = DateTime(
      _currentPrenotazione.start.year,
      _currentPrenotazione.start.month,
      _currentPrenotazione.start.day,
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

                    // Filtro manuale orari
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
                                  'prenotazioneId': _currentPrenotazione.id,
                                  'campoNome': _currentPrenotazione.campoNome,
                                  'dataPartita': DateFormat(
                                    'dd/MM/yyyy',
                                  ).format(_currentPrenotazione.start),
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
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("Invito inviato!")));
      },
      child: Text(text),
    );
  }
}
