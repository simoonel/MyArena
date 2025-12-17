import 'package:flutter/material.dart';
import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:prova_dart/screens/welcome_screen.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'inserisci_campo_screen.dart';
import '../services/auth_service.dart';

class UserScreen extends StatelessWidget {
  const UserScreen({super.key});

  Future<void> _logout(BuildContext context) async {
    await AuthService.instance.logout();
    if (!context.mounted) return;

    // Navigator.pushAndRemoveUntil(
    //   context,
    //   MaterialPageRoute(builder: (_) => const WelcomeScreen()), //!DA CAPIRE COSA FA STA COSA
    //   (route) => false,
    // );
  }

  @override
  Widget build(BuildContext context) {
    final user=FirebaseAuth.instance.currentUser;

    return AdaptiveScaffold(
      appBar: AdaptiveAppBar(
        title: "Profilo",
        actions: [
          AdaptiveAppBarAction(
            onPressed: () => _logout(context),
            iosSymbol: 'rectangle.portrait.and.arrow.right',    //per ios
            icon: Icons.logout,                                 //per android
          ),
        ],
      ),
      body: StreamBuilder<bool>(
        //ascoltiamo lo stream creato in AuthService
        stream: AuthService.instance.isAdminStream,
        builder: (context,snapshot){
          // se sta caricando mostra la rotellina attiva
          if(snapshot.connectionState==ConnectionState.waiting){
            return const Center(child: CircularProgressIndicator.adaptive());
          }

          //prende il dato, se è nullo lo considera false
          final isAmmininistratore=snapshot.data ?? false;

          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // info utente (foto e email)
                const CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.grey,
                  child: Icon(Icons.person,size:40,color:Colors.white),
                ),
                const SizedBox(height: 12),
                Text(
                  user?.email ?? "Utente", // mostra l'email (o "Utente" se null)
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 18,fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 30),

                //logica amministratore, se è admin mostra il pannello, altrimenti la richiesta
                if(isAmmininistratore)
                  _buildAdminPanel(context)
                else
                  _buildBecomeAdminCard(context),
              ],
            ),
          );
        },
      ),
    );
  }


  // widget per amministratore
  Widget _buildAdminPanel(BuildContext context){
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        // ignore: deprecated_member_use
        border: Border.all(color: Colors.green.withOpacity(0.5)),
        boxShadow: [
          // ignore: deprecated_member_use
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified,color: Colors.green),
              SizedBox(width: 8),
              Text("Sei un amministratore",style: TextStyle(fontWeight: FontWeight.bold,color: Colors.green)),
            ],
          ),
          const SizedBox(height: 16),

          //pulsante per inserire campo
          AdaptiveButton.child(
            onPressed: (){
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InserisciCampo()),
              );
            },
            child: const Text("Inserisci Nuovo Campo"),
          ),
        ],
      ),
    );
  }


  //widget per diventare amministratore
  Widget _buildBecomeAdminCard(BuildContext context){
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow:[
          // ignore: deprecated_member_use
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        children: [
          const Text("Hai un centro sportivo?",style: TextStyle(fontSize: 18,fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          const Text(
            "Diventa amministratore per inserire i tuoi campi!",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey),
          ),
          const SizedBox(height: 20),

          // pulsante diventa admin
          AdaptiveButton.child(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const InserisciCampo()),
              );
            },
            child: const Text("Inserisci un campo e diventa admin!"),
          ),
        ],
      ),
    );
  }


}
