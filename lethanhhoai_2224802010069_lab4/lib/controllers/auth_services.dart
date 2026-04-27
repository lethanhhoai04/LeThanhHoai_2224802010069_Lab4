import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Tạo tài khoản bằng email/password
  Future<String> createAccountWithEmail(String email, String password) async {
    try {
      UserCredential userCredential =
          await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        await _firestore.collection("users").doc(user.uid).set({
          "uid": user.uid,
          "email": user.email ?? email.trim(),
          "name": "",
          "photoURL": "",
          "provider": "email",
          "createdAt": FieldValue.serverTimestamp(),
          "lastLoginAt": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      return "Account Created";
    } on FirebaseAuthException catch (e) {
      return e.message.toString();
    } catch (e) {
      return e.toString();
    }
  }

  // Đăng nhập bằng email/password
  Future<String> loginWithEmail(String email, String password) async {
    try {
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      User? user = userCredential.user;

      if (user != null) {
        await _firestore.collection("users").doc(user.uid).set({
          "uid": user.uid,
          "email": user.email ?? email.trim(),
          "name": user.displayName ?? "",
          "photoURL": user.photoURL ?? "",
          "provider": "email",
          "lastLoginAt": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      return "Login Successful";
    } on FirebaseAuthException catch (e) {
      return e.message.toString();
    } catch (e) {
      return e.toString();
    }
  }

  // Đăng xuất
  Future<void> logout() async {
    await _auth.signOut();

    if (!kIsWeb) {
      try {
        if (await GoogleSignIn().isSignedIn()) {
          await GoogleSignIn().signOut();
        }
      } catch (e) {
        print("GOOGLE SIGN OUT ERROR: $e");
      }
    }
  }

  // Kiểm tra đã đăng nhập chưa
  Future<bool> isLoggedIn() async {
    User? user = _auth.currentUser;
    return user != null;
  }

  // Đăng nhập Google
  Future<String> continueWithGoogle() async {
    try {
      UserCredential userCredential;

      if (kIsWeb) {
        // Dùng popup cho web
        GoogleAuthProvider googleProvider = GoogleAuthProvider();
        googleProvider.addScope('email');
        userCredential = await _auth.signInWithPopup(googleProvider);
      } else {
        // Dùng GoogleSignIn cho mobile
        final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();

        if (googleUser == null) {
          return "Google Login Cancelled";
        }

        final GoogleSignInAuthentication gAuth =
            await googleUser.authentication;

        final OAuthCredential creds = GoogleAuthProvider.credential(
          accessToken: gAuth.accessToken,
          idToken: gAuth.idToken,
        );

        userCredential = await _auth.signInWithCredential(creds);
      }

      User? user = userCredential.user;

      if (user != null) {
        await _firestore.collection("users").doc(user.uid).set({
          "uid": user.uid,
          "email": user.email ?? "",
          "name": user.displayName ?? "",
          "photoURL": user.photoURL ?? "",
          "phoneNumber": user.phoneNumber ?? "",
          "provider": "google",
          "createdAt": FieldValue.serverTimestamp(),
          "lastLoginAt": FieldValue.serverTimestamp(),
        }, SetOptions(merge: true));
      }

      return "Google Login Successful";
    } on FirebaseAuthException catch (e) {
      return e.message.toString();
    } catch (e) {
      return e.toString();
    }
  }
}