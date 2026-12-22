// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Polish (`pl`).
class AppLocalizationsPl extends AppLocalizations {
  AppLocalizationsPl([String locale = 'pl']) : super(locale);

  @override
  String get about => 'O aplikacji';

  @override
  String get accentColor => 'Kolor przewodni';

  @override
  String accuracy(int n) {
    return '$n% trafnych';
  }

  @override
  String get achievements => 'Osiągnięcia';

  @override
  String get activity => 'Aktywność';

  @override
  String get adChoices => 'Prywatność reklam';

  @override
  String get adUnavailable => 'Teraz nie ma dostępnej reklamy. Spróbuj za chwilę.';

  @override
  String get advancedStats => 'Z Premium zobaczysz trendy, średnie i czasy odpowiedzi w każdej grze.';

  @override
  String get advertisement => 'Reklama';

  @override
  String get again => 'Jeszcze raz';

  @override
  String get allGames => 'Wszystkie gry';

  @override
  String get analytics => 'Udostępniaj statystyki użycia';

  @override
  String get analyticsSub => 'Pomaga nam naprawiać błędy i dopracowywać gry';

  @override
  String get appearance => 'Wygląd';

  @override
  String attemptsLeft(int n) {
    return 'Darmowe próby na dziś: $n';
  }

  @override
  String get average => 'Średnia';

  @override
  String avgMs(int n) {
    return 'średnio $n ms';
  }

  @override
  String get badCode => 'Ten kod nie działa. Sprawdź znaki i czy oboje macie najnowszą wersję.';

  @override
  String get best => 'Rekord';

  @override
  String bestIs(int n) {
    return 'Twój rekord to $n.';
  }

  @override
  String get bonusDaily => 'Wyzwanie dodatkowe';

  @override
  String get bonusReady => 'Jeszcze trzy gry na dziś';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'Średnia z pięciu umiejętności, liczona z najlepszych ostatnich gier. Mierzy Twoją formę w Snapwit i nic więcej.';

  @override
  String get buyCancelled => 'Zakup anulowany. Nic nie pobraliśmy.';

  @override
  String get buyFailed =>
      'Zakup się nie powiódł. Spróbuj ponownie albo sprawdź metodę płatności w Google Play.';

  @override
  String get buyPending => 'Płatność w toku. Odblokujemy po potwierdzeniu przez Google Play.';

  @override
  String get buyThanks => 'Dziękujemy! Zakup jest aktywny.';

  @override
  String get calm => 'Mniej animacji';

  @override
  String get calmSub => 'Wyłącza ozdobne animacje';

  @override
  String get canYouBeatMe => 'Pobijesz mnie?';

  @override
  String get cannotOpen => 'Nie udało się otworzyć strony. Sprawdź połączenie.';

  @override
  String get challengeFriend => 'Rzuć wyzwanie';

  @override
  String get challengeHow =>
      'Gracie dokładnie te same rundy, każde na swoim telefonie i kiedy chce. Wygrywa wyższy wynik.';

  @override
  String get challengeSub => 'Te same rundy, dwa telefony, jeden kod';

  @override
  String get close => 'Zamknij';

  @override
  String get code => 'Kod';

  @override
  String get colorSymbols => 'Symbole na kolorach';

  @override
  String get colorSymbolsSub => 'Graj bez rozróżniania kolorów';

  @override
  String get copied => 'Kod skopiowany';

  @override
  String get copyCode => 'Kopiuj kod';

  @override
  String get customMix => 'Własny zestaw';

  @override
  String get customMixHow => 'Wybierz co najmniej dwie gry albo zmierz się ze wszystkimi piętnastoma.';

  @override
  String get customMixSub => 'Twój własny wybór gier';

  @override
  String get dailyChallenge => 'Wyzwanie dnia';

  @override
  String get disclaimer => 'Snapwit to gra. Wyniki nie są testem IQ, oceną medyczną ani diagnozą.';

  @override
  String get draw => 'Dokładny remis!';

  @override
  String get duelHow =>
      'Połóżcie telefon między sobą. Widzicie tę samą rundę, a punkt zdobywa pierwsza dobra odpowiedź. Błąd blokuje do następnej rundy.';

  @override
  String get duelLose => 'Było blisko';

  @override
  String duelRule(int n) {
    return 'Kto pierwszy zdobędzie $n pkt';
  }

  @override
  String get duelSub => 'Dwie osoby, jeden telefon';

  @override
  String get duelWin => 'Wygrana!';

  @override
  String get firstResult => 'Pierwszy wynik: teraz go pobij';

  @override
  String get go => 'Dalej';

  @override
  String get haptics => 'Wibracje';

  @override
  String get haveCode => 'Masz kod?';

  @override
  String get history => 'Historia';

  @override
  String historyLimit(int n) {
    return 'Ostatnie $n dni. Premium pokazuje całość.';
  }

  @override
  String get home => 'Ekran główny';

  @override
  String get impossibleHow => 'Co rundę inna gra i coraz trudniej. Jak daleko zajdziesz?';

  @override
  String get impossibleSub => 'Jeden błąd i koniec';

  @override
  String get inARow => 'z rzędu';

  @override
  String get language => 'Język';

  @override
  String get licenses => 'Licencje open source';

  @override
  String get marathon => 'Wszystkie 15 gier';

  @override
  String get modeDuel => '1 na 1';

  @override
  String get modeImpossible => 'Niemożliwe';

  @override
  String get modeMix => 'Zestaw na 60 sekund';

  @override
  String get modes => 'Tryby';

  @override
  String newBest(int n) {
    return 'Nowy rekord, o $n więcej';
  }

  @override
  String get newChallenge => 'Stwórz nowe';

  @override
  String get newChallengeHow => 'Najpierw zagraj, potem wyślij wynik z kodem.';

  @override
  String get newLabel => 'Nowa';

  @override
  String get nextGame => 'Następna gra';

  @override
  String nextIn(String s) {
    return 'Następne za $s';
  }

  @override
  String get nothingToRestore => 'Na tym koncie Google nie ma zakupów.';

  @override
  String get oneMistake => 'Jeden błąd kończy grę';

  @override
  String get oneTime => 'Jedna płatność. Bez subskrypcji.';

  @override
  String passUntil(String s) {
    return 'Premium działa do $s';
  }

  @override
  String get pause => 'Pauza';

  @override
  String get paused => 'Pauza';

  @override
  String get pausedHint => 'Przerwana runda liczy się jako błąd. Następna zacznie się od nowa.';

  @override
  String get perkColors => 'Wszystkie kolory przewodnie';

  @override
  String get perkHistory => 'Pełna historia gier';

  @override
  String get perkModes => 'Niemożliwe bez limitu, własne zestawy i maraton 15 gier';

  @override
  String get perkNoAds => 'Bez reklam';

  @override
  String get perkStats => 'Trendy, średnie i czasy odpowiedzi w każdej grze';

  @override
  String get play => 'Graj';

  @override
  String get playAndSend => 'Zagraj i wyślij';

  @override
  String get playing => 'Rozgrywka';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'Masz Premium';

  @override
  String get premiumForever => 'Premium na zawsze';

  @override
  String get premiumSub => 'Bez reklam, więcej trybów i statystyk';

  @override
  String get premiumTitle => 'Płacisz raz, masz na stałe';

  @override
  String get privacy => 'Prywatność';

  @override
  String get privacyPolicy => 'Polityka prywatności';

  @override
  String get progressTitle => 'Postępy';

  @override
  String get quickPlay => 'Szybka gra';

  @override
  String get quit => 'Zakończ';

  @override
  String get rematch => 'Rewanż';

  @override
  String get removeAds => 'Tylko usuń reklamy';

  @override
  String get restore => 'Przywróć zakupy';

  @override
  String get restored => 'Zakupy przywrócone';

  @override
  String get resume => 'Kontynuuj';

  @override
  String rounds(int n) {
    return 'Rundy: $n';
  }

  @override
  String get score => 'Wynik';

  @override
  String seconds(int n) {
    return '$n sekund';
  }

  @override
  String get settings => 'Ustawienia';

  @override
  String get share => 'Udostępnij';

  @override
  String get shareFailed => 'Nie udało się udostępnić. Spróbuj ponownie.';

  @override
  String get shareHint => 'Z tym kodem znajomy zagra dokładnie te same rundy.';

  @override
  String shareImpossible(int n) {
    return 'Mój wynik w trybie Niemożliwe w Snapwit: $n z rzędu. Pobijesz mnie?';
  }

  @override
  String shareText(int n, String s) {
    return 'Mój wynik: $n/1000, $s. Pobijesz mnie?';
  }

  @override
  String get sound => 'Dźwięk';

  @override
  String get start => 'Start';

  @override
  String get stats => 'Statystyki';

  @override
  String get statsEmpty => 'Jeszcze nic tu nie ma. Zagraj, a się pojawi.';

  @override
  String get storeOffline => 'Google Play jest teraz niedostępne. Reszta działa offline.';

  @override
  String streakDays(int n) {
    return 'Dni z rzędu: $n';
  }

  @override
  String get support => 'Pomoc i kontakt';

  @override
  String get terms => 'Warunki korzystania';

  @override
  String get themeDark => 'Ciemny';

  @override
  String get themeLight => 'Jasny';

  @override
  String get themeSystem => 'Systemowy';

  @override
  String get time => 'Czas odpowiedzi';

  @override
  String toBeat(int n) {
    return 'Do pobicia: $n';
  }

  @override
  String get training => 'Trening';

  @override
  String get trainingSub => 'Wybierz umiejętność. Trudność dopasuje się do Ciebie.';

  @override
  String tryPremium(int n) {
    return 'Wypróbuj Premium przez $n min';
  }

  @override
  String get unlockColor => 'Odblokuj ten kolor';

  @override
  String get unlockColorBody =>
      'Obejrzyj jedną reklamę, by zachować ten kolor, albo zdobądź wszystkie z Premium.';

  @override
  String get unlocked => 'Osiągnięcie odblokowane';

  @override
  String get watchAd => 'Obejrzyj reklamę';

  @override
  String get watchAdToPlay => 'Obejrzyj reklamę, by zagrać jeszcze raz';

  @override
  String get watchAdToUnlock => 'Obejrzyj reklamę, by odblokować';

  @override
  String get welcomeTitle => 'Jaki masz refleks?';

  @override
  String youLost(int n) {
    return '$n wciąż niepobite';
  }

  @override
  String youWon(int n) {
    return 'Pobity wynik $n!';
  }

  @override
  String get rTop => 'Znakomicie.';

  @override
  String get rGreat => 'Świetna runda.';

  @override
  String get rGood => 'Solidnie.';

  @override
  String get rOk => 'Rozkręcasz się.';

  @override
  String get rLow => 'Trudne. Jeszcze raz.';

  @override
  String get sSpeed => 'Szybkość';

  @override
  String get sMemory => 'Pamięć';

  @override
  String get sFocus => 'Skupienie';

  @override
  String get sLogic => 'Logika';

  @override
  String get sPrecision => 'Precyzja';

  @override
  String get gReaction => 'Refleks';

  @override
  String get gVisualMemory => 'Powidok';

  @override
  String get gNumberMemory => 'Sejf cyfr';

  @override
  String get gColorConfusion => 'Pierścień czy rdzeń';

  @override
  String get gPattern => 'Co dalej';

  @override
  String get gFastMath => 'Brakująca liczba';

  @override
  String get gFindDiff => 'Dwa obrazki';

  @override
  String get gSequence => 'Echo';

  @override
  String get gPeripheral => 'Kątem oka';

  @override
  String get gTracking => 'W tłumie';

  @override
  String get gOddOneOut => 'Odmieniec';

  @override
  String get gPrecisionTap => 'W punkt';

  @override
  String get gReverse => 'Na opak';

  @override
  String get gSpatial => 'Po omacku';

  @override
  String get gRhythm => 'Trzymaj rytm';

  @override
  String get hReaction => 'Dotknij, gdy połówki się złączą. Nie wcześniej.';

  @override
  String get hVisualMemory => 'Zapamiętaj podświetlone pola i dotknij ich.';

  @override
  String get hNumberMemory => 'Zapamiętaj liczbę i wpisz ją.';

  @override
  String get hColorConfusion => 'Zobacz, co wskazuje szpilka, i dotknij tego koloru.';

  @override
  String get hPattern => 'Odkryj regułę i wybierz, co będzie dalej.';

  @override
  String get hFastMath => 'Dotknij liczby, która uzupełnia działanie.';

  @override
  String get hFindDiff => 'Jeden kształt się zmienił. Dotknij go na dowolnym obrazku.';

  @override
  String get hSequence => 'Zapamiętaj kolejność i ją powtórz.';

  @override
  String get hPeripheral => 'Patrz na krzyżyk. Dotknij miejsca, gdzie błysnęła pełna kropka.';

  @override
  String get hTracking => 'Śledź oznaczone kropki, a potem ich dotknij.';

  @override
  String get hOddOneOut => 'Jeden kształt jest inny. Znajdź go.';

  @override
  String get hPrecisionTap => 'Dotknij, gdy kurczący się pierścień trafi w cel.';

  @override
  String get hReverse => 'Pełna strzałka: przesuń w jej stronę. Pusta: w przeciwną.';

  @override
  String get hSpatial => 'Idź w myślach za strzałkami od kropki. Dotknij miejsca, gdzie skończysz.';

  @override
  String get hRhythm => 'Posłuchaj rytmu i wystukuj go dalej.';

  @override
  String get aFirstGame => 'Ukończ pierwszą grę';

  @override
  String get aAllGames => 'Zagraj we wszystkie 15 gier';

  @override
  String aScore(int n) {
    return 'Zdobądź $n w dowolnej grze';
  }

  @override
  String aStreak(int n) {
    return 'Graj $n dni z rzędu';
  }

  @override
  String aGames(int n) {
    return 'Ukończ $n gier';
  }

  @override
  String aBrain(int n) {
    return 'Osiągnij Brain Score $n';
  }

  @override
  String aImpossible(int n) {
    return 'Przetrwaj $n rund w trybie Niemożliwe';
  }

  @override
  String get aDuel => 'Rozegraj pojedynek 1 na 1';

  @override
  String get aChallenge => 'Zagraj w wyzwanie z kodem';
}
