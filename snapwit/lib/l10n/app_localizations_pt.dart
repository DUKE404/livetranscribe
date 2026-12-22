// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get about => 'Sobre';

  @override
  String get accentColor => 'Cor de destaque';

  @override
  String accuracy(int n) {
    return '$n% de acertos';
  }

  @override
  String get achievements => 'Conquistas';

  @override
  String get activity => 'Atividade';

  @override
  String get adChoices => 'Privacidade dos anúncios';

  @override
  String get adUnavailable => 'Nenhum anúncio disponível agora. Tente de novo em instantes.';

  @override
  String get advancedStats => 'Com o Premium você vê evolução, média e tempos de cada jogo.';

  @override
  String get advertisement => 'Publicidade';

  @override
  String get again => 'De novo';

  @override
  String get allGames => 'Todos os jogos';

  @override
  String get analytics => 'Compartilhar estatísticas de uso';

  @override
  String get analyticsSub => 'Ajuda a corrigir falhas e equilibrar os jogos';

  @override
  String get appearance => 'Aparência';

  @override
  String attemptsLeft(int n) {
    return 'Tentativas grátis hoje: $n';
  }

  @override
  String get average => 'Média';

  @override
  String avgMs(int n) {
    return '$n ms em média';
  }

  @override
  String get badCode => 'Este código não funciona. Confira as letras e se ambos têm a versão mais recente.';

  @override
  String get best => 'Recorde';

  @override
  String bestIs(int n) {
    return 'Seu recorde é $n.';
  }

  @override
  String get bonusDaily => 'Desafio bônus';

  @override
  String get bonusReady => 'Mais três jogos para hoje';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'A média das suas cinco habilidades nas melhores partidas recentes. Mede sua forma no Snapwit e nada mais.';

  @override
  String get buyCancelled => 'Compra cancelada. Nada foi cobrado.';

  @override
  String get buyFailed =>
      'A compra não foi concluída. Tente de novo ou confira a forma de pagamento no Google Play.';

  @override
  String get buyPending => 'Pagamento pendente. Libera quando o Google Play confirmar.';

  @override
  String get buyThanks => 'Obrigado! Sua compra está ativa.';

  @override
  String get calm => 'Menos movimento';

  @override
  String get calmSub => 'Desativa animações decorativas';

  @override
  String get canYouBeatMe => 'Consegue me vencer?';

  @override
  String get cannotOpen => 'Não foi possível abrir a página. Confira sua conexão.';

  @override
  String get challengeFriend => 'Desafie um amigo';

  @override
  String get challengeHow =>
      'Vocês jogam exatamente as mesmas rodadas, cada um no seu celular, quando quiser. Vence a maior pontuação.';

  @override
  String get challengeSub => 'Mesmas rodadas, dois celulares, um código';

  @override
  String get close => 'Fechar';

  @override
  String get code => 'Código';

  @override
  String get colorSymbols => 'Símbolos nas cores';

  @override
  String get colorSymbolsSub => 'Jogue sem depender das cores';

  @override
  String get copied => 'Código copiado';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get customMix => 'Mix próprio';

  @override
  String get customMixHow => 'Escolha pelo menos dois jogos ou encare os quinze de uma vez.';

  @override
  String get customMixSub => 'Sua própria seleção de jogos';

  @override
  String get dailyChallenge => 'Desafio diário';

  @override
  String get disclaimer =>
      'Snapwit é um jogo. As pontuações não são teste de QI, avaliação médica nem diagnóstico.';

  @override
  String get draw => 'Empate exato!';

  @override
  String get duelHow =>
      'Coloquem o celular entre vocês. Os dois veem a mesma rodada; a primeira resposta certa marca. Quem erra espera a próxima.';

  @override
  String get duelLose => 'Foi por pouco';

  @override
  String duelRule(int n) {
    return 'Quem fizer $n pontos primeiro';
  }

  @override
  String get duelSub => 'Dois jogadores, um celular';

  @override
  String get duelWin => 'Você venceu!';

  @override
  String get firstResult => 'Primeiro resultado: agora supere';

  @override
  String get go => 'Ir';

  @override
  String get haptics => 'Vibração';

  @override
  String get haveCode => 'Tem um código?';

  @override
  String get history => 'Histórico';

  @override
  String historyLimit(int n) {
    return 'Últimos $n dias. O Premium mostra tudo.';
  }

  @override
  String get home => 'Início';

  @override
  String get impossibleHow => 'Um jogo diferente a cada rodada, cada vez mais difícil. Até onde você vai?';

  @override
  String get impossibleSub => 'Um erro e acabou';

  @override
  String get inARow => 'seguidas';

  @override
  String get language => 'Idioma';

  @override
  String get licenses => 'Licenças de código aberto';

  @override
  String get marathon => 'Todos os 15 jogos';

  @override
  String get modeDuel => '1 contra 1';

  @override
  String get modeImpossible => 'Impossível';

  @override
  String get modeMix => 'Mix de 60 segundos';

  @override
  String get modes => 'Modos';

  @override
  String newBest(int n) {
    return 'Novo recorde, $n a mais';
  }

  @override
  String get newChallenge => 'Crie um novo';

  @override
  String get newChallengeHow => 'Jogue primeiro e depois envie sua pontuação com o código.';

  @override
  String get newLabel => 'Novo';

  @override
  String get nextGame => 'Próximo';

  @override
  String nextIn(String s) {
    return 'Próximo em $s';
  }

  @override
  String get nothingToRestore => 'Nenhuma compra encontrada nesta conta Google.';

  @override
  String get oneMistake => 'Um erro encerra a partida';

  @override
  String get oneTime => 'Um pagamento. Sem assinatura.';

  @override
  String passUntil(String s) {
    return 'Premium ativo até $s';
  }

  @override
  String get pause => 'Pausar';

  @override
  String get paused => 'Pausado';

  @override
  String get pausedHint => 'A rodada interrompida conta como erro. A próxima começa do zero.';

  @override
  String get perkColors => 'Todas as cores de destaque';

  @override
  String get perkHistory => 'Histórico completo de partidas';

  @override
  String get perkModes => 'Impossível sem limite, mixes próprios e a maratona de 15 jogos';

  @override
  String get perkNoAds => 'Sem anúncios';

  @override
  String get perkStats => 'Evolução, médias e tempos de cada jogo';

  @override
  String get play => 'Jogar';

  @override
  String get playAndSend => 'Jogar e enviar';

  @override
  String get playing => 'Jogo';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'O Premium é seu';

  @override
  String get premiumForever => 'Premium para sempre';

  @override
  String get premiumSub => 'Sem anúncios, mais modos, mais dados';

  @override
  String get premiumTitle => 'Pague uma vez e é seu';

  @override
  String get privacy => 'Privacidade';

  @override
  String get privacyPolicy => 'Política de privacidade';

  @override
  String get progressTitle => 'Progresso';

  @override
  String get quickPlay => 'Jogo rápido';

  @override
  String get quit => 'Sair';

  @override
  String get rematch => 'Revanche';

  @override
  String get removeAds => 'Só remover anúncios';

  @override
  String get restore => 'Restaurar compras';

  @override
  String get restored => 'Compras restauradas';

  @override
  String get resume => 'Continuar';

  @override
  String rounds(int n) {
    return 'Rodadas: $n';
  }

  @override
  String get score => 'Pontuação';

  @override
  String seconds(int n) {
    return '$n segundos';
  }

  @override
  String get settings => 'Configurações';

  @override
  String get share => 'Compartilhar';

  @override
  String get shareFailed => 'Não foi possível compartilhar. Tente de novo.';

  @override
  String get shareHint => 'Com este código, seu amigo joga exatamente as mesmas rodadas.';

  @override
  String shareImpossible(int n) {
    return 'Sobrevivi a $n rodadas do Impossível no Snapwit. Consegue me vencer?';
  }

  @override
  String shareText(int n, String s) {
    return 'Fiz $n/1000 em $s. Consegue me vencer?';
  }

  @override
  String get sound => 'Som';

  @override
  String get start => 'Começar';

  @override
  String get stats => 'Estatísticas';

  @override
  String get statsEmpty => 'Nada por aqui ainda. Jogue uma partida e vai aparecer.';

  @override
  String get storeOffline => 'O Google Play não está acessível agora. O resto funciona offline.';

  @override
  String streakDays(int n) {
    return 'Dias seguidos: $n';
  }

  @override
  String get support => 'Ajuda e contato';

  @override
  String get terms => 'Termos de uso';

  @override
  String get themeDark => 'Escuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get time => 'Tempo';

  @override
  String toBeat(int n) {
    return 'Para vencer: $n';
  }

  @override
  String get training => 'Treino';

  @override
  String get trainingSub => 'Escolha uma habilidade. A dificuldade se adapta a você.';

  @override
  String tryPremium(int n) {
    return 'Teste o Premium por $n min';
  }

  @override
  String get unlockColor => 'Desbloquear esta cor';

  @override
  String get unlockColorBody => 'Assista a um anúncio para ficar com esta cor ou tenha todas com o Premium.';

  @override
  String get unlocked => 'Conquista desbloqueada';

  @override
  String get watchAd => 'Ver anúncio';

  @override
  String get watchAdToPlay => 'Veja um anúncio para mais uma tentativa';

  @override
  String get watchAdToUnlock => 'Veja um anúncio para desbloquear';

  @override
  String get welcomeTitle => 'Qual é a sua velocidade?';

  @override
  String youLost(int n) {
    return '$n segue imbatível';
  }

  @override
  String youWon(int n) {
    return 'Você superou $n!';
  }

  @override
  String get rTop => 'Extraordinário.';

  @override
  String get rGreat => 'Ótima partida.';

  @override
  String get rGood => 'Muito bem.';

  @override
  String get rOk => 'Esquentando.';

  @override
  String get rLow => 'Difícil. Tente de novo.';

  @override
  String get sSpeed => 'Velocidade';

  @override
  String get sMemory => 'Memória';

  @override
  String get sFocus => 'Foco';

  @override
  String get sLogic => 'Lógica';

  @override
  String get sPrecision => 'Precisão';

  @override
  String get gReaction => 'Reflexo';

  @override
  String get gVisualMemory => 'Clarão';

  @override
  String get gNumberMemory => 'Cofre de números';

  @override
  String get gColorConfusion => 'Anel ou núcleo';

  @override
  String get gPattern => 'O que vem depois';

  @override
  String get gFastMath => 'Número que falta';

  @override
  String get gFindDiff => 'Duas cenas';

  @override
  String get gSequence => 'Eco';

  @override
  String get gPeripheral => 'Canto do olho';

  @override
  String get gTracking => 'Na multidão';

  @override
  String get gOddOneOut => 'O diferente';

  @override
  String get gPrecisionTap => 'Na mosca';

  @override
  String get gReverse => 'Ao contrário';

  @override
  String get gSpatial => 'Às cegas';

  @override
  String get gRhythm => 'No ritmo';

  @override
  String get hReaction => 'Toque assim que as metades se juntarem. Não antes.';

  @override
  String get hVisualMemory => 'Memorize os quadros acesos e toque neles.';

  @override
  String get hNumberMemory => 'Memorize o número e digite.';

  @override
  String get hColorConfusion => 'Veja onde o alfinete aponta e toque nessa cor.';

  @override
  String get hPattern => 'Descubra a regra e escolha o que vem depois.';

  @override
  String get hFastMath => 'Toque no número que completa a conta.';

  @override
  String get hFindDiff => 'Uma forma mudou. Toque nela em qualquer cena.';

  @override
  String get hSequence => 'Veja a ordem das luzes e repita.';

  @override
  String get hPeripheral => 'Olhe para a cruz. Toque onde o ponto cheio piscou.';

  @override
  String get hTracking => 'Siga os pontos marcados e depois toque neles.';

  @override
  String get hOddOneOut => 'Uma forma é diferente. Encontre.';

  @override
  String get hPrecisionTap => 'Toque quando o anel encontrar o alvo.';

  @override
  String get hReverse => 'Seta cheia: deslize na direção dela. Vazia: ao contrário.';

  @override
  String get hSpatial => 'Siga as setas de cabeça a partir do ponto. Toque onde terminar.';

  @override
  String get hRhythm => 'Ouça o ritmo e continue tocando.';

  @override
  String get aFirstGame => 'Termine sua primeira partida';

  @override
  String get aAllGames => 'Jogue todos os 15 jogos';

  @override
  String aScore(int n) {
    return 'Faça $n em qualquer jogo';
  }

  @override
  String aStreak(int n) {
    return 'Jogue $n dias seguidos';
  }

  @override
  String aGames(int n) {
    return 'Termine $n partidas';
  }

  @override
  String aBrain(int n) {
    return 'Alcance $n de Brain Score';
  }

  @override
  String aImpossible(int n) {
    return 'Sobreviva a $n rodadas do Impossível';
  }

  @override
  String get aDuel => 'Jogue um 1 contra 1';

  @override
  String get aChallenge => 'Jogue um desafio com código';
}
