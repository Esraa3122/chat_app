import 'package:chat_app/core/app_constants/story_constants.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class ListOfColorStory extends StatelessWidget {
  const ListOfColorStory(
      {super.key, required this.onSelected, required this.selectedClr});
  final ValueChanged<int> onSelected;
  final int selectedClr;

  @override
  Widget build(BuildContext context) {
    final palette = StoryConstants.gradients.entries.toList();
    return Container(
        height: 58,
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            color: const Color(0x55091021),
            border: Border.all(color: Colors.white24)),
        clipBehavior: Clip.antiAlias,
        child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 6),
            itemCount: palette.length,
            itemBuilder: (context, i) {
              final choice = palette[i];
              final selected = selectedClr == choice.key;
              return Semantics(
                  button: true,
                  selected: selected,
                  label: "${'story_gradient'.tr()} ${i + 1}",
                  child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => onSelected(choice.key),
                      child: SizedBox(
                          width: 48,
                          child: Center(
                              child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 180),
                                  width: selected ? 42 : 34,
                                  height: selected ? 42 : 34,
                                  decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient:
                                          StoryConstants.gradient(choice.value),
                                      border: Border.all(
                                          color: selected
                                              ? Colors.white
                                              : Colors.white38,
                                          width: selected ? 2.5 : 1)),
                                  child: selected
                                      ? Icon(Icons.check_rounded,
                                          size: 21,
                                          color: StoryConstants.ink(
                                              choice.key, choice.value))
                                      : null)))));
            }));
  }
}
