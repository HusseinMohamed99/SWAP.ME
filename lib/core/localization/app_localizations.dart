import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Baddilha'**
  String get appTitle;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'My notifications'**
  String get notifications;

  /// No description provided for @myAds.
  ///
  /// In en, this message translates to:
  /// **'My ads'**
  String get myAds;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get profile;

  /// No description provided for @addAd.
  ///
  /// In en, this message translates to:
  /// **'Add an ad'**
  String get addAd;

  /// No description provided for @swap.
  ///
  /// In en, this message translates to:
  /// **'Swap'**
  String get swap;

  /// No description provided for @noCategoriesYet.
  ///
  /// In en, this message translates to:
  /// **'No categories yet'**
  String get noCategoriesYet;

  /// No description provided for @noAdsYet.
  ///
  /// In en, this message translates to:
  /// **'No ads yet'**
  String get noAdsYet;

  /// No description provided for @somethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get somethingWentWrong;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Baddilha'**
  String get welcomeTitle;

  /// No description provided for @welcomeBody.
  ///
  /// In en, this message translates to:
  /// **'Swap what you have for what you need, no money involved'**
  String get welcomeBody;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get signUp;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @onboarding1Title.
  ///
  /// In en, this message translates to:
  /// **'Got something you don\'t need?'**
  String get onboarding1Title;

  /// No description provided for @onboarding1Body.
  ///
  /// In en, this message translates to:
  /// **'Post it and swap it for something useful'**
  String get onboarding1Body;

  /// No description provided for @onboarding2Title.
  ///
  /// In en, this message translates to:
  /// **'Browse categories and ads'**
  String get onboarding2Title;

  /// No description provided for @onboarding2Body.
  ///
  /// In en, this message translates to:
  /// **'Plenty of things are waiting for a new owner'**
  String get onboarding2Body;

  /// No description provided for @onboarding3Title.
  ///
  /// In en, this message translates to:
  /// **'Request a swap'**
  String get onboarding3Title;

  /// No description provided for @onboarding3Body.
  ///
  /// In en, this message translates to:
  /// **'And connect with the ad owner'**
  String get onboarding3Body;

  /// No description provided for @onboarding4Title.
  ///
  /// In en, this message translates to:
  /// **'Just swap it'**
  String get onboarding4Title;

  /// No description provided for @onboarding4Body.
  ///
  /// In en, this message translates to:
  /// **'Your old thing could be someone else\'s treasure'**
  String get onboarding4Body;

  /// No description provided for @noData.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get noData;

  /// No description provided for @noProductsYet.
  ///
  /// In en, this message translates to:
  /// **'No products yet'**
  String get noProductsYet;

  /// No description provided for @signUpSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account was created successfully'**
  String get signUpSuccess;

  /// No description provided for @joinBaddilha.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to join Baddilha'**
  String get joinBaddilha;

  /// No description provided for @enterFirstName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your first name'**
  String get enterFirstName;

  /// No description provided for @firstName.
  ///
  /// In en, this message translates to:
  /// **'First name'**
  String get firstName;

  /// No description provided for @enterLastName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your last name'**
  String get enterLastName;

  /// No description provided for @lastName.
  ///
  /// In en, this message translates to:
  /// **'Last name'**
  String get lastName;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterEmail;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPassword;

  /// No description provided for @passwordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordMismatch;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @enterBirthDate.
  ///
  /// In en, this message translates to:
  /// **'Please enter your birth date'**
  String get enterBirthDate;

  /// No description provided for @birthDate.
  ///
  /// In en, this message translates to:
  /// **'Birth date'**
  String get birthDate;

  /// No description provided for @enterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get enterPhone;

  /// No description provided for @phoneMustBe11.
  ///
  /// In en, this message translates to:
  /// **'Phone number must be 11 digits'**
  String get phoneMustBe11;

  /// No description provided for @enterPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number'**
  String get enterPhoneHint;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in now'**
  String get alreadyHaveAccount;

  /// No description provided for @signInSuccess.
  ///
  /// In en, this message translates to:
  /// **'Signed in successfully'**
  String get signInSuccess;

  /// No description provided for @signInBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your details to sign in to your account'**
  String get signInBody;

  /// No description provided for @forgotPasswordQ.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordQ;

  /// No description provided for @noAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Create one'**
  String get noAccount;

  /// No description provided for @forgotPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPasswordTitle;

  /// No description provided for @forgotPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'We will email you a link to reset your password'**
  String get forgotPasswordBody;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @verifyEmailSent.
  ///
  /// In en, this message translates to:
  /// **'A confirmation email was sent'**
  String get verifyEmailSent;

  /// No description provided for @verifyEmailTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email'**
  String get verifyEmailTitle;

  /// No description provided for @verifyEmailBody.
  ///
  /// In en, this message translates to:
  /// **'Check your email and tap the link to activate your account'**
  String get verifyEmailBody;

  /// No description provided for @didntReceiveCode.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t receive the code?'**
  String get didntReceiveCode;

  /// No description provided for @homePage.
  ///
  /// In en, this message translates to:
  /// **'Home page'**
  String get homePage;

  /// No description provided for @adsLabel.
  ///
  /// In en, this message translates to:
  /// **'Ads:'**
  String get adsLabel;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @since.
  ///
  /// In en, this message translates to:
  /// **'Since'**
  String get since;

  /// No description provided for @adCreatedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your ad was created successfully'**
  String get adCreatedSuccess;

  /// No description provided for @checkSomeData.
  ///
  /// In en, this message translates to:
  /// **'Please review some of the details'**
  String get checkSomeData;

  /// No description provided for @postYourAd.
  ///
  /// In en, this message translates to:
  /// **'Post your ad'**
  String get postYourAd;

  /// No description provided for @enterProductData.
  ///
  /// In en, this message translates to:
  /// **'Enter the product details'**
  String get enterProductData;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add a photo'**
  String get addPhoto;

  /// No description provided for @enterProductName.
  ///
  /// In en, this message translates to:
  /// **'Please enter the product name'**
  String get enterProductName;

  /// No description provided for @productName.
  ///
  /// In en, this message translates to:
  /// **'Product name'**
  String get productName;

  /// No description provided for @enterField.
  ///
  /// In en, this message translates to:
  /// **'Please fill in this field'**
  String get enterField;

  /// No description provided for @chooseCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose the category'**
  String get chooseCategory;

  /// No description provided for @chooseSection.
  ///
  /// In en, this message translates to:
  /// **'Choose the section'**
  String get chooseSection;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Please enter a description'**
  String get enterDescription;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @enterSwapProductData.
  ///
  /// In en, this message translates to:
  /// **'Enter the swap product details'**
  String get enterSwapProductData;

  /// No description provided for @chooseSwapCategory.
  ///
  /// In en, this message translates to:
  /// **'Choose the category to swap with'**
  String get chooseSwapCategory;

  /// No description provided for @publishAd.
  ///
  /// In en, this message translates to:
  /// **'Publish ad'**
  String get publishAd;

  /// No description provided for @addAdPhotoPlease.
  ///
  /// In en, this message translates to:
  /// **'Please add a photo for the ad'**
  String get addAdPhotoPlease;

  /// No description provided for @mainDetails.
  ///
  /// In en, this message translates to:
  /// **'Main details'**
  String get mainDetails;

  /// No description provided for @section.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section;

  /// No description provided for @subSection.
  ///
  /// In en, this message translates to:
  /// **'Sub-section'**
  String get subSection;

  /// No description provided for @ratingZero.
  ///
  /// In en, this message translates to:
  /// **'Rating (0.0)'**
  String get ratingZero;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get theme;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @noNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'Swap requests and alerts will show up here'**
  String get noNotificationsBody;

  /// No description provided for @profileGuest.
  ///
  /// In en, this message translates to:
  /// **'Baddilha guest'**
  String get profileGuest;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @minutesUnit.
  ///
  /// In en, this message translates to:
  /// **'min ago'**
  String get minutesUnit;

  /// No description provided for @hoursUnit.
  ///
  /// In en, this message translates to:
  /// **'h ago'**
  String get hoursUnit;

  /// No description provided for @daysUnit.
  ///
  /// In en, this message translates to:
  /// **'d ago'**
  String get daysUnit;

  /// No description provided for @requestSwap.
  ///
  /// In en, this message translates to:
  /// **'Request swap'**
  String get requestSwap;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'What are you looking for?'**
  String get searchHint;

  /// No description provided for @allCategories.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allCategories;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @searchAds.
  ///
  /// In en, this message translates to:
  /// **'Search ads'**
  String get searchAds;

  /// No description provided for @noSearchResults.
  ///
  /// In en, this message translates to:
  /// **'No matching ads'**
  String get noSearchResults;

  /// No description provided for @noSearchResultsBody.
  ///
  /// In en, this message translates to:
  /// **'Try a different word or category'**
  String get noSearchResultsBody;

  /// No description provided for @favorites.
  ///
  /// In en, this message translates to:
  /// **'My favorites'**
  String get favorites;

  /// No description provided for @noFavoritesYet.
  ///
  /// In en, this message translates to:
  /// **'No favorites yet'**
  String get noFavoritesYet;

  /// No description provided for @noFavoritesBody.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on any ad to keep it here'**
  String get noFavoritesBody;

  /// No description provided for @addToFavorites.
  ///
  /// In en, this message translates to:
  /// **'Add to favorites'**
  String get addToFavorites;

  /// No description provided for @removeFromFavorites.
  ///
  /// In en, this message translates to:
  /// **'Remove from favorites'**
  String get removeFromFavorites;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save changes'**
  String get saveChanges;

  /// No description provided for @profileSaved.
  ///
  /// In en, this message translates to:
  /// **'Your profile was saved'**
  String get profileSaved;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phone;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get markAllRead;

  /// No description provided for @unreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'unread'**
  String get unreadNotifications;

  /// No description provided for @wantsToSwapWith.
  ///
  /// In en, this message translates to:
  /// **'Wants:'**
  String get wantsToSwapWith;

  /// No description provided for @swapRequests.
  ///
  /// In en, this message translates to:
  /// **'Swap requests'**
  String get swapRequests;

  /// No description provided for @incomingRequests.
  ///
  /// In en, this message translates to:
  /// **'Incoming'**
  String get incomingRequests;

  /// No description provided for @outgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'Outgoing'**
  String get outgoingRequests;

  /// No description provided for @noIncomingRequests.
  ///
  /// In en, this message translates to:
  /// **'No incoming requests yet'**
  String get noIncomingRequests;

  /// No description provided for @noIncomingRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'When someone offers a swap for one of your ads, it will show up here.'**
  String get noIncomingRequestsBody;

  /// No description provided for @noOutgoingRequests.
  ///
  /// In en, this message translates to:
  /// **'No outgoing requests yet'**
  String get noOutgoingRequests;

  /// No description provided for @noOutgoingRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'Requests you send from an ad page will show up here.'**
  String get noOutgoingRequestsBody;

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel request'**
  String get cancelRequest;

  /// No description provided for @statusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get statusPending;

  /// No description provided for @statusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get statusAccepted;

  /// No description provided for @statusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get statusRejected;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @adAvailable.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get adAvailable;

  /// No description provided for @adSwapped.
  ///
  /// In en, this message translates to:
  /// **'Swapped'**
  String get adSwapped;

  /// No description provided for @yourAd.
  ///
  /// In en, this message translates to:
  /// **'Your ad'**
  String get yourAd;

  /// No description provided for @alreadySwapped.
  ///
  /// In en, this message translates to:
  /// **'Already swapped'**
  String get alreadySwapped;

  /// No description provided for @chooseYourAd.
  ///
  /// In en, this message translates to:
  /// **'Choose your ad to offer'**
  String get chooseYourAd;

  /// No description provided for @swapMessageHint.
  ///
  /// In en, this message translates to:
  /// **'Message (optional)'**
  String get swapMessageHint;

  /// No description provided for @sendRequest.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get sendRequest;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Swap request sent'**
  String get requestSent;

  /// No description provided for @requestFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the request, try again'**
  String get requestFailed;

  /// No description provided for @noAdsToOffer.
  ///
  /// In en, this message translates to:
  /// **'You have no available ads to offer yet. Post an ad first.'**
  String get noAdsToOffer;

  /// No description provided for @offeredInExchange.
  ///
  /// In en, this message translates to:
  /// **'offered in exchange for'**
  String get offeredInExchange;

  /// No description provided for @swapRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted, both ads are now swapped'**
  String get swapRequestAccepted;

  /// No description provided for @swapRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected'**
  String get swapRequestRejected;

  /// No description provided for @swapRequestCancelled.
  ///
  /// In en, this message translates to:
  /// **'Request cancelled'**
  String get swapRequestCancelled;

  /// No description provided for @editAd.
  ///
  /// In en, this message translates to:
  /// **'Edit ad'**
  String get editAd;

  /// No description provided for @deleteAd.
  ///
  /// In en, this message translates to:
  /// **'Delete ad'**
  String get deleteAd;

  /// No description provided for @deleteAdConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this ad?'**
  String get deleteAdConfirmTitle;

  /// No description provided for @deleteAdConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The ad will be removed permanently and cannot be restored.'**
  String get deleteAdConfirmBody;

  /// No description provided for @adUpdated.
  ///
  /// In en, this message translates to:
  /// **'Ad updated'**
  String get adUpdated;

  /// No description provided for @adDeleted.
  ///
  /// In en, this message translates to:
  /// **'Ad deleted'**
  String get adDeleted;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @adPhotos.
  ///
  /// In en, this message translates to:
  /// **'Ad photos'**
  String get adPhotos;

  /// No description provided for @adPhotosHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 6 photos. The first is the cover — long-press and drag to reorder.'**
  String get adPhotosHint;

  /// No description provided for @coverPhoto.
  ///
  /// In en, this message translates to:
  /// **'Cover'**
  String get coverPhoto;

  /// No description provided for @removePhoto.
  ///
  /// In en, this message translates to:
  /// **'Remove photo'**
  String get removePhoto;

  /// No description provided for @uploadingPhotos.
  ///
  /// In en, this message translates to:
  /// **'Uploading photos {done}/{total}…'**
  String uploadingPhotos(int done, int total);

  /// No description provided for @photoUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Photo upload failed, nothing was saved. Check your connection and try again.'**
  String get photoUploadFailed;

  /// No description provided for @profilePhotoUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile photo updated'**
  String get profilePhotoUpdated;

  /// No description provided for @forceUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'Time to update بدّلها'**
  String get forceUpdateTitle;

  /// No description provided for @forceUpdateBody.
  ///
  /// In en, this message translates to:
  /// **'A newer version ({latestVersion}) is required to keep swapping safely. Please update the app to continue.'**
  String forceUpdateBody(String latestVersion);

  /// No description provided for @forceUpdateCurrentVersion.
  ///
  /// In en, this message translates to:
  /// **'Your version: {currentVersion}'**
  String forceUpdateCurrentVersion(String currentVersion);

  /// No description provided for @maintenanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Heads up'**
  String get maintenanceTitle;

  /// No description provided for @maintenanceDismiss.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get maintenanceDismiss;

  /// No description provided for @chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get chats;

  /// No description provided for @noChatsYet.
  ///
  /// In en, this message translates to:
  /// **'No chats yet'**
  String get noChatsYet;

  /// No description provided for @noChatsBody.
  ///
  /// In en, this message translates to:
  /// **'When a swap request is accepted, you can chat with the other party here to arrange the meetup.'**
  String get noChatsBody;

  /// No description provided for @openChat.
  ///
  /// In en, this message translates to:
  /// **'Open chat'**
  String get openChat;

  /// No description provided for @chatTitle.
  ///
  /// In en, this message translates to:
  /// **'Swap chat'**
  String get chatTitle;

  /// No description provided for @messageHint.
  ///
  /// In en, this message translates to:
  /// **'Type a message…'**
  String get messageHint;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @sendPhoto.
  ///
  /// In en, this message translates to:
  /// **'Send a photo'**
  String get sendPhoto;

  /// No description provided for @shareMeetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Share meeting place'**
  String get shareMeetingPlace;

  /// No description provided for @meetingPlace.
  ///
  /// In en, this message translates to:
  /// **'Meeting place'**
  String get meetingPlace;

  /// No description provided for @meetingPlaceHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. In front of Maadi metro station, 6 PM'**
  String get meetingPlaceHint;

  /// No description provided for @coordinatesOptional.
  ///
  /// In en, this message translates to:
  /// **'Coordinates (optional)'**
  String get coordinatesOptional;

  /// No description provided for @coordinatesHint.
  ///
  /// In en, this message translates to:
  /// **'30.0444, 31.2357'**
  String get coordinatesHint;

  /// No description provided for @coordinatesInvalid.
  ///
  /// In en, this message translates to:
  /// **'Coordinates look wrong — write them like 30.0444, 31.2357 or leave empty'**
  String get coordinatesInvalid;

  /// No description provided for @meetingPlaceRequired.
  ///
  /// In en, this message translates to:
  /// **'Write the meeting place first'**
  String get meetingPlaceRequired;

  /// No description provided for @photoMessage.
  ///
  /// In en, this message translates to:
  /// **'Photo'**
  String get photoMessage;

  /// No description provided for @locationMessage.
  ///
  /// In en, this message translates to:
  /// **'Meeting place'**
  String get locationMessage;

  /// No description provided for @noMessagesYet.
  ///
  /// In en, this message translates to:
  /// **'Start the conversation'**
  String get noMessagesYet;

  /// No description provided for @noMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'Agree on a place and time to meet, and send a photo of the item if you like.'**
  String get noMessagesBody;

  /// No description provided for @messageFailed.
  ///
  /// In en, this message translates to:
  /// **'Message not sent, try again'**
  String get messageFailed;

  /// No description provided for @chatUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Chat opens only after the swap request is accepted'**
  String get chatUnavailable;

  /// No description provided for @unreadMessages.
  ///
  /// In en, this message translates to:
  /// **'unread messages'**
  String get unreadMessages;

  /// No description provided for @statusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get statusCompleted;

  /// No description provided for @confirmSwapDone.
  ///
  /// In en, this message translates to:
  /// **'Swap done'**
  String get confirmSwapDone;

  /// No description provided for @confirmSwapDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm the swap happened?'**
  String get confirmSwapDoneTitle;

  /// No description provided for @confirmSwapDoneBody.
  ///
  /// In en, this message translates to:
  /// **'When both sides confirm, the swap counts as successful and rating opens.'**
  String get confirmSwapDoneBody;

  /// No description provided for @youConfirmedWaiting.
  ///
  /// In en, this message translates to:
  /// **'You confirmed — waiting for the other side'**
  String get youConfirmedWaiting;

  /// No description provided for @otherConfirmedWaitingYou.
  ///
  /// In en, this message translates to:
  /// **'The other side confirmed — confirm too to complete it'**
  String get otherConfirmedWaitingYou;

  /// No description provided for @swapCompleted.
  ///
  /// In en, this message translates to:
  /// **'Swap completed successfully'**
  String get swapCompleted;

  /// No description provided for @swapConfirmFailed.
  ///
  /// In en, this message translates to:
  /// **'Confirmation not saved, try again'**
  String get swapConfirmFailed;

  /// No description provided for @rateSwap.
  ///
  /// In en, this message translates to:
  /// **'Rate the swap'**
  String get rateSwap;

  /// No description provided for @rateOtherParty.
  ///
  /// In en, this message translates to:
  /// **'Rate the other party'**
  String get rateOtherParty;

  /// No description provided for @ratingCommentHint.
  ///
  /// In en, this message translates to:
  /// **'Comment (optional) — how was it?'**
  String get ratingCommentHint;

  /// No description provided for @submitRating.
  ///
  /// In en, this message translates to:
  /// **'Submit rating'**
  String get submitRating;

  /// No description provided for @chooseStars.
  ///
  /// In en, this message translates to:
  /// **'Choose the stars first'**
  String get chooseStars;

  /// No description provided for @ratingSent.
  ///
  /// In en, this message translates to:
  /// **'Your rating was saved, thanks!'**
  String get ratingSent;

  /// No description provided for @alreadyRated.
  ///
  /// In en, this message translates to:
  /// **'You already rated this swap'**
  String get alreadyRated;

  /// No description provided for @ratingFailed.
  ///
  /// In en, this message translates to:
  /// **'Rating not saved, try again'**
  String get ratingFailed;

  /// No description provided for @noRatingsYet.
  ///
  /// In en, this message translates to:
  /// **'No ratings yet'**
  String get noRatingsYet;

  /// No description provided for @ratingsCount.
  ///
  /// In en, this message translates to:
  /// **'ratings'**
  String get ratingsCount;

  /// No description provided for @averageRating.
  ///
  /// In en, this message translates to:
  /// **'Average rating'**
  String get averageRating;

  /// No description provided for @successfulSwaps.
  ///
  /// In en, this message translates to:
  /// **'Successful swaps'**
  String get successfulSwaps;

  /// No description provided for @successfulSwapsHistory.
  ///
  /// In en, this message translates to:
  /// **'Successful swaps history'**
  String get successfulSwapsHistory;

  /// No description provided for @noSuccessfulSwapsYet.
  ///
  /// In en, this message translates to:
  /// **'No successful swaps yet'**
  String get noSuccessfulSwapsYet;

  /// No description provided for @noSuccessfulSwapsBody.
  ///
  /// In en, this message translates to:
  /// **'When a swap completes with both sides confirming, it will show here.'**
  String get noSuccessfulSwapsBody;

  /// No description provided for @receivedRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings you received'**
  String get receivedRatings;

  /// No description provided for @ownerRating.
  ///
  /// In en, this message translates to:
  /// **'Ad owner rating'**
  String get ownerRating;

  /// No description provided for @allLabel.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get allLabel;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @chooseCity.
  ///
  /// In en, this message translates to:
  /// **'Choose the city'**
  String get chooseCity;

  /// No description provided for @allCities.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get allCities;

  /// No description provided for @cityUnspecified.
  ///
  /// In en, this message translates to:
  /// **'City unspecified'**
  String get cityUnspecified;

  /// No description provided for @areaOptional.
  ///
  /// In en, this message translates to:
  /// **'District / area (optional)'**
  String get areaOptional;

  /// No description provided for @areaHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. Nasr City, Smouha…'**
  String get areaHint;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get locationLabel;

  /// No description provided for @itemCondition.
  ///
  /// In en, this message translates to:
  /// **'Item condition'**
  String get itemCondition;

  /// No description provided for @chooseCondition.
  ///
  /// In en, this message translates to:
  /// **'Choose the item condition'**
  String get chooseCondition;

  /// No description provided for @conditionNew.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get conditionNew;

  /// No description provided for @conditionUsedExcellent.
  ///
  /// In en, this message translates to:
  /// **'Used — excellent'**
  String get conditionUsedExcellent;

  /// No description provided for @conditionUsedGood.
  ///
  /// In en, this message translates to:
  /// **'Used — good'**
  String get conditionUsedGood;

  /// No description provided for @conditionUsedFair.
  ///
  /// In en, this message translates to:
  /// **'Used — fair'**
  String get conditionUsedFair;

  /// No description provided for @conditionUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Condition unspecified'**
  String get conditionUnspecified;

  /// No description provided for @allConditions.
  ///
  /// In en, this message translates to:
  /// **'All conditions'**
  String get allConditions;

  /// No description provided for @cashDifference.
  ///
  /// In en, this message translates to:
  /// **'Cash difference'**
  String get cashDifference;

  /// No description provided for @pureSwap.
  ///
  /// In en, this message translates to:
  /// **'Pure swap, no cash difference'**
  String get pureSwap;

  /// No description provided for @cashDifferenceAllowed.
  ///
  /// In en, this message translates to:
  /// **'Cash difference allowed'**
  String get cashDifferenceAllowed;

  /// No description provided for @cashDifferenceUnspecified.
  ///
  /// In en, this message translates to:
  /// **'Cash difference unspecified'**
  String get cashDifferenceUnspecified;

  /// No description provided for @cashDifferenceAmountOptional.
  ///
  /// In en, this message translates to:
  /// **'Approximate difference amount (optional)'**
  String get cashDifferenceAmountOptional;

  /// No description provided for @cashDifferenceAmountHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 500'**
  String get cashDifferenceAmountHint;

  /// No description provided for @cashAmountInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount or leave it empty'**
  String get cashAmountInvalid;

  /// No description provided for @approxCashDifference.
  ///
  /// In en, this message translates to:
  /// **'Approx. cash difference {amount} EGP'**
  String approxCashDifference(String amount);

  /// No description provided for @adStats.
  ///
  /// In en, this message translates to:
  /// **'Ad stats'**
  String get adStats;

  /// No description provided for @viewsLabel.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get viewsLabel;

  /// No description provided for @favoritesCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Favorited'**
  String get favoritesCountLabel;

  /// No description provided for @requestsLabel.
  ///
  /// In en, this message translates to:
  /// **'Incoming requests'**
  String get requestsLabel;

  /// No description provided for @adStatsNote.
  ///
  /// In en, this message translates to:
  /// **'Views and favorites count from when stats were enabled; your own views of your ad are not counted.'**
  String get adStatsNote;

  /// No description provided for @approxDistanceFromYourAd.
  ///
  /// In en, this message translates to:
  /// **'About {km} km from your ad\'s location (approximate)'**
  String approxDistanceFromYourAd(String km);

  /// No description provided for @adCoordinates.
  ///
  /// In en, this message translates to:
  /// **'Ad coordinates (hand-entered)'**
  String get adCoordinates;

  /// No description provided for @reportAd.
  ///
  /// In en, this message translates to:
  /// **'Report this ad'**
  String get reportAd;

  /// No description provided for @reportUser.
  ///
  /// In en, this message translates to:
  /// **'Report this user'**
  String get reportUser;

  /// No description provided for @reportTitle.
  ///
  /// In en, this message translates to:
  /// **'Send a report'**
  String get reportTitle;

  /// No description provided for @reportReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get reportReasonLabel;

  /// No description provided for @reportReasonSpam.
  ///
  /// In en, this message translates to:
  /// **'Spam or repeated ads'**
  String get reportReasonSpam;

  /// No description provided for @reportReasonFraud.
  ///
  /// In en, this message translates to:
  /// **'Fraud or scam'**
  String get reportReasonFraud;

  /// No description provided for @reportReasonInappropriate.
  ///
  /// In en, this message translates to:
  /// **'Inappropriate content'**
  String get reportReasonInappropriate;

  /// No description provided for @reportReasonWrongInfo.
  ///
  /// In en, this message translates to:
  /// **'Wrong or misleading info'**
  String get reportReasonWrongInfo;

  /// No description provided for @reportReasonHarassment.
  ///
  /// In en, this message translates to:
  /// **'Harassment or abuse'**
  String get reportReasonHarassment;

  /// No description provided for @reportReasonOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get reportReasonOther;

  /// No description provided for @reportDetailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Details (optional)'**
  String get reportDetailsOptional;

  /// No description provided for @reportDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Tell us what happened…'**
  String get reportDetailsHint;

  /// No description provided for @sendReport.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get sendReport;

  /// No description provided for @reportSent.
  ///
  /// In en, this message translates to:
  /// **'Report sent. Thank you — it will be reviewed.'**
  String get reportSent;

  /// No description provided for @reportAlreadySent.
  ///
  /// In en, this message translates to:
  /// **'You already reported this, or reporting is not allowed here.'**
  String get reportAlreadySent;

  /// No description provided for @reportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not send the report. Check your connection and try again.'**
  String get reportFailed;

  /// No description provided for @chooseReportReason.
  ///
  /// In en, this message translates to:
  /// **'Choose a reason first'**
  String get chooseReportReason;

  /// No description provided for @blockUser.
  ///
  /// In en, this message translates to:
  /// **'Block this user'**
  String get blockUser;

  /// No description provided for @unblockUser.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get unblockUser;

  /// No description provided for @blockConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Block this user?'**
  String get blockConfirmTitle;

  /// No description provided for @blockConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'Their ads and swap requests will be hidden from you, and neither of you can send the other a swap request. They can still see your public ads.'**
  String get blockConfirmBody;

  /// No description provided for @userBlocked.
  ///
  /// In en, this message translates to:
  /// **'User blocked'**
  String get userBlocked;

  /// No description provided for @userUnblocked.
  ///
  /// In en, this message translates to:
  /// **'User unblocked'**
  String get userUnblocked;

  /// No description provided for @blockedUsers.
  ///
  /// In en, this message translates to:
  /// **'Blocked users'**
  String get blockedUsers;

  /// No description provided for @noBlockedUsers.
  ///
  /// In en, this message translates to:
  /// **'No blocked users'**
  String get noBlockedUsers;

  /// No description provided for @noBlockedUsersBody.
  ///
  /// In en, this message translates to:
  /// **'Users you block will appear here so you can unblock them anytime.'**
  String get noBlockedUsersBody;

  /// No description provided for @blockedNote.
  ///
  /// In en, this message translates to:
  /// **'Blocking hides their ads and requests from you and stops swap requests between you.'**
  String get blockedNote;

  /// No description provided for @adHiddenByAdmin.
  ///
  /// In en, this message translates to:
  /// **'Hidden by admin'**
  String get adHiddenByAdmin;

  /// No description provided for @adHiddenNote.
  ///
  /// In en, this message translates to:
  /// **'This ad was hidden by the admin and no longer appears in lists or search. Only you and the admin can see it.'**
  String get adHiddenNote;

  /// No description provided for @spamActiveLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached the limit of 20 active ads. Swap or delete an ad before publishing a new one.'**
  String get spamActiveLimit;

  /// No description provided for @spamDailyLimit.
  ///
  /// In en, this message translates to:
  /// **'You reached today\'s limit of 5 new ads. You can publish again tomorrow.'**
  String get spamDailyLimit;

  /// No description provided for @adminPanel.
  ///
  /// In en, this message translates to:
  /// **'Admin panel'**
  String get adminPanel;

  /// No description provided for @adminOnlyNote.
  ///
  /// In en, this message translates to:
  /// **'This panel is only for the admin account.'**
  String get adminOnlyNote;

  /// No description provided for @adminReports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get adminReports;

  /// No description provided for @adminHiddenAds.
  ///
  /// In en, this message translates to:
  /// **'Hidden ads'**
  String get adminHiddenAds;

  /// No description provided for @adminCategories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get adminCategories;

  /// No description provided for @noReports.
  ///
  /// In en, this message translates to:
  /// **'No reports'**
  String get noReports;

  /// No description provided for @noReportsBody.
  ///
  /// In en, this message translates to:
  /// **'New reports will appear here for review.'**
  String get noReportsBody;

  /// No description provided for @reportOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get reportOpen;

  /// No description provided for @reportReviewed.
  ///
  /// In en, this message translates to:
  /// **'Reviewed'**
  String get reportReviewed;

  /// No description provided for @reportDismissed.
  ///
  /// In en, this message translates to:
  /// **'Dismissed'**
  String get reportDismissed;

  /// No description provided for @markReviewed.
  ///
  /// In en, this message translates to:
  /// **'Mark reviewed'**
  String get markReviewed;

  /// No description provided for @dismissReport.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismissReport;

  /// No description provided for @hideAd.
  ///
  /// In en, this message translates to:
  /// **'Hide ad'**
  String get hideAd;

  /// No description provided for @unhideAd.
  ///
  /// In en, this message translates to:
  /// **'Unhide'**
  String get unhideAd;

  /// No description provided for @adHiddenDone.
  ///
  /// In en, this message translates to:
  /// **'Ad hidden'**
  String get adHiddenDone;

  /// No description provided for @adUnhiddenDone.
  ///
  /// In en, this message translates to:
  /// **'Ad is visible again'**
  String get adUnhiddenDone;

  /// No description provided for @noHiddenAds.
  ///
  /// In en, this message translates to:
  /// **'No hidden ads'**
  String get noHiddenAds;

  /// No description provided for @reportOnAd.
  ///
  /// In en, this message translates to:
  /// **'Report on an ad'**
  String get reportOnAd;

  /// No description provided for @reportOnUser.
  ///
  /// In en, this message translates to:
  /// **'Report on a user'**
  String get reportOnUser;

  /// No description provided for @addCategory.
  ///
  /// In en, this message translates to:
  /// **'Add category'**
  String get addCategory;

  /// No description provided for @addSubCategory.
  ///
  /// In en, this message translates to:
  /// **'Add sub-category'**
  String get addSubCategory;

  /// No description provided for @categoryNameAr.
  ///
  /// In en, this message translates to:
  /// **'Name (Arabic)'**
  String get categoryNameAr;

  /// No description provided for @categoryNameEn.
  ///
  /// In en, this message translates to:
  /// **'Name (English, optional)'**
  String get categoryNameEn;

  /// No description provided for @renameCategory.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get renameCategory;

  /// No description provided for @deleteCategoryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this category?'**
  String get deleteCategoryConfirmTitle;

  /// No description provided for @deleteCategoryConfirmBody.
  ///
  /// In en, this message translates to:
  /// **'The category and its sub-categories will be deleted. Existing ads keep their stored category names.'**
  String get deleteCategoryConfirmBody;

  /// No description provided for @deleteSubCategoryConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this sub-category?'**
  String get deleteSubCategoryConfirmTitle;

  /// No description provided for @categorySaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get categorySaved;

  /// No description provided for @categoryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get categoryDeleted;

  /// No description provided for @adminCategoriesNote.
  ///
  /// In en, this message translates to:
  /// **'Renaming a category does not rename it on existing ads; they keep the name stored when published.'**
  String get adminCategoriesNote;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @blockedUserFallback.
  ///
  /// In en, this message translates to:
  /// **'Blocked user'**
  String get blockedUserFallback;

  /// No description provided for @swapBlockedNote.
  ///
  /// In en, this message translates to:
  /// **'You blocked this user, so swap requests are disabled.'**
  String get swapBlockedNote;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More actions'**
  String get moreActions;

  /// No description provided for @matchesForYou.
  ///
  /// In en, this message translates to:
  /// **'Matches for you'**
  String get matchesForYou;

  /// No description provided for @matchesForYouBody.
  ///
  /// In en, this message translates to:
  /// **'Ads whose owners want what you offer, and offer what you want'**
  String get matchesForYouBody;

  /// No description provided for @noMatchesYet.
  ///
  /// In en, this message translates to:
  /// **'No matches yet'**
  String get noMatchesYet;

  /// No description provided for @noMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Post an available ad and say what you want in return. When someone offers that and wants yours, the match shows up here.'**
  String get noMatchesBody;

  /// No description provided for @matchScore.
  ///
  /// In en, this message translates to:
  /// **'Match strength {score}'**
  String matchScore(int score);

  /// No description provided for @matchReasonExact.
  ///
  /// In en, this message translates to:
  /// **'You both want each other\'s exact item'**
  String get matchReasonExact;

  /// No description provided for @matchReasonCategory.
  ///
  /// In en, this message translates to:
  /// **'You both want each other\'s category'**
  String get matchReasonCategory;

  /// No description provided for @matchReasonSameCity.
  ///
  /// In en, this message translates to:
  /// **'Same city'**
  String get matchReasonSameCity;

  /// No description provided for @matchReasonPureSwap.
  ///
  /// In en, this message translates to:
  /// **'Pure swap on both sides'**
  String get matchReasonPureSwap;

  /// No description provided for @yourAdWants.
  ///
  /// In en, this message translates to:
  /// **'Your ad wants'**
  String get yourAdWants;

  /// No description provided for @theirAdWants.
  ///
  /// In en, this message translates to:
  /// **'Their ad wants'**
  String get theirAdWants;

  /// No description provided for @savedSearches.
  ///
  /// In en, this message translates to:
  /// **'Saved searches'**
  String get savedSearches;

  /// No description provided for @saveSearch.
  ///
  /// In en, this message translates to:
  /// **'Save this search'**
  String get saveSearch;

  /// No description provided for @searchSaved.
  ///
  /// In en, this message translates to:
  /// **'Search saved. We will alert you here when a new matching ad appears.'**
  String get searchSaved;

  /// No description provided for @searchAlreadySaved.
  ///
  /// In en, this message translates to:
  /// **'This search is already saved'**
  String get searchAlreadySaved;

  /// No description provided for @saveSearchEmpty.
  ///
  /// In en, this message translates to:
  /// **'Write a word or choose a filter first'**
  String get saveSearchEmpty;

  /// No description provided for @saveSearchFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the search, try again'**
  String get saveSearchFailed;

  /// No description provided for @noSavedSearchesYet.
  ///
  /// In en, this message translates to:
  /// **'No saved searches yet'**
  String get noSavedSearchesYet;

  /// No description provided for @noSavedSearchesBody.
  ///
  /// In en, this message translates to:
  /// **'Save a search from the search screen and we will alert you in the app when a new matching ad is posted.'**
  String get noSavedSearchesBody;

  /// No description provided for @deleteSavedSearch.
  ///
  /// In en, this message translates to:
  /// **'Delete saved search'**
  String get deleteSavedSearch;

  /// No description provided for @savedSearchDeleted.
  ///
  /// In en, this message translates to:
  /// **'Saved search deleted'**
  String get savedSearchDeleted;

  /// No description provided for @savedSearchAny.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get savedSearchAny;

  /// No description provided for @notificationSettings.
  ///
  /// In en, this message translates to:
  /// **'Notification settings'**
  String get notificationSettings;

  /// No description provided for @notifyRequests.
  ///
  /// In en, this message translates to:
  /// **'Swap requests'**
  String get notifyRequests;

  /// No description provided for @notifyRequestsBody.
  ///
  /// In en, this message translates to:
  /// **'New requests and accept/reject outcomes'**
  String get notifyRequestsBody;

  /// No description provided for @notifyMessages.
  ///
  /// In en, this message translates to:
  /// **'Chat messages'**
  String get notifyMessages;

  /// No description provided for @notifyMessagesBody.
  ///
  /// In en, this message translates to:
  /// **'New messages in swap chats'**
  String get notifyMessagesBody;

  /// No description provided for @notifyMatches.
  ///
  /// In en, this message translates to:
  /// **'Matches and saved searches'**
  String get notifyMatches;

  /// No description provided for @notifyMatchesBody.
  ///
  /// In en, this message translates to:
  /// **'Smart matches and new ads matching your saved searches'**
  String get notifyMatchesBody;

  /// No description provided for @pushPermissionGranted.
  ///
  /// In en, this message translates to:
  /// **'Push notifications are allowed on this device'**
  String get pushPermissionGranted;

  /// No description provided for @pushPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Push notifications are off for this device. Allow them from system settings to receive alerts outside the app.'**
  String get pushPermissionDenied;

  /// No description provided for @pushPermissionNote.
  ///
  /// In en, this message translates to:
  /// **'In-app alerts always work here. Push delivery outside the app needs the server sender, which is not enabled yet.'**
  String get pushPermissionNote;

  /// No description provided for @notificationSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Notification settings saved'**
  String get notificationSettingsSaved;

  /// No description provided for @notificationSettingsFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not save notification settings, try again'**
  String get notificationSettingsFailed;

  /// No description provided for @tripleSwapsTitle.
  ///
  /// In en, this message translates to:
  /// **'Suggested triple swaps'**
  String get tripleSwapsTitle;

  /// No description provided for @tripleSwapsBody.
  ///
  /// In en, this message translates to:
  /// **'You want the second ad, its owner wants the third, and the third owner wants yours — everyone gives one item and receives another.'**
  String get tripleSwapsBody;

  /// No description provided for @noTripleSwapsYet.
  ///
  /// In en, this message translates to:
  /// **'No triple swap fits right now. It appears when your ad, a second ad and a third ad each want the next one in the chain.'**
  String get noTripleSwapsYet;

  /// No description provided for @tripleChainStrength.
  ///
  /// In en, this message translates to:
  /// **'Chain strength {score}'**
  String tripleChainStrength(int score);

  /// No description provided for @tripleReasonExact.
  ///
  /// In en, this message translates to:
  /// **'Exact items wanted all the way round'**
  String get tripleReasonExact;

  /// No description provided for @tripleReasonCategory.
  ///
  /// In en, this message translates to:
  /// **'Categories wanted all the way round'**
  String get tripleReasonCategory;

  /// No description provided for @tripleReasonSameCity.
  ///
  /// In en, this message translates to:
  /// **'All three in the same city'**
  String get tripleReasonSameCity;

  /// No description provided for @tripleReasonPureSwap.
  ///
  /// In en, this message translates to:
  /// **'Pure swap on all three sides'**
  String get tripleReasonPureSwap;

  /// No description provided for @tripleYourAd.
  ///
  /// In en, this message translates to:
  /// **'Your ad'**
  String get tripleYourAd;

  /// No description provided for @tripleSecondAd.
  ///
  /// In en, this message translates to:
  /// **'Second ad'**
  String get tripleSecondAd;

  /// No description provided for @tripleThirdAd.
  ///
  /// In en, this message translates to:
  /// **'Third ad'**
  String get tripleThirdAd;

  /// No description provided for @tripleWants.
  ///
  /// In en, this message translates to:
  /// **'wants'**
  String get tripleWants;

  /// No description provided for @startTripleSwap.
  ///
  /// In en, this message translates to:
  /// **'Start triple swap'**
  String get startTripleSwap;

  /// No description provided for @startTripleSwapTitle.
  ///
  /// In en, this message translates to:
  /// **'Start this triple swap?'**
  String get startTripleSwapTitle;

  /// No description provided for @startTripleSwapBody.
  ///
  /// In en, this message translates to:
  /// **'We will send a linked request to each of the other two owners. Nothing is marked swapped until BOTH accept; if either rejects, the whole chain is cancelled. After both accept, chats open between you and each of them to arrange the handovers (the other two have no direct chat).'**
  String get startTripleSwapBody;

  /// No description provided for @tripleSwapStarted.
  ///
  /// In en, this message translates to:
  /// **'Triple swap started — both owners got a request'**
  String get tripleSwapStarted;

  /// No description provided for @tripleSwapStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not start the triple swap, try again'**
  String get tripleSwapStartFailed;

  /// No description provided for @tripleSwapAlreadyActive.
  ///
  /// In en, this message translates to:
  /// **'One of these ads is already in an active triple swap'**
  String get tripleSwapAlreadyActive;

  /// No description provided for @myTripleChains.
  ///
  /// In en, this message translates to:
  /// **'My triple swaps'**
  String get myTripleChains;

  /// No description provided for @chainStatePending.
  ///
  /// In en, this message translates to:
  /// **'Waiting for both owners'**
  String get chainStatePending;

  /// No description provided for @chainStatePartiallyAccepted.
  ///
  /// In en, this message translates to:
  /// **'One owner accepted — waiting for the other'**
  String get chainStatePartiallyAccepted;

  /// No description provided for @chainStateFullyAccepted.
  ///
  /// In en, this message translates to:
  /// **'Both accepted — arrange the handovers in chat'**
  String get chainStateFullyAccepted;

  /// No description provided for @chainStateCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled — a party rejected or withdrew, nothing was swapped'**
  String get chainStateCancelled;

  /// No description provided for @chainInitiator.
  ///
  /// In en, this message translates to:
  /// **'Initiator'**
  String get chainInitiator;

  /// No description provided for @chainSecondParty.
  ///
  /// In en, this message translates to:
  /// **'Second party'**
  String get chainSecondParty;

  /// No description provided for @chainThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Third party'**
  String get chainThirdParty;

  /// No description provided for @chainConsented.
  ///
  /// In en, this message translates to:
  /// **'Consented by starting'**
  String get chainConsented;

  /// No description provided for @cancelTripleChain.
  ///
  /// In en, this message translates to:
  /// **'Cancel chain'**
  String get cancelTripleChain;

  /// No description provided for @chainLegNote.
  ///
  /// In en, this message translates to:
  /// **'Part of a triple swap: you give your ad\'s item and receive the other item shown. Ads are marked swapped only when both other parties accept; if one rejects, the whole chain is cancelled.'**
  String get chainLegNote;

  /// No description provided for @chainWaitingOtherNote.
  ///
  /// In en, this message translates to:
  /// **'You accepted. The ads stay available until the other party accepts too.'**
  String get chainWaitingOtherNote;

  /// No description provided for @shareAd.
  ///
  /// In en, this message translates to:
  /// **'Share ad'**
  String get shareAd;

  /// No description provided for @copyAdLink.
  ///
  /// In en, this message translates to:
  /// **'Copy ad link'**
  String get copyAdLink;

  /// No description provided for @adLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Ad link copied'**
  String get adLinkCopied;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open sharing, try copying the link'**
  String get shareFailed;

  /// No description provided for @adNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'This ad is not available'**
  String get adNotFoundTitle;

  /// No description provided for @adNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'The link may be wrong, or the ad was deleted, hidden or already swapped. Check the link and try again.'**
  String get adNotFoundBody;

  /// No description provided for @openingSharedAd.
  ///
  /// In en, this message translates to:
  /// **'Opening the shared ad…'**
  String get openingSharedAd;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently delete your account and data'**
  String get deleteAccountSubtitle;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete your account permanently?'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountBody.
  ///
  /// In en, this message translates to:
  /// **'This permanently deletes your profile and photo, all your ads, your favorites, saved searches, blocked list, notifications, and the sign-in account itself. Pending swap requests will be cancelled or rejected. This account cannot be restored.'**
  String get deleteAccountBody;

  /// No description provided for @deleteAccountLimits.
  ///
  /// In en, this message translates to:
  /// **'In all honesty, what may remain: your photos on Cloudinary (unsigned uploads cannot delete them), accepted/completed swap records, ratings and chats on the other party\'s side, snapshots of your ads saved in other users\' favorites, and reports you filed with the admin.'**
  String get deleteAccountLimits;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete my account permanently'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountPasswordTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm with your password'**
  String get deleteAccountPasswordTitle;

  /// No description provided for @deleteAccountPasswordBody.
  ///
  /// In en, this message translates to:
  /// **'Enter your current password to delete your account. If your data is already deleted, this step deletes the sign-in account itself.'**
  String get deleteAccountPasswordBody;

  /// No description provided for @deleteAccountWrongPassword.
  ///
  /// In en, this message translates to:
  /// **'Wrong password, try again'**
  String get deleteAccountWrongPassword;

  /// No description provided for @deletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Deleting your account and data…'**
  String get deletingAccount;

  /// No description provided for @deleteAccountPartial.
  ///
  /// In en, this message translates to:
  /// **'Deletion did not finish: some of your data may already be deleted. Try again and it will resume where it stopped.'**
  String get deleteAccountPartial;

  /// No description provided for @deleteAccountSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account and data were deleted'**
  String get deleteAccountSuccess;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not delete the account, try again'**
  String get deleteAccountFailed;

  /// No description provided for @clearSearchHistory.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearSearchHistory;

  /// No description provided for @recentSearches.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get recentSearches;

  /// No description provided for @recentlyViewed.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get recentlyViewed;

  /// No description provided for @sortMostFavorited.
  ///
  /// In en, this message translates to:
  /// **'Most favorited'**
  String get sortMostFavorited;

  /// No description provided for @sortMostViewed.
  ///
  /// In en, this message translates to:
  /// **'Most viewed'**
  String get sortMostViewed;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest'**
  String get sortOldest;

  /// No description provided for @adExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get adExpired;

  /// No description provided for @adRenewed.
  ///
  /// In en, this message translates to:
  /// **'Ad renewed for 30 more days'**
  String get adRenewed;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @draftRestored.
  ///
  /// In en, this message translates to:
  /// **'We restored your unfinished ad draft'**
  String get draftRestored;

  /// No description provided for @renewAd.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get renewAd;

  /// No description provided for @renewAdFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not renew the ad, try again'**
  String get renewAdFailed;

  /// No description provided for @safetyTipInspect.
  ///
  /// In en, this message translates to:
  /// **'Inspect the item carefully before swapping'**
  String get safetyTipInspect;

  /// No description provided for @safetyTipNoAdvancePayment.
  ///
  /// In en, this message translates to:
  /// **'Never send money in advance'**
  String get safetyTipNoAdvancePayment;

  /// No description provided for @safetyTipPublicPlace.
  ///
  /// In en, this message translates to:
  /// **'Meet in a public, busy place'**
  String get safetyTipPublicPlace;

  /// No description provided for @safetyTipsTitle.
  ///
  /// In en, this message translates to:
  /// **'Stay safe when you meet'**
  String get safetyTipsTitle;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
