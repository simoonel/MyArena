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
      // 1. Spostiamo lo StreamBuilder qui, come radice del corpo
      body: StreamBuilder<QuerySnapshot>(
        stream: mm.myAvailabilities,
        builder: (context, snapshot) {
          
          // Gestione stato caricamento iniziale
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          final docs = snapshot.data?.docs ?? [];
          // 2. Calcoliamo se l'utente ha disponibilità
          final hasDisponibilita = docs.isNotEmpty;

          return Column(
            children: [
              // HEADER CON STATO GENERALE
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
                            // Opzionale: rendiamo il testo grigio se disabilitato
                            color: hasDisponibilita ? null : Colors.grey,
                          ),
                        ),
                        Text(
                          // Logica testo: Se non ha disponibilità -> "Non attivo (Manca disp.)"
                          // Altrimenti -> Visibile/Nascosto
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
                    // 3. LO SWITCH MODIFICATO
                    Switch.adaptive(
                      // Forziamo visivamente a FALSE se non ci sono disponibilità
                      value: mm.isOnline && hasDisponibilita, 
                      
                      // LOGICA DI DISABILITAZIONE:
                      // Se hasDisponibilita è true -> usa la funzione toggle.
                      // Se è false -> onChanged diventa NULL (disabilita lo switch).
                      onChanged: hasDisponibilita 
                          ? (val) => mm.toggleOnline() 
                          : null, 
                    )
                  ],
                ),
              ),

              const Divider(height: 1),

              // LISTA (Ora usiamo direttamente 'docs' che abbiamo estratto sopra)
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
              
              // PULSANTE AGGIUNGI (Resta uguale)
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

  //dialogo di inserimento
  void showAddDialog(BuildContext context, MatchmakingProvider mm) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay start = const TimeOfDay(hour: 18, minute: 00);
    TimeOfDay end = const TimeOfDay(hour: 20, minute: 00);
    String sport = "Calcio a 5"; // Default

    // LISTA DEGLI SPORT DISPONIBILI
    final List<String> sportDisponibili = [
      "Calcio a 5",
      "Tennis",
      "Padel",
      "Basket"
    ];

    showAdaptiveDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text("Nuova Disponibilità"),
              content: SingleChildScrollView( // Aggiunto per evitare overflow su schermi piccoli
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // DATA
                    ListTile(
                      title: const Text("Data"),
                      subtitle: Text(DateFormat('dd/MM/yyyy').format(selectedDate)),
                      trailing: const Icon(Icons.calendar_month),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 30)),
                        );
                        if (d != null) setState(() => selectedDate = d);
                      },
                    ),
                    // ORA INIZIO
                    ListTile(
                      title: const Text("Dalle"),
                      subtitle: Text(start.format(context)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: start);
                        if (t != null) setState(() => start = t);
                      },
                    ),
                    // ORA FINE
                    ListTile(
                      title: const Text("Alle"),
                      subtitle: Text(end.format(context)),
                      trailing: const Icon(Icons.access_time),
                      onTap: () async {
                        final t = await showTimePicker(context: context, initialTime: end);
                        if (t != null) setState(() => end = t);
                      },
                    ),
                    
                    // SELETTORE SPORT (MODIFICATO) 
                    ListTile(
                      title: const Text("Sport"),
                      subtitle: Text(sport, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                      trailing: const Icon(Icons.arrow_drop_down_circle_outlined), // Icona che suggerisce la scelta
                      onTap: () async {
                        // Mostra un dialogo semplice con la lista
                        final selectedSport = await showDialog<String>(
                          context: context,
                          builder: (BuildContext ctx) {
                            return SimpleDialog(
                              title: const Text('Scegli lo sport'),
                              children: sportDisponibili.map((String s) {
                                return SimpleDialogOption(
                                  onPressed: () {
                                    Navigator.pop(ctx, s); // Ritorna lo sport scelto
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                                    child: Text(s, style: const TextStyle(fontSize: 16)),
                                  ),
                                );
                              }).toList(),
                            );
                          },
                        );
  
                        // Se l'utente ha scelto qualcosa, aggiorniamo lo stato
                        if (selectedSport != null) {
                          setState(() {
                            sport = selectedSport;
                          });
                        }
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
                  onPressed: () {
                    mm.addDisponibilita(
                      data: selectedDate,
                      oraInizio: start,
                      oraFine: end,
                      sport: sport,
                    );
                    Navigator.pop(context);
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









  