import 'dart:io';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/screens/matchmaking_screen.dart';
import 'package:prova_dart/screens/user_prenotazioni_screen.dart';
import 'package:prova_dart/screens/user_screen.dart';
import 'package:prova_dart/widget/search_bar_custom.dart';
import 'package:provider/provider.dart';

import '../providers/campi_provider.dart';
import '../screens/home_content.dart';
import '../providers/geo_provider.dart';
import '../providers/matchmaking_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController searchController = TextEditingController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final geo = Provider.of<GeoProvider>(context, listen: false);
      final campi = Provider.of<CampiProvider>(context, listen: false);

      try {
        // ottieni posizione
        await geo.initLocation();

        // aggiorna provider dei campi con la posizione
        if (geo.latitudine != null && geo.longitudine != null) {
          campi.aggiornaPosizione(geo.latitudine!, geo.longitudine!);
        }

        // ricarica campi già ordinati per distanza
        await campi.fetchCampi();
      } catch (e) {
        print("Errore GPS: $e");
      }
    });
  }

  int currentIndex = 0;
  bool searchVisible = false;

  final List<Widget> pages = [
    HomeContent(),
    UserPrenotazioniScreen(),
    MatchmakingScreen(),
    UserScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final campiProvider = Provider.of<CampiProvider>(context);
    final matchmakingProvider = Provider.of<MatchmakingProvider>(context);

    return StreamBuilder<QuerySnapshot>(
      stream: matchmakingProvider.myAvailabilities,
      builder: (context, snapshot) {
        // Aggiorna lo stato online in base alle disponibilità
        WidgetsBinding.instance.addPostFrameCallback((_) {
          final count = snapshot.data?.docs.length ?? 0;
          matchmakingProvider.updateOnlineStatus(count);
        });

        return Stack(
          children: [
            AdaptiveScaffold(
              body: SafeArea(child: pages[currentIndex]),
              minimizeBehavior: TabBarMinimizeBehavior.never,
              bottomNavigationBar: AdaptiveBottomNavigationBar(
                selectedIndex: currentIndex,
                onTap: (index) {
              setState(() {
                if (index == 4) {
                  if (currentIndex != 0) {
                    // se non è home -> home
                    currentIndex = 0;
                    searchVisible = true;
                  } else {
                    searchVisible = !searchVisible;
                    if (!searchVisible) {
                      searchController.clear();
                      campiProvider.cerca("");
                    }
                  }
                  return; // Do not switch tab via normal logic
                }

                // Normal page switch
                currentIndex = index;

                // If switching page, close search
                searchVisible = false;
                searchController.clear();
                campiProvider.cerca("");
              });
            },
            items: [
              // 1. HOME
              AdaptiveNavigationDestination(
                icon: Platform.isIOS ? 'house.fill' : Icons.home,
                label: 'Home',
              ),
              
              // 2. PRENOTAZIONI
              AdaptiveNavigationDestination(
                icon: Platform.isIOS ? 'ticket.fill' : Icons.confirmation_number,
                label: 'Prenotazioni',
              ),
              
              // 3. MATCHMAKING
              AdaptiveNavigationDestination(
                icon: Platform.isIOS
                    ? (matchmakingProvider.isOnline
                        ? 'checkmark.circle.fill'
                        : 'xmark.circle.fill')
                    : (matchmakingProvider.isOnline
                        ? Icons.check_circle
                        : Icons.cancel),
                label: 'Matchmaking',
              ),
              
              // 4. PROFILO
              AdaptiveNavigationDestination(
                icon: Platform.isIOS ? 'person.fill' : Icons.person,
                label: 'Profilo',
              ),
              
              // 5. CERCA
              AdaptiveNavigationDestination(
                icon: Platform.isIOS
                    ? (searchVisible ? 'xmark' : 'magnifyingglass')
                    : (searchVisible ? Icons.close : Icons.search),
                label: 'Cerca',
                isSearch: true,
              ),
            ],
          ),
        ),

        // 👆 Sopra: barra di ricerca che si mostra tipo iOS
        Positioned(
          bottom: (Platform.isIOS ? 100 : 90) +
              MediaQuery.of(context).viewInsets.bottom, // posizione fluida sopra la bottom bar
          left: 16,
          right: 16,
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: searchVisible
                ? _buildSearchField(context, campiProvider)
                : const SizedBox.shrink(),
          ),
        ),
      ],
    );
      },
    );
  }

  // 👇 Search bar nativa iOS/Material su Android
  /*Widget _buildSearchField(BuildContext context, CampiProvider campiProvider) {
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
  }*/

  Widget _buildSearchField(BuildContext context, CampiProvider campiProvider) {
    return SearchBarCustom( // Usa la classe corretta che abbiamo appena creato
      controller: searchController,
      onChanged: (value) => campiProvider.cerca(value),
    );
  }
}