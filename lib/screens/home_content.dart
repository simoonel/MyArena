import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/campi_provider.dart';
import '../widget/filtro_campo.dart';
import '../widget/search_bar.dart';

class HomeContent extends StatelessWidget {

  final searchController = TextEditingController();

  HomeContent({super.key});

  @override
  Widget build(BuildContext context) {
    final campiProvider = Provider.of<CampiProvider>(context);
    final campi = campiProvider.campi;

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
                  .map((label) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: FiltroCampo(
                          label: label,
                          icon: Icons.sports,
                          selected: campiProvider.filtro == label,
                          onTap: () => campiProvider.filtraCampi(label),
                        ),
                      ))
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
                      return Card(
                        child: ListTile(
                          title: Text(campo.nome),
                          subtitle: Text("${campo.tipologia} • €${campo.prezzo}"),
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
