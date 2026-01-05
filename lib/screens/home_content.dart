import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/campi_provider.dart';
import '../widget/filtro_campo.dart';
import '../widget/search_bar.dart';
import '../providers/geo_provider.dart';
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
                  ),
          ),
        ],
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
