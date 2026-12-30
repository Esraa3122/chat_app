import 'package:chat_app/config/themes/message_entity_extension.dart';
import 'package:chat_app/features/message/data/models/message_model.dart';
import 'package:chat_app/features/message/domain/entities/message_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class MessageGroupsRemoteDataSource {
  Future<void> sendGroupMessage({
    required String message,
    required String groupId,
    String? type,
    MessageEntity? replyMessage,
  });
  Stream<List<MessageModel>> getGroupMessages(String groupId);
  Future<void> markMessageAsRead(String groupId, String messageId);
}

class MessageGroupsRemoteDataSourceImpl
    implements MessageGroupsRemoteDataSource {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Future<void> sendGroupMessage(
      {required String message,
      required String groupId,
      String? type,
      MessageEntity? replyMessage}) async {
    String msgId = FirebaseFirestore.instance
        .collection("groups")
        .doc(groupId)
        .collection("messages")
        .doc()
        .id;
    String myUid = FirebaseAuth.instance.currentUser!.uid;

    MessageModel messagesModel = MessageModel(
      id: msgId,
      message: message,
      createdAt: DateTime.now(),
      toId: "",
      fromId: myUid,
      type: type ?? "text",
      read: "",
      replyMessage: replyMessage,
    );

    final room = firestore.collection('groups').doc(groupId);
    final groupDoc = await room.get();
    if (!groupDoc.exists) throw StateError('Group not found');
    final batch = firestore.batch();
    batch.set(room.collection('messages').doc(msgId), messagesModel.toJson());
    final data = groupDoc.data()!;
    List<dynamic> members = data['members'] ?? [];

    Map<String, dynamic> updates = {
      "last_message": messagesModel.typeText,
      "last_message_time": DateTime.now().millisecondsSinceEpoch.toString(),
    };

    for (String memberId in members) {
      if (memberId != myUid) {
        updates['unread_counts.$memberId'] = FieldValue.increment(1);
      }
    }

    batch.update(room, updates);
    await batch.commit();
  }

  @override
  Stream<List<MessageModel>> getGroupMessages(String groupId) {
    return firestore
        .collection("groups")
        .doc(groupId)
        .collection("messages")
        .orderBy("created_at", descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => MessageModel.fromJson(doc.data()))
            .toList());
  }

  @override
  Future<void> markMessageAsRead(String groupId, String messageId) async {
    await FirebaseFirestore.instance
        .collection("groups")
        .doc(groupId)
        .collection("messages")
        .doc(messageId)
        .update({"read": "read"});
  }
}
