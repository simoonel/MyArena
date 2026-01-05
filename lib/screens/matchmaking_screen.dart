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
      // appBar: const AdaptiveAppBar(title: "Le mie disponibilità"),
      body: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Material(
          color: Colors.transparent,
          child: StreamBuilder<QuerySnapshot>(
            stream: mm.myAvailabilities,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator.adaptive());
              }
        
              final docs = snapshot.data?.docs ?? [];
              final hasDisponibilita = docs.isNotEmpty;
        
              return SafeArea(
                child: Column(
                  children: [
                    const Text(
                      "Matchmaking",
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
        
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
                                      : (mm.isOnline
                                            ? Colors.green
                                            : Colors.grey),
                                ),
                              ),
                            ],
                          ),
                          Switch.adaptive(
                            value: mm.isOnline && hasDisponibilita,
                            onChanged: hasDisponibilita
                                ? (val) => mm.toggleOnline()
                                : null,
                          ),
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
                                  const Icon(
                                    Icons.calendar_today,
                                    size: 50,
                                    color: Colors.grey,
                                  ),
                                  const SizedBox(height: 10),
                                  const Text(
                                    "Non hai dato disponibilità.",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                  const SizedBox(height: 5),
                                  const Text(
                                    "Aggiungine una per attivare il matchmaking!",
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.builder(
                              itemCount: docs.length,
                              itemBuilder: (context, index) {
                                final data =
                                    docs[index].data() as Map<String, dynamic>;
                                final docId = docs[index].id;
                                final dataDate = (data['data'] as Timestamp)
                                    .toDate();
                                final dataFormat = DateFormat(
                                  'dd/MM/yyyy',
                                ).format(dataDate);
        
                                return Dismissible(
                                  key: Key(docId),
                                  background: Container(
                                    color: Colors.red,
                                    alignment: Alignment.centerRight,
                                    padding: const EdgeInsets.only(right: 20),
                                    child: const Icon(
                                      Icons.delete,
                                      color: Colors.white,
                                    ),
                                  ),
                                  onDismissed: (_) =>
                                      mm.deleteDisponibilita(docId),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.blue.withOpacity(
                                        0.1,
                                      ),
                                      child: const Icon(
                                        Icons.sports_soccer,
                                        color: Colors.blue,
                                      ),
                                    ),
                                    title: Text("${data['sport']} - $dataFormat"),
                                    subtitle: Text(
                                      "Dalle ${data['oraInizio']} alle ${data['oraFine']}",
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.red,
                                      ),
                                      onPressed: () =>
                                          mm.deleteDisponibilita(docId),
                                    ),
                                  ),
                                );
                              },
                            ),
                    ),
        
                    // PULSANTE AGGIUNGI
                    Padding(
                      padding: const EdgeInsets.only(bottom: 50),
                      child: AdaptiveButton.child(
                        onPressed: () => showAddDialog(context, mm),
                        child: const Text("Aggiungi nuova disponibilità"),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  // --- DIALOGO DI INSERIMENTO ---
  void showAddDialog(BuildContext parentContext, MatchmakingProvider mm) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay start = const TimeOfDay(hour: 18, minute: 00);
    TimeOfDay end = const TimeOfDay(hour: 20, minute: 00);
    String sport = "Calcio a 5";

    final List<String> sportDisponibili = [
      "Calcio a 5",
      "Tennis",
      "Padel",
      "Basket",
    ];

    showDialog(
      context: parentContext,
      builder: (BuildContext context) {
        // StatefulBuilder per aggiornare solo il dialogo
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("Nuova Disponibilità"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // DATA
                    ListTile(
                      leading: const Icon(
                        Icons.calendar_today,
                        color: Colors.blue,
                      ),
                      title: const Text("Data"),
                      subtitle: Text(
                        DateFormat('dd/MM/yyyy').format(selectedDate),
                      ),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 30),
                          ),
                        );
                        if (d != null) setDialogState(() => selectedDate = d);
                      },
                    ),

                    // ORA INIZIO
                    ListTile(
                      leading: const Icon(
                        Icons.access_time,
                        color: Colors.green,
                      ),
                      title: const Text("Dalle"),
                      subtitle: Text(start.format(context)),
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: start,
                        );
                        if (t != null) setDialogState(() => start = t);
                      },
                    ),

                    // ORA FINE
                    ListTile(
                      leading: const Icon(
                        Icons.access_time_filled,
                        color: Colors.red,
                      ),
                      title: const Text("Alle"),
                      subtitle: Text(end.format(context)),
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: end,
                        );
                        if (t != null) setDialogState(() => end = t);
                      },
                    ),

                    const Divider(),

                    // SELETTORE SPORT
                    ListTile(
                      leading: const Icon(
                        Icons.sports_soccer,
                        color: Colors.orange,
                      ),
                      title: const Text("Sport"),
                      subtitle: Text(
                        sport,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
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
                        if (selected != null)
                          setDialogState(() => sport = selected);
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    "Annulla",
                    style: TextStyle(color: Colors.grey),
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    // Logica di salvataggio
                    final successo = await mm.addDisponibilita(
                      data: selectedDate,
                      oraInizio: start,
                      oraFine: end,
                      sport: sport,
                    );

                    // Gestione risultato
                    if (successo) {
                      if (context.mounted) {
                        Navigator.pop(context); // Chiudi dialogo successo
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text("Disponibilità aggiunta!"),
                          ),
                        );
                      }
                    } else {
                      // Errore: Conflitto rilevato
                      if (context.mounted) {
                        showDialog(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            title: const Text("Impossibile inserire"),
                            content: const Text(
                              "Hai già confermato una partita in questa data e orario.\n"
                              "Non puoi essere disponibile se sei già impegnato!",
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(ctx),
                                child: const Text("Ok, ho capito"),
                              ),
                            ],
                          ),
                        );
                      }
                    }
                  },
                  child: const Text("Salva"),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
