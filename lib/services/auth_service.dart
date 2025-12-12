import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AuthService {
  AuthService._(); // costruttore privato
  static final AuthService instance = AuthService._(); // singleton

  final FirebaseAuth _firebaseAuth = FirebaseAuth.instance;

  User? get currentUser => _firebaseAuth.currentUser;
  Stream<User?> get authStateChanges => _firebaseAuth.authStateChanges();

  Future<void> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    await _firebaseAuth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }


  Future<void> signUp({
    required String email,
    required String password,
    required String nome,
    required String cognome,
    required String telefono,
    required String dataNascita,
  }) async {
    try {
      // 1. Crea l'utente nell'Autenticazione (Email/Pass)
      UserCredential cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // 2. Se ha successo, salva i dettagli nel Database (Firestore)
      if (cred.user != null) {
        await FirebaseFirestore.instance.collection("users").doc(cred.user!.uid).set({
          "nome": nome,
          "cognome": cognome,
          "email": email,
          "telefono": telefono,
          "dataNascita": dataNascita,
          "isAmministratore": false, // Default: utente normale
          "createdAt": FieldValue.serverTimestamp(), // Data creazione
        });
      }
    } catch (e) {
      // Rilanciamo l'errore così il Controller può mostrarlo all'utente
      rethrow; 
    }
  }

  

  // Future<void> saveUserData({
  //   required String uid,
  //   required String name,
  //   required String surname,
  //   required String phone,
  // }) async {
  //   await _firebaseAuth.instance.collection("users").doc(uid).set({
  //     "name": name,
  //     "surname": surname,
  //     "phone": phone,
  //     "createdAt": _firebaseAuth.serverTimestamp(),
  //   });
  // }

  Future<void> logout() async {
    await _firebaseAuth.signOut();
  }

  Future<void> resetPassword({required String email}) async {
    await _firebaseAuth.sendPasswordResetEmail(email: email);
  }

  //ascolta in tempo reale se l'utente è admin
  Stream<bool> get isAdminStream{
    final user=FirebaseAuth.instance.currentUser;

    if(user==null)return Stream.value(false);

    return FirebaseFirestore.instance
    .collection('users')
    .doc(user.uid)
    .snapshots()
    .map((snapshot){
      final data=snapshot.data();
      //torna true se il campo isAmministratore esiste ed è true
      return data!=null && data['isAmministratore']==true;
    });
  }

  //aggiorna il ruolo su firebase
  Future<void> diventaAmministratore() async{
    final user=FirebaseAuth.instance.currentUser;
    if(user!=null){
      await FirebaseFirestore.instance
      .collection('users')
      .doc(user.uid)
      .set({
        'isAmministratore': true
      }, SetOptions(merge: true)); //non cancella gli altri dati
    }
  }
}
