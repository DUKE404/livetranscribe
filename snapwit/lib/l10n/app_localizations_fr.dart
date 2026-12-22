// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get about => 'À propos';

  @override
  String get accentColor => 'Couleur d’accent';

  @override
  String accuracy(int n) {
    return '$n % de réussite';
  }

  @override
  String get achievements => 'Succès';

  @override
  String get activity => 'Activité';

  @override
  String get adChoices => 'Confidentialité des annonces';

  @override
  String get adUnavailable => 'Aucune annonce disponible pour l’instant. Réessaie dans un moment.';

  @override
  String get advancedStats => 'Avec Premium, suis l’évolution, la moyenne et les temps de chaque jeu.';

  @override
  String get advertisement => 'Publicité';

  @override
  String get again => 'Rejouer';

  @override
  String get allGames => 'Tous les jeux';

  @override
  String get analytics => 'Partager les statistiques d’usage';

  @override
  String get analyticsSub => 'Nous aide à corriger les plantages et équilibrer les jeux';

  @override
  String get appearance => 'Apparence';

  @override
  String attemptsLeft(int n) {
    return 'Essais gratuits aujourd’hui : $n';
  }

  @override
  String get average => 'Moyenne';

  @override
  String avgMs(int n) {
    return '$n ms en moyenne';
  }

  @override
  String get badCode =>
      'Ce code ne fonctionne pas. Vérifie les caractères et que vous avez tous deux la dernière version.';

  @override
  String get best => 'Record';

  @override
  String bestIs(int n) {
    return 'Ton record est de $n.';
  }

  @override
  String get bonusDaily => 'Défi bonus';

  @override
  String get bonusReady => 'Trois jeux de plus aujourd’hui';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'La moyenne de tes cinq compétences d’après tes meilleures parties récentes. Il mesure ta forme dans Snapwit, rien d’autre.';

  @override
  String get buyCancelled => 'Achat annulé. Tu n’as pas été débité.';

  @override
  String get buyFailed =>
      'L’achat n’a pas abouti. Réessaie ou vérifie ton moyen de paiement dans Google Play.';

  @override
  String get buyPending => 'Paiement en attente. Déblocage dès confirmation de Google Play.';

  @override
  String get buyThanks => 'Merci ! Ton achat est actif.';

  @override
  String get calm => 'Moins d’animations';

  @override
  String get calmSub => 'Désactive les animations décoratives';

  @override
  String get canYouBeatMe => 'Peux-tu me battre ?';

  @override
  String get cannotOpen => 'Impossible d’ouvrir la page. Vérifie ta connexion.';

  @override
  String get challengeFriend => 'Défier un ami';

  @override
  String get challengeHow =>
      'Vous jouez exactement les mêmes manches, chacun sur son téléphone, quand vous voulez. Le meilleur score gagne.';

  @override
  String get challengeSub => 'Mêmes manches, deux téléphones, un code';

  @override
  String get close => 'Fermer';

  @override
  String get code => 'Code';

  @override
  String get colorSymbols => 'Symboles sur les couleurs';

  @override
  String get colorSymbolsSub => 'Jouer sans distinguer les couleurs';

  @override
  String get copied => 'Code copié';

  @override
  String get copyCode => 'Copier le code';

  @override
  String get customMix => 'Mix personnalisé';

  @override
  String get customMixHow => 'Choisis au moins deux jeux, ou enchaîne les quinze d’un coup.';

  @override
  String get customMixSub => 'Ta propre sélection de jeux';

  @override
  String get dailyChallenge => 'Défi du jour';

  @override
  String get disclaimer =>
      'Snapwit est un jeu. Les scores ne sont ni un test de QI, ni un avis médical, ni un diagnostic.';

  @override
  String get draw => 'Égalité parfaite !';

  @override
  String get duelHow =>
      'Posez le téléphone entre vous. Vous voyez la même manche ; la première bonne réponse marque. Une erreur te bloque jusqu’à la suivante.';

  @override
  String get duelLose => 'Presque';

  @override
  String duelRule(int n) {
    return 'Premier à $n points';
  }

  @override
  String get duelSub => 'Deux joueurs, un téléphone';

  @override
  String get duelWin => 'Gagné !';

  @override
  String get firstResult => 'Premier résultat : à toi de le battre';

  @override
  String get go => 'OK';

  @override
  String get haptics => 'Vibrations';

  @override
  String get haveCode => 'Tu as un code ?';

  @override
  String get history => 'Historique';

  @override
  String historyLimit(int n) {
    return '$n derniers jours. Premium affiche tout.';
  }

  @override
  String get home => 'Accueil';

  @override
  String get impossibleHow => 'Un jeu différent à chaque manche, de plus en plus dur. Jusqu’où iras-tu ?';

  @override
  String get impossibleSub => 'Une erreur et c’est fini';

  @override
  String get inARow => 'd’affilée';

  @override
  String get language => 'Langue';

  @override
  String get licenses => 'Licences open source';

  @override
  String get marathon => 'Les 15 jeux';

  @override
  String get modeDuel => '1 contre 1';

  @override
  String get modeImpossible => 'Impossible';

  @override
  String get modeMix => 'Mix 60 secondes';

  @override
  String get modes => 'Modes';

  @override
  String newBest(int n) {
    return 'Nouveau record, $n de plus';
  }

  @override
  String get newChallenge => 'Lancer un nouveau défi';

  @override
  String get newChallengeHow => 'Joue d’abord, puis envoie ton score avec le code.';

  @override
  String get newLabel => 'Nouveau';

  @override
  String get nextGame => 'Jeu suivant';

  @override
  String nextIn(String s) {
    return 'Prochain dans $s';
  }

  @override
  String get nothingToRestore => 'Aucun achat trouvé sur ce compte Google.';

  @override
  String get oneMistake => 'Une erreur met fin à la partie';

  @override
  String get oneTime => 'Un seul paiement. Pas d’abonnement.';

  @override
  String passUntil(String s) {
    return 'Premium actif jusqu’à $s';
  }

  @override
  String get pause => 'Pause';

  @override
  String get paused => 'En pause';

  @override
  String get pausedHint => 'La manche interrompue compte comme ratée. La suivante repart à zéro.';

  @override
  String get perkColors => 'Toutes les couleurs d’accent';

  @override
  String get perkHistory => 'Historique complet des parties';

  @override
  String get perkModes => 'Impossible illimité, mix personnalisés et marathon de 15 jeux';

  @override
  String get perkNoAds => 'Aucune publicité';

  @override
  String get perkStats => 'Évolution, moyennes et temps pour chaque jeu';

  @override
  String get play => 'Jouer';

  @override
  String get playAndSend => 'Jouer et envoyer';

  @override
  String get playing => 'Jeu';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'Premium est à toi';

  @override
  String get premiumForever => 'Premium à vie';

  @override
  String get premiumSub => 'Sans pub, plus de modes, plus de stats';

  @override
  String get premiumTitle => 'Paie une fois, garde-le';

  @override
  String get privacy => 'Confidentialité';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get progressTitle => 'Progrès';

  @override
  String get quickPlay => 'Partie rapide';

  @override
  String get quit => 'Quitter';

  @override
  String get rematch => 'Revanche';

  @override
  String get removeAds => 'Seulement sans publicité';

  @override
  String get restore => 'Restaurer les achats';

  @override
  String get restored => 'Achats restaurés';

  @override
  String get resume => 'Continuer';

  @override
  String rounds(int n) {
    return 'Manches : $n';
  }

  @override
  String get score => 'Score';

  @override
  String seconds(int n) {
    return '$n secondes';
  }

  @override
  String get settings => 'Réglages';

  @override
  String get share => 'Partager';

  @override
  String get shareFailed => 'Le partage a échoué. Réessaie.';

  @override
  String get shareHint => 'Avec ce code, ton ami joue exactement les mêmes manches.';

  @override
  String shareImpossible(int n) {
    return 'J’ai survécu à $n manches d’Impossible dans Snapwit. Peux-tu me battre ?';
  }

  @override
  String shareText(int n, String s) {
    return 'J’ai fait $n/1000 à $s. Peux-tu me battre ?';
  }

  @override
  String get sound => 'Son';

  @override
  String get start => 'Commencer';

  @override
  String get stats => 'Stats';

  @override
  String get statsEmpty => 'Rien pour l’instant. Joue une partie et ça s’affichera.';

  @override
  String get storeOffline => 'Google Play est injoignable pour l’instant. Le reste marche hors ligne.';

  @override
  String streakDays(int n) {
    return 'Jours d’affilée : $n';
  }

  @override
  String get support => 'Aide et contact';

  @override
  String get terms => 'Conditions d’utilisation';

  @override
  String get themeDark => 'Sombre';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeSystem => 'Système';

  @override
  String get time => 'Temps';

  @override
  String toBeat(int n) {
    return 'À battre : $n';
  }

  @override
  String get training => 'Entraînement';

  @override
  String get trainingSub => 'Choisis une compétence. La difficulté s’adapte à toi.';

  @override
  String tryPremium(int n) {
    return 'Essayer Premium $n min';
  }

  @override
  String get unlockColor => 'Débloquer cette couleur';

  @override
  String get unlockColorBody =>
      'Regarde une annonce pour garder cette couleur, ou obtiens-les toutes avec Premium.';

  @override
  String get unlocked => 'Succès débloqué';

  @override
  String get watchAd => 'Voir l’annonce';

  @override
  String get watchAdToPlay => 'Regarde une annonce pour un essai de plus';

  @override
  String get watchAdToUnlock => 'Regarde une annonce pour débloquer';

  @override
  String get welcomeTitle => 'Tu réagis vite ?';

  @override
  String youLost(int n) {
    return '$n reste à battre';
  }

  @override
  String youWon(int n) {
    return 'Tu as battu $n !';
  }

  @override
  String get rTop => 'Exceptionnel.';

  @override
  String get rGreat => 'Belle partie.';

  @override
  String get rGood => 'Solide.';

  @override
  String get rOk => 'Tu t’échauffes.';

  @override
  String get rLow => 'Pas facile. On y retourne.';

  @override
  String get sSpeed => 'Vitesse';

  @override
  String get sMemory => 'Mémoire';

  @override
  String get sFocus => 'Attention';

  @override
  String get sLogic => 'Logique';

  @override
  String get sPrecision => 'Précision';

  @override
  String get gReaction => 'Réflexe';

  @override
  String get gVisualMemory => 'Rémanence';

  @override
  String get gNumberMemory => 'Coffre à chiffres';

  @override
  String get gColorConfusion => 'Anneau ou cœur';

  @override
  String get gPattern => 'Et ensuite ?';

  @override
  String get gFastMath => 'Nombre manquant';

  @override
  String get gFindDiff => 'Deux scènes';

  @override
  String get gSequence => 'Écho';

  @override
  String get gPeripheral => 'Coin de l’œil';

  @override
  String get gTracking => 'Dans la foule';

  @override
  String get gOddOneOut => 'L’intrus';

  @override
  String get gPrecisionTap => 'Pile dessus';

  @override
  String get gReverse => 'Le monde à l’envers';

  @override
  String get gSpatial => 'À l’aveugle';

  @override
  String get gRhythm => 'En rythme';

  @override
  String get hReaction => 'Touche dès que les moitiés se rejoignent. Pas avant.';

  @override
  String get hVisualMemory => 'Retiens les cases allumées, puis touche-les.';

  @override
  String get hNumberMemory => 'Retiens le nombre, puis tape-le.';

  @override
  String get hColorConfusion => 'Regarde où pointe l’épingle et touche cette couleur.';

  @override
  String get hPattern => 'Trouve la règle et choisis la suite.';

  @override
  String get hFastMath => 'Touche le nombre qui complète l’opération.';

  @override
  String get hFindDiff => 'Une forme a changé. Touche-la dans l’une des scènes.';

  @override
  String get hSequence => 'Observe l’ordre des lumières, puis répète-le.';

  @override
  String get hPeripheral => 'Fixe la croix. Touche l’endroit où le point plein a brillé.';

  @override
  String get hTracking => 'Suis les points marqués, puis touche-les.';

  @override
  String get hOddOneOut => 'Une forme est différente. Trouve-la.';

  @override
  String get hPrecisionTap => 'Touche quand l’anneau rejoint la cible.';

  @override
  String get hReverse => 'Flèche pleine : glisse dans son sens. Creuse : à l’opposé.';

  @override
  String get hSpatial => 'Suis les flèches de tête depuis le point. Touche l’arrivée.';

  @override
  String get hRhythm => 'Écoute le rythme, puis continue en tapant.';

  @override
  String get aFirstGame => 'Termine ta première partie';

  @override
  String get aAllGames => 'Joue aux 15 jeux';

  @override
  String aScore(int n) {
    return 'Atteins $n dans un jeu';
  }

  @override
  String aStreak(int n) {
    return 'Joue $n jours d’affilée';
  }

  @override
  String aGames(int n) {
    return 'Termine $n parties';
  }

  @override
  String aBrain(int n) {
    return 'Atteins un Brain Score de $n';
  }

  @override
  String aImpossible(int n) {
    return 'Survis à $n manches d’Impossible';
  }

  @override
  String get aDuel => 'Joue un 1 contre 1';

  @override
  String get aChallenge => 'Joue un défi avec un code';
}
