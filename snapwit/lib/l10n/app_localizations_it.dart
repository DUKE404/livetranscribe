// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get about => 'Informazioni';

  @override
  String get accentColor => 'Colore principale';

  @override
  String accuracy(int n) {
    return '$n% corrette';
  }

  @override
  String get achievements => 'Obiettivi';

  @override
  String get activity => 'Attività';

  @override
  String get adChoices => 'Privacy degli annunci';

  @override
  String get adUnavailable => 'Nessun annuncio disponibile al momento. Riprova tra poco.';

  @override
  String get advancedStats => 'Con Premium vedi andamento, media e tempi di ogni gioco.';

  @override
  String get advertisement => 'Pubblicità';

  @override
  String get again => 'Ancora';

  @override
  String get allGames => 'Tutti i giochi';

  @override
  String get analytics => 'Condividi statistiche di utilizzo';

  @override
  String get analyticsSub => 'Ci aiuta a correggere i crash e bilanciare i giochi';

  @override
  String get appearance => 'Aspetto';

  @override
  String attemptsLeft(int n) {
    return 'Tentativi gratis oggi: $n';
  }

  @override
  String get average => 'Media';

  @override
  String avgMs(int n) {
    return '$n ms in media';
  }

  @override
  String get badCode =>
      'Questo codice non funziona. Controlla le lettere e che abbiate entrambi l’ultima versione.';

  @override
  String get best => 'Record';

  @override
  String bestIs(int n) {
    return 'Il tuo record è $n.';
  }

  @override
  String get bonusDaily => 'Sfida bonus';

  @override
  String get bonusReady => 'Altri tre giochi per oggi';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'La media delle tue cinque abilità nelle migliori partite recenti. Misura la tua forma in Snapwit e nient’altro.';

  @override
  String get buyCancelled => 'Acquisto annullato. Non ti è stato addebitato nulla.';

  @override
  String get buyFailed =>
      'L’acquisto non è riuscito. Riprova o controlla il metodo di pagamento in Google Play.';

  @override
  String get buyPending => 'Pagamento in attesa. Si sblocca alla conferma di Google Play.';

  @override
  String get buyThanks => 'Grazie! Il tuo acquisto è attivo.';

  @override
  String get calm => 'Meno movimento';

  @override
  String get calmSub => 'Disattiva le animazioni decorative';

  @override
  String get canYouBeatMe => 'Riesci a battermi?';

  @override
  String get cannotOpen => 'Impossibile aprire la pagina. Controlla la connessione.';

  @override
  String get challengeFriend => 'Sfida un amico';

  @override
  String get challengeHow =>
      'Giocate esattamente gli stessi round, ognuno sul suo telefono, quando volete. Vince il punteggio più alto.';

  @override
  String get challengeSub => 'Stessi round, due telefoni, un codice';

  @override
  String get close => 'Chiudi';

  @override
  String get code => 'Codice';

  @override
  String get colorSymbols => 'Simboli sui colori';

  @override
  String get colorSymbolsSub => 'Gioca senza distinguere i colori';

  @override
  String get copied => 'Codice copiato';

  @override
  String get copyCode => 'Copia codice';

  @override
  String get customMix => 'Mix personale';

  @override
  String get customMixHow => 'Scegli almeno due giochi, oppure affrontali tutti e quindici.';

  @override
  String get customMixSub => 'La tua selezione di giochi';

  @override
  String get dailyChallenge => 'Sfida del giorno';

  @override
  String get disclaimer =>
      'Snapwit è un gioco. I punteggi non sono un test del QI, una valutazione medica o una diagnosi.';

  @override
  String get draw => 'Parità perfetta!';

  @override
  String get duelHow =>
      'Mettete il telefono tra voi. Vedete lo stesso round; la prima risposta giusta fa punto. Chi sbaglia aspetta il round dopo.';

  @override
  String get duelLose => 'Per un soffio';

  @override
  String duelRule(int n) {
    return 'Vince chi arriva a $n punti';
  }

  @override
  String get duelSub => 'Due giocatori, un telefono';

  @override
  String get duelWin => 'Hai vinto!';

  @override
  String get firstResult => 'Primo risultato: ora battilo';

  @override
  String get go => 'Vai';

  @override
  String get haptics => 'Vibrazione';

  @override
  String get haveCode => 'Hai un codice?';

  @override
  String get history => 'Cronologia';

  @override
  String historyLimit(int n) {
    return 'Ultimi $n giorni. Premium mostra tutto.';
  }

  @override
  String get home => 'Home';

  @override
  String get impossibleHow => 'Un gioco diverso a ogni round, sempre più difficile. Fin dove arrivi?';

  @override
  String get impossibleSub => 'Un errore ed è finita';

  @override
  String get inARow => 'di fila';

  @override
  String get language => 'Lingua';

  @override
  String get licenses => 'Licenze open source';

  @override
  String get marathon => 'Tutti i 15 giochi';

  @override
  String get modeDuel => '1 contro 1';

  @override
  String get modeImpossible => 'Impossibile';

  @override
  String get modeMix => 'Mix da 60 secondi';

  @override
  String get modes => 'Modalità';

  @override
  String newBest(int n) {
    return 'Nuovo record, $n in più';
  }

  @override
  String get newChallenge => 'Creane una nuova';

  @override
  String get newChallengeHow => 'Gioca prima tu, poi invia il punteggio con il codice.';

  @override
  String get newLabel => 'Nuovo';

  @override
  String get nextGame => 'Prossimo';

  @override
  String nextIn(String s) {
    return 'La prossima tra $s';
  }

  @override
  String get nothingToRestore => 'Nessun acquisto trovato su questo account Google.';

  @override
  String get oneMistake => 'Un errore chiude la partita';

  @override
  String get oneTime => 'Un solo pagamento. Nessun abbonamento.';

  @override
  String passUntil(String s) {
    return 'Premium attivo fino alle $s';
  }

  @override
  String get pause => 'Pausa';

  @override
  String get paused => 'In pausa';

  @override
  String get pausedHint => 'Il round interrotto vale come errore. Il prossimo riparte da zero.';

  @override
  String get perkColors => 'Tutti i colori principali';

  @override
  String get perkHistory => 'Cronologia completa delle partite';

  @override
  String get perkModes => 'Impossibile senza limiti, mix personali e maratona di 15 giochi';

  @override
  String get perkNoAds => 'Niente pubblicità';

  @override
  String get perkStats => 'Andamento, medie e tempi di ogni gioco';

  @override
  String get play => 'Gioca';

  @override
  String get playAndSend => 'Gioca e invia';

  @override
  String get playing => 'Gioco';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'Premium è tuo';

  @override
  String get premiumForever => 'Premium per sempre';

  @override
  String get premiumSub => 'Niente ads, più modalità, più dati';

  @override
  String get premiumTitle => 'Paghi una volta, è tuo';

  @override
  String get privacy => 'Privacy';

  @override
  String get privacyPolicy => 'Informativa sulla privacy';

  @override
  String get progressTitle => 'Progressi';

  @override
  String get quickPlay => 'Partita veloce';

  @override
  String get quit => 'Esci';

  @override
  String get rematch => 'Rivincita';

  @override
  String get removeAds => 'Rimuovi solo gli annunci';

  @override
  String get restore => 'Ripristina acquisti';

  @override
  String get restored => 'Acquisti ripristinati';

  @override
  String get resume => 'Continua';

  @override
  String rounds(int n) {
    return 'Round: $n';
  }

  @override
  String get score => 'Punteggio';

  @override
  String seconds(int n) {
    return '$n secondi';
  }

  @override
  String get settings => 'Impostazioni';

  @override
  String get share => 'Condividi';

  @override
  String get shareFailed => 'Condivisione non riuscita. Riprova.';

  @override
  String get shareHint => 'Con questo codice il tuo amico gioca gli stessi identici round.';

  @override
  String shareImpossible(int n) {
    return 'Ho superato $n round di Impossibile in Snapwit. Riesci a battermi?';
  }

  @override
  String shareText(int n, String s) {
    return 'Ho fatto $n/1000 in $s. Riesci a battermi?';
  }

  @override
  String get sound => 'Audio';

  @override
  String get start => 'Inizia';

  @override
  String get stats => 'Statistiche';

  @override
  String get statsEmpty => 'Ancora niente. Gioca una partita e apparirà.';

  @override
  String get storeOffline => 'Google Play non è raggiungibile ora. Il resto funziona offline.';

  @override
  String streakDays(int n) {
    return 'Giorni di fila: $n';
  }

  @override
  String get support => 'Aiuto e contatti';

  @override
  String get terms => 'Termini d’uso';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get time => 'Tempo';

  @override
  String toBeat(int n) {
    return 'Da battere: $n';
  }

  @override
  String get training => 'Allenamento';

  @override
  String get trainingSub => 'Scegli un’abilità. La difficoltà si adatta a te.';

  @override
  String tryPremium(int n) {
    return 'Prova Premium per $n min';
  }

  @override
  String get unlockColor => 'Sblocca questo colore';

  @override
  String get unlockColorBody => 'Guarda un annuncio per tenere questo colore o ottienili tutti con Premium.';

  @override
  String get unlocked => 'Obiettivo sbloccato';

  @override
  String get watchAd => 'Guarda annuncio';

  @override
  String get watchAdToPlay => 'Guarda un annuncio per un altro tentativo';

  @override
  String get watchAdToUnlock => 'Guarda un annuncio per sbloccare';

  @override
  String get welcomeTitle => 'Quanto sei veloce?';

  @override
  String youLost(int n) {
    return '$n resta imbattuto';
  }

  @override
  String youWon(int n) {
    return 'Hai battuto $n!';
  }

  @override
  String get rTop => 'Straordinario.';

  @override
  String get rGreat => 'Gran partita.';

  @override
  String get rGood => 'Molto bene.';

  @override
  String get rOk => 'Ti stai scaldando.';

  @override
  String get rLow => 'Difficile. Riprova.';

  @override
  String get sSpeed => 'Velocità';

  @override
  String get sMemory => 'Memoria';

  @override
  String get sFocus => 'Attenzione';

  @override
  String get sLogic => 'Logica';

  @override
  String get sPrecision => 'Precisione';

  @override
  String get gReaction => 'Scatto';

  @override
  String get gVisualMemory => 'Bagliore';

  @override
  String get gNumberMemory => 'Cassaforte';

  @override
  String get gColorConfusion => 'Anello o nucleo';

  @override
  String get gPattern => 'Cosa viene dopo';

  @override
  String get gFastMath => 'Numero mancante';

  @override
  String get gFindDiff => 'Due scene';

  @override
  String get gSequence => 'Eco';

  @override
  String get gPeripheral => 'Coda dell’occhio';

  @override
  String get gTracking => 'Nella folla';

  @override
  String get gOddOneOut => 'L’intruso';

  @override
  String get gPrecisionTap => 'In pieno';

  @override
  String get gReverse => 'Al contrario';

  @override
  String get gSpatial => 'Alla cieca';

  @override
  String get gRhythm => 'A tempo';

  @override
  String get hReaction => 'Tocca appena le metà si uniscono. Non prima.';

  @override
  String get hVisualMemory => 'Memorizza le caselle accese, poi toccale.';

  @override
  String get hNumberMemory => 'Memorizza il numero, poi digitalo.';

  @override
  String get hColorConfusion => 'Guarda dove punta lo spillo e tocca quel colore.';

  @override
  String get hPattern => 'Trova la regola e scegli cosa viene dopo.';

  @override
  String get hFastMath => 'Tocca il numero che completa l’operazione.';

  @override
  String get hFindDiff => 'Una forma è cambiata. Toccala in una delle scene.';

  @override
  String get hSequence => 'Osserva l’ordine delle luci, poi ripetilo.';

  @override
  String get hPeripheral => 'Fissa la croce. Tocca dove è apparso il punto pieno.';

  @override
  String get hTracking => 'Segui i punti segnati, poi toccali.';

  @override
  String get hOddOneOut => 'Una forma è diversa. Trovala.';

  @override
  String get hPrecisionTap => 'Tocca quando l’anello raggiunge il bersaglio.';

  @override
  String get hReverse => 'Freccia piena: scorri nella sua direzione. Vuota: al contrario.';

  @override
  String get hSpatial => 'Segui le frecce a mente dal punto. Tocca dove arrivi.';

  @override
  String get hRhythm => 'Ascolta il ritmo, poi continua toccando.';

  @override
  String get aFirstGame => 'Finisci la prima partita';

  @override
  String get aAllGames => 'Gioca a tutti i 15 giochi';

  @override
  String aScore(int n) {
    return 'Fai $n in un gioco';
  }

  @override
  String aStreak(int n) {
    return 'Gioca $n giorni di fila';
  }

  @override
  String aGames(int n) {
    return 'Finisci $n partite';
  }

  @override
  String aBrain(int n) {
    return 'Raggiungi un Brain Score di $n';
  }

  @override
  String aImpossible(int n) {
    return 'Supera $n round di Impossibile';
  }

  @override
  String get aDuel => 'Gioca un 1 contro 1';

  @override
  String get aChallenge => 'Gioca una sfida con codice';
}
