import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:provider/provider.dart';

import '../providers/matchmaking_provider.dart';

class MatchmakingScreen extends StatelessWidget {
  const MatchmakingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final mm = context.watch<MatchmakingProvider>();

    return AdaptiveScaffold(
      appBar: const AdaptiveAppBar(
        title: "Matchmaking",
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              mm.isOnline ? "Sei ONLINE" : "Sei OFFLINE",
              style: const TextStyle(fontSize: 28),
            ),
            const SizedBox(height: 20),
            AdaptiveButton.child(
              onPressed: () => mm.toggleOnline(),
              child: Text(mm.isOnline ? "Vai offline" : "Vai online"),
            ),
          ],
        ),
      ),
    );
  }
}
