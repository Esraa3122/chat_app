import 'package:chat_app/features/groups/data/data_sources/group_directory.dart';
import 'package:chat_app/features/groups/domain/entities/groups_entity.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LiveGroup extends StatefulWidget {
  final GroupsEntity group;
  final Widget Function(GroupsEntity group) builder;
  const LiveGroup({super.key, required this.group, required this.builder});

  @override
  State<LiveGroup> createState() => _LiveGroupState();
}

class _LiveGroupState extends State<LiveGroup> {
  late final profiles =
      GroupDirectory(FirebaseFirestore.instance).watch(widget.group.members);
  @override
  Widget build(BuildContext context) => StreamBuilder<Profiles>(
      stream: profiles,
      builder: (context, snapshot) => widget.builder(snapshot.hasData
          ? GroupDirectory.resolve(widget.group, snapshot.requireData)
          : widget.group));
}
