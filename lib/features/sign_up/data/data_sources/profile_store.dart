import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileStore {
  final FirebaseFirestore firestore;

  ProfileStore(this.firestore);

  static String phoneKey(String phone) =>
      phone.replaceAll(RegExp(r'[^0-9]'), '');

  static Map<String, dynamic> directoryEntry(UserModel user) => {
        'uid': user.uid,
        'name': user.name,
        'profile_pic_url': user.profilePicUrl,
      };

  Future<void> save(UserModel user, {bool create = false}) async {
    final private = firestore.collection('users').doc(user.uid);
    final public = firestore.collection('directory').doc(user.uid);
    final phone = phoneKey(user.phone);
    final phones = firestore.collection('phoneLookup');
    await firestore.runTransaction((transaction) async {
      final previous = await transaction.get(private);
      final oldPhone = previous.data()?['phone_key'] as String? ?? '';
      if (oldPhone.isNotEmpty && oldPhone != phone) {
        transaction
            .delete(phones.doc(oldPhone).collection('entries').doc(user.uid));
      }
      if (phone.isNotEmpty) {
        transaction.set(phones.doc(phone).collection('entries').doc(user.uid),
            {'uid': user.uid});
      }
      transaction.set(
          private,
          {
            ...user.toJson(),
            'phone_key': phone,
            if (create) 'createdAt': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true));
      transaction.set(public, directoryEntry(user));
    });
  }

  Future<void> updatePhoto(String uid, String url) async {
    final batch = firestore.batch();
    for (final name in ['users', 'directory']) {
      batch.update(
          firestore.collection(name).doc(uid), {'profile_pic_url': url});
    }
    await batch.commit();
  }

  Future<List<UserModel>> findByPhone(String phone, String currentUid) async {
    final key = phoneKey(phone);
    if (key.length < 7 || key.length > 15) return [];
    final matches = await firestore
        .collection('phoneLookup')
        .doc(key)
        .collection('entries')
        .limit(10)
        .get();
    final users = <UserModel>[];
    for (final match in matches.docs) {
      if (match.id == currentUid) continue;
      final doc = await firestore.collection('directory').doc(match.id).get();
      if (doc.exists) {
        users.add(UserModel.fromJson({...doc.data()!, 'phone': phone}));
      }
    }
    return users;
  }
}
