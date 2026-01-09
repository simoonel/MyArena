import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../controllers/campo_dettaglio_controller.dart';
import '../controllers/prenotazione_controller.dart';
import '../model/campo.dart';
import '../model/slot.dart';
import '../widget/slot_picker.dart';
import '../sheets/alert_dialog.dart';

class CampoDettaglioScreen extends StatefulWidget {
  final String campoId;

  const CampoDettaglioScreen({super.key, required this.campoId});

  @override
  State<CampoDettaglioScreen> createState() => _CampoDettaglioScreenState();
}

class _CampoDettaglioScreenState extends State<CampoDettaglioScreen> {
  DateTime _selectedDate = DateTime.now();
  Slot? _selectedSlot;

  Campo? _campo;
  bool _loading = true;

  late CampoDettaglioController controller;

  final PrenotazioneController prenotazioneController =
      PrenotazioneController();

  @override
  void initState() {
    super.initState();
    _loadCampo();
  }

  // carica il campo da Firestore usando campoId
  Future<void> _loadCampo() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('campi')
          .doc(widget.campoId)
          .get();

      if (!doc.exists) {
        throw Exception("Campo non trovato");
      }

      final campo = Campo.fromFirestore(doc.data()!, doc.id);

      setState(() {
        _campo = campo;
        controller = CampoDettaglioController(campo: campo);
        _loading = false;
      });
    } catch (e) {
      debugPrint("Errore caricamento campo: $e");
    }
  }

  // selettore data
  Future<void> _pickDate() async {
    final newDate = await controller.pickDate(
      context: context,
      currentDate: _selectedDate,
    );

    if (newDate != null) {
      setState(() {
        _selectedDate = newDate;
        _selectedSlot = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    //caricamento
    if (_loading || _campo == null) {
      return const AdaptiveScaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final dateString = controller.formatDate(_selectedDate);

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(useNativeToolbar: true),
      body: SafeArea(
        child: Column(
          children: [
            //CONTENUTO SCORREVOLE
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    controller.buildImage(),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          //NOME
                          Text(
                            _campo!.nome,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          //INDIRIZZO + PREZZO
                          GestureDetector(
                            onTap: () => controller.openMap(
                              _campo!.latitudine,
                              _campo!.longitudine,
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: Colors
                                      .blue,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    _campo!.indirizzo,
                                    style: const TextStyle(
                                      color: Colors.blue,
                                      decoration: TextDecoration
                                          .underline,
                                    ),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                Text(
                                  "€${_campo!.prezzo.toStringAsFixed(0)}",
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                    decoration: TextDecoration
                                        .none,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 16),

                          //DESCRIZIONE
                          const Text(
                            "Descrizione",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _campo!.descrizione.isNotEmpty
                                ? _campo!.descrizione
                                : "Nessuna descrizione disponibile.",
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 10),

                          //SELETTORE DATA
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Seleziona data",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _pickDate,
                                icon: const Icon(Icons.calendar_month),
                                label: Text(dateString),
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // SLOT PICKER
                          SlotPicker(
                            campo: _campo!,
                            selectedDate: _selectedDate,
                            onSlotSelected: (slot) {
                              setState(() {
                                _selectedSlot = _selectedSlot == slot
                                    ? null
                                    : slot;
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            //BOTTONE FISSO IN BASSO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: AdaptiveButton.child(
                enabled: _selectedSlot != null,
                style: _selectedSlot != null
                    ? AdaptiveButtonStyle.prominentGlass
                    : AdaptiveButtonStyle.glass,
                onPressed: _selectedSlot == null
                    ? null
                    : () async {
                        final user = FirebaseAuth.instance.currentUser;

                        if (user == null) return;

                        try {
                          await prenotazioneController.prenota(
                            campo: _campo!,
                            slot: _selectedSlot!,
                            userId: user.uid,
                          );
                          Navigator.pop(context);
                          AdaptiveCustomAlertDialog.show(
                            context: context,
                            type: AlertType.success,
                            message: "Prenotazione avvenuta con successo!\n\nHai bisogno di altri giocatori? Consulta la lista di match-making disponibile nelle 'Prenotazioni'.",);
                        } catch (e) {
                          if(e.toString().contains("Hai già una prenotazione in questo orario")) {
                            AdaptiveCustomAlertDialog.show(
                              context: context,
                              type: AlertType.error,
                              message: "Lo slot selezionato è già stato prenotato da un'altra partita. Seleziona un altro orario.",
                            );
                            return;
                          }
                          if(e.toString().contains("Hai una disponibilità matchmaking")) {
                            AdaptiveCustomAlertDialog.show(
                              context: context,
                              type: AlertType.error,
                              message: "Hai una disponibilità di match-making attiva per questo orario. Rimuovila prima di effettuare una prenotazione.",
                            );
                            return;
                          }
                          if(e.toString().contains("Hai già accettato un invito")) {
                            AdaptiveCustomAlertDialog.show(
                              context: context,
                              type: AlertType.error,
                              message: "Hai già accettato un invito per questo orario.",
                            );
                            return;
                          }
                          AdaptiveCustomAlertDialog.show(
                            context: context,
                            type: AlertType.error,
                            message: "Errore prenotazione, riprovare",
                          );
                          debugPrint("Errore prenotazione: $e");
                        }
                      },
                child: Text(
                  _selectedSlot == null
                      ? "Scegli un orario"
                      : "Prenota per ${controller.formatSlotTime(_selectedSlot!)}",
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
