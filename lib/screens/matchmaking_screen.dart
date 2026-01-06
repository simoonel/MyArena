import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/matchmaking_provider.dart';
import 'package:intl/intl.dart';

class MatchmakingScreen extends StatelessWidget {
  const MatchmakingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mm = context.watch<MatchmakingProvider>();

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(
        title: "Le mie disponibilità",
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: mm.myAvailabilities,
        builder: (context, snapshot) {
          
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          final docs = snapshot.data?.docs ?? [];
          final hasDisponibilita = docs.isNotEmpty;

          return Column(
            children: [
              // HEADER CON SWITCH
              Container(
                padding: const EdgeInsets.all(20),
                color: Theme.of(context).cardColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Stato Matchmaking",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: hasDisponibilita ? null : Colors.grey,
                          ),
                        ),
                        Text(
                          !hasDisponibilita 
                              ? "Aggiungi disponibilità per attivare" 
                              : (mm.isOnline ? "Visibile" : "Nascosto"),
                          style: TextStyle(
                            fontSize: 13,
                            color: !hasDisponibilita 
                                ? Colors.orange 
                                : (mm.isOnline ? Colors.green : Colors.grey),
                          ),
                        ),
                      ],
                    ),
                    Switch.adaptive(
                      value: mm.isOnline && hasDisponibilita, 
                      onChanged: hasDisponibilita 
                          ? (val) => mm.toggleOnline() 
                          : null, 
                    )
                  ],
                ),
              ),

              const Divider(height: 1),

              // LISTA DISPONIBILITÀ
              Expanded(
                child: !hasDisponibilita
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.calendar_today, size: 50, color: Colors.grey),
                            const SizedBox(height: 10),
                            const Text("Non hai dato disponibilità.",
                                style: TextStyle(color: Colors.grey)),
                            const SizedBox(height: 5),
                            const Text("Aggiungine una per attivare il matchmaking!",
                                style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: docs.length,
                        itemBuilder: (context, index) {
                          final data = docs[index].data() as Map<String, dynamic>;
                          final docId = docs[index].id;
                          final dataDate = (data['data'] as Timestamp).toDate();
                          final dataFormat = DateFormat('dd/MM/yyyy').format(dataDate);

                          return Dismissible(
                            key: Key(docId),
                            background: Container(
                                color: Colors.red,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 20),
                                child: const Icon(Icons.delete, color: Colors.white)),
                            onDismissed: (_) => mm.deleteDisponibilita(docId),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue.withOpacity(0.1),
                                child: const Icon(Icons.sports_soccer, color: Colors.blue),
                              ),
                              title: Text("${data['sport']} - $dataFormat"),
                              subtitle: Text(
                                  "Dalle ${data['oraInizio']} alle ${data['oraFine']}"),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.red),
                                onPressed: () => mm.deleteDisponibilita(docId),
                              ),
                            ),
                          );
                        },
                      ),
              ),
              
              // PULSANTE AGGIUNGI
              Padding(
                padding: const EdgeInsets.all(20),
                child: AdaptiveButton.child(
                  onPressed: () => showAddDialog(context, mm),
                  child: const Text("Aggiungi nuova disponibilità"),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // -----------------------------------------------------------
  // --- DA QUI IN POI È LA PARTE MODIFICATA (RIGA 184+) ---
  // -----------------------------------------------------------

  // --- DIALOGO DI INSERIMENTO (ADAPTIVE CON VALIDAZIONE) ---
  // --- DIALOGO DI INSERIMENTO COMPLETO (ADAPTIVE + VALIDAZIONE + FIX ERRORI) ---
  void showAddDialog(BuildContext parentContext, MatchmakingProvider mm) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay start = const TimeOfDay(hour: 18, minute: 00);
    TimeOfDay end = const TimeOfDay(hour: 20, minute: 00);
    String sport = "Calcio a 5"; 

    final List<String> sportDisponibili = [
      "Calcio a 5", "Tennis", "Padel", "Basket"
    ];

    showAdaptiveDialog(
      context: parentContext,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            
            // 1. CALCOLO VALIDITÀ ORARIO
            final startMinutes = start.hour * 60 + start.minute;
            final endMinutes = end.hour * 60 + end.minute;
            
            // È valido solo se la fine è DOPO l'inizio
            final isTimeValid = endMinutes > startMinutes;

            return AlertDialog.adaptive(
              title: const Text("Nuova Disponibilità"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // DATA
                    ListTile(
                      title: const Text("Data"),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                      trailing: const Icon(Icons.calendar_today, color: Colors.blue),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (d != null) setDialogState(() => selectedDate = d);
                      },
                    ),

                    // ORA INIZIO
                    ListTile(
                      title: const Text("Dalle"),
                      subtitle: Text(start.format(context)),
                      trailing: const Icon(Icons.access_time, color: Colors.green),
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: start);
                        if (t != null) setDialogState(() => start = t);
                      },
                    ),

                    // ORA FINE
                    ListTile(
                      title: const Text("Alle"),
                      subtitle: Text(
                        end.format(context),
                        style: TextStyle(
                          // Se non valido, coloriamo il testo di rosso per avvisare
                          color: isTimeValid ? null : Colors.red,
                          fontWeight: isTimeValid ? FontWeight.normal : FontWeight.bold,
                        ),
                      ),
                      trailing: Icon(Icons.access_time_filled, 
                        color: isTimeValid ? Colors.red : Colors.grey
                      ),
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: end);
                        if (t != null) setDialogState(() => end = t);
                      },
                    ),

                    // MESSAGGIO ERRORE (Appare solo se orario invalido)
                    if (!isTimeValid)
                      const Padding(
                        padding: EdgeInsets.only(top: 5, bottom: 5),
                        child: Text(
                          "L'orario di fine deve essere dopo l'inizio!",
                          style: TextStyle(color: Colors.red, fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ),

                    const Divider(),

                    // SELETTORE SPORT
                    ListTile(
                      title: const Text("Sport"),
                      subtitle: Text(
                        sport,
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                      trailing: const Icon(Icons.arrow_drop_down),
                      onTap: () async {
                        final selected = await showDialog<String>(
                          context: context,
                          builder: (ctx) => SimpleDialog(
                            title: const Text("Scegli Sport"),
                            children: sportDisponibili.map((s) {
                              return SimpleDialogOption(
                                onPressed: () => Navigator.pop(ctx, s),
                                child: Padding(
                                  padding: const EdgeInsets.all(10.0),
                                  child: Text(s),
                                ),
                              );
                            }).toList(),
                          ),
                        );
                        if (selected != null) setDialogState(() => sport = selected);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text("Annulla"),
                ),
                TextButton(
                  // DISABILITA IL TASTO SE NON VALIDO
                  onPressed: isTimeValid ? () async {
                    // Chiamata al provider
                    final errore = await mm.addDisponibilita(
                      data: selectedDate,
                      oraInizio: start,
                      oraFine: end,
                      sport: sport,
                    );

                    // --- FIX QUI SOTTO ---
                    // Se errore == null -> Successo
                    // Se errore != null -> Errore (contiene il messaggio)
                    if (errore == null) {
                      if (context.mounted) {
                        Navigator.pop(context); // Chiudi dialogo successo
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Disponibilità aggiunta!")),
                        );
                      }
                    } else {
                      // Mostriamo l'errore specifico restituito dal provider
                      if (context.mounted) {
                        showAdaptiveDialog(
                          context: context,
                          builder: (ctx) => AlertDialog.adaptive(
                            title: const Text("Attenzione"),
                            content: Text(errore), // Messaggio dinamico
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Ok"),
                              ),
                            ],
                          ),
                        );
                      }
                    }
                  } : null, // Tasto non cliccabile se orario invalido
                  
                  child: Text(
                    "Salva", 
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isTimeValid ? null : Colors.grey 
                    )
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
