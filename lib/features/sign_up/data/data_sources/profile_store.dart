import 'package:chat_app/core/validations/phone_number.dart';
import 'package:chat_app/features/sign_up/data/models/user_model.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:easy_localization/easy_localization.dart';

class PhoneFailure implements Exception {
  final String key;
  const PhoneFailure(this.key);
  @override
  String toString() => key.tr();
}

class ProfileStore {
  final FirebaseFirestore firestore;
  ProfileStore(this.firestore);

  static PhoneNumber requirePhone(String phone, String countryCode) {
    final number = PhoneNumber.parse(phone, countryCode);
    if (number == null) throw const PhoneFailure('enter_valid_number');
    return number;
  }

  static Map<String, dynamic> directoryEntry(UserModel user) => {
        'uid': user.uid,
        'name': user.name,
        'profile_pic_url': user.profilePicUrl,
      };

  Future<Set<String>> _legacy(PhoneNumber number) async {
    final entries = await Future.wait(number.legacyKeys
        .where((s) => s.length <= 15)
        .map((id) => firestore
            .collection('phoneLookup')
            .doc(id)
            .collection('entries')
            .limit(10)
            .get(const GetOptions(source: Source.server))));
    return {
      for (final snapshot in entries)
        for (final entry in snapshot.docs) entry.id
    };
  }

  Future<void> save(UserModel user, {bool create = false}) async {
    final number = requirePhone(user.phone, user.countryCode);
    final private = firestore.collection('users').doc(user.uid);
    final public = firestore.collection('directory').doc(user.uid);
    final claims = firestore.collection('phoneOwners');
    final claim = claims.doc(number.key);
    final oldIds = await _legacy(number);
    await firestore.runTransaction((transaction) async {
      final previous = await transaction.get(private);
      final target = await transaction.get(claim);
      final data = previous.data();
      final oldKey = data?['phone_key'] as String? ?? '';
      final legacy = data != null && data['phone_version'] != 2;
      if ((target.exists && target.data()?['uid'] != user.uid) ||
          (!target.exists && oldIds.any((uid) => uid != user.uid))) {
        throw const PhoneFailure('phone_in_use');
      }
      if (legacy && RegExp(r'^[0-9]{7,15}$').hasMatch(oldKey)) {
        transaction.delete(firestore
            .collection('phoneLookup')
            .doc(oldKey)
            .collection('entries')
            .doc(user.uid));
      }
      if (!legacy && oldKey.isNotEmpty && oldKey != number.key) {
        transaction.delete(claims.doc(oldKey));
      }
      if (!target.exists) transaction.set(claim, {'uid': user.uid});
      transaction.set(
          private,
          {
            ...user.toJson(),
            'phone': number.national,
            'phone_key': number.key,
            'country_code': '+${number.dial}',
            'phone_version': 2,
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

  Future<List<UserModel>> findByPhone(
      PhoneNumber number, String currentUid) async {
    final owner =
        await firestore.collection('phoneOwners').doc(number.key).get();
    final ids =
        owner.exists ? {owner.get('uid') as String} : await _legacy(number);
    final users = <UserModel>[];
    for (final id in ids) {
      if (id == currentUid) continue;
      final doc = await firestore.collection('directory').doc(id).get();
      if (doc.exists) {
        users.add(UserModel.fromJson({
          ...doc.data()!,
          'phone': number.national,
          'country_code': '+${number.dial}'
        }));
      }
    }
    return users;
  }
}
