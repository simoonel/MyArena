import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/matchmaking_provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MatchmakingScreen extends StatelessWidget {
  const MatchmakingScreen({super.key});

  // 1. HELPER PERCORSO ICONA
  String _getIconPath(String sportName) {
    switch (sportName) {
      case "Calcio a 5":
        return 'assets/images/calcio.svg';
      case "Tennis":
        return 'assets/images/tennis.svg';
      case "Padel":
        return 'assets/images/padel.svg';
      case "Basket":
        return 'assets/images/basket.svg';
      default:
        return 'assets/images/tutti.svg';
    }
  }

  // 2. HELPER COLORE ICONA 🎨
  Color _getSportColor(String sportName) {
    switch (sportName) {
      case "Calcio a 5":
        return Colors.green;
      case "Basket":
        return Colors.orange;
      case "Tennis":
        return Colors.lime.shade600; // Verde Lime acceso
      case "Padel":
        return Colors.blue;
      default:
        return Colors.grey; // Tutti gli altri grigio
    }
  }

  @override
  Widget build(BuildContext context) {
    final mm = context.watch<MatchmakingProvider>();

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(
        title: "Le mie disponibilità",
      ),
      // 🔥 FIX PER IOS: Avvolgiamo tutto in un Material trasparente
      // Questo permette ai widget come Switch e ListTile di funzionare su iPhone
      body: Material(
        color: Colors.transparent, 
        child: StreamBuilder<QuerySnapshot>(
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
                            final sportName = data['sport'] ?? "Altro";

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
                                  backgroundColor: Colors.transparent, 
                                  child: SvgPicture.asset(
                                    _getIconPath(sportName),
                                    width: 28,
                                    height: 28,
                                    // 🎨 COLORE APPLICATO QUI
                                    colorFilter: ColorFilter.mode(
                                      _getSportColor(sportName), 
                                      BlendMode.srcIn
                                    ),
                                  ),
                                ),
                                title: Text("$sportName - $dataFormat"),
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
      ),
    );
  }

  // --- DIALOGO DI INSERIMENTO COMPLETO ---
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
            
            final startMinutes = start.hour * 60 + start.minute;
            final endMinutes = end.hour * 60 + end.minute;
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

                    // SELETTORE SPORT (CON COLORE DINAMICO)
                    ListTile(
                      leading: SvgPicture.asset(
                        _getIconPath(sport),
                        width: 28,
                        height: 28,
                        // 🎨 COLORE APPLICATO ALL'ICONA SELEZIONATA
                        colorFilter: ColorFilter.mode(
                          _getSportColor(sport), 
                          BlendMode.srcIn
                        ),
                      ),
                      title: const Text("Sport"),
                      subtitle: Text(
                        sport,
                        style: TextStyle(
                          fontWeight: FontWeight.bold, 
                          color: _getSportColor(sport) // Coloriamo anche il testo per stile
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
                                  padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 10.0),
                                  child: Row(
                                    children: [
                                      // 🎨 COLORE APPLICATO A TUTTE LE ICONE NEL POPUP
                                      SvgPicture.asset(
                                        _getIconPath(s),
                                        width: 24,
                                        height: 24,
                                        colorFilter: ColorFilter.mode(
                                          _getSportColor(s), 
                                          BlendMode.srcIn
                                        ),
                                      ),
                                      const SizedBox(width: 15),
                                      Text(s, style: const TextStyle(fontSize: 16)),
                                    ],
                                  ),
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
                  onPressed: isTimeValid ? () async {
                    final errore = await mm.addDisponibilita(
                      data: selectedDate,
                      oraInizio: start,
                      oraFine: end,
                      sport: sport,
                    );

                    if (errore == null) {
                      if (context.mounted) {
                        Navigator.pop(context); 
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text("Disponibilità aggiunta!")),
                        );
                      }
                    } else {
                      if (context.mounted) {
                        showAdaptiveDialog(
                          context: context,
                          builder: (ctx) => AlertDialog.adaptive(
                            title: const Text("Attenzione"),
                            content: Text(errore), 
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
                  } : null, 
                  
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