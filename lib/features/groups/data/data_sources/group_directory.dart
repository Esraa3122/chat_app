import 'package:chat_app/features/groups/data/models/groups_model.dart';
import 'package:chat_app/features/groups/domain/entities/groups_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:rxdart/rxdart.dart';

typedef Profiles = Map<String, Map<String, dynamic>>;

class GroupDirectory {
  final FirebaseFirestore firestore;
  GroupDirectory(this.firestore);

  // Lookup by ID, never by query order. Legacy groups provide offline fallbacks.
  static GroupsModel resolve(GroupsEntity group, Profiles profiles) {
    String field(int i, String key, List<String> fallback) {
      final profile = profiles[group.members[i]];
      if (profile != null && profile.containsKey(key)) {
        return profile[key] as String? ?? '';
      }
      return i < fallback.length ? fallback[i] : '';
    }

    return GroupsModel(
      id: group.id,
      name: group.name,
      members: group.members,
      memberNames: List.generate(
          group.members.length, (i) => field(i, 'name', group.memberNames)),
      image: List.generate(group.members.length,
          (i) => field(i, 'profile_pic_url', group.image)),
      adminsId: group.adminsId,
      createdAt: group.createdAt,
      lastMessage: group.lastMessage,
      lastMessageTime: group.lastMessageTime,
      unreadCounts: group.unreadCounts,
    );
  }

  Stream<Profiles> watch(List<String> ids) {
    if (ids.isEmpty) return Stream.value({});
    final queries = <Stream<Profiles>>[];
    for (var i = 0; i < ids.length; i += 10) {
      final chunk = ids.skip(i).take(10).toList();
      queries.add(firestore
          .collection('directory')
          .where(FieldPath.documentId, whereIn: chunk)
          .snapshots()
          .map((s) => {for (final d in s.docs) d.id: d.data()})
          .onErrorReturn(<String, Map<String, dynamic>>{}));
    }
    return Rx.combineLatestList(queries)
        .map((parts) => {for (final part in parts) ...part});
  }

  // Incoming messages update the room summary without resubscribing to profiles.
  Stream<List<GroupsModel>> bind(Stream<List<GroupsModel>> rooms) {
    final shared = rooms.shareReplay(maxSize: 1);
    final directory = shared
        .map((groups) =>
            (groups.expand((g) => g.members).toSet().toList()..sort()))
        .distinct(listEquals)
        .switchMap(watch);
    return Rx.combineLatest2(
        shared,
        directory,
        (List<GroupsModel> groups, Profiles profiles) =>
            groups.map((group) => resolve(group, profiles)).toList());
  }
}
