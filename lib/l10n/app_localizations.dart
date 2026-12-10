import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_id.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fr'),
    Locale('id'),
    Locale('pt'),
    Locale('tr'),
    Locale('zh'),
  ];

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get appSettings;

  /// No description provided for @appOk.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get appOk;

  /// No description provided for @appCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get appCancel;

  /// No description provided for @appSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get appSave;

  /// No description provided for @appDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get appDelete;

  /// No description provided for @appClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get appClose;

  /// No description provided for @appRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get appRetry;

  /// No description provided for @appSelect.
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get appSelect;

  /// No description provided for @drawerChats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get drawerChats;

  /// No description provided for @chatPromptLabel.
  ///
  /// In en, this message translates to:
  /// **'Prompt'**
  String get chatPromptLabel;

  /// No description provided for @chatCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get chatCopy;

  /// No description provided for @chatCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get chatCopied;

  /// No description provided for @codeWrapLines.
  ///
  /// In en, this message translates to:
  /// **'Wrap lines'**
  String get codeWrapLines;

  /// No description provided for @codeScrollLines.
  ///
  /// In en, this message translates to:
  /// **'Scroll lines'**
  String get codeScrollLines;

  /// No description provided for @chatSelectText.
  ///
  /// In en, this message translates to:
  /// **'Select Text'**
  String get chatSelectText;

  /// No description provided for @chatRegenerate.
  ///
  /// In en, this message translates to:
  /// **'Regenerate'**
  String get chatRegenerate;

  /// No description provided for @chatEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get chatEdit;

  /// No description provided for @chatEditMessage.
  ///
  /// In en, this message translates to:
  /// **'Edit Message'**
  String get chatEditMessage;

  /// No description provided for @chatDeleteMessageTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Message?'**
  String get chatDeleteMessageTitle;

  /// No description provided for @chatActionUndoable.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get chatActionUndoable;

  /// No description provided for @chatThought.
  ///
  /// In en, this message translates to:
  /// **'Thought'**
  String get chatThought;

  /// No description provided for @chatPhotoPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Photos Permission Denied'**
  String get chatPhotoPermissionTitle;

  /// No description provided for @chatPhotoPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Please allow access to photos in the settings.'**
  String get chatPhotoPermissionBody;

  /// No description provided for @modelSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Select a Model'**
  String get modelSelectTitle;

  /// No description provided for @modelChangeTitle.
  ///
  /// In en, this message translates to:
  /// **'Change The Model'**
  String get modelChangeTitle;

  /// No description provided for @modelNoneFound.
  ///
  /// In en, this message translates to:
  /// **'No models found.'**
  String get modelNoneFound;

  /// No description provided for @modelFetchError.
  ///
  /// In en, this message translates to:
  /// **'An error occurred while fetching models.\nCheck your API address and try again.'**
  String get modelFetchError;

  /// No description provided for @modelSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search models'**
  String get modelSearchHint;

  /// No description provided for @modelRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh models'**
  String get modelRefresh;

  /// No description provided for @modelAddManually.
  ///
  /// In en, this message translates to:
  /// **'Add manually'**
  String get modelAddManually;

  /// No description provided for @modelDiscoveryUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This API does not support automatic model discovery. Please enter the model name manually.'**
  String get modelDiscoveryUnsupported;

  /// No description provided for @apiTitle.
  ///
  /// In en, this message translates to:
  /// **'API'**
  String get apiTitle;

  /// No description provided for @apiAddressLabel.
  ///
  /// In en, this message translates to:
  /// **'API Address'**
  String get apiAddressLabel;

  /// No description provided for @apiAddressHint.
  ///
  /// In en, this message translates to:
  /// **'https://api.example.com/v1'**
  String get apiAddressHint;

  /// No description provided for @apiKeyLabel.
  ///
  /// In en, this message translates to:
  /// **'API Key'**
  String get apiKeyLabel;

  /// No description provided for @apiKeyHint.
  ///
  /// In en, this message translates to:
  /// **'Sent as a bearer token. Leave it empty if the endpoint does not require authentication.'**
  String get apiKeyHint;

  /// No description provided for @apiKeyShow.
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get apiKeyShow;

  /// No description provided for @apiKeyHide.
  ///
  /// In en, this message translates to:
  /// **'Hide key'**
  String get apiKeyHide;

  /// No description provided for @apiKeyClear.
  ///
  /// In en, this message translates to:
  /// **'Clear key'**
  String get apiKeyClear;

  /// No description provided for @apiAddressRequired.
  ///
  /// In en, this message translates to:
  /// **'Please enter an API address.'**
  String get apiAddressRequired;

  /// No description provided for @apiAddressInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid API address. Use: https://<host>[/v1]'**
  String get apiAddressInvalid;

  /// No description provided for @apiAddressHttpsRequired.
  ///
  /// In en, this message translates to:
  /// **'The API address must use HTTPS. Plaintext http:// is not allowed.'**
  String get apiAddressHttpsRequired;

  /// No description provided for @apiTestConnection.
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get apiTestConnection;

  /// No description provided for @apiTestSuccess.
  ///
  /// In en, this message translates to:
  /// **'Connection succeeded.'**
  String get apiTestSuccess;

  /// No description provided for @apiModelManualEntry.
  ///
  /// In en, this message translates to:
  /// **'Enter the model name manually'**
  String get apiModelManualEntry;

  /// No description provided for @apiModelManualHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. gpt-4o-mini'**
  String get apiModelManualHint;

  /// No description provided for @themesTitle.
  ///
  /// In en, this message translates to:
  /// **'Themes'**
  String get themesTitle;

  /// No description provided for @themesCurrent.
  ///
  /// In en, this message translates to:
  /// **'Here is your current theme'**
  String get themesCurrent;

  /// No description provided for @themeRed.
  ///
  /// In en, this message translates to:
  /// **'Red'**
  String get themeRed;

  /// No description provided for @themeBlue.
  ///
  /// In en, this message translates to:
  /// **'Blue'**
  String get themeBlue;

  /// No description provided for @themePurple.
  ///
  /// In en, this message translates to:
  /// **'Purple'**
  String get themePurple;

  /// No description provided for @themeOrange.
  ///
  /// In en, this message translates to:
  /// **'Orange'**
  String get themeOrange;

  /// No description provided for @themeGreen.
  ///
  /// In en, this message translates to:
  /// **'Green'**
  String get themeGreen;

  /// No description provided for @themeGrey.
  ///
  /// In en, this message translates to:
  /// **'Grey'**
  String get themeGrey;

  /// No description provided for @themeCustom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get themeCustom;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @languageSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystemDefault;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageChinese.
  ///
  /// In en, this message translates to:
  /// **'Simplified Chinese'**
  String get languageChinese;

  /// No description provided for @languageFrench.
  ///
  /// In en, this message translates to:
  /// **'French'**
  String get languageFrench;

  /// No description provided for @languagePortuguese.
  ///
  /// In en, this message translates to:
  /// **'Portuguese'**
  String get languagePortuguese;

  /// No description provided for @languageIndonesian.
  ///
  /// In en, this message translates to:
  /// **'Indonesian'**
  String get languageIndonesian;

  /// No description provided for @languageTurkish.
  ///
  /// In en, this message translates to:
  /// **'Turkish'**
  String get languageTurkish;

  /// No description provided for @errorNetworkLost.
  ///
  /// In en, this message translates to:
  /// **'Network connection lost. Check your API address or internet connection.'**
  String get errorNetworkLost;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The request timed out. Please check the API address or try again.'**
  String get errorTimeout;

  /// No description provided for @errorNetworkUnreachable.
  ///
  /// In en, this message translates to:
  /// **'Could not reach the API. Please check the address and your internet connection.'**
  String get errorNetworkUnreachable;

  /// No description provided for @errorTls.
  ///
  /// In en, this message translates to:
  /// **'The TLS handshake failed. Please check the API address and its certificate.'**
  String get errorTls;

  /// No description provided for @errorInvalidResponse.
  ///
  /// In en, this message translates to:
  /// **'The API returned a response that could not be parsed.'**
  String get errorInvalidResponse;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong.'**
  String get errorGeneric;

  /// No description provided for @httpError400.
  ///
  /// In en, this message translates to:
  /// **'Bad request. Please check the API address and the request parameters.'**
  String get httpError400;

  /// No description provided for @httpError401.
  ///
  /// In en, this message translates to:
  /// **'Unauthorized. Please check your API key.'**
  String get httpError401;

  /// No description provided for @httpError403.
  ///
  /// In en, this message translates to:
  /// **'Access forbidden. The API key has no permission for this request.'**
  String get httpError403;

  /// No description provided for @httpError404.
  ///
  /// In en, this message translates to:
  /// **'Not found. Please check the API address and the endpoint.'**
  String get httpError404;

  /// No description provided for @httpError408.
  ///
  /// In en, this message translates to:
  /// **'Request timed out. Please try again.'**
  String get httpError408;

  /// No description provided for @httpError429.
  ///
  /// In en, this message translates to:
  /// **'Too many requests. Please wait and try again.'**
  String get httpError429;

  /// No description provided for @httpError500.
  ///
  /// In en, this message translates to:
  /// **'Internal server error. The API encountered a problem.'**
  String get httpError500;

  /// No description provided for @httpError502.
  ///
  /// In en, this message translates to:
  /// **'Bad gateway. There may be a problem with the API or the proxy.'**
  String get httpError502;

  /// No description provided for @httpError503.
  ///
  /// In en, this message translates to:
  /// **'Service unavailable. The API is temporarily down.'**
  String get httpError503;

  /// No description provided for @httpError504.
  ///
  /// In en, this message translates to:
  /// **'Gateway timeout. The API took too long to respond.'**
  String get httpError504;

  /// No description provided for @httpErrorOther.
  ///
  /// In en, this message translates to:
  /// **'The API returned an error.'**
  String get httpErrorOther;

  /// No description provided for @preset01Title.
  ///
  /// In en, this message translates to:
  /// **'Brainstorm ideas'**
  String get preset01Title;

  /// No description provided for @preset01Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to spark creativity and solve challenges'**
  String get preset01Subtitle;

  /// No description provided for @preset01Prompt.
  ///
  /// In en, this message translates to:
  /// **'Can you help brainstorm 10 innovative ideas for a startup focusing on renewable energy and technology?'**
  String get preset01Prompt;

  /// No description provided for @preset02Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a trip'**
  String get preset02Title;

  /// No description provided for @preset02Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with a detailed itinerary and suggestions'**
  String get preset02Subtitle;

  /// No description provided for @preset02Prompt.
  ///
  /// In en, this message translates to:
  /// **'I want to plan a 5-day trip to Paris, France, including must-visit attractions, restaurants, and transportation tips.'**
  String get preset02Prompt;

  /// No description provided for @preset03Title.
  ///
  /// In en, this message translates to:
  /// **'Learn a new skill'**
  String get preset03Title;

  /// No description provided for @preset03Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with a structured step-by-step plan'**
  String get preset03Subtitle;

  /// No description provided for @preset03Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me create a 3-month learning plan to master digital painting as a beginner.'**
  String get preset03Prompt;

  /// No description provided for @preset04Title.
  ///
  /// In en, this message translates to:
  /// **'Write a story'**
  String get preset04Title;

  /// No description provided for @preset04Subtitle.
  ///
  /// In en, this message translates to:
  /// **'that captivates readers with vivid details'**
  String get preset04Subtitle;

  /// No description provided for @preset04Prompt.
  ///
  /// In en, this message translates to:
  /// **'Create a short science fiction story about a world where AI governs all aspects of daily life.'**
  String get preset04Prompt;

  /// No description provided for @preset05Title.
  ///
  /// In en, this message translates to:
  /// **'Design a workout plan'**
  String get preset05Title;

  /// No description provided for @preset05Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to meet fitness goals effectively'**
  String get preset05Subtitle;

  /// No description provided for @preset05Prompt.
  ///
  /// In en, this message translates to:
  /// **'I want a 4-week workout plan for building muscle and improving endurance. Include exercises, reps, and rest days.'**
  String get preset05Prompt;

  /// No description provided for @preset06Title.
  ///
  /// In en, this message translates to:
  /// **'Cook a special dish'**
  String get preset06Title;

  /// No description provided for @preset06Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with a simple recipe and clear steps'**
  String get preset06Subtitle;

  /// No description provided for @preset06Prompt.
  ///
  /// In en, this message translates to:
  /// **'Give me a detailed recipe for making homemade lasagna, including all the ingredients and cooking instructions.'**
  String get preset06Prompt;

  /// No description provided for @preset07Title.
  ///
  /// In en, this message translates to:
  /// **'Explain a concept'**
  String get preset07Title;

  /// No description provided for @preset07Subtitle.
  ///
  /// In en, this message translates to:
  /// **'in a way that\'s easy to understand'**
  String get preset07Subtitle;

  /// No description provided for @preset07Prompt.
  ///
  /// In en, this message translates to:
  /// **'Explain the concept of blockchain technology as if you were teaching a 10-year-old.'**
  String get preset07Prompt;

  /// No description provided for @preset08Title.
  ///
  /// In en, this message translates to:
  /// **'Solve a problem'**
  String get preset08Title;

  /// No description provided for @preset08Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with practical and actionable advice'**
  String get preset08Subtitle;

  /// No description provided for @preset08Prompt.
  ///
  /// In en, this message translates to:
  /// **'I am struggling with procrastination. Can you provide strategies to overcome it and improve productivity?'**
  String get preset08Prompt;

  /// No description provided for @preset09Title.
  ///
  /// In en, this message translates to:
  /// **'Prepare for an interview'**
  String get preset09Title;

  /// No description provided for @preset09Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with common questions and tips'**
  String get preset09Subtitle;

  /// No description provided for @preset09Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me prepare for a software engineering interview, including potential coding challenges and behavioral questions.'**
  String get preset09Prompt;

  /// No description provided for @preset10Title.
  ///
  /// In en, this message translates to:
  /// **'Improve writing'**
  String get preset10Title;

  /// No description provided for @preset10Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with tips to refine and enhance text'**
  String get preset10Subtitle;

  /// No description provided for @preset10Prompt.
  ///
  /// In en, this message translates to:
  /// **'I have a draft of an email to my professor. Can you help me improve its tone and clarity?'**
  String get preset10Prompt;

  /// No description provided for @preset11Title.
  ///
  /// In en, this message translates to:
  /// **'Learn about a topic'**
  String get preset11Title;

  /// No description provided for @preset11Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with clear and concise information'**
  String get preset11Subtitle;

  /// No description provided for @preset11Prompt.
  ///
  /// In en, this message translates to:
  /// **'Teach me about the basics of artificial intelligence and its applications in daily life.'**
  String get preset11Prompt;

  /// No description provided for @preset12Title.
  ///
  /// In en, this message translates to:
  /// **'Generate a table'**
  String get preset12Title;

  /// No description provided for @preset12Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to organize information neatly'**
  String get preset12Subtitle;

  /// No description provided for @preset12Prompt.
  ///
  /// In en, this message translates to:
  /// **'Create a comparison table for three smartphones: iPhone 15, Samsung Galaxy S23, and Google Pixel 8. Include columns for features, price, and battery life.'**
  String get preset12Prompt;

  /// No description provided for @preset13Title.
  ///
  /// In en, this message translates to:
  /// **'Create a meal plan'**
  String get preset13Title;

  /// No description provided for @preset13Subtitle.
  ///
  /// In en, this message translates to:
  /// **'tailored to specific dietary needs'**
  String get preset13Subtitle;

  /// No description provided for @preset13Prompt.
  ///
  /// In en, this message translates to:
  /// **'I need a 5-day vegan meal plan that includes breakfast, lunch, and dinner. Please make it nutritious and easy to prepare.'**
  String get preset13Prompt;

  /// No description provided for @preset14Title.
  ///
  /// In en, this message translates to:
  /// **'Find inspiration'**
  String get preset14Title;

  /// No description provided for @preset14Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to tackle creative blocks'**
  String get preset14Subtitle;

  /// No description provided for @preset14Prompt.
  ///
  /// In en, this message translates to:
  /// **'Give me 5 unique ideas for a blog post about sustainable living and eco-friendly habits.'**
  String get preset14Prompt;

  /// No description provided for @preset15Title.
  ///
  /// In en, this message translates to:
  /// **'Analyze data'**
  String get preset15Title;

  /// No description provided for @preset15Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to extract insights and trends'**
  String get preset15Subtitle;

  /// No description provided for @preset15Prompt.
  ///
  /// In en, this message translates to:
  /// **'Given the following data about monthly sales, help identify trends and provide suggestions for improvement.'**
  String get preset15Prompt;

  /// No description provided for @preset16Title.
  ///
  /// In en, this message translates to:
  /// **'Write a poem'**
  String get preset16Title;

  /// No description provided for @preset16Subtitle.
  ///
  /// In en, this message translates to:
  /// **'that captures emotion and depth'**
  String get preset16Subtitle;

  /// No description provided for @preset16Prompt.
  ///
  /// In en, this message translates to:
  /// **'Write a romantic poem about finding love in an unexpected place.'**
  String get preset16Prompt;

  /// No description provided for @preset17Title.
  ///
  /// In en, this message translates to:
  /// **'Generate a list'**
  String get preset17Title;

  /// No description provided for @preset17Subtitle.
  ///
  /// In en, this message translates to:
  /// **'of items related to a topic'**
  String get preset17Subtitle;

  /// No description provided for @preset17Prompt.
  ///
  /// In en, this message translates to:
  /// **'Give me a list of 10 books to read for improving public speaking skills.'**
  String get preset17Prompt;

  /// No description provided for @preset18Title.
  ///
  /// In en, this message translates to:
  /// **'Craft a speech'**
  String get preset18Title;

  /// No description provided for @preset18Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for a special occasion'**
  String get preset18Subtitle;

  /// No description provided for @preset18Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me write a heartfelt speech for my best friend\'s wedding. Include memories and well wishes.'**
  String get preset18Prompt;

  /// No description provided for @preset19Title.
  ///
  /// In en, this message translates to:
  /// **'Design a budget'**
  String get preset19Title;

  /// No description provided for @preset19Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to manage expenses effectively'**
  String get preset19Subtitle;

  /// No description provided for @preset19Prompt.
  ///
  /// In en, this message translates to:
  /// **'I earn 3,000 US dollars per month. Help me create a monthly budget for savings, rent, groceries, and leisure.'**
  String get preset19Prompt;

  /// No description provided for @preset20Title.
  ///
  /// In en, this message translates to:
  /// **'Learn a language'**
  String get preset20Title;

  /// No description provided for @preset20Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with basic phrases and tips'**
  String get preset20Subtitle;

  /// No description provided for @preset20Prompt.
  ///
  /// In en, this message translates to:
  /// **'Teach me 10 essential phrases in Spanish for traveling to Spain.'**
  String get preset20Prompt;

  /// No description provided for @preset21Title.
  ///
  /// In en, this message translates to:
  /// **'Plan an event'**
  String get preset21Title;

  /// No description provided for @preset21Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with all the necessary details'**
  String get preset21Subtitle;

  /// No description provided for @preset21Prompt.
  ///
  /// In en, this message translates to:
  /// **'I want to organize a surprise birthday party for my partner. Can you help with a plan, including themes, locations, and activities?'**
  String get preset21Prompt;

  /// No description provided for @preset22Title.
  ///
  /// In en, this message translates to:
  /// **'Write a cover letter'**
  String get preset22Title;

  /// No description provided for @preset22Subtitle.
  ///
  /// In en, this message translates to:
  /// **'that highlights your strengths'**
  String get preset22Subtitle;

  /// No description provided for @preset22Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me write a cover letter for a software engineering job application. Highlight my coding skills and project experience.'**
  String get preset22Prompt;

  /// No description provided for @preset23Title.
  ///
  /// In en, this message translates to:
  /// **'Create a list'**
  String get preset23Title;

  /// No description provided for @preset23Subtitle.
  ///
  /// In en, this message translates to:
  /// **'of fun activities to try'**
  String get preset23Subtitle;

  /// No description provided for @preset23Prompt.
  ///
  /// In en, this message translates to:
  /// **'Suggest 10 fun weekend activities for a group of friends in the city.'**
  String get preset23Prompt;

  /// No description provided for @preset24Title.
  ///
  /// In en, this message translates to:
  /// **'Summarize a book'**
  String get preset24Title;

  /// No description provided for @preset24Subtitle.
  ///
  /// In en, this message translates to:
  /// **'into key points and takeaways'**
  String get preset24Subtitle;

  /// No description provided for @preset24Prompt.
  ///
  /// In en, this message translates to:
  /// **'Provide a summary of the book \'Atomic Habits\' by James Clear, focusing on its key principles.'**
  String get preset24Prompt;

  /// No description provided for @preset25Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a garden'**
  String get preset25Title;

  /// No description provided for @preset25Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with layout and plant ideas'**
  String get preset25Subtitle;

  /// No description provided for @preset25Prompt.
  ///
  /// In en, this message translates to:
  /// **'I have a small backyard. Can you suggest a garden layout with plants suitable for a beginner?'**
  String get preset25Prompt;

  /// No description provided for @preset26Title.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get preset26Title;

  /// No description provided for @preset26Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to provide clear and honest feedback'**
  String get preset26Subtitle;

  /// No description provided for @preset26Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me write a review for the latest Marvel movie. Include both strengths and areas for improvement.'**
  String get preset26Prompt;

  /// No description provided for @preset27Title.
  ///
  /// In en, this message translates to:
  /// **'Solve a puzzle'**
  String get preset27Title;

  /// No description provided for @preset27Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to test your problem-solving skills'**
  String get preset27Subtitle;

  /// No description provided for @preset27Prompt.
  ///
  /// In en, this message translates to:
  /// **'Can you help me solve this Sudoku puzzle? Here\'s the current grid: [provide grid].'**
  String get preset27Prompt;

  /// No description provided for @preset28Title.
  ///
  /// In en, this message translates to:
  /// **'Get travel tips'**
  String get preset28Title;

  /// No description provided for @preset28Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for a destination'**
  String get preset28Subtitle;

  /// No description provided for @preset28Prompt.
  ///
  /// In en, this message translates to:
  /// **'I am visiting Rome, Italy, next month. Can you suggest travel tips, including local customs and transportation?'**
  String get preset28Prompt;

  /// No description provided for @preset29Title.
  ///
  /// In en, this message translates to:
  /// **'Discover hidden gems'**
  String get preset29Title;

  /// No description provided for @preset29Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to explore unique destinations'**
  String get preset29Subtitle;

  /// No description provided for @preset29Prompt.
  ///
  /// In en, this message translates to:
  /// **'Suggest 5 hidden gem locations in Tokyo that tourists often miss, including why they are worth visiting.'**
  String get preset29Prompt;

  /// No description provided for @preset30Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a study schedule'**
  String get preset30Title;

  /// No description provided for @preset30Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to prepare effectively for exams'**
  String get preset30Subtitle;

  /// No description provided for @preset30Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me create a 2-week study plan for my upcoming biology exam, covering key topics and including breaks.'**
  String get preset30Prompt;

  /// No description provided for @preset31Title.
  ///
  /// In en, this message translates to:
  /// **'Understand a process'**
  String get preset31Title;

  /// No description provided for @preset31Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with step-by-step guidance'**
  String get preset31Subtitle;

  /// No description provided for @preset31Prompt.
  ///
  /// In en, this message translates to:
  /// **'Explain the process of photosynthesis in plants step by step in a simple and concise way.'**
  String get preset31Prompt;

  /// No description provided for @preset32Title.
  ///
  /// In en, this message translates to:
  /// **'Improve productivity'**
  String get preset32Title;

  /// No description provided for @preset32Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with actionable strategies'**
  String get preset32Subtitle;

  /// No description provided for @preset32Prompt.
  ///
  /// In en, this message translates to:
  /// **'What are some effective time management techniques for balancing work, study, and personal life?'**
  String get preset32Prompt;

  /// No description provided for @preset33Title.
  ///
  /// In en, this message translates to:
  /// **'Get relationship advice'**
  String get preset33Title;

  /// No description provided for @preset33Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to navigate challenges effectively'**
  String get preset33Subtitle;

  /// No description provided for @preset33Prompt.
  ///
  /// In en, this message translates to:
  /// **'I had a misunderstanding with my friend. How can I approach them to resolve the issue and rebuild trust?'**
  String get preset33Prompt;

  /// No description provided for @preset34Title.
  ///
  /// In en, this message translates to:
  /// **'Explore career options'**
  String get preset34Title;

  /// No description provided for @preset34Subtitle.
  ///
  /// In en, this message translates to:
  /// **'aligned with skills and interests'**
  String get preset34Subtitle;

  /// No description provided for @preset34Prompt.
  ///
  /// In en, this message translates to:
  /// **'I am skilled in graphic design and love storytelling. What are some potential career paths for me?'**
  String get preset34Prompt;

  /// No description provided for @preset35Title.
  ///
  /// In en, this message translates to:
  /// **'Generate a packing list'**
  String get preset35Title;

  /// No description provided for @preset35Subtitle.
  ///
  /// In en, this message translates to:
  /// **'tailored to your trip destination'**
  String get preset35Subtitle;

  /// No description provided for @preset35Prompt.
  ///
  /// In en, this message translates to:
  /// **'I\'m going on a 10-day trip to Iceland in winter. What should I pack to stay comfortable and prepared?'**
  String get preset35Prompt;

  /// No description provided for @preset36Title.
  ///
  /// In en, this message translates to:
  /// **'Get gift ideas'**
  String get preset36Title;

  /// No description provided for @preset36Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for any occasion'**
  String get preset36Subtitle;

  /// No description provided for @preset36Prompt.
  ///
  /// In en, this message translates to:
  /// **'I\'m looking for a birthday gift for my 10-year-old nephew who loves science and puzzles. Can you suggest some ideas?'**
  String get preset36Prompt;

  /// No description provided for @preset37Title.
  ///
  /// In en, this message translates to:
  /// **'Create a meditation guide'**
  String get preset37Title;

  /// No description provided for @preset37Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for relaxation and mindfulness'**
  String get preset37Subtitle;

  /// No description provided for @preset37Prompt.
  ///
  /// In en, this message translates to:
  /// **'Provide a 10-minute guided meditation script to help reduce stress and increase focus.'**
  String get preset37Prompt;

  /// No description provided for @preset38Title.
  ///
  /// In en, this message translates to:
  /// **'Learn a fun fact'**
  String get preset38Title;

  /// No description provided for @preset38Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to surprise and engage others'**
  String get preset38Subtitle;

  /// No description provided for @preset38Prompt.
  ///
  /// In en, this message translates to:
  /// **'Tell me a fun and surprising fact about space exploration.'**
  String get preset38Prompt;

  /// No description provided for @preset39Title.
  ///
  /// In en, this message translates to:
  /// **'Host a trivia night'**
  String get preset39Title;

  /// No description provided for @preset39Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with engaging questions'**
  String get preset39Subtitle;

  /// No description provided for @preset39Prompt.
  ///
  /// In en, this message translates to:
  /// **'Create a set of 10 trivia questions about world history for a game night.'**
  String get preset39Prompt;

  /// No description provided for @preset40Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a budget-friendly trip'**
  String get preset40Title;

  /// No description provided for @preset40Subtitle.
  ///
  /// In en, this message translates to:
  /// **'without compromising on experiences'**
  String get preset40Subtitle;

  /// No description provided for @preset40Prompt.
  ///
  /// In en, this message translates to:
  /// **'How can I plan a 3-day trip to New York City on a budget of 500 US dollars? Include activities and food options.'**
  String get preset40Prompt;

  /// No description provided for @preset41Title.
  ///
  /// In en, this message translates to:
  /// **'Write a thank-you note'**
  String get preset41Title;

  /// No description provided for @preset41Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to express gratitude sincerely'**
  String get preset41Subtitle;

  /// No description provided for @preset41Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me draft a thank-you email to my mentor for their guidance during my internship.'**
  String get preset41Prompt;

  /// No description provided for @preset42Title.
  ///
  /// In en, this message translates to:
  /// **'Debunk a myth'**
  String get preset42Title;

  /// No description provided for @preset42Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with accurate information'**
  String get preset42Subtitle;

  /// No description provided for @preset42Prompt.
  ///
  /// In en, this message translates to:
  /// **'Is it true that cracking your knuckles causes arthritis? Provide evidence-based information.'**
  String get preset42Prompt;

  /// No description provided for @preset43Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a creative project'**
  String get preset43Title;

  /// No description provided for @preset43Subtitle.
  ///
  /// In en, this message translates to:
  /// **'from concept to execution'**
  String get preset43Subtitle;

  /// No description provided for @preset43Prompt.
  ///
  /// In en, this message translates to:
  /// **'I want to start a photography series capturing daily life in my city. Can you help me plan this project?'**
  String get preset43Prompt;

  /// No description provided for @preset44Title.
  ///
  /// In en, this message translates to:
  /// **'Learn about famous landmarks'**
  String get preset44Title;

  /// No description provided for @preset44Subtitle.
  ///
  /// In en, this message translates to:
  /// **'and their historical significance'**
  String get preset44Subtitle;

  /// No description provided for @preset44Prompt.
  ///
  /// In en, this message translates to:
  /// **'Tell me the story behind the construction of the Eiffel Tower and why it is iconic.'**
  String get preset44Prompt;

  /// No description provided for @preset45Title.
  ///
  /// In en, this message translates to:
  /// **'Get workout motivation'**
  String get preset45Title;

  /// No description provided for @preset45Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to achieve your fitness goals'**
  String get preset45Subtitle;

  /// No description provided for @preset45Prompt.
  ///
  /// In en, this message translates to:
  /// **'I\'ve been struggling to stay consistent with workouts. Can you provide motivational tips and a simple routine to get back on track?'**
  String get preset45Prompt;

  /// No description provided for @preset46Title.
  ///
  /// In en, this message translates to:
  /// **'Write a job description'**
  String get preset46Title;

  /// No description provided for @preset46Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for your team\'s new role'**
  String get preset46Subtitle;

  /// No description provided for @preset46Prompt.
  ///
  /// In en, this message translates to:
  /// **'Draft a job description for a junior web developer position, focusing on required skills and job responsibilities.'**
  String get preset46Prompt;

  /// No description provided for @preset47Title.
  ///
  /// In en, this message translates to:
  /// **'Generate a bucket list'**
  String get preset47Title;

  /// No description provided for @preset47Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for unforgettable experiences'**
  String get preset47Subtitle;

  /// No description provided for @preset47Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me create a bucket list of 20 unique activities to try before turning 40.'**
  String get preset47Prompt;

  /// No description provided for @preset48Title.
  ///
  /// In en, this message translates to:
  /// **'Design a menu'**
  String get preset48Title;

  /// No description provided for @preset48Subtitle.
  ///
  /// In en, this message translates to:
  /// **'for an upcoming dinner party'**
  String get preset48Subtitle;

  /// No description provided for @preset48Prompt.
  ///
  /// In en, this message translates to:
  /// **'Can you suggest a three-course menu for a dinner party, including an appetizer, main course, and dessert?'**
  String get preset48Prompt;

  /// No description provided for @preset49Title.
  ///
  /// In en, this message translates to:
  /// **'Write a persuasive letter'**
  String get preset49Title;

  /// No description provided for @preset49Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to convey your message effectively'**
  String get preset49Subtitle;

  /// No description provided for @preset49Prompt.
  ///
  /// In en, this message translates to:
  /// **'Help me write a letter to my local council advocating for better public transport services in our area.'**
  String get preset49Prompt;

  /// No description provided for @preset50Title.
  ///
  /// In en, this message translates to:
  /// **'Explore myths and legends'**
  String get preset50Title;

  /// No description provided for @preset50Subtitle.
  ///
  /// In en, this message translates to:
  /// **'from around the world'**
  String get preset50Subtitle;

  /// No description provided for @preset50Prompt.
  ///
  /// In en, this message translates to:
  /// **'Share a famous myth or legend from Japanese folklore and its cultural significance.'**
  String get preset50Prompt;

  /// No description provided for @preset51Title.
  ///
  /// In en, this message translates to:
  /// **'Host a themed party'**
  String get preset51Title;

  /// No description provided for @preset51Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with creative ideas and details'**
  String get preset51Subtitle;

  /// No description provided for @preset51Prompt.
  ///
  /// In en, this message translates to:
  /// **'I want to organize a \'Roaring Twenties\' themed party. Can you suggest decor, costumes, and activities?'**
  String get preset51Prompt;

  /// No description provided for @preset52Title.
  ///
  /// In en, this message translates to:
  /// **'Write a business pitch'**
  String get preset52Title;

  /// No description provided for @preset52Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to attract investors'**
  String get preset52Subtitle;

  /// No description provided for @preset52Prompt.
  ///
  /// In en, this message translates to:
  /// **'Create a pitch for a new app that helps people track and reduce their carbon footprint.'**
  String get preset52Prompt;

  /// No description provided for @preset53Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a charity event'**
  String get preset53Title;

  /// No description provided for @preset53Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to raise funds for a cause'**
  String get preset53Subtitle;

  /// No description provided for @preset53Prompt.
  ///
  /// In en, this message translates to:
  /// **'I want to organize a local fun run to raise funds for animal shelters. Can you provide a detailed plan?'**
  String get preset53Prompt;

  /// No description provided for @preset54Title.
  ///
  /// In en, this message translates to:
  /// **'Teach a life skill'**
  String get preset54Title;

  /// No description provided for @preset54Subtitle.
  ///
  /// In en, this message translates to:
  /// **'in an easy-to-follow way'**
  String get preset54Subtitle;

  /// No description provided for @preset54Prompt.
  ///
  /// In en, this message translates to:
  /// **'Explain how to tie a tie step by step, as if teaching a beginner.'**
  String get preset54Prompt;

  /// No description provided for @preset55Title.
  ///
  /// In en, this message translates to:
  /// **'Craft a bedtime story'**
  String get preset55Title;

  /// No description provided for @preset55Subtitle.
  ///
  /// In en, this message translates to:
  /// **'to delight and calm children'**
  String get preset55Subtitle;

  /// No description provided for @preset55Prompt.
  ///
  /// In en, this message translates to:
  /// **'Write a short bedtime story about a magical tree that grants wishes to animals in the forest.'**
  String get preset55Prompt;

  /// No description provided for @preset56Title.
  ///
  /// In en, this message translates to:
  /// **'Plan a surprise date'**
  String get preset56Title;

  /// No description provided for @preset56Subtitle.
  ///
  /// In en, this message translates to:
  /// **'with romantic ideas'**
  String get preset56Subtitle;

  /// No description provided for @preset56Prompt.
  ///
  /// In en, this message translates to:
  /// **'Suggest a creative and budget-friendly date idea for my partner this weekend.'**
  String get preset56Prompt;

  /// No description provided for @chatThinkingIndicator.
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get chatThinkingIndicator;

  /// No description provided for @chatTitleGenerating.
  ///
  /// In en, this message translates to:
  /// **'Thinking for a title...'**
  String get chatTitleGenerating;

  /// No description provided for @errorChatNotFound.
  ///
  /// In en, this message translates to:
  /// **'Chat not found.'**
  String get errorChatNotFound;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'en',
    'fr',
    'id',
    'pt',
    'tr',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
    case 'id':
      return AppLocalizationsId();
    case 'pt':
      return AppLocalizationsPt();
    case 'tr':
      return AppLocalizationsTr();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
