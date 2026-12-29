class HelpQuestionModel {
  final String category;
  final String question;
  final String answer;

  const HelpQuestionModel({
    required this.category,
    required this.question,
    required this.answer,
  });
}

const helpCategories = ['help_general', 'help_account', 'chats', 'groups'];

const helpQuestions = [
  HelpQuestionModel(
    category: 'help_account',
    question: 'help_register_question',
    answer: 'help_register_answer',
  ),
  HelpQuestionModel(
    category: 'help_account',
    question: 'help_password_question',
    answer: 'help_password_answer',
  ),
  HelpQuestionModel(
    category: 'help_account',
    question: 'help_signin_question',
    answer: 'help_signin_answer',
  ),
  HelpQuestionModel(
    category: 'groups',
    question: 'help_group_question',
    answer: 'help_group_answer',
  ),
  HelpQuestionModel(
    category: 'chats',
    question: 'help_friend_question',
    answer: 'help_friend_answer',
  ),
  HelpQuestionModel(
    category: 'chats',
    question: 'help_reply_question',
    answer: 'help_reply_answer',
  ),
  HelpQuestionModel(
    category: 'help_account',
    question: 'help_profile_question',
    answer: 'help_profile_answer',
  ),
  HelpQuestionModel(
    category: 'groups',
    question: 'help_find_group_question',
    answer: 'help_find_group_answer',
  ),
  HelpQuestionModel(
    category: 'help_general',
    question: 'help_language_question',
    answer: 'help_language_answer',
  ),
  HelpQuestionModel(
    category: 'help_general',
    question: 'help_theme_question',
    answer: 'help_theme_answer',
  ),
];
