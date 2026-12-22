// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get about => 'About';

  @override
  String get accentColor => 'Accent color';

  @override
  String accuracy(int n) {
    return '$n% correct';
  }

  @override
  String get achievements => 'Achievements';

  @override
  String get activity => 'Activity';

  @override
  String get adChoices => 'Ad privacy choices';

  @override
  String get adUnavailable => 'No ad is available right now. Try again in a moment.';

  @override
  String get advancedStats => 'See score trends, averages and answer times for every game with Premium.';

  @override
  String get advertisement => 'Advertisement';

  @override
  String get again => 'Again';

  @override
  String get allGames => 'All games';

  @override
  String get analytics => 'Share usage statistics';

  @override
  String get analyticsSub => 'Helps us fix crashes and balance the games';

  @override
  String get appearance => 'Appearance';

  @override
  String attemptsLeft(int n) {
    return 'Free attempts today: $n';
  }

  @override
  String get average => 'Average';

  @override
  String avgMs(int n) {
    return '$n ms average';
  }

  @override
  String get badCode =>
      'This code does not work. Check the letters, and make sure both of you have the latest version.';

  @override
  String get best => 'Best';

  @override
  String bestIs(int n) {
    return 'Your best is $n.';
  }

  @override
  String get bonusDaily => 'Bonus challenge';

  @override
  String get bonusReady => 'Three more games for today';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'The average of your five skills, based on your best recent games. It measures your form in Snapwit and nothing else.';

  @override
  String get buyCancelled => 'Purchase cancelled. You were not charged.';

  @override
  String get buyFailed =>
      'The purchase did not go through. Try again, or check your payment method in Google Play.';

  @override
  String get buyPending => 'Payment is pending. It unlocks once Google Play confirms it.';

  @override
  String get buyThanks => 'Thank you! Your purchase is active.';

  @override
  String get calm => 'Less motion';

  @override
  String get calmSub => 'Turns off decorative animations';

  @override
  String get canYouBeatMe => 'Can you beat me?';

  @override
  String get cannotOpen => 'Could not open the page. Check your connection.';

  @override
  String get challengeFriend => 'Challenge a friend';

  @override
  String get challengeHow =>
      'You both play exactly the same rounds, on your own phones, whenever you like. The higher score wins.';

  @override
  String get challengeSub => 'Same rounds, two phones, one code';

  @override
  String get close => 'Close';

  @override
  String get code => 'Code';

  @override
  String get colorSymbols => 'Symbols on colors';

  @override
  String get colorSymbolsSub => 'Play without relying on color vision';

  @override
  String get copied => 'Code copied';

  @override
  String get copyCode => 'Copy code';

  @override
  String get customMix => 'Custom mix';

  @override
  String get customMixHow => 'Pick at least two games, or take on all fifteen in one go.';

  @override
  String get customMixSub => 'Your own set of games';

  @override
  String get dailyChallenge => 'Daily Challenge';

  @override
  String get disclaimer =>
      'Snapwit is a game. Scores are not an IQ test, a medical assessment or a diagnosis.';

  @override
  String get draw => 'A perfect tie!';

  @override
  String get duelHow =>
      'Put the phone between you. You both see the same round; the first correct answer takes the point. A wrong answer locks you out until the next round.';

  @override
  String get duelLose => 'So close';

  @override
  String duelRule(int n) {
    return 'First to $n points';
  }

  @override
  String get duelSub => 'Two players, one phone';

  @override
  String get duelWin => 'You win!';

  @override
  String get firstResult => 'First result: now beat it';

  @override
  String get go => 'Go';

  @override
  String get haptics => 'Vibration';

  @override
  String get haveCode => 'Got a code?';

  @override
  String get history => 'History';

  @override
  String historyLimit(int n) {
    return 'Showing the last $n days. Premium keeps everything.';
  }

  @override
  String get home => 'Home';

  @override
  String get impossibleHow => 'A new game every round, and it gets harder fast. How far can you go?';

  @override
  String get impossibleSub => 'One mistake and it is over';

  @override
  String get inARow => 'in a row';

  @override
  String get language => 'Language';

  @override
  String get licenses => 'Open-source licenses';

  @override
  String get marathon => 'All 15 games';

  @override
  String get modeDuel => '1 vs 1';

  @override
  String get modeImpossible => 'Impossible';

  @override
  String get modeMix => '60-second mix';

  @override
  String get modes => 'Modes';

  @override
  String newBest(int n) {
    return 'New best, up by $n';
  }

  @override
  String get newChallenge => 'Start a new one';

  @override
  String get newChallengeHow => 'Play first, then send your score with the code.';

  @override
  String get newLabel => 'New';

  @override
  String get nextGame => 'Next game';

  @override
  String nextIn(String s) {
    return 'Next one in $s';
  }

  @override
  String get nothingToRestore => 'No purchases found on this Google account.';

  @override
  String get oneMistake => 'One mistake ends the run';

  @override
  String get oneTime => 'One payment. No subscription.';

  @override
  String passUntil(String s) {
    return 'Premium is active until $s';
  }

  @override
  String get pause => 'Pause';

  @override
  String get paused => 'Paused';

  @override
  String get pausedHint => 'The round you left counts as a miss. The next one starts fresh.';

  @override
  String get perkColors => 'Every accent color';

  @override
  String get perkHistory => 'Full history of every game';

  @override
  String get perkModes => 'Unlimited Impossible, custom mixes and the 15-game marathon';

  @override
  String get perkNoAds => 'No ads';

  @override
  String get perkStats => 'Trends, averages and answer times for every game';

  @override
  String get play => 'Play';

  @override
  String get playAndSend => 'Play and send';

  @override
  String get playing => 'Playing';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'Premium is yours';

  @override
  String get premiumForever => 'Premium forever';

  @override
  String get premiumSub => 'No ads, more modes, deeper stats';

  @override
  String get premiumTitle => 'Pay once, keep it';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get progressTitle => 'Progress';

  @override
  String get quickPlay => 'Quick play';

  @override
  String get quit => 'Quit';

  @override
  String get rematch => 'Rematch';

  @override
  String get removeAds => 'Just remove ads';

  @override
  String get restore => 'Restore purchases';

  @override
  String get restored => 'Purchases restored';

  @override
  String get resume => 'Continue';

  @override
  String rounds(int n) {
    return 'Rounds: $n';
  }

  @override
  String get score => 'Score';

  @override
  String seconds(int n) {
    return '$n seconds';
  }

  @override
  String get settings => 'Settings';

  @override
  String get share => 'Share';

  @override
  String get shareFailed => 'Sharing did not work. Try again.';

  @override
  String get shareHint => 'Your friend gets exactly the same rounds with this code.';

  @override
  String shareImpossible(int n) {
    return 'I survived $n rounds of Impossible in Snapwit. Can you beat me?';
  }

  @override
  String shareText(int n, String s) {
    return 'I scored $n/1000 in $s. Can you beat me?';
  }

  @override
  String get sound => 'Sound';

  @override
  String get start => 'Start';

  @override
  String get stats => 'Stats';

  @override
  String get statsEmpty => 'Nothing here yet. Play a game and it shows up.';

  @override
  String get storeOffline => 'Google Play is not reachable right now. Everything else works offline.';

  @override
  String streakDays(int n) {
    return 'Day streak: $n';
  }

  @override
  String get support => 'Help and contact';

  @override
  String get terms => 'Terms of use';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'System';

  @override
  String get time => 'Answer time';

  @override
  String toBeat(int n) {
    return 'To beat: $n';
  }

  @override
  String get training => 'Training';

  @override
  String get trainingSub => 'Pick a skill. The difficulty follows how well you play.';

  @override
  String tryPremium(int n) {
    return 'Try Premium for $n min';
  }

  @override
  String get unlockColor => 'Unlock this color';

  @override
  String get unlockColorBody => 'Watch one ad to keep this color, or get all of them with Premium.';

  @override
  String get unlocked => 'Achievement unlocked';

  @override
  String get watchAd => 'Watch ad';

  @override
  String get watchAdToPlay => 'Watch an ad for one more attempt';

  @override
  String get watchAdToUnlock => 'Watch an ad to unlock';

  @override
  String get welcomeTitle => 'How fast are you?';

  @override
  String youLost(int n) {
    return '$n still stands';
  }

  @override
  String youWon(int n) {
    return 'You beat $n!';
  }

  @override
  String get rTop => 'Outstanding.';

  @override
  String get rGreat => 'Sharp round.';

  @override
  String get rGood => 'Solid.';

  @override
  String get rOk => 'Warming up.';

  @override
  String get rLow => 'Tough one. Go again.';

  @override
  String get sSpeed => 'Speed';

  @override
  String get sMemory => 'Memory';

  @override
  String get sFocus => 'Focus';

  @override
  String get sLogic => 'Logic';

  @override
  String get sPrecision => 'Precision';

  @override
  String get gReaction => 'Snap';

  @override
  String get gVisualMemory => 'Afterglow';

  @override
  String get gNumberMemory => 'Digit Vault';

  @override
  String get gColorConfusion => 'Ring or Core';

  @override
  String get gPattern => 'What Comes Next';

  @override
  String get gFastMath => 'Missing Number';

  @override
  String get gFindDiff => 'Two Scenes';

  @override
  String get gSequence => 'Echo';

  @override
  String get gPeripheral => 'Corner of the Eye';

  @override
  String get gTracking => 'Lost in the Crowd';

  @override
  String get gOddOneOut => 'The Odd One';

  @override
  String get gPrecisionTap => 'Dead Center';

  @override
  String get gReverse => 'Opposite Day';

  @override
  String get gSpatial => 'Blind Walk';

  @override
  String get gRhythm => 'Keep the Beat';

  @override
  String get hReaction => 'Tap the moment the halves snap together. Not before.';

  @override
  String get hVisualMemory => 'Remember the lit tiles, then tap them.';

  @override
  String get hNumberMemory => 'Remember the number, then type it.';

  @override
  String get hColorConfusion => 'See where the pin points, then tap that color.';

  @override
  String get hPattern => 'Work out the rule and pick what comes next.';

  @override
  String get hFastMath => 'Tap the number that completes the sum.';

  @override
  String get hFindDiff => 'One shape has changed. Tap it in either scene.';

  @override
  String get hSequence => 'Watch the pads light up, then repeat the order.';

  @override
  String get hPeripheral => 'Keep your eyes on the cross. Tap where the solid dot flashed.';

  @override
  String get hTracking => 'Follow the marked dots as they move, then tap them.';

  @override
  String get hOddOneOut => 'One shape is different. Find it.';

  @override
  String get hPrecisionTap => 'Tap when the shrinking ring meets the target.';

  @override
  String get hReverse => 'Solid arrow: swipe its way. Hollow arrow: swipe the opposite way.';

  @override
  String get hSpatial => 'Follow the arrows in your head from the dot. Tap where you end up.';

  @override
  String get hRhythm => 'Listen to the beat, then keep it going by tapping.';

  @override
  String get aFirstGame => 'Finish your first game';

  @override
  String get aAllGames => 'Play all 15 games';

  @override
  String aScore(int n) {
    return 'Score $n in any game';
  }

  @override
  String aStreak(int n) {
    return 'Play $n days in a row';
  }

  @override
  String aGames(int n) {
    return 'Finish $n games';
  }

  @override
  String aBrain(int n) {
    return 'Reach a Brain Score of $n';
  }

  @override
  String aImpossible(int n) {
    return 'Survive $n rounds of Impossible';
  }

  @override
  String get aDuel => 'Play a 1 vs 1 match';

  @override
  String get aChallenge => 'Play a friend’s challenge';
}
