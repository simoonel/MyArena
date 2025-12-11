import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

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

  Future<UserCredential> createUserWithEmailAndPassword({
  required String email,
  required String password,
  required String nome,
  required String cognome,
  required String telefono,
  required String dataNascita,
}) async {
  final cred = await _firebaseAuth.createUserWithEmailAndPassword(
    email: email,
    password: password,
  );

  await FirebaseFirestore.instance
      .collection("users")
      .doc(cred.user!.uid)
      .set({
        "nome": nome,
        "cognome": cognome,
        "email": email,
        "telefono": telefono,
        "dataNascita": dataNascita,
        "createdAt": FieldValue.serverTimestamp(),
      });

  return cred;
}

  // Future<void> createUserWithEmailAndPassword({
  //   required String email,
  //   required String password,
  //   required String nome,
  //   required String cognome,
  //   required String telefono,
  //   required DateTime dataNascita,
  // }) async {
  //   try {
  //     UserCredential cred = await _firebaseAuth.createUserWithEmailAndPassword(
  //       email: email,
  //       password: password,
  //     );
  //     await saveUserData(
  //       uid: cred.user!.uid,
  //       name: nome,
  //       surname: cognome,
  //       phone: telefono,
  //     );
  //   } catch (error) {
  //     print(error);
  //   }
  // }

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
}
