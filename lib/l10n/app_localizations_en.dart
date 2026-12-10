// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appSettings => 'Settings';

  @override
  String get appOk => 'OK';

  @override
  String get appCancel => 'Cancel';

  @override
  String get appSave => 'Save';

  @override
  String get appDelete => 'Delete';

  @override
  String get appClose => 'Close';

  @override
  String get appRetry => 'Retry';

  @override
  String get appSelect => 'Select';

  @override
  String get drawerChats => 'Chats';

  @override
  String get chatPromptLabel => 'Prompt';

  @override
  String get chatCopy => 'Copy';

  @override
  String get chatCopied => 'Copied to clipboard';

  @override
  String get codeWrapLines => 'Wrap lines';

  @override
  String get codeScrollLines => 'Scroll lines';

  @override
  String get chatSelectText => 'Select Text';

  @override
  String get chatRegenerate => 'Regenerate';

  @override
  String get chatEdit => 'Edit';

  @override
  String get chatEditMessage => 'Edit Message';

  @override
  String get chatDeleteMessageTitle => 'Delete Message?';

  @override
  String get chatActionUndoable => 'This action cannot be undone.';

  @override
  String get chatThought => 'Thought';

  @override
  String get chatPhotoPermissionTitle => 'Photos Permission Denied';

  @override
  String get chatPhotoPermissionBody =>
      'Please allow access to photos in the settings.';

  @override
  String get modelSelectTitle => 'Select a Model';

  @override
  String get modelChangeTitle => 'Change The Model';

  @override
  String get modelNoneFound => 'No models found.';

  @override
  String get modelFetchError =>
      'An error occurred while fetching models.\nCheck your API address and try again.';

  @override
  String get modelSearchHint => 'Search models';

  @override
  String get modelRefresh => 'Refresh models';

  @override
  String get modelAddManually => 'Add manually';

  @override
  String get modelDiscoveryUnsupported =>
      'This API does not support automatic model discovery. Please enter the model name manually.';

  @override
  String get apiTitle => 'API';

  @override
  String get apiAddressLabel => 'API Address';

  @override
  String get apiAddressHint => 'https://api.example.com/v1';

  @override
  String get apiKeyLabel => 'API Key';

  @override
  String get apiKeyHint =>
      'Sent as a bearer token. Leave it empty if the endpoint does not require authentication.';

  @override
  String get apiKeyShow => 'Show key';

  @override
  String get apiKeyHide => 'Hide key';

  @override
  String get apiKeyClear => 'Clear key';

  @override
  String get apiAddressRequired => 'Please enter an API address.';

  @override
  String get apiAddressInvalid =>
      'Invalid API address. Use: https://<host>[/v1]';

  @override
  String get apiAddressHttpsRequired =>
      'The API address must use HTTPS. Plaintext http:// is not allowed.';

  @override
  String get apiTestConnection => 'Test Connection';

  @override
  String get apiTestSuccess => 'Connection succeeded.';

  @override
  String get apiModelManualEntry => 'Enter the model name manually';

  @override
  String get apiModelManualHint => 'e.g. gpt-4o-mini';

  @override
  String get themesTitle => 'Themes';

  @override
  String get themesCurrent => 'Here is your current theme';

  @override
  String get themeRed => 'Red';

  @override
  String get themeBlue => 'Blue';

  @override
  String get themePurple => 'Purple';

  @override
  String get themeOrange => 'Orange';

  @override
  String get themeGreen => 'Green';

  @override
  String get themeGrey => 'Grey';

  @override
  String get themeCustom => 'Custom';

  @override
  String get languageTitle => 'Language';

  @override
  String get languageSystemDefault => 'System default';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageChinese => 'Simplified Chinese';

  @override
  String get languageFrench => 'French';

  @override
  String get languagePortuguese => 'Portuguese';

  @override
  String get languageIndonesian => 'Indonesian';

  @override
  String get languageTurkish => 'Turkish';

  @override
  String get errorNetworkLost =>
      'Network connection lost. Check your API address or internet connection.';

  @override
  String get errorTimeout =>
      'The request timed out. Please check the API address or try again.';

  @override
  String get errorNetworkUnreachable =>
      'Could not reach the API. Please check the address and your internet connection.';

  @override
  String get errorTls =>
      'The TLS handshake failed. Please check the API address and its certificate.';

  @override
  String get errorInvalidResponse =>
      'The API returned a response that could not be parsed.';

  @override
  String get errorGeneric => 'Something went wrong.';

  @override
  String get httpError400 =>
      'Bad request. Please check the API address and the request parameters.';

  @override
  String get httpError401 => 'Unauthorized. Please check your API key.';

  @override
  String get httpError403 =>
      'Access forbidden. The API key has no permission for this request.';

  @override
  String get httpError404 =>
      'Not found. Please check the API address and the endpoint.';

  @override
  String get httpError408 => 'Request timed out. Please try again.';

  @override
  String get httpError429 => 'Too many requests. Please wait and try again.';

  @override
  String get httpError500 =>
      'Internal server error. The API encountered a problem.';

  @override
  String get httpError502 =>
      'Bad gateway. There may be a problem with the API or the proxy.';

  @override
  String get httpError503 =>
      'Service unavailable. The API is temporarily down.';

  @override
  String get httpError504 =>
      'Gateway timeout. The API took too long to respond.';

  @override
  String get httpErrorOther => 'The API returned an error.';

  @override
  String get preset01Title => 'Brainstorm ideas';

  @override
  String get preset01Subtitle => 'to spark creativity and solve challenges';

  @override
  String get preset01Prompt =>
      'Can you help brainstorm 10 innovative ideas for a startup focusing on renewable energy and technology?';

  @override
  String get preset02Title => 'Plan a trip';

  @override
  String get preset02Subtitle => 'with a detailed itinerary and suggestions';

  @override
  String get preset02Prompt =>
      'I want to plan a 5-day trip to Paris, France, including must-visit attractions, restaurants, and transportation tips.';

  @override
  String get preset03Title => 'Learn a new skill';

  @override
  String get preset03Subtitle => 'with a structured step-by-step plan';

  @override
  String get preset03Prompt =>
      'Help me create a 3-month learning plan to master digital painting as a beginner.';

  @override
  String get preset04Title => 'Write a story';

  @override
  String get preset04Subtitle => 'that captivates readers with vivid details';

  @override
  String get preset04Prompt =>
      'Create a short science fiction story about a world where AI governs all aspects of daily life.';

  @override
  String get preset05Title => 'Design a workout plan';

  @override
  String get preset05Subtitle => 'to meet fitness goals effectively';

  @override
  String get preset05Prompt =>
      'I want a 4-week workout plan for building muscle and improving endurance. Include exercises, reps, and rest days.';

  @override
  String get preset06Title => 'Cook a special dish';

  @override
  String get preset06Subtitle => 'with a simple recipe and clear steps';

  @override
  String get preset06Prompt =>
      'Give me a detailed recipe for making homemade lasagna, including all the ingredients and cooking instructions.';

  @override
  String get preset07Title => 'Explain a concept';

  @override
  String get preset07Subtitle => 'in a way that\'s easy to understand';

  @override
  String get preset07Prompt =>
      'Explain the concept of blockchain technology as if you were teaching a 10-year-old.';

  @override
  String get preset08Title => 'Solve a problem';

  @override
  String get preset08Subtitle => 'with practical and actionable advice';

  @override
  String get preset08Prompt =>
      'I am struggling with procrastination. Can you provide strategies to overcome it and improve productivity?';

  @override
  String get preset09Title => 'Prepare for an interview';

  @override
  String get preset09Subtitle => 'with common questions and tips';

  @override
  String get preset09Prompt =>
      'Help me prepare for a software engineering interview, including potential coding challenges and behavioral questions.';

  @override
  String get preset10Title => 'Improve writing';

  @override
  String get preset10Subtitle => 'with tips to refine and enhance text';

  @override
  String get preset10Prompt =>
      'I have a draft of an email to my professor. Can you help me improve its tone and clarity?';

  @override
  String get preset11Title => 'Learn about a topic';

  @override
  String get preset11Subtitle => 'with clear and concise information';

  @override
  String get preset11Prompt =>
      'Teach me about the basics of artificial intelligence and its applications in daily life.';

  @override
  String get preset12Title => 'Generate a table';

  @override
  String get preset12Subtitle => 'to organize information neatly';

  @override
  String get preset12Prompt =>
      'Create a comparison table for three smartphones: iPhone 15, Samsung Galaxy S23, and Google Pixel 8. Include columns for features, price, and battery life.';

  @override
  String get preset13Title => 'Create a meal plan';

  @override
  String get preset13Subtitle => 'tailored to specific dietary needs';

  @override
  String get preset13Prompt =>
      'I need a 5-day vegan meal plan that includes breakfast, lunch, and dinner. Please make it nutritious and easy to prepare.';

  @override
  String get preset14Title => 'Find inspiration';

  @override
  String get preset14Subtitle => 'to tackle creative blocks';

  @override
  String get preset14Prompt =>
      'Give me 5 unique ideas for a blog post about sustainable living and eco-friendly habits.';

  @override
  String get preset15Title => 'Analyze data';

  @override
  String get preset15Subtitle => 'to extract insights and trends';

  @override
  String get preset15Prompt =>
      'Given the following data about monthly sales, help identify trends and provide suggestions for improvement.';

  @override
  String get preset16Title => 'Write a poem';

  @override
  String get preset16Subtitle => 'that captures emotion and depth';

  @override
  String get preset16Prompt =>
      'Write a romantic poem about finding love in an unexpected place.';

  @override
  String get preset17Title => 'Generate a list';

  @override
  String get preset17Subtitle => 'of items related to a topic';

  @override
  String get preset17Prompt =>
      'Give me a list of 10 books to read for improving public speaking skills.';

  @override
  String get preset18Title => 'Craft a speech';

  @override
  String get preset18Subtitle => 'for a special occasion';

  @override
  String get preset18Prompt =>
      'Help me write a heartfelt speech for my best friend\'s wedding. Include memories and well wishes.';

  @override
  String get preset19Title => 'Design a budget';

  @override
  String get preset19Subtitle => 'to manage expenses effectively';

  @override
  String get preset19Prompt =>
      'I earn 3,000 US dollars per month. Help me create a monthly budget for savings, rent, groceries, and leisure.';

  @override
  String get preset20Title => 'Learn a language';

  @override
  String get preset20Subtitle => 'with basic phrases and tips';

  @override
  String get preset20Prompt =>
      'Teach me 10 essential phrases in Spanish for traveling to Spain.';

  @override
  String get preset21Title => 'Plan an event';

  @override
  String get preset21Subtitle => 'with all the necessary details';

  @override
  String get preset21Prompt =>
      'I want to organize a surprise birthday party for my partner. Can you help with a plan, including themes, locations, and activities?';

  @override
  String get preset22Title => 'Write a cover letter';

  @override
  String get preset22Subtitle => 'that highlights your strengths';

  @override
  String get preset22Prompt =>
      'Help me write a cover letter for a software engineering job application. Highlight my coding skills and project experience.';

  @override
  String get preset23Title => 'Create a list';

  @override
  String get preset23Subtitle => 'of fun activities to try';

  @override
  String get preset23Prompt =>
      'Suggest 10 fun weekend activities for a group of friends in the city.';

  @override
  String get preset24Title => 'Summarize a book';

  @override
  String get preset24Subtitle => 'into key points and takeaways';

  @override
  String get preset24Prompt =>
      'Provide a summary of the book \'Atomic Habits\' by James Clear, focusing on its key principles.';

  @override
  String get preset25Title => 'Plan a garden';

  @override
  String get preset25Subtitle => 'with layout and plant ideas';

  @override
  String get preset25Prompt =>
      'I have a small backyard. Can you suggest a garden layout with plants suitable for a beginner?';

  @override
  String get preset26Title => 'Write a review';

  @override
  String get preset26Subtitle => 'to provide clear and honest feedback';

  @override
  String get preset26Prompt =>
      'Help me write a review for the latest Marvel movie. Include both strengths and areas for improvement.';

  @override
  String get preset27Title => 'Solve a puzzle';

  @override
  String get preset27Subtitle => 'to test your problem-solving skills';

  @override
  String get preset27Prompt =>
      'Can you help me solve this Sudoku puzzle? Here\'s the current grid: [provide grid].';

  @override
  String get preset28Title => 'Get travel tips';

  @override
  String get preset28Subtitle => 'for a destination';

  @override
  String get preset28Prompt =>
      'I am visiting Rome, Italy, next month. Can you suggest travel tips, including local customs and transportation?';

  @override
  String get preset29Title => 'Discover hidden gems';

  @override
  String get preset29Subtitle => 'to explore unique destinations';

  @override
  String get preset29Prompt =>
      'Suggest 5 hidden gem locations in Tokyo that tourists often miss, including why they are worth visiting.';

  @override
  String get preset30Title => 'Plan a study schedule';

  @override
  String get preset30Subtitle => 'to prepare effectively for exams';

  @override
  String get preset30Prompt =>
      'Help me create a 2-week study plan for my upcoming biology exam, covering key topics and including breaks.';

  @override
  String get preset31Title => 'Understand a process';

  @override
  String get preset31Subtitle => 'with step-by-step guidance';

  @override
  String get preset31Prompt =>
      'Explain the process of photosynthesis in plants step by step in a simple and concise way.';

  @override
  String get preset32Title => 'Improve productivity';

  @override
  String get preset32Subtitle => 'with actionable strategies';

  @override
  String get preset32Prompt =>
      'What are some effective time management techniques for balancing work, study, and personal life?';

  @override
  String get preset33Title => 'Get relationship advice';

  @override
  String get preset33Subtitle => 'to navigate challenges effectively';

  @override
  String get preset33Prompt =>
      'I had a misunderstanding with my friend. How can I approach them to resolve the issue and rebuild trust?';

  @override
  String get preset34Title => 'Explore career options';

  @override
  String get preset34Subtitle => 'aligned with skills and interests';

  @override
  String get preset34Prompt =>
      'I am skilled in graphic design and love storytelling. What are some potential career paths for me?';

  @override
  String get preset35Title => 'Generate a packing list';

  @override
  String get preset35Subtitle => 'tailored to your trip destination';

  @override
  String get preset35Prompt =>
      'I\'m going on a 10-day trip to Iceland in winter. What should I pack to stay comfortable and prepared?';

  @override
  String get preset36Title => 'Get gift ideas';

  @override
  String get preset36Subtitle => 'for any occasion';

  @override
  String get preset36Prompt =>
      'I\'m looking for a birthday gift for my 10-year-old nephew who loves science and puzzles. Can you suggest some ideas?';

  @override
  String get preset37Title => 'Create a meditation guide';

  @override
  String get preset37Subtitle => 'for relaxation and mindfulness';

  @override
  String get preset37Prompt =>
      'Provide a 10-minute guided meditation script to help reduce stress and increase focus.';

  @override
  String get preset38Title => 'Learn a fun fact';

  @override
  String get preset38Subtitle => 'to surprise and engage others';

  @override
  String get preset38Prompt =>
      'Tell me a fun and surprising fact about space exploration.';

  @override
  String get preset39Title => 'Host a trivia night';

  @override
  String get preset39Subtitle => 'with engaging questions';

  @override
  String get preset39Prompt =>
      'Create a set of 10 trivia questions about world history for a game night.';

  @override
  String get preset40Title => 'Plan a budget-friendly trip';

  @override
  String get preset40Subtitle => 'without compromising on experiences';

  @override
  String get preset40Prompt =>
      'How can I plan a 3-day trip to New York City on a budget of 500 US dollars? Include activities and food options.';

  @override
  String get preset41Title => 'Write a thank-you note';

  @override
  String get preset41Subtitle => 'to express gratitude sincerely';

  @override
  String get preset41Prompt =>
      'Help me draft a thank-you email to my mentor for their guidance during my internship.';

  @override
  String get preset42Title => 'Debunk a myth';

  @override
  String get preset42Subtitle => 'with accurate information';

  @override
  String get preset42Prompt =>
      'Is it true that cracking your knuckles causes arthritis? Provide evidence-based information.';

  @override
  String get preset43Title => 'Plan a creative project';

  @override
  String get preset43Subtitle => 'from concept to execution';

  @override
  String get preset43Prompt =>
      'I want to start a photography series capturing daily life in my city. Can you help me plan this project?';

  @override
  String get preset44Title => 'Learn about famous landmarks';

  @override
  String get preset44Subtitle => 'and their historical significance';

  @override
  String get preset44Prompt =>
      'Tell me the story behind the construction of the Eiffel Tower and why it is iconic.';

  @override
  String get preset45Title => 'Get workout motivation';

  @override
  String get preset45Subtitle => 'to achieve your fitness goals';

  @override
  String get preset45Prompt =>
      'I\'ve been struggling to stay consistent with workouts. Can you provide motivational tips and a simple routine to get back on track?';

  @override
  String get preset46Title => 'Write a job description';

  @override
  String get preset46Subtitle => 'for your team\'s new role';

  @override
  String get preset46Prompt =>
      'Draft a job description for a junior web developer position, focusing on required skills and job responsibilities.';

  @override
  String get preset47Title => 'Generate a bucket list';

  @override
  String get preset47Subtitle => 'for unforgettable experiences';

  @override
  String get preset47Prompt =>
      'Help me create a bucket list of 20 unique activities to try before turning 40.';

  @override
  String get preset48Title => 'Design a menu';

  @override
  String get preset48Subtitle => 'for an upcoming dinner party';

  @override
  String get preset48Prompt =>
      'Can you suggest a three-course menu for a dinner party, including an appetizer, main course, and dessert?';

  @override
  String get preset49Title => 'Write a persuasive letter';

  @override
  String get preset49Subtitle => 'to convey your message effectively';

  @override
  String get preset49Prompt =>
      'Help me write a letter to my local council advocating for better public transport services in our area.';

  @override
  String get preset50Title => 'Explore myths and legends';

  @override
  String get preset50Subtitle => 'from around the world';

  @override
  String get preset50Prompt =>
      'Share a famous myth or legend from Japanese folklore and its cultural significance.';

  @override
  String get preset51Title => 'Host a themed party';

  @override
  String get preset51Subtitle => 'with creative ideas and details';

  @override
  String get preset51Prompt =>
      'I want to organize a \'Roaring Twenties\' themed party. Can you suggest decor, costumes, and activities?';

  @override
  String get preset52Title => 'Write a business pitch';

  @override
  String get preset52Subtitle => 'to attract investors';

  @override
  String get preset52Prompt =>
      'Create a pitch for a new app that helps people track and reduce their carbon footprint.';

  @override
  String get preset53Title => 'Plan a charity event';

  @override
  String get preset53Subtitle => 'to raise funds for a cause';

  @override
  String get preset53Prompt =>
      'I want to organize a local fun run to raise funds for animal shelters. Can you provide a detailed plan?';

  @override
  String get preset54Title => 'Teach a life skill';

  @override
  String get preset54Subtitle => 'in an easy-to-follow way';

  @override
  String get preset54Prompt =>
      'Explain how to tie a tie step by step, as if teaching a beginner.';

  @override
  String get preset55Title => 'Craft a bedtime story';

  @override
  String get preset55Subtitle => 'to delight and calm children';

  @override
  String get preset55Prompt =>
      'Write a short bedtime story about a magical tree that grants wishes to animals in the forest.';

  @override
  String get preset56Title => 'Plan a surprise date';

  @override
  String get preset56Subtitle => 'with romantic ideas';

  @override
  String get preset56Prompt =>
      'Suggest a creative and budget-friendly date idea for my partner this weekend.';

  @override
  String get chatThinkingIndicator => 'Thinking';

  @override
  String get chatTitleGenerating => 'Thinking for a title...';

  @override
  String get errorChatNotFound => 'Chat not found.';
}
