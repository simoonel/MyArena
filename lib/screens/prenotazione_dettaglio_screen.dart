import 'dart:io';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:prova_dart/controllers/app_theme.dart';
import '../model/prenotazione.dart';
import 'modifica_prenotazione_screen.dart';
import '../sheets/alert_dialog.dart';

class PrenotazioneDettaglioScreen extends StatefulWidget {
  final Prenotazione prenotazione;

  const PrenotazioneDettaglioScreen({super.key, required this.prenotazione});

  @override
  State<PrenotazioneDettaglioScreen> createState() =>
      _PrenotazioneDettaglioScreenState();
}

class _PrenotazioneDettaglioScreenState
    extends State<PrenotazioneDettaglioScreen> {
  
  // Formatta il nome dello sport per la visualizzazione
  String? _formattaNomeSport(String? raw) {
    if (raw == null) return null;
    final lower = raw.toLowerCase().trim();
    
    // Mapping specifici
    if (lower == 'calcio_5' || lower == 'calcio 5') {
      return 'Calcio a 5';
    }
    if (lower == 'calcio a 5') {
      return 'Calcio a 5';
    }
    
    // Per altri sport, capitalizza la prima lettera
    if (raw.isNotEmpty) {
      return raw[0].toUpperCase() + raw.substring(1);
    }
    return raw;
  }

  @override
  Widget build(BuildContext context) {
    // ascolta le modifiche al documento in tempo reale
    return StreamBuilder<DocumentSnapshot>(
      stream: FirebaseFirestore.instance
          .collection('campi')
          .doc(widget.prenotazione.campoId)
          .collection('prenotazioni')
          .doc(widget.prenotazione.id)
          .snapshots(),
      builder: (context, snapshot) {
        //Gestione Caricamento o Errori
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

        //ricostruisce l'oggetto Prenotazione dai dati del DB
        final data = snapshot.data!.data() as Map<String, dynamic>;

        // Crea una nuova istanza di Prenotazione con i dati aggiornati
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
                icon: Icons.edit,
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

                      //TASTO TROVA GIOCATORI
                      SizedBox(
                        width: double.infinity,
                        child: AdaptiveButton.child(
                          //passo la prenotazione aggiornata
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

                      //TASTO CHIUDI ISCRIZIONI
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

  //LOGICA MODIFICA
  void _mostraDialogoModifica(BuildContext context, Prenotazione current) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ModificaPrenotazioneScreen(prenotazione: current),
      ),
    );
  }

  //LOGICA CHIUSURA & MATCHMAKING
  void _confermaChiusura(BuildContext context, Prenotazione current) {
    AdaptiveCustomAlertDialog.show(
      context: context,
      type: AlertType.confirm,
      title: "Chiudere le iscrizioni?",
      message: "Tutti gli inviti in attesa verranno annullati.",
      actions: [
        AlertAction(
          title: "No",
          style: AlertActionStyle.destructive,
          onPressed: () {},
        ),
        AlertAction(
          title: "Si",
          style: AlertActionStyle.cancel,
          onPressed: () {
            Navigator.pop(context);
            _chiudiInviti(context, current);
          },
        ),
      ],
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
        AdaptiveCustomAlertDialog.show(
          context: context,
          type: AlertType.warning,
          message: "Iscrizioni chiuse!",
        );
      }
    } catch (e) {
      print("Errore chiusura: $e");
    }
  }

  //MOSTRA GIOCATORI & INVITO
  void _mostraGiocatoriDisponibili(
    BuildContext context,
    Prenotazione current,
  ) async {
    final currentUser = FirebaseAuth.instance.currentUser?.uid;
    final matchStart = DateFormat('HH:mm').format(current.start);
    final matchEnd = DateFormat('HH:mm').format(current.end);

    final startOfDay = DateTime(
      current.start.year,
      current.start.month,
      current.start.day,
    );
    final endOfDay = startOfDay.add(const Duration(days: 1));

    // Recupera la tipologia (sport) del campo
    String? tipologiaCampo;
    try {
      final campoDoc = await FirebaseFirestore.instance
          .collection('campi')
          .doc(current.campoId)
          .get();
      if (campoDoc.exists) {
        final campoData = campoDoc.data();
        final rawTipologia = campoData?['tipologia'] ?? campoData?['sport'];
        // Formatta il nome dello sport per la visualizzazione
        tipologiaCampo = _formattaNomeSport(rawTipologia);
      }
    } catch (e) {
      print("Errore recupero tipologia campo: $e");
    }

    if (!context.mounted) return;

    // Funzione per costruire il contenuto del popup (condivisa tra iOS e Android)
    Widget buildSheetContent(BuildContext ctx) {
      return Column(
        children: [
          // Drag handle
          Container(
            margin: const EdgeInsets.only(top: 12, bottom: 8),
            width: 40,
            height: 5,
            decoration: BoxDecoration(
              color: Colors.grey.shade400,
              borderRadius: BorderRadius.circular(2.5),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Giocatori Disponibili",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.sheetTextColor(ctx),
                        ),
                      ),
                      Text(
                        "Per ${tipologiaCampo ?? 'la partita'} del ${DateFormat('dd/MM').format(current.start)} alle $matchStart",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(ctx),
                  icon: Icon(
                    Platform.isIOS 
                        ? CupertinoIcons.xmark_circle_fill 
                        : Icons.close,
                    size: 28,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          const Divider(),

          // Lista giocatori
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
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator.adaptive(),
                  );
                }

                final docs = snapshot.data!.docs;

                final validi = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  final uid = doc.reference.parent.parent!.id;
                  if (uid == currentUser) return false;

                  // Filtro per sport
                  String normalizzaSport(String? s) {
                    if (s == null) return '';
                    return s
                        .toLowerCase()
                        .replaceAll('_', ' ')
                        .replaceAll(' a ', ' ')
                        .replaceAll('  ', ' ')
                        .trim();
                  }

                  final sportNorm = normalizzaSport(data['sport']?.toString());
                  final tipologiaNorm = normalizzaSport(tipologiaCampo);

                  if (tipologiaNorm.isNotEmpty &&
                      sportNorm.isNotEmpty &&
                      sportNorm != tipologiaNorm) {
                    return false;
                  }

                  final dStart = data['oraInizio'].toString();
                  final dEnd = data['oraFine'].toString();
                  return (dStart.compareTo(matchStart) <= 0) &&
                      (dEnd.compareTo(matchEnd) >= 0);
                }).toList();

                if (validi.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_search,
                          size: 50,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          child: Text(
                            tipologiaCampo != null
                                ? "Nessun giocatore disponibile per $tipologiaCampo."
                                : "Nessun giocatore disponibile.",
                            style: TextStyle(color: Colors.grey.shade500),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: validi.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final doc = validi[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final uid = doc.reference.parent.parent!.id;

                    return Container(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          // Avatar
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              color: AppTheme.CardColor(ctx),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.person,
                              color: AppTheme.sheetTextColor(ctx),
                            ),
                          ),
                          const SizedBox(width: 12),
                          // Info
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Giocatore (${data['sport']})",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: AppTheme.sheetTextColor(ctx),
                                  ),
                                ),
                                Text(
                                  "${data['oraInizio']} - ${data['oraFine']}",
                                  style: const TextStyle(
                                    color: Colors.grey,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Send button
                          IconButton(
                            onPressed: () =>
                                _mostraSceltaDurataEInvia(context, uid, {
                                  'prenotazioneId': current.id,
                                  'campoId': current.campoId,
                                  'campoNome': current.campoNome,
                                  'dataPartita': DateFormat('dd/MM/yyyy')
                                      .format(current.start),
                                  'oraInizio': matchStart,
                                }),
                            icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.teal.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Platform.isIOS 
                                    ? CupertinoIcons.paperplane_fill 
                                    : Icons.send,
                                color: AppColors.teal,
                                size: 20,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      );
    }

    // Mostra il popup appropriato per la piattaforma
    if (Platform.isIOS) {
      showCupertinoModalPopup(
        context: context,
        builder: (ctx) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: BoxDecoration(
              color: AppTheme.sheetColor(context),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: buildSheetContent(ctx),
          );
        },
      );
    } else {
      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) {
          return Container(
            height: MediaQuery.of(context).size.height * 0.75,
            decoration: BoxDecoration(
              color: Theme.of(context).scaffoldBackgroundColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: buildSheetContent(ctx),
          );
        },
      );
    }
  }

  void _mostraSceltaDurataEInvia(
    BuildContext context,
    String giocatoreId,
    Map<String, dynamic> dati,
  ) {
    showCupertinoModalPopup(
      context: context,
      builder: (ctx) => CupertinoActionSheet(
        title: Text(
          "Scadenza invito",
          style: TextStyle(color: AppTheme.sheetTextColor(context)),
        ),
        message: Text(
          "Quanto tempo ha il giocatore per rispondere?",
          style: TextStyle(color: Colors.grey.shade600),
        ),
        actions: [
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _inviaInvito(context, giocatoreId, dati, 15);
            },
            child: const Text("15 Minuti"),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _inviaInvito(context, giocatoreId, dati, 30);
            },
            child: const Text("30 Minuti"),
          ),
          CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(ctx);
              _inviaInvito(context, giocatoreId, dati, 60);
            },
            child: const Text("1 Ora"),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          isDestructiveAction: true,
          onPressed: () => Navigator.pop(ctx),
          child: const Text("Annulla"),
        ),
      ),
    );
  }

  Future<void> _inviaInvito(
    BuildContext context,
    String giocatoreId,
    Map<String, dynamic> dati,
    int minuti,
  ) async {
    final scadenza = DateTime.now().add(Duration(minutes: minuti));
    try {
      await FirebaseFirestore.instance.collection('inviti').add({
        'fromUserId': FirebaseAuth.instance.currentUser!.uid,
        'toUserId': giocatoreId,
        'prenotazioneId': dati['prenotazioneId'],
        'campoId': dati['campoId'],
        'campoNome': dati['campoNome'],
        'dataPartita': dati['dataPartita'],
        'oraInizio': dati['oraInizio'],
        'scadenza': Timestamp.fromDate(scadenza),
        'stato': 'pending',
        'timestamp': FieldValue.serverTimestamp(),
      });
      if (context.mounted) {
        AdaptiveCustomAlertDialog.show(
          context: context,
          type: AlertType.success,
          message: "Invito inviato (Scade tra $minuti min).",
        );
      }
    } catch (e) {
      print("Errore invio: $e");
    }
  }
}
