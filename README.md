<p align="center">
  <img src="docs/logo.png" alt="Logo MyArena" width="120">
</p>

<h1 align="center">MyArena</h1>

<p align="center">
  <b>Prenota il campo. Trova i giocatori.</b><br>
  App Flutter per prenotare campi di calcio a 5, padel, tennis e basket e completare la squadra con il matchmaking.
</p>

<p align="center">
  <img alt="Flutter" src="https://img.shields.io/badge/Flutter-Dart%203.9-02569B?logo=flutter">
  <img alt="Firebase" src="https://img.shields.io/badge/Backend-Firebase-FFCA28?logo=firebase&logoColor=black">
  <img alt="Piattaforme" src="https://img.shields.io/badge/Piattaforme-iOS%20%7C%20Android-028090">
</p>

Progetto d'esame di **Ingegneria del Software** · Università della Calabria · A.A. 2025-2026
Autori: **Simone Leone**, **Mirko Paonessa**

---

## Indice

- [Funzionalità](#funzionalità)
- [Schermate](#schermate)
- [Tecnologie](#tecnologie)
- [Architettura](#architettura)
- [Struttura del progetto](#struttura-del-progetto)
- [Avvio in locale](#avvio-in-locale)
- [Autori](#autori)

## Funzionalità

**Accesso**
- Registrazione con nome, cognome, email, telefono, città e data di nascita.
- Password robusta: almeno 8 caratteri, con maiuscola, minuscola, numero e simbolo.
- Login, logout e recupero password con Firebase Authentication. Se la sessione è attiva l'app apre direttamente la Home.

**Trova un campo**
- Posizione tramite GPS, con il nome della città. Si può cambiare cercando un indirizzo.
- Campi ordinati per distanza («850 m da te», «4.2 km da te»).
- Filtri per sport (Calcio a 5, Basket, Tennis, Padel) e ricerca per nome.

**Prenotazione**
- Scheda del campo con prezzo, descrizione e indirizzo apribile in Mappe.
- Slot da un'ora tra apertura e chiusura. Sono mostrati solo quelli liberi e non ancora passati.
- Prima di salvare l'app controlla che lo slot sia ancora libero e che l'utente non abbia, alla stessa ora, una disponibilità di matchmaking attiva o un invito già accettato.

**Le mie prenotazioni**
- Schede Future, Passate e Inviti.
- Modifica di data e orario, con lo slot attuale evidenziato. Gli inviti già inviati vengono annullati.
- Cancellazione con conferma.

**Matchmaking e inviti**
- Ogni utente indica sport, data e fascia oraria in cui è libero e sceglie se essere visibile.
- Chi organizza una partita vede i giocatori disponibili per quello sport e quell'orario e manda un invito che scade dopo 15, 30 o 60 minuti.
- L'invitato vede il conto alla rovescia e accetta o rifiuta. Con «Partita al completo» l'organizzatore chiude le iscrizioni e annulla gli inviti in attesa.

**Notifiche push**
- Ogni notifica è un documento in `users/{userId}/notifiche`. La Cloud Function `sendPushNotification` la invia al telefono con Firebase Cloud Messaging.

**Area gestore**
- Chi ha un centro sportivo inserisce il primo campo e diventa amministratore.
- Dal profilo può modificare o eliminare i suoi campi. Eliminando un campo si cancellano anche le relative prenotazioni.

**Tema chiaro e scuro**
- L'app segue il tema del telefono (`ThemeMode.system`) con temi Material e Cupertino definiti in `AppTheme`.
- Su iOS 26 la barra di navigazione usa il Liquid Glass nativo, su Android lo stile Material.

## Schermate

<table>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/01-benvenuto.png" width="200" alt="Benvenuto"><br><sub>Benvenuto</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/02-registrazione.png" width="200" alt="Registrazione"><br><sub>Registrazione</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/03-home.png" width="200" alt="Home"><br><sub>Home</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/05-dettaglio-campo.png" width="200" alt="Dettaglio campo"><br><sub>Dettaglio campo</sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/06-prenotazione-confermata.png" width="200" alt="Prenotazione confermata"><br><sub>Prenotazione confermata</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/07-prenotazioni.png" width="200" alt="Le mie prenotazioni"><br><sub>Le mie prenotazioni</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/08-matchmaking.png" width="200" alt="Matchmaking"><br><sub>Matchmaking</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/09-dettaglio-partita.png" width="200" alt="Dettaglio partita"><br><sub>Dettaglio partita</sub></td>
  </tr>
  <tr>
    <td align="center" width="25%"><img src="docs/screenshots/10-giocatori-disponibili.png" width="200" alt="Giocatori disponibili"><br><sub>Giocatori disponibili</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/11-inviti.png" width="200" alt="I miei inviti"><br><sub>I miei inviti</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/12-profilo.png" width="200" alt="Profilo"><br><sub>Profilo</sub></td>
    <td align="center" width="25%"><img src="docs/screenshots/13-inserisci-campo.png" width="200" alt="Inserisci campo"><br><sub>Inserisci campo</sub></td>
  </tr>
</table>

### Tema chiaro e scuro

<table>
  <tr>
    <td align="center" width="50%"><img src="docs/screenshots/03-home.png" width="200" alt="Tema chiaro"><br><sub>Tema chiaro</sub></td>
    <td align="center" width="50%"><img src="docs/screenshots/04-home-scuro.png" width="200" alt="Tema scuro"><br><sub>Tema scuro</sub></td>
  </tr>
</table>

## Tecnologie

| Area | Strumento |
|---|---|
| App | Flutter, Dart 3.9 |
| Interfaccia | [`adaptive_platform_ui`](https://pub.dev/packages/adaptive_platform_ui), `flutter_svg` |
| Stato | `provider` |
| Backend | Firebase Authentication, Cloud Firestore, Cloud Storage |
| Notifiche | Firebase Cloud Messaging, Cloud Functions (Node.js 18) |
| Posizione | `geolocator`, `geocoding` |
| Collegamenti esterni | `url_launcher` (Mappe, chiamata all'organizzatore) |

## Architettura

L'app è organizzata a livelli. Ogni livello usa solo quello sottostante.

```
UI            lib/screens, lib/sheets, lib/widget
   │
Applicazione  lib/controllers, lib/providers
   │
Dominio       lib/Model  (Campo, Prenotazione, Slot)
   │
Servizi       lib/services + Firebase (Auth, Firestore, Storage, Messaging, Functions)
```

Collezioni Firestore usate: `users` (con la sottocollezione `notifiche`), `campi`, `prenotazioni`, `disponibilita`, `inviti`.

## Struttura del progetto

```
lib/
├── main.dart              # avvio, Firebase, provider, temi
├── Model/                 # Campo, Prenotazione, Slot
├── controllers/           # logica delle schermate e tema (app_theme.dart)
├── providers/             # CampiProvider, GeoProvider, MatchmakingProvider
├── screens/               # schermate dell'app
├── services/              # autenticazione e notifiche
├── sheets/                # login, registrazione, recupero password, dialoghi
└── widget/                # componenti riutilizzabili (SlotPicker, FiltroCampo, …)
functions/                 # Cloud Function per le notifiche push
assets/images/             # logo e icone degli sport
```

## Avvio in locale

**Requisiti**
- Flutter SDK stabile con Dart 3.9.2 o superiore
- Xcode e CocoaPods per iOS (iOS 14 o superiore), Android Studio per Android
- Un progetto Firebase con Authentication (email e password), Firestore, Storage e Cloud Messaging attivi

**Passi**

```bash
git clone https://github.com/simoonel/MyArena.git
cd MyArena
flutter pub get
flutter run
```

La repo contiene già la configurazione del progetto Firebase usato durante lo sviluppo. Per collegare l'app a un progetto Firebase tuo, rigenera i file di configurazione con FlutterFire:

```bash
dart pub global activate flutterfire_cli
flutterfire configure
```

**Cloud Function per le notifiche** (facoltativa, richiede il piano Blaze di Firebase):

```bash
cd functions
npm install
firebase deploy --only functions
```

## Autori

- **Simone Leone** · [@simoonel](https://github.com/simoonel)
- **Mirko Paonessa** · [@mirkopaonessa](https://github.com/mirkopaonessa)

Progetto realizzato per l'esame di Ingegneria del Software, Università della Calabria, A.A. 2025-2026.
