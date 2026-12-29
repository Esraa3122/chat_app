import 'package:chat_app/core/app_constants/context_ext.dart';
import 'package:chat_app/features/more/data/models/help_question_model.dart';
import 'package:chat_app/features/more/presentation/screens/widgets/help_categories.dart';
import 'package:chat_app/features/more/presentation/screens/widgets/help_question_tile.dart';
import 'package:chat_app/features/more/presentation/screens/widgets/help_search_field.dart';
import 'package:chat_app/features/more/presentation/screens/widgets/more_info_app_bar.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class HelpCenterScreen extends StatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  State<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends State<HelpCenterScreen> {
  final TextEditingController searchController = TextEditingController();
  String selectedCategory = helpCategories.first;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void selectCategory(String category) {
    setState(() => selectedCategory = category);
  }

  String normalize(String text) {
    return text
        .trim()
        .toLowerCase()
        .replaceAll(RegExp('[أإآ]'), 'ا')
        .replaceAll(RegExp('[ً-ْ]'), '')
        .replaceAll('ة', 'ه');
  }

  @override
  Widget build(BuildContext context) {
    final search = normalize(searchController.text);
    final questions = helpQuestions.where((model) {
      final inCategory = selectedCategory == helpCategories.first ||
          model.category == selectedCategory;
      return inCategory &&
          (search.isEmpty ||
              normalize(model.question.tr(context: context)).contains(search) ||
              normalize(model.answer.tr(context: context)).contains(search));
    }).toList();

    return Scaffold(
      backgroundColor: context.color.mainColor,
      appBar: moreInfoAppBar(context, 'help_center'),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 22.w),
          child: Column(
            children: [
              SizedBox(height: 12.h),
              HelpSearchField(
                controller: searchController,
                selectedCategory: selectedCategory,
                onSelected: selectCategory,
                onChanged: (_) => setState(() {}),
              ),
              SizedBox(height: 12.h),
              HelpCategories(
                selectedCategory: selectedCategory,
                onSelected: selectCategory,
              ),
              SizedBox(height: 12.h),
              Expanded(
                child: questions.isEmpty
                    ? Center(
                        child: SingleChildScrollView(
                          child: Column(
                            children: [
                              Text('help_empty'.tr(context: context),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      color: context.color.textColor)),
                              TextButton(
                                onPressed: () {
                                  searchController.clear();
                                  selectCategory(helpCategories.first);
                                },
                                child: Text('help_reset'.tr(context: context),
                                    style: TextStyle(
                                        color: context.color.textSplashColor)),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey((selectedCategory, search)),
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        itemCount: questions.length,
                        itemBuilder: (context, index) {
                          return HelpQuestionTile(model: questions[index]);
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
