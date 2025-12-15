
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart'; // Assicurati di avere questo import nel pubspec
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/model/slot.dart'; // Importa il modello Slot
import 'package:prova_dart/widget/slot_picker.dart';

class CampoDettaglioScreen extends StatefulWidget {
  final Campo campo;

  const CampoDettaglioScreen({super.key, required this.campo});

  @override
  State<CampoDettaglioScreen> createState() => _CampoDettaglioScreenState();
}

class _CampoDettaglioScreenState extends State<CampoDettaglioScreen> {
  // Stato della schermata
  DateTime _selectedDate = DateTime.now();
  Slot? _selectedSlot;

  // Funzione per aprire il calendario
  Future<void> _pickDate() async {
    final now = DateTime.now();
    final newDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 30)), // Prenotabile fino a 30gg
      locale: const Locale('it', 'IT'), // Se hai configurato la localizzazione
    );

    if (newDate != null) {
      setState(() {
        _selectedDate = newDate;
        _selectedSlot = null; // Resetta lo slot se cambi giorno
      });
    }
  }

  // Funzione finta di prenotazione
  void _prenota() {
    if (_selectedSlot == null) return;
    
    // Qui andrà la logica per salvare su Firebase
    final ora = DateFormat('HH:mm').format(_selectedSlot!.start);
    final giorno = DateFormat('dd/MM').format(_selectedDate);
    
    print("Prenotazione per il $giorno alle $ora");
    
    showAdaptiveDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Conferma"),
        content: Text("Vuoi prenotare per il $giorno alle ore $ora?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annulla")),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context); // Torna alla home
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Prenotazione inviata!")),
              );
            },
            child: const Text("Conferma"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Formattazione data per il pulsante (es. "Lun 15 Dic")
    final dateString = DateFormat('EEE d MMM', 'it_IT').format(_selectedDate);

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(
        title: "Dettagli Campo",
        useNativeToolbar: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // PARTE SCORREVOLE (Info campo)
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // IMMAGINE CAMPO
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        image: widget.campo.fotoUrl.isNotEmpty
                            ? DecorationImage(
                                image: NetworkImage(widget.campo.fotoUrl),
                                fit: BoxFit.cover,
                              )
                            : null,
                      ),
                      child: widget.campo.fotoUrl.isEmpty
                          ? const Icon(Icons.sports_soccer, size: 50, color: Colors.grey)
                          : null,
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // NOME
                          Text(
                            widget.campo.nome,
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          
                          // INDIRIZZO E PREZZO
                          Row(
                            children: [
                              const Icon(Icons.location_on, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  widget.campo.indirizzo,
                                  style: const TextStyle(color: Colors.grey),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                "€${widget.campo.prezzo.toStringAsFixed(0)}",
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          
                          // DESCRIZIONE
                          const Text(
                            "Descrizione",
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            widget.campo.descrizione.isNotEmpty 
                                ? widget.campo.descrizione 
                                : "Nessuna descrizione disponibile.",
                            style: const TextStyle(color: Colors.black87),
                          ),
                          
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 10),

                          // SELETTORE DATA
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Seleziona Data",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              TextButton.icon(
                                onPressed: _pickDate,
                                icon: const Icon(Icons.calendar_month),
                                label: Text(dateString), // Mostra data scelta
                              ),
                            ],
                          ),

                          const SizedBox(height: 10),

                          // 🔥 SLOT PICKER (Il tuo widget aggiornato)
                          SlotPicker(
                            campo: widget.campo,
                            selectedDate: _selectedDate,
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

            // BARRA IN BASSO (Prenota)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    offset: const Offset(0, -4),
                    blurRadius: 10,
                  )
                ],
              ),
              child: SafeArea(
                child: AdaptiveButton.child(
                  // Disabilita se non c'è slot selezionato
                  enabled: _selectedSlot != null,
                  style: _selectedSlot != null 
                      ? AdaptiveButtonStyle.prominentGlass
                      : AdaptiveButtonStyle.glass,
                  onPressed: _prenota,
                  child: Text(
                    _selectedSlot == null 
                        ? "Scegli un orario" 
                        : "Prenota per ${DateFormat('HH:mm').format(_selectedSlot!.start)}",
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}







/*import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/widget/slot_picker.dart';
import '../controllers/campo_dettaglio_controller.dart';

class CampoDettaglioScreen extends StatelessWidget {
  final Campo campo;

  const CampoDettaglioScreen({super.key, required this.campo});

  @override
  Widget build(BuildContext context) {
    final CampoDettaglioController controller = CampoDettaglioController(
      campo: campo,
    );
    return AdaptiveScaffold(
      appBar: AdaptiveAppBar(useNativeToolbar: true),

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: Text(
                    "Prenota il tuo campo",
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      controller.buildImage(),
                      Text(
                        campo.nome,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(campo.indirizzo),
                      const SizedBox(height: 6),
                      Text("€${campo.prezzo} / 90 min"),
                      const SizedBox(height: 12),
                      Text(campo.descrizione),
                    ],
                  ),
                ),

                const Divider(),
                //slot picker
                Expanded(child: SlotPicker(campo: campo)),
              ],
            );
          },
        ),
      ),
    );
  }
}*/
