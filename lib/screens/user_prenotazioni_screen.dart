import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import '../controllers/user_prenotazioni_controller.dart';
import '../model/prenotazione.dart';
import '../widget/prenotazione_widget.dart';

class UserPrenotazioniScreen extends StatefulWidget {
  const UserPrenotazioniScreen({super.key});

  @override
  State<UserPrenotazioniScreen> createState() => _UserPrenotazioniScreenState();
}

class _UserPrenotazioniScreenState extends State<UserPrenotazioniScreen> {
  final controller = UserPrenotazioniController();

  int _segmentIndex = 0;
  late Future<List<Prenotazione>> _future;

  @override
  void initState() {
    super.initState();
    _future = controller.caricaPrenotazioniUtente();
  }

  @override
  Widget build(BuildContext context) {
    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(
        title: "Le mie prenotazioni",
        useNativeToolbar: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: AdaptiveSegmentedControl(
                labels: const ["Future", "Passate"],
                selectedIndex: _segmentIndex,
                onValueChanged: (index) {
                  setState(() {
                    _segmentIndex = index;
                  });
                },
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Prenotazione>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    // return const Center(
                    //   child: AdaptiveProgressIndicator(),
                    // );
                  }

                  if (snapshot.hasError) {
                    return const Center(child: Text("Errore nel caricamento"));
                  }

                  final all = snapshot.data!;
                  final list = _segmentIndex == 0
                      ? controller.future(all)
                      : controller.passate(all);

                  if (list.isEmpty) {
                    return const Center(child: Text("Nessuna prenotazione"));
                  }

                  // return ListView.builder(
                  //   itemCount: list.length,
                  //   itemBuilder: (context, index) {
                  //     return PrenotazioneWidget(
                  //       prenotazione: list[index],
                  //     );
                  //   },
                  // );
                  // return Dismissible(
                  //   key: ValueKey(list[index].id),
                  //   direction: DismissDirection.endToStart,
                  //   background: Container(
                  //     color: Colors.red,
                  //     alignment: Alignment.centerRight,
                  //     padding: const EdgeInsets.only(right: 20),
                  //     child: const Icon(Icons.delete, color: Colors.white),
                  //   ),
                  //   onDismissed: (_) async {
                  //     await controller.cancellaPrenotazione(list[index]);
                  //     setState(() {
                  //       _future = controller.caricaPrenotazioniUtente();
                  //     });
                  //   },
                  //   child: PrenotazioneWidget(prenotazione: list[index]),
                  // );
                  return ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, index) {
                      final prenotazione = list[index];

                      return Dismissible(
                        key: ValueKey(prenotazione.id),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          color: Colors.red,
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          child: const Icon(Icons.delete, color: Colors.white),
                        ),
                        onDismissed: (_) async {
                          await controller.cancellaPrenotazione(prenotazione);
                          setState(() {
                            _future = controller.caricaPrenotazioniUtente();
                          });
                        },
                        child: PrenotazioneWidget(prenotazione: prenotazione),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
