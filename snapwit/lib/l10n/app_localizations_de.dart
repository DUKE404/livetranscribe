// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get about => 'Über';

  @override
  String get accentColor => 'Akzentfarbe';

  @override
  String accuracy(int n) {
    return '$n % richtig';
  }

  @override
  String get achievements => 'Erfolge';

  @override
  String get activity => 'Aktivität';

  @override
  String get adChoices => 'Datenschutz bei Werbung';

  @override
  String get adUnavailable => 'Gerade ist keine Werbung verfügbar. Versuche es gleich noch einmal.';

  @override
  String get advancedStats =>
      'Mit Premium siehst du Verlauf, Durchschnitt und Antwortzeiten für jedes Spiel.';

  @override
  String get advertisement => 'Anzeige';

  @override
  String get again => 'Nochmal';

  @override
  String get allGames => 'Alle Spiele';

  @override
  String get analytics => 'Nutzungsstatistik teilen';

  @override
  String get analyticsSub => 'Hilft uns, Abstürze zu beheben und Spiele abzustimmen';

  @override
  String get appearance => 'Darstellung';

  @override
  String attemptsLeft(int n) {
    return 'Freie Versuche heute: $n';
  }

  @override
  String get average => 'Durchschnitt';

  @override
  String avgMs(int n) {
    return 'Ø $n ms';
  }

  @override
  String get badCode =>
      'Dieser Code funktioniert nicht. Prüfe die Zeichen und ob ihr beide die neueste Version habt.';

  @override
  String get best => 'Bestwert';

  @override
  String bestIs(int n) {
    return 'Dein Rekord ist $n.';
  }

  @override
  String get bonusDaily => 'Bonus-Herausforderung';

  @override
  String get bonusReady => 'Drei weitere Spiele für heute';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'Der Schnitt deiner fünf Fähigkeiten aus deinen besten letzten Spielen. Er misst deine Form in Snapwit und sonst nichts.';

  @override
  String get buyCancelled => 'Kauf abgebrochen. Dir wurde nichts berechnet.';

  @override
  String get buyFailed =>
      'Der Kauf hat nicht geklappt. Versuche es erneut oder prüfe die Zahlungsart in Google Play.';

  @override
  String get buyPending => 'Zahlung ausstehend. Freischaltung nach Bestätigung durch Google Play.';

  @override
  String get buyThanks => 'Danke! Dein Kauf ist aktiv.';

  @override
  String get calm => 'Weniger Bewegung';

  @override
  String get calmSub => 'Schaltet dekorative Animationen aus';

  @override
  String get canYouBeatMe => 'Schlägst du mich?';

  @override
  String get cannotOpen => 'Seite konnte nicht geöffnet werden. Prüfe deine Verbindung.';

  @override
  String get challengeFriend => 'Freunde herausfordern';

  @override
  String get challengeHow =>
      'Ihr spielt genau dieselben Runden, jeder auf seinem Handy, wann ihr wollt. Der höhere Wert gewinnt.';

  @override
  String get challengeSub => 'Gleiche Runden, zwei Handys, ein Code';

  @override
  String get close => 'Schließen';

  @override
  String get code => 'Code';

  @override
  String get colorSymbols => 'Symbole auf Farben';

  @override
  String get colorSymbolsSub => 'Spielen, ohne Farben unterscheiden zu müssen';

  @override
  String get copied => 'Code kopiert';

  @override
  String get copyCode => 'Code kopieren';

  @override
  String get customMix => 'Eigener Mix';

  @override
  String get customMixHow => 'Wähle mindestens zwei Spiele oder nimm alle fünfzehn auf einmal.';

  @override
  String get customMixSub => 'Deine eigene Spielauswahl';

  @override
  String get dailyChallenge => 'Tägliche Challenge';

  @override
  String get disclaimer =>
      'Snapwit ist ein Spiel. Die Werte sind kein IQ-Test, keine medizinische Beurteilung und keine Diagnose.';

  @override
  String get draw => 'Genau unentschieden!';

  @override
  String get duelHow =>
      'Legt das Handy zwischen euch. Ihr seht dieselbe Runde; die erste richtige Antwort holt den Punkt. Wer falsch liegt, setzt bis zur nächsten Runde aus.';

  @override
  String get duelLose => 'Knapp vorbei';

  @override
  String duelRule(int n) {
    return 'Wer zuerst $n Punkte hat';
  }

  @override
  String get duelSub => 'Zwei Spieler, ein Handy';

  @override
  String get duelWin => 'Gewonnen!';

  @override
  String get firstResult => 'Erstes Ergebnis: jetzt übertriff es';

  @override
  String get go => 'Los';

  @override
  String get haptics => 'Vibration';

  @override
  String get haveCode => 'Hast du einen Code?';

  @override
  String get history => 'Verlauf';

  @override
  String historyLimit(int n) {
    return 'Letzte $n Tage. Premium zeigt alles.';
  }

  @override
  String get home => 'Start';

  @override
  String get impossibleHow =>
      'Jede Runde ein anderes Spiel, und es wird schnell schwerer. Wie weit kommst du?';

  @override
  String get impossibleSub => 'Ein Fehler und es ist vorbei';

  @override
  String get inARow => 'in Folge';

  @override
  String get language => 'Sprache';

  @override
  String get licenses => 'Open-Source-Lizenzen';

  @override
  String get marathon => 'Alle 15 Spiele';

  @override
  String get modeDuel => '1 gegen 1';

  @override
  String get modeImpossible => 'Unmöglich';

  @override
  String get modeMix => '60-Sekunden-Mix';

  @override
  String get modes => 'Modi';

  @override
  String newBest(int n) {
    return 'Neuer Rekord, $n mehr';
  }

  @override
  String get newChallenge => 'Neue Herausforderung';

  @override
  String get newChallengeHow => 'Spiel zuerst und schicke dann dein Ergebnis mit dem Code.';

  @override
  String get newLabel => 'Neu';

  @override
  String get nextGame => 'Nächstes Spiel';

  @override
  String nextIn(String s) {
    return 'Nächste in $s';
  }

  @override
  String get nothingToRestore => 'Keine Käufe in diesem Google-Konto gefunden.';

  @override
  String get oneMistake => 'Ein Fehler beendet den Lauf';

  @override
  String get oneTime => 'Eine Zahlung. Kein Abo.';

  @override
  String passUntil(String s) {
    return 'Premium ist aktiv bis $s';
  }

  @override
  String get pause => 'Pause';

  @override
  String get paused => 'Pausiert';

  @override
  String get pausedHint => 'Die unterbrochene Runde zählt als Fehler. Danach geht es normal weiter.';

  @override
  String get perkColors => 'Alle Akzentfarben';

  @override
  String get perkHistory => 'Vollständiger Spielverlauf';

  @override
  String get perkModes => 'Unbegrenzt Unmöglich, eigene Mixe und der 15-Spiele-Marathon';

  @override
  String get perkNoAds => 'Keine Werbung';

  @override
  String get perkStats => 'Verlauf, Durchschnitt und Antwortzeiten für jedes Spiel';

  @override
  String get play => 'Spielen';

  @override
  String get playAndSend => 'Spielen und senden';

  @override
  String get playing => 'Spielen';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'Premium gehört dir';

  @override
  String get premiumForever => 'Premium für immer';

  @override
  String get premiumSub => 'Keine Werbung, mehr Modi, mehr Statistik';

  @override
  String get premiumTitle => 'Einmal zahlen, behalten';

  @override
  String get privacy => 'Datenschutz';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get progressTitle => 'Fortschritt';

  @override
  String get quickPlay => 'Schnelles Spiel';

  @override
  String get quit => 'Beenden';

  @override
  String get rematch => 'Revanche';

  @override
  String get removeAds => 'Nur Werbung entfernen';

  @override
  String get restore => 'Käufe wiederherstellen';

  @override
  String get restored => 'Käufe wiederhergestellt';

  @override
  String get resume => 'Weiter';

  @override
  String rounds(int n) {
    return 'Runden: $n';
  }

  @override
  String get score => 'Punkte';

  @override
  String seconds(int n) {
    return '$n Sekunden';
  }

  @override
  String get settings => 'Einstellungen';

  @override
  String get share => 'Teilen';

  @override
  String get shareFailed => 'Teilen hat nicht geklappt. Versuche es noch einmal.';

  @override
  String get shareHint => 'Mit diesem Code spielt dein Freund genau dieselben Runden.';

  @override
  String shareImpossible(int n) {
    return 'Ich habe $n Runden Unmöglich in Snapwit überlebt. Schlägst du mich?';
  }

  @override
  String shareText(int n, String s) {
    return 'Ich habe $n/1000 in $s. Schlägst du mich?';
  }

  @override
  String get sound => 'Ton';

  @override
  String get start => 'Start';

  @override
  String get stats => 'Statistik';

  @override
  String get statsEmpty => 'Noch nichts hier. Spiel eine Runde und es erscheint.';

  @override
  String get storeOffline => 'Google Play ist gerade nicht erreichbar. Alles andere funktioniert offline.';

  @override
  String streakDays(int n) {
    return 'Tage in Folge: $n';
  }

  @override
  String get support => 'Hilfe und Kontakt';

  @override
  String get terms => 'Nutzungsbedingungen';

  @override
  String get themeDark => 'Dunkel';

  @override
  String get themeLight => 'Hell';

  @override
  String get themeSystem => 'System';

  @override
  String get time => 'Antwortzeit';

  @override
  String toBeat(int n) {
    return 'Zu schlagen: $n';
  }

  @override
  String get training => 'Training';

  @override
  String get trainingSub => 'Wähle eine Fähigkeit. Die Schwierigkeit passt sich dir an.';

  @override
  String tryPremium(int n) {
    return 'Premium $n Min. testen';
  }

  @override
  String get unlockColor => 'Farbe freischalten';

  @override
  String get unlockColorBody =>
      'Sieh dir eine Werbung an, um diese Farbe zu behalten, oder hol dir alle mit Premium.';

  @override
  String get unlocked => 'Erfolg freigeschaltet';

  @override
  String get watchAd => 'Werbung ansehen';

  @override
  String get watchAdToPlay => 'Werbung ansehen für einen weiteren Versuch';

  @override
  String get watchAdToUnlock => 'Werbung ansehen zum Freischalten';

  @override
  String get welcomeTitle => 'Wie schnell bist du?';

  @override
  String youLost(int n) {
    return '$n bleibt ungeschlagen';
  }

  @override
  String youWon(int n) {
    return '$n geschlagen!';
  }

  @override
  String get rTop => 'Überragend.';

  @override
  String get rGreat => 'Starke Runde.';

  @override
  String get rGood => 'Solide.';

  @override
  String get rOk => 'Du wirst warm.';

  @override
  String get rLow => 'Schwierig. Gleich nochmal.';

  @override
  String get sSpeed => 'Tempo';

  @override
  String get sMemory => 'Gedächtnis';

  @override
  String get sFocus => 'Fokus';

  @override
  String get sLogic => 'Logik';

  @override
  String get sPrecision => 'Präzision';

  @override
  String get gReaction => 'Reflex';

  @override
  String get gVisualMemory => 'Nachbild';

  @override
  String get gNumberMemory => 'Zahlentresor';

  @override
  String get gColorConfusion => 'Ring oder Kern';

  @override
  String get gPattern => 'Was kommt jetzt';

  @override
  String get gFastMath => 'Fehlende Zahl';

  @override
  String get gFindDiff => 'Zwei Bilder';

  @override
  String get gSequence => 'Echo';

  @override
  String get gPeripheral => 'Augenwinkel';

  @override
  String get gTracking => 'In der Menge';

  @override
  String get gOddOneOut => 'Der Abweichler';

  @override
  String get gPrecisionTap => 'Volltreffer';

  @override
  String get gReverse => 'Verkehrte Welt';

  @override
  String get gSpatial => 'Blindflug';

  @override
  String get gRhythm => 'Im Takt';

  @override
  String get hReaction => 'Tippe, sobald die Hälften zusammenschnappen. Nicht vorher.';

  @override
  String get hVisualMemory => 'Merke dir die leuchtenden Felder und tippe sie an.';

  @override
  String get hNumberMemory => 'Merke dir die Zahl und tippe sie ein.';

  @override
  String get hColorConfusion => 'Schau, wohin die Nadel zeigt, und tippe die Farbe.';

  @override
  String get hPattern => 'Finde die Regel und wähle, was folgt.';

  @override
  String get hFastMath => 'Tippe die Zahl, die die Rechnung löst.';

  @override
  String get hFindDiff => 'Eine Form hat sich geändert. Tippe sie in einem der Bilder an.';

  @override
  String get hSequence => 'Merke dir die Reihenfolge und wiederhole sie.';

  @override
  String get hPeripheral => 'Schau auf das Kreuz. Tippe, wo der volle Punkt aufblitzte.';

  @override
  String get hTracking => 'Verfolge die markierten Punkte und tippe sie an.';

  @override
  String get hOddOneOut => 'Eine Form ist anders. Finde sie.';

  @override
  String get hPrecisionTap => 'Tippe, wenn der Ring das Ziel trifft.';

  @override
  String get hReverse => 'Voller Pfeil: in Pfeilrichtung wischen. Hohler Pfeil: entgegengesetzt.';

  @override
  String get hSpatial => 'Folge den Pfeilen im Kopf ab dem Punkt. Tippe auf das Ziel.';

  @override
  String get hRhythm => 'Hör den Takt und tippe ihn weiter.';

  @override
  String get aFirstGame => 'Beende dein erstes Spiel';

  @override
  String get aAllGames => 'Spiele alle 15 Spiele';

  @override
  String aScore(int n) {
    return 'Erreiche $n in einem Spiel';
  }

  @override
  String aStreak(int n) {
    return 'Spiele $n Tage in Folge';
  }

  @override
  String aGames(int n) {
    return 'Beende $n Spiele';
  }

  @override
  String aBrain(int n) {
    return 'Erreiche einen Brain Score von $n';
  }

  @override
  String aImpossible(int n) {
    return 'Überlebe $n Runden Unmöglich';
  }

  @override
  String get aDuel => 'Spiele ein 1-gegen-1-Match';

  @override
  String get aChallenge => 'Spiele eine Challenge mit Code';
}
