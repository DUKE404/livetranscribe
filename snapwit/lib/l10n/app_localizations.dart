import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_it.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    ...GlobalMaterialLocalizations.delegates,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('it'),
    Locale('pl'),
    Locale('pt'),
  ];

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @accentColor.
  ///
  /// In en, this message translates to:
  /// **'Accent color'**
  String get accentColor;

  /// No description provided for @accuracy.
  ///
  /// In en, this message translates to:
  /// **'{n}% correct'**
  String accuracy(int n);

  /// No description provided for @achievements.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get achievements;

  /// No description provided for @activity.
  ///
  /// In en, this message translates to:
  /// **'Activity'**
  String get activity;

  /// No description provided for @adChoices.
  ///
  /// In en, this message translates to:
  /// **'Ad privacy choices'**
  String get adChoices;

  /// No description provided for @adUnavailable.
  ///
  /// In en, this message translates to:
  /// **'No ad is available right now. Try again in a moment.'**
  String get adUnavailable;

  /// No description provided for @advancedStats.
  ///
  /// In en, this message translates to:
  /// **'See score trends, averages and answer times for every game with Premium.'**
  String get advancedStats;

  /// No description provided for @advertisement.
  ///
  /// In en, this message translates to:
  /// **'Advertisement'**
  String get advertisement;

  /// No description provided for @again.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get again;

  /// No description provided for @allGames.
  ///
  /// In en, this message translates to:
  /// **'All games'**
  String get allGames;

  /// No description provided for @analytics.
  ///
  /// In en, this message translates to:
  /// **'Share usage statistics'**
  String get analytics;

  /// No description provided for @analyticsSub.
  ///
  /// In en, this message translates to:
  /// **'Helps us fix crashes and balance the games'**
  String get analyticsSub;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @attemptsLeft.
  ///
  /// In en, this message translates to:
  /// **'Free attempts today: {n}'**
  String attemptsLeft(int n);

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @avgMs.
  ///
  /// In en, this message translates to:
  /// **'{n} ms average'**
  String avgMs(int n);

  /// No description provided for @badCode.
  ///
  /// In en, this message translates to:
  /// **'This code does not work. Check the letters, and make sure both of you have the latest version.'**
  String get badCode;

  /// No description provided for @best.
  ///
  /// In en, this message translates to:
  /// **'Best'**
  String get best;

  /// No description provided for @bestIs.
  ///
  /// In en, this message translates to:
  /// **'Your best is {n}.'**
  String bestIs(int n);

  /// No description provided for @bonusDaily.
  ///
  /// In en, this message translates to:
  /// **'Bonus challenge'**
  String get bonusDaily;

  /// No description provided for @bonusReady.
  ///
  /// In en, this message translates to:
  /// **'Three more games for today'**
  String get bonusReady;

  /// No description provided for @brainScore.
  ///
  /// In en, this message translates to:
  /// **'Brain Score'**
  String get brainScore;

  /// No description provided for @brainScoreNote.
  ///
  /// In en, this message translates to:
  /// **'The average of your five skills, based on your best recent games. It measures your form in Snapwit and nothing else.'**
  String get brainScoreNote;

  /// No description provided for @buyCancelled.
  ///
  /// In en, this message translates to:
  /// **'Purchase cancelled. You were not charged.'**
  String get buyCancelled;

  /// No description provided for @buyFailed.
  ///
  /// In en, this message translates to:
  /// **'The purchase did not go through. Try again, or check your payment method in Google Play.'**
  String get buyFailed;

  /// No description provided for @buyPending.
  ///
  /// In en, this message translates to:
  /// **'Payment is pending. It unlocks once Google Play confirms it.'**
  String get buyPending;

  /// No description provided for @buyThanks.
  ///
  /// In en, this message translates to:
  /// **'Thank you! Your purchase is active.'**
  String get buyThanks;

  /// No description provided for @calm.
  ///
  /// In en, this message translates to:
  /// **'Less motion'**
  String get calm;

  /// No description provided for @calmSub.
  ///
  /// In en, this message translates to:
  /// **'Turns off decorative animations'**
  String get calmSub;

  /// No description provided for @canYouBeatMe.
  ///
  /// In en, this message translates to:
  /// **'Can you beat me?'**
  String get canYouBeatMe;

  /// No description provided for @cannotOpen.
  ///
  /// In en, this message translates to:
  /// **'Could not open the page. Check your connection.'**
  String get cannotOpen;

  /// No description provided for @challengeFriend.
  ///
  /// In en, this message translates to:
  /// **'Challenge a friend'**
  String get challengeFriend;

  /// No description provided for @challengeHow.
  ///
  /// In en, this message translates to:
  /// **'You both play exactly the same rounds, on your own phones, whenever you like. The higher score wins.'**
  String get challengeHow;

  /// No description provided for @challengeSub.
  ///
  /// In en, this message translates to:
  /// **'Same rounds, two phones, one code'**
  String get challengeSub;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get code;

  /// No description provided for @colorSymbols.
  ///
  /// In en, this message translates to:
  /// **'Symbols on colors'**
  String get colorSymbols;

  /// No description provided for @colorSymbolsSub.
  ///
  /// In en, this message translates to:
  /// **'Play without relying on color vision'**
  String get colorSymbolsSub;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Code copied'**
  String get copied;

  /// No description provided for @copyCode.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get copyCode;

  /// No description provided for @customMix.
  ///
  /// In en, this message translates to:
  /// **'Custom mix'**
  String get customMix;

  /// No description provided for @customMixHow.
  ///
  /// In en, this message translates to:
  /// **'Pick at least two games, or take on all fifteen in one go.'**
  String get customMixHow;

  /// No description provided for @customMixSub.
  ///
  /// In en, this message translates to:
  /// **'Your own set of games'**
  String get customMixSub;

  /// No description provided for @dailyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Daily Challenge'**
  String get dailyChallenge;

  /// No description provided for @disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Snapwit is a game. Scores are not an IQ test, a medical assessment or a diagnosis.'**
  String get disclaimer;

  /// No description provided for @draw.
  ///
  /// In en, this message translates to:
  /// **'A perfect tie!'**
  String get draw;

  /// No description provided for @duelHow.
  ///
  /// In en, this message translates to:
  /// **'Put the phone between you. You both see the same round; the first correct answer takes the point. A wrong answer locks you out until the next round.'**
  String get duelHow;

  /// No description provided for @duelLose.
  ///
  /// In en, this message translates to:
  /// **'So close'**
  String get duelLose;

  /// No description provided for @duelRule.
  ///
  /// In en, this message translates to:
  /// **'First to {n} points'**
  String duelRule(int n);

  /// No description provided for @duelSub.
  ///
  /// In en, this message translates to:
  /// **'Two players, one phone'**
  String get duelSub;

  /// No description provided for @duelWin.
  ///
  /// In en, this message translates to:
  /// **'You win!'**
  String get duelWin;

  /// No description provided for @firstResult.
  ///
  /// In en, this message translates to:
  /// **'First result: now beat it'**
  String get firstResult;

  /// No description provided for @go.
  ///
  /// In en, this message translates to:
  /// **'Go'**
  String get go;

  /// No description provided for @haptics.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get haptics;

  /// No description provided for @haveCode.
  ///
  /// In en, this message translates to:
  /// **'Got a code?'**
  String get haveCode;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @historyLimit.
  ///
  /// In en, this message translates to:
  /// **'Showing the last {n} days. Premium keeps everything.'**
  String historyLimit(int n);

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @impossibleHow.
  ///
  /// In en, this message translates to:
  /// **'A new game every round, and it gets harder fast. How far can you go?'**
  String get impossibleHow;

  /// No description provided for @impossibleSub.
  ///
  /// In en, this message translates to:
  /// **'One mistake and it is over'**
  String get impossibleSub;

  /// No description provided for @inARow.
  ///
  /// In en, this message translates to:
  /// **'in a row'**
  String get inARow;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @licenses.
  ///
  /// In en, this message translates to:
  /// **'Open-source licenses'**
  String get licenses;

  /// No description provided for @marathon.
  ///
  /// In en, this message translates to:
  /// **'All 15 games'**
  String get marathon;

  /// No description provided for @modeDuel.
  ///
  /// In en, this message translates to:
  /// **'1 vs 1'**
  String get modeDuel;

  /// No description provided for @modeImpossible.
  ///
  /// In en, this message translates to:
  /// **'Impossible'**
  String get modeImpossible;

  /// No description provided for @modeMix.
  ///
  /// In en, this message translates to:
  /// **'60-second mix'**
  String get modeMix;

  /// No description provided for @modes.
  ///
  /// In en, this message translates to:
  /// **'Modes'**
  String get modes;

  /// No description provided for @newBest.
  ///
  /// In en, this message translates to:
  /// **'New best, up by {n}'**
  String newBest(int n);

  /// No description provided for @newChallenge.
  ///
  /// In en, this message translates to:
  /// **'Start a new one'**
  String get newChallenge;

  /// No description provided for @newChallengeHow.
  ///
  /// In en, this message translates to:
  /// **'Play first, then send your score with the code.'**
  String get newChallengeHow;

  /// No description provided for @newLabel.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newLabel;

  /// No description provided for @nextGame.
  ///
  /// In en, this message translates to:
  /// **'Next game'**
  String get nextGame;

  /// No description provided for @nextIn.
  ///
  /// In en, this message translates to:
  /// **'Next one in {s}'**
  String nextIn(String s);

  /// No description provided for @nothingToRestore.
  ///
  /// In en, this message translates to:
  /// **'No purchases found on this Google account.'**
  String get nothingToRestore;

  /// No description provided for @oneMistake.
  ///
  /// In en, this message translates to:
  /// **'One mistake ends the run'**
  String get oneMistake;

  /// No description provided for @oneTime.
  ///
  /// In en, this message translates to:
  /// **'One payment. No subscription.'**
  String get oneTime;

  /// No description provided for @passUntil.
  ///
  /// In en, this message translates to:
  /// **'Premium is active until {s}'**
  String passUntil(String s);

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @pausedHint.
  ///
  /// In en, this message translates to:
  /// **'The round you left counts as a miss. The next one starts fresh.'**
  String get pausedHint;

  /// No description provided for @perkColors.
  ///
  /// In en, this message translates to:
  /// **'Every accent color'**
  String get perkColors;

  /// No description provided for @perkHistory.
  ///
  /// In en, this message translates to:
  /// **'Full history of every game'**
  String get perkHistory;

  /// No description provided for @perkModes.
  ///
  /// In en, this message translates to:
  /// **'Unlimited Impossible, custom mixes and the 15-game marathon'**
  String get perkModes;

  /// No description provided for @perkNoAds.
  ///
  /// In en, this message translates to:
  /// **'No ads'**
  String get perkNoAds;

  /// No description provided for @perkStats.
  ///
  /// In en, this message translates to:
  /// **'Trends, averages and answer times for every game'**
  String get perkStats;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @playAndSend.
  ///
  /// In en, this message translates to:
  /// **'Play and send'**
  String get playAndSend;

  /// No description provided for @playing.
  ///
  /// In en, this message translates to:
  /// **'Playing'**
  String get playing;

  /// No description provided for @premium.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premium;

  /// No description provided for @premiumActive.
  ///
  /// In en, this message translates to:
  /// **'Premium is yours'**
  String get premiumActive;

  /// No description provided for @premiumForever.
  ///
  /// In en, this message translates to:
  /// **'Premium forever'**
  String get premiumForever;

  /// No description provided for @premiumSub.
  ///
  /// In en, this message translates to:
  /// **'No ads, more modes, deeper stats'**
  String get premiumSub;

  /// No description provided for @premiumTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay once, keep it'**
  String get premiumTitle;

  /// No description provided for @privacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacy;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get privacyPolicy;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progressTitle;

  /// No description provided for @quickPlay.
  ///
  /// In en, this message translates to:
  /// **'Quick play'**
  String get quickPlay;

  /// No description provided for @quit.
  ///
  /// In en, this message translates to:
  /// **'Quit'**
  String get quit;

  /// No description provided for @rematch.
  ///
  /// In en, this message translates to:
  /// **'Rematch'**
  String get rematch;

  /// No description provided for @removeAds.
  ///
  /// In en, this message translates to:
  /// **'Just remove ads'**
  String get removeAds;

  /// No description provided for @restore.
  ///
  /// In en, this message translates to:
  /// **'Restore purchases'**
  String get restore;

  /// No description provided for @restored.
  ///
  /// In en, this message translates to:
  /// **'Purchases restored'**
  String get restored;

  /// No description provided for @resume.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get resume;

  /// No description provided for @rounds.
  ///
  /// In en, this message translates to:
  /// **'Rounds: {n}'**
  String rounds(int n);

  /// No description provided for @score.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get score;

  /// No description provided for @seconds.
  ///
  /// In en, this message translates to:
  /// **'{n} seconds'**
  String seconds(int n);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @shareFailed.
  ///
  /// In en, this message translates to:
  /// **'Sharing did not work. Try again.'**
  String get shareFailed;

  /// No description provided for @shareHint.
  ///
  /// In en, this message translates to:
  /// **'Your friend gets exactly the same rounds with this code.'**
  String get shareHint;

  /// No description provided for @shareImpossible.
  ///
  /// In en, this message translates to:
  /// **'I survived {n} rounds of Impossible in Snapwit. Can you beat me?'**
  String shareImpossible(int n);

  /// No description provided for @shareText.
  ///
  /// In en, this message translates to:
  /// **'I scored {n}/1000 in {s}. Can you beat me?'**
  String shareText(int n, String s);

  /// No description provided for @sound.
  ///
  /// In en, this message translates to:
  /// **'Sound'**
  String get sound;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @stats.
  ///
  /// In en, this message translates to:
  /// **'Stats'**
  String get stats;

  /// No description provided for @statsEmpty.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet. Play a game and it shows up.'**
  String get statsEmpty;

  /// No description provided for @storeOffline.
  ///
  /// In en, this message translates to:
  /// **'Google Play is not reachable right now. Everything else works offline.'**
  String get storeOffline;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'Day streak: {n}'**
  String streakDays(int n);

  /// No description provided for @support.
  ///
  /// In en, this message translates to:
  /// **'Help and contact'**
  String get support;

  /// No description provided for @terms.
  ///
  /// In en, this message translates to:
  /// **'Terms of use'**
  String get terms;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Answer time'**
  String get time;

  /// No description provided for @toBeat.
  ///
  /// In en, this message translates to:
  /// **'To beat: {n}'**
  String toBeat(int n);

  /// No description provided for @training.
  ///
  /// In en, this message translates to:
  /// **'Training'**
  String get training;

  /// No description provided for @trainingSub.
  ///
  /// In en, this message translates to:
  /// **'Pick a skill. The difficulty follows how well you play.'**
  String get trainingSub;

  /// No description provided for @tryPremium.
  ///
  /// In en, this message translates to:
  /// **'Try Premium for {n} min'**
  String tryPremium(int n);

  /// No description provided for @unlockColor.
  ///
  /// In en, this message translates to:
  /// **'Unlock this color'**
  String get unlockColor;

  /// No description provided for @unlockColorBody.
  ///
  /// In en, this message translates to:
  /// **'Watch one ad to keep this color, or get all of them with Premium.'**
  String get unlockColorBody;

  /// No description provided for @unlocked.
  ///
  /// In en, this message translates to:
  /// **'Achievement unlocked'**
  String get unlocked;

  /// No description provided for @watchAd.
  ///
  /// In en, this message translates to:
  /// **'Watch ad'**
  String get watchAd;

  /// No description provided for @watchAdToPlay.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad for one more attempt'**
  String get watchAdToPlay;

  /// No description provided for @watchAdToUnlock.
  ///
  /// In en, this message translates to:
  /// **'Watch an ad to unlock'**
  String get watchAdToUnlock;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'How fast are you?'**
  String get welcomeTitle;

  /// No description provided for @youLost.
  ///
  /// In en, this message translates to:
  /// **'{n} still stands'**
  String youLost(int n);

  /// No description provided for @youWon.
  ///
  /// In en, this message translates to:
  /// **'You beat {n}!'**
  String youWon(int n);

  /// No description provided for @rTop.
  ///
  /// In en, this message translates to:
  /// **'Outstanding.'**
  String get rTop;

  /// No description provided for @rGreat.
  ///
  /// In en, this message translates to:
  /// **'Sharp round.'**
  String get rGreat;

  /// No description provided for @rGood.
  ///
  /// In en, this message translates to:
  /// **'Solid.'**
  String get rGood;

  /// No description provided for @rOk.
  ///
  /// In en, this message translates to:
  /// **'Warming up.'**
  String get rOk;

  /// No description provided for @rLow.
  ///
  /// In en, this message translates to:
  /// **'Tough one. Go again.'**
  String get rLow;

  /// No description provided for @sSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get sSpeed;

  /// No description provided for @sMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get sMemory;

  /// No description provided for @sFocus.
  ///
  /// In en, this message translates to:
  /// **'Focus'**
  String get sFocus;

  /// No description provided for @sLogic.
  ///
  /// In en, this message translates to:
  /// **'Logic'**
  String get sLogic;

  /// No description provided for @sPrecision.
  ///
  /// In en, this message translates to:
  /// **'Precision'**
  String get sPrecision;

  /// No description provided for @gReaction.
  ///
  /// In en, this message translates to:
  /// **'Snap'**
  String get gReaction;

  /// No description provided for @gVisualMemory.
  ///
  /// In en, this message translates to:
  /// **'Afterglow'**
  String get gVisualMemory;

  /// No description provided for @gNumberMemory.
  ///
  /// In en, this message translates to:
  /// **'Digit Vault'**
  String get gNumberMemory;

  /// No description provided for @gColorConfusion.
  ///
  /// In en, this message translates to:
  /// **'Ring or Core'**
  String get gColorConfusion;

  /// No description provided for @gPattern.
  ///
  /// In en, this message translates to:
  /// **'What Comes Next'**
  String get gPattern;

  /// No description provided for @gFastMath.
  ///
  /// In en, this message translates to:
  /// **'Missing Number'**
  String get gFastMath;

  /// No description provided for @gFindDiff.
  ///
  /// In en, this message translates to:
  /// **'Two Scenes'**
  String get gFindDiff;

  /// No description provided for @gSequence.
  ///
  /// In en, this message translates to:
  /// **'Echo'**
  String get gSequence;

  /// No description provided for @gPeripheral.
  ///
  /// In en, this message translates to:
  /// **'Corner of the Eye'**
  String get gPeripheral;

  /// No description provided for @gTracking.
  ///
  /// In en, this message translates to:
  /// **'Lost in the Crowd'**
  String get gTracking;

  /// No description provided for @gOddOneOut.
  ///
  /// In en, this message translates to:
  /// **'The Odd One'**
  String get gOddOneOut;

  /// No description provided for @gPrecisionTap.
  ///
  /// In en, this message translates to:
  /// **'Dead Center'**
  String get gPrecisionTap;

  /// No description provided for @gReverse.
  ///
  /// In en, this message translates to:
  /// **'Opposite Day'**
  String get gReverse;

  /// No description provided for @gSpatial.
  ///
  /// In en, this message translates to:
  /// **'Blind Walk'**
  String get gSpatial;

  /// No description provided for @gRhythm.
  ///
  /// In en, this message translates to:
  /// **'Keep the Beat'**
  String get gRhythm;

  /// No description provided for @hReaction.
  ///
  /// In en, this message translates to:
  /// **'Tap the moment the halves snap together. Not before.'**
  String get hReaction;

  /// No description provided for @hVisualMemory.
  ///
  /// In en, this message translates to:
  /// **'Remember the lit tiles, then tap them.'**
  String get hVisualMemory;

  /// No description provided for @hNumberMemory.
  ///
  /// In en, this message translates to:
  /// **'Remember the number, then type it.'**
  String get hNumberMemory;

  /// No description provided for @hColorConfusion.
  ///
  /// In en, this message translates to:
  /// **'See where the pin points, then tap that color.'**
  String get hColorConfusion;

  /// No description provided for @hPattern.
  ///
  /// In en, this message translates to:
  /// **'Work out the rule and pick what comes next.'**
  String get hPattern;

  /// No description provided for @hFastMath.
  ///
  /// In en, this message translates to:
  /// **'Tap the number that completes the sum.'**
  String get hFastMath;

  /// No description provided for @hFindDiff.
  ///
  /// In en, this message translates to:
  /// **'One shape has changed. Tap it in either scene.'**
  String get hFindDiff;

  /// No description provided for @hSequence.
  ///
  /// In en, this message translates to:
  /// **'Watch the pads light up, then repeat the order.'**
  String get hSequence;

  /// No description provided for @hPeripheral.
  ///
  /// In en, this message translates to:
  /// **'Keep your eyes on the cross. Tap where the solid dot flashed.'**
  String get hPeripheral;

  /// No description provided for @hTracking.
  ///
  /// In en, this message translates to:
  /// **'Follow the marked dots as they move, then tap them.'**
  String get hTracking;

  /// No description provided for @hOddOneOut.
  ///
  /// In en, this message translates to:
  /// **'One shape is different. Find it.'**
  String get hOddOneOut;

  /// No description provided for @hPrecisionTap.
  ///
  /// In en, this message translates to:
  /// **'Tap when the shrinking ring meets the target.'**
  String get hPrecisionTap;

  /// No description provided for @hReverse.
  ///
  /// In en, this message translates to:
  /// **'Solid arrow: swipe its way. Hollow arrow: swipe the opposite way.'**
  String get hReverse;

  /// No description provided for @hSpatial.
  ///
  /// In en, this message translates to:
  /// **'Follow the arrows in your head from the dot. Tap where you end up.'**
  String get hSpatial;

  /// No description provided for @hRhythm.
  ///
  /// In en, this message translates to:
  /// **'Listen to the beat, then keep it going by tapping.'**
  String get hRhythm;

  /// No description provided for @aFirstGame.
  ///
  /// In en, this message translates to:
  /// **'Finish your first game'**
  String get aFirstGame;

  /// No description provided for @aAllGames.
  ///
  /// In en, this message translates to:
  /// **'Play all 15 games'**
  String get aAllGames;

  /// No description provided for @aScore.
  ///
  /// In en, this message translates to:
  /// **'Score {n} in any game'**
  String aScore(int n);

  /// No description provided for @aStreak.
  ///
  /// In en, this message translates to:
  /// **'Play {n} days in a row'**
  String aStreak(int n);

  /// No description provided for @aGames.
  ///
  /// In en, this message translates to:
  /// **'Finish {n} games'**
  String aGames(int n);

  /// No description provided for @aBrain.
  ///
  /// In en, this message translates to:
  /// **'Reach a Brain Score of {n}'**
  String aBrain(int n);

  /// No description provided for @aImpossible.
  ///
  /// In en, this message translates to:
  /// **'Survive {n} rounds of Impossible'**
  String aImpossible(int n);

  /// No description provided for @aDuel.
  ///
  /// In en, this message translates to:
  /// **'Play a 1 vs 1 match'**
  String get aDuel;

  /// No description provided for @aChallenge.
  ///
  /// In en, this message translates to:
  /// **'Play a friend’s challenge'**
  String get aChallenge;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['de', 'en', 'es', 'fr', 'it', 'pl', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'it':
      return AppLocalizationsIt();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
