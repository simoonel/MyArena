import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../controllers/campo_dettaglio_controller.dart';
import '../controllers/prenotazione_controller.dart';
import '../model/campo.dart';
import '../model/prenotazione.dart';
import '../model/slot.dart';
import '../widget/slot_picker.dart';
import '../sheets/alert_dialog.dart';

class ModificaPrenotazioneScreen extends StatefulWidget {
  final Prenotazione prenotazione;

  const ModificaPrenotazioneScreen({super.key, required this.prenotazione});

  @override
  State<ModificaPrenotazioneScreen> createState() =>
      _ModificaPrenotazioneScreenState();
}

class _ModificaPrenotazioneScreenState
    extends State<ModificaPrenotazioneScreen> {
  DateTime _selectedDate = DateTime.now();
  Slot? _selectedSlot;

  Campo? _campo;
  bool _loading = true;
  bool _saving = false;

  late CampoDettaglioController controller;
  final PrenotazioneController prenotazioneController = PrenotazioneController();

  @override
  void initState() {
    super.initState();
    _selectedDate = widget.prenotazione.start;
    _loadCampo();
  }

  Future<void> _loadCampo() async {
    try {
      final doc = await FirebaseFirestore.instance
          .collection('campi')
          .doc(widget.prenotazione.campoId)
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
      setState(() {
        _loading = false;
      });
    }
  }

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

  Future<void> _confermaModifica() async {
    if (_selectedSlot == null) return;

    setState(() {
      _saving = true;
    });

    try {
      await prenotazioneController.modificaPrenotazione(
        oldPrenotazione: widget.prenotazione,
        newSlot: _selectedSlot!,
      );

      if (mounted) {
        Navigator.pop(context);
        AdaptiveCustomAlertDialog.show(
          context: context,
          type: AlertType.success,
          message: "Prenotazione modificata con successo!\n\nGli inviti precedenti sono stati eliminati.",
        );
      }
    } catch (e) {
      debugPrint("Errore modifica: $e");
      if (mounted) {
        AdaptiveCustomAlertDialog.show(
          context: context,
          type: AlertType.error,
          message: "Errore durante la modifica: $e",
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading || _campo == null) {
      return const AdaptiveScaffold(
        body: Center(child: CircularProgressIndicator.adaptive()),
      );
    }

    final dateString = controller.formatDate(_selectedDate);
    final currentBookingDateStr = DateFormat('dd/MM/yyyy').format(widget.prenotazione.start);
    final currentBookingTimeStr = DateFormat('HH:mm').format(widget.prenotazione.start);

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(
        title: "Modifica Prenotazione",
        useNativeToolbar: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // CONTENUTO SCORREVOLE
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
                          // NOME CAMPO
                          Text(
                            _campo!.nome,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          // INDIRIZZO
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _campo!.indirizzo,
                                  style: const TextStyle(color: Colors.grey),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 20),

                          // INFO PRENOTAZIONE ATTUALE
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.blue.withOpacity(0.3)),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.info_outline, color: Colors.blue),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Prenotazione attuale",
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.blue,
                                        ),
                                      ),
                                      Text(
                                        "$currentBookingDateStr alle $currentBookingTimeStr",
                                        style: const TextStyle(color: Colors.blue),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 10),

                          // SELETTORE DATA
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Seleziona nuova data",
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

                          // INFO SLOT BLU
                          const Text(
                            "Lo slot attuale è evidenziato in blu",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),

                          const SizedBox(height: 10),

                          // SLOT PICKER con evidenziazione slot attuale
                          SlotPicker(
                            campo: _campo!,
                            selectedDate: _selectedDate,
                            currentBookingStart: widget.prenotazione.start,
                            excludeBookingId: widget.prenotazione.id,
                            onSlotSelected: (slot) {
                              setState(() {
                                _selectedSlot = slot;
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

            // BOTTONE FISSO IN BASSO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: AdaptiveButton.child(
                enabled: _selectedSlot != null && !_saving,
                style: _selectedSlot != null
                    ? AdaptiveButtonStyle.prominentGlass
                    : AdaptiveButtonStyle.glass,
                onPressed: _selectedSlot == null || _saving
                    ? null
                    : () => _confermaModifica(),
                child: _saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        _selectedSlot == null
                            ? "Scegli un nuovo orario"
                            : "Conferma modifica: ${controller.formatSlotTime(_selectedSlot!)}",
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
