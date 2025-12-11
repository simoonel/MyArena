import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/screens/matchmaking_screen.dart';
import 'package:prova_dart/screens/prenotazione_screen.dart';
import 'package:prova_dart/screens/user_screen.dart';
import 'package:provider/provider.dart';

import '../providers/campi_provider.dart';
import '../screens/home_content.dart';
import '../providers/geo_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final geo = Provider.of<GeoProvider>(context, listen: false);
      final campi = Provider.of<CampiProvider>(context, listen: false);

      try {
        // 1️⃣ ottieni posizione
        await geo.initLocation(); 

        // 2️⃣ aggiorna provider dei campi con la posizione
        if (geo.latitudine != null && geo.longitudine != null) {
          campi.aggiornaPosizione(geo.latitudine!, geo.longitudine!);
        }

        // 3️⃣ ricarica campi già ordinati per distanza
        await campi.fetchCampi(); 
      } catch (e) {
        print("Errore GPS: $e");
      }
    });
  }

  int currentIndex = 0;
  bool searchVisible = false;

  final List<Widget> pages =[
    HomeContent(),
    PrenotazioneScreen(),
    MatchmakingScreen(),
    UserScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final campiProvider = Provider.of<CampiProvider>(context);

    return Stack(
        children: [
          // 👇 Sotto: contenuto della pagina selezionata
          AdaptiveScaffold(
            body: SafeArea(child: pages[currentIndex]),
      
            bottomNavigationBar: AdaptiveBottomNavigationBar(
              useNativeBottomBar: true,
              selectedIndex: currentIndex,
              onTap: (index) {
                setState(() {
                  if (index == 4) {
                    // 🔍 Toggle ricerca
                    searchVisible = !searchVisible;
      
                    if (!searchVisible) {
                      searchController.clear();
                      campiProvider.cerca("");
                    }
      
                    return; // NON cambiare tab
                  }
      
                  // Cambio pagina normale
                  currentIndex = index;
      
                  // Se cambio pagina, chiudo la ricerca
                  searchVisible = false;
                  searchController.clear();
                  campiProvider.cerca("");
                });
              },
      
              items: const [
                AdaptiveNavigationDestination(icon: 'house.fill', label: 'Home'),
                AdaptiveNavigationDestination(icon: 'ticket.fill', label: 'Prenotazioni'),
                AdaptiveNavigationDestination(icon: 'circle.fill', label: 'Matchmaking'),
                AdaptiveNavigationDestination(icon: 'person.fill', label: 'Profilo'),
                AdaptiveNavigationDestination(icon: 'magnifyingglass', label: 'Cerca'),
              ],
            ),
          ),
      
          // 👆 Sopra: barra di ricerca che si mostra tipo iOS
          Positioned(
            bottom: Platform.isIOS ? 65 : 72, // posizione fluida sopra la bottom bar
            left: 16,
            right: 16,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              // curve: Curves.easeInOut,
              child: searchVisible
                  ? _buildSearchField(context, campiProvider)
                  : const SizedBox.shrink(),
            ),
          ),
        ],
      );
  }

  // 👇 Search bar nativa iOS/Material su Android
  Widget _buildSearchField(BuildContext context, CampiProvider campiProvider) {
    if (Platform.isIOS) {
      return CupertinoSearchTextField(
        autofocus: true,
        controller: searchController,
        placeholder: "Cerca campi...",
        onChanged: (value) => campiProvider.cerca(value),
      );
    }

    // Android style
    return TextField(
      autofocus: true,
      controller: searchController,
      onChanged: (value) => campiProvider.cerca(value),
      decoration: InputDecoration(
        hintText: "Cerca campi...",
        prefixIcon: const Icon(Icons.search),
        filled: true,
        fillColor: Colors.grey.withOpacity(0.15),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}
