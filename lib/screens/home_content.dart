import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/campi_provider.dart';
import '../widget/filtro_campo.dart';
import '../providers/geo_provider.dart';
import '../controllers/app_theme.dart';
import 'campo_dettaglio_screen.dart';

class HomeContent extends StatefulWidget {
  const HomeContent({super.key});

  @override
  State<HomeContent> createState() => _HomeContentState();
}

class _HomeContentState extends State<HomeContent> {
  @override
  void initState() {
    super.initState();
    // 🔥 FORZA IL CARICAMENTO APPENA ENTRI IN HOME
    WidgetsBinding.instance.addPostFrameCallback((_) {
      print("Tentativo di caricamento campi..."); // Debug
      Provider.of<CampiProvider>(context, listen: false).fetchCampi();
    });
  }

  String formattaDistanza(double metri) {
    if (metri < 1000) {
      return "${metri.toStringAsFixed(0)} m da te";
    } else {
      return "${(metri / 1000).toStringAsFixed(1)} km da te";
    }
  }

  String formattaTipologia(String tipo) {
    // Controlliamo il valore grezzo (es. "calcio_5")
    switch (tipo.toLowerCase()) {
      case 'calcio_5':
        return "Calcio a 5";
      case 'basket':
        return "Basket";
      case 'tennis':
        return "Tennis";
      case 'padel':
        return "Padel";
      default:
        if (tipo.isNotEmpty) {
          return tipo[0].toUpperCase() + tipo.substring(1);
        }
        return tipo;
    }
  }

  @override
  Widget build(BuildContext context) {
    final campiProvider = Provider.of<CampiProvider>(context);
    final campi = campiProvider.campi;
    final geo = Provider.of<GeoProvider>(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          const Text(
            "MyArena",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          // const SizedBox(height: 12),

          // SearchBarWidget(
          //   controller: searchController,
          //   onChanged: campiProvider.cerca,
          // ),
          const SizedBox(height: 16),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children:
                  [
                    {
                      "label": "Tutti",
                      "asset": "assets/images/tutti.svg",
                      "color": Colors.blueGrey,
                    },
                    {
                      "label": "Calcio a 5",
                      "asset": "assets/images/calcio.svg",
                      "color": Colors.green,
                    },
                    {
                      "label": "Basket",
                      "asset": "assets/images/basket.svg",
                      "color": Colors.orange,
                    },
                    {
                      "label": "Tennis",
                      "asset": "assets/images/tennis.svg",
                      "color": Colors.lime,
                    },
                    {
                      "label": "Padel",
                      "asset": "assets/images/padel.svg",
                      "color": Colors.blue,
                    },
                  ].map((data) {
                    final label = data['label'] as String;
                    final asset = data['asset'] as String;
                    final color = data['color'] as Color;

                    return Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: FiltroCampo(
                        label: label,
                        assetPath: asset,
                        color: color,
                        selected: campiProvider.filtro == label,
                        onTap: () => campiProvider.filtraCampi(label),
                      ),
                    );
                  }).toList(),
            ),
          ),

          const SizedBox(height: 16),

          // 📍 SEZIONE POSIZIONE
          _buildPosizioneRow(context, geo),

          const SizedBox(height: 16),

          Expanded(
            child: campi.isEmpty
                ? const Center(child: Text("Nessun campo trovato."))
                : ListView.builder(
                    itemCount: campi.length,
                    itemBuilder: (_, index) {
                      final campo = campi[index];

                      double? distanza;
                      if (geo.latitudine != null && geo.longitudine != null) {
                        distanza = campo.distanzaDa(
                          geo.latitudine!,
                          geo.longitudine!,
                        );
                      }

                      return Card(
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CampoDettaglioScreen(campoId: campo.id),
                              ),
                            );
                          },
                          title: Text(campo.nome),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${formattaTipologia(campo.tipologia)} • €${campo.prezzo}",
                              ),
                              if (distanza != null)
                                Text(
                                  formattaDistanza(distanza),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                    padding: EdgeInsets.only(bottom: 40),
                  ),
          ),
        ],
      ),
    );
  }

  /// 📍 Widget che mostra la posizione attuale - cliccabile per modificarla
  Widget _buildPosizioneRow(BuildContext context, GeoProvider geo) {
    final campiProvider = Provider.of<CampiProvider>(context, listen: false);

    String posizioneText;
    if (geo.erroreGPS != null) {
      posizioneText = "Posizione non disponibile";
    } else if (geo.nomePosizione != null) {
      posizioneText = geo.nomePosizione!;
    } else if (geo.latitudine != null && geo.longitudine != null) {
      posizioneText =
          "${geo.latitudine!.toStringAsFixed(4)}, ${geo.longitudine!.toStringAsFixed(4)}";
    } else {
      posizioneText = "Localizzazione in corso...";
    }

    return GestureDetector(
      onTap: () => _mostraDialogModificaPosizione(context, geo, campiProvider),
      child: Row(
        children: [
          Icon(
            Icons.location_on,
            color: geo.erroreGPS != null ? Colors.red : Colors.blue,
            size: 18,
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              posizioneText,
              style: TextStyle(
                color: geo.erroreGPS != null ? Colors.red : Colors.blue,
                fontWeight: FontWeight.w500,
                fontSize: 14,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.keyboard_arrow_down, color: Colors.grey[600], size: 20),
        ],
      ),
    );
  }

  // Dialog per modificare la posizione
  void _mostraDialogModificaPosizione(
    BuildContext context,
    GeoProvider geo,
    CampiProvider campiProvider,
  ) {
    final controller = TextEditingController();
    bool isLoading = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final sheetBg = AppTheme.sheetColor(context);
          final sheetText = AppTheme.sheetTextColor(context);

          return Container(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(ctx).viewInsets.bottom,
            ),
            decoration: BoxDecoration(
              color: sheetBg,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Handle bar
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: sheetText.withOpacity(0.3),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  Text(
                    "Modifica posizione",
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: sheetText,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Campo di ricerca
                  TextField(
                    controller: controller,
                    style: TextStyle(color: sheetText),
                    decoration: InputDecoration(
                      hintText: "Cerca città o indirizzo...",
                      hintStyle: TextStyle(color: sheetText.withOpacity(0.5)),
                      prefixIcon: Icon(
                        Icons.search,
                        color: sheetText.withOpacity(0.7),
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: sheetText.withOpacity(0.1),
                    ),
                    onSubmitted: (value) async {
                      if (value.isEmpty) return;
                      setModalState(() => isLoading = true);

                      final success = await geo.cercaIndirizzo(value);

                      if (success) {
                        // Aggiorna anche i campi ordinati
                        if (geo.latitudine != null && geo.longitudine != null) {
                          campiProvider.aggiornaPosizione(
                            geo.latitudine!,
                            geo.longitudine!,
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      } else {
                        setModalState(() => isLoading = false);
                      }
                    },
                  ),

                  if (geo.erroreGPS != null &&
                      geo.erroreGPS!.contains("non trovato"))
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        geo.erroreGPS!,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ),

                  const SizedBox(height: 16),

                  // Bottone cerca
                  AdaptiveButton(
                    enabled: !isLoading,
                    style: AdaptiveButtonStyle.prominentGlass,
                    onPressed: isLoading
                        ? null
                        : () async {
                            if (controller.text.isEmpty) return;
                            setModalState(() => isLoading = true);

                            final success = await geo.cercaIndirizzo(
                              controller.text,
                            );

                            if (success) {
                              if (geo.latitudine != null &&
                                  geo.longitudine != null) {
                                campiProvider.aggiornaPosizione(
                                  geo.latitudine!,
                                  geo.longitudine!,
                                );
                              }
                              if (ctx.mounted) Navigator.pop(ctx);
                            } else {
                              setModalState(() => isLoading = false);
                            }
                          },
                    label: isLoading ? "Caricamento..." : "Cerca",
                  ),

                  const SizedBox(height: 12),

                  // Bottone usa GPS
                  AdaptiveButton(
                    enabled: !isLoading,
                    style: AdaptiveButtonStyle.glass,
                    onPressed: isLoading
                        ? null
                        : () async {
                            setModalState(() => isLoading = true);

                            await geo.usaPosizioneGPS();

                            if (geo.latitudine != null &&
                                geo.longitudine != null) {
                              campiProvider.aggiornaPosizione(
                                geo.latitudine!,
                                geo.longitudine!,
                              );
                            }

                            if (ctx.mounted) Navigator.pop(ctx);
                          },
                    label: "Usa posizione GPS",
                  ),

                  const SizedBox(height: 8),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/*class HomeContent extends StatelessWidget {
  final searchController = TextEditingController();

  String formattaDistanza(double metri) {
    if (metri < 1000) {
      return "${metri.toStringAsFixed(0)} m da te";
    } else {
      return "${(metri / 1000).toStringAsFixed(1)} km da te";
    }
  }

  HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final campiProvider = Provider.of<CampiProvider>(context);
    final campi = campiProvider.campi;
    final geo = Provider.of<GeoProvider>(context);

    return Padding(
      
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        children: [
          const Text(
            "MyArena",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),

          // const SizedBox(height: 12),

          // SearchBarWidget(
          //   controller: searchController,
          //   onChanged: campiProvider.cerca,
          // ),
          const SizedBox(height: 16),

          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: ["Tutti", "calcio_5", "Basket", "Tennis", "Padel"]
                  .map(
                    (label) => Padding(
                      padding: const EdgeInsets.only(right: 10),
                      child: FiltroCampo(
                        label: label,
                        icon: Icons.sports,
                        selected: campiProvider.filtro == label,
                        onTap: () => campiProvider.filtraCampi(label),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: campi.isEmpty
                ? const Center(child: Text("Nessun campo trovato."))
                : ListView.builder(
                    itemCount: campi.length,
                    itemBuilder: (_, index) {
                      final campo = campi[index];

                      double? distanza;
                      if (geo.latitudine != null && geo.longitudine != null) {
                        distanza = campo.distanzaDa(
                          geo.latitudine!,
                          geo.longitudine!,
                        );
                      }

                      return Card(
                        child: ListTile(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    CampoDettaglioScreen(campo: campo),
                              ),
                            );
                          },
                          title: Text(campo.nome),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text("${campo.tipologia} • €${campo.prezzo}"),
                              if (distanza != null)
                                Text(
                                  formattaDistanza(distanza),
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
*/
