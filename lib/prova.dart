// import 'package:flutter/cupertino.dart';
import 'dart:ui';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';

void main() {
  runApp(const MyArena());
}

class MyArena extends StatelessWidget {
  const MyArena({super.key});

  @override
  Widget build(BuildContext context) {
    return AdaptiveApp(
      localizationsDelegates: [
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate, // Important!
        GlobalWidgetsLocalizations.delegate,
      ],
      supportedLocales: [Locale('en', ''), Locale('de', ''), Locale('tr', '')],
      // debugShowCheckedModeBanner: false,
      // theme: ThemeData(
      //   colorScheme: ColorScheme.fromSeed(
      //     seedColor: Colors.teal,
      //     brightness: Brightness.dark,
      //   ),
      // ),
      home: AdaptiveScaffold(
        appBar: AdaptiveAppBar(
          title: "MyArena",
          useNativeToolbar: true,
          
          // theme:ThemeData(
          //   colorScheme: ColorScheme.fromSeed(
          //     seedColor: Colors.teal,
          //     brightness: Brightness.dark,
          //   )
          // )
        ),


        // appBar: AdaptiveAppBar(
        //   title: 'My Arena',
        //   actions: [
        //     AdaptiveAppBarAction(
        //       onPressed: () {},
        //       iosSymbol: 'person',
        //       icon: Icons.settings,
        //     ),
        //   ],
        // ),
        bottomNavigationBar: AdaptiveBottomNavigationBar(
          items: [
            AdaptiveNavigationDestination(icon: 'house.fill', label: 'Home'),
            AdaptiveNavigationDestination(
              icon: 'person.fill',
              label: 'Profile',
            ),
          ],
          selectedIndex: 0,
          onTap: (index) {},
        ),
      ),
    );




  }
}
