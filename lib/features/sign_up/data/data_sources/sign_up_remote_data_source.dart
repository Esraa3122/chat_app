import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/features/sign_up/data/data_sources/profile_store.dart';
import 'package:chat_app/core/services/google_sign_in_service.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:chat_app/injection_container.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class SignUpRemoteDataSource {
  Future<UserModel> createUserWithEmailAndPassword(
      {required String email,
      required String password,
      required String name,
      required String phone,
      required String countryCode});
  Future<UserModel> signInWithGoogle({required RequestPhone requestPhone});
}

class SignUpRemoteDataSourceImpl extends SignUpRemoteDataSource {
  Future<void> _saveNew(UserModel profile, UserCredential credential,
      {required bool created}) async {
    try {
      await ProfileStore(FirebaseFirestore.instance)
          .save(profile, create: true);
    } catch (error) {
      // Roll back only a newly-created Auth user after a definitive rejection.
      final rejected = error is PhoneFailure ||
          (error is FirebaseException && error.code == 'permission-denied');
      if (created && rejected) {
        try {
          await credential.user!.delete();
        } on FirebaseAuthException {
          await FirebaseAuth.instance.signOut();
          throw const PhoneFailure('registration_cleanup');
        }
      } else {
        await FirebaseAuth.instance.signOut();
      }
      if (error is FirebaseException && error.code == 'permission-denied') {
        throw const PhoneFailure('profile_rules');
      }
      rethrow;
    }
  }

  @override
  Future<UserModel> createUserWithEmailAndPassword(
      {required String email,
      required String password,
      required String name,
      required String phone,
      required String countryCode}) async {
    final number = ProfileStore.requirePhone(phone, countryCode);
    UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );

    UserModel userModel = UserModel(
        uid: userCredential.user!.uid,
        name: name,
        email: email,
        phone: number.national,
        countryCode: countryCode,
        gender: '',
        birthday: '',
        profilePicUrl: null);

    await _saveNew(userModel, userCredential, created: true);
    return userModel;
  }

  @override
  Future<UserModel> signInWithGoogle(
      {required RequestPhone requestPhone}) async {
    final googleUser = await getIt<GoogleSignInService>().signIn();
    if (googleUser == null) {
      throw const PhoneFailure('google_cancelled');
    }

    final googleAuth = googleUser.authentication;
    final idToken = googleAuth.idToken;
    if (idToken == null) {
      throw Exception(
          'Missing Google ID token. Check serverClientId / SHA-1 / OAuth client configuration.');
    }

    final credential = GoogleAuthProvider.credential(idToken: idToken);

    final userCredential =
        await FirebaseAuth.instance.signInWithCredential(credential);
    final firebaseUser = userCredential.user;
    if (firebaseUser == null) {
      throw Exception('Firebase sign-in failed: user is null.');
    }

    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(firebaseUser.uid)
          .get();
      if (doc.exists) return UserModel.fromJson(doc.data()!);
      // Only a new profile needs a number. Never overwrite a returning user's data.
      final number = await requestPhone();
      if (number == null) {
        if (userCredential.additionalUserInfo?.isNewUser == true) {
          await firebaseUser.delete();
        }
        throw const PhoneFailure('google_cancelled');
      }
      final profile = UserModel(
          uid: firebaseUser.uid,
          name: firebaseUser.displayName ??
              googleUser.displayName ??
              googleUser.email.split('@').first,
          email: firebaseUser.email ?? googleUser.email,
          phone: number.national,
          countryCode: '+${number.dial}',
          gender: '',
          birthday: '',
          profilePicUrl: firebaseUser.photoURL ?? googleUser.photoUrl);
      await _saveNew(profile, userCredential,
          created: userCredential.additionalUserInfo?.isNewUser == true);
      return profile;
    } catch (_) {
      if (FirebaseAuth.instance.currentUser?.uid == firebaseUser.uid) {
        await FirebaseAuth.instance.signOut();
      }
      rethrow;
    }
  }
}
