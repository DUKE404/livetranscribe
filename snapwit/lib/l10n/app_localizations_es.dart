// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get about => 'Acerca de';

  @override
  String get accentColor => 'Color de acento';

  @override
  String accuracy(int n) {
    return '$n % de aciertos';
  }

  @override
  String get achievements => 'Logros';

  @override
  String get activity => 'Actividad';

  @override
  String get adChoices => 'Privacidad de los anuncios';

  @override
  String get adUnavailable => 'Ahora no hay anuncios disponibles. Inténtalo en un momento.';

  @override
  String get advancedStats => 'Con Premium ves la evolución, la media y los tiempos de cada juego.';

  @override
  String get advertisement => 'Publicidad';

  @override
  String get again => 'Otra vez';

  @override
  String get allGames => 'Todos los juegos';

  @override
  String get analytics => 'Compartir estadísticas de uso';

  @override
  String get analyticsSub => 'Nos ayuda a corregir fallos y equilibrar los juegos';

  @override
  String get appearance => 'Apariencia';

  @override
  String attemptsLeft(int n) {
    return 'Intentos gratis hoy: $n';
  }

  @override
  String get average => 'Media';

  @override
  String avgMs(int n) {
    return '$n ms de media';
  }

  @override
  String get badCode => 'Este código no funciona. Revisa las letras y que ambos tengáis la última versión.';

  @override
  String get best => 'Récord';

  @override
  String bestIs(int n) {
    return 'Tu récord es $n.';
  }

  @override
  String get bonusDaily => 'Reto extra';

  @override
  String get bonusReady => 'Tres juegos más para hoy';

  @override
  String get brainScore => 'Brain Score';

  @override
  String get brainScoreNote =>
      'La media de tus cinco habilidades según tus mejores partidas recientes. Mide tu forma en Snapwit y nada más.';

  @override
  String get buyCancelled => 'Compra cancelada. No se te ha cobrado nada.';

  @override
  String get buyFailed =>
      'La compra no se completó. Inténtalo de nuevo o revisa tu método de pago en Google Play.';

  @override
  String get buyPending => 'Pago pendiente. Se activará cuando Google Play lo confirme.';

  @override
  String get buyThanks => '¡Gracias! Tu compra está activa.';

  @override
  String get calm => 'Menos movimiento';

  @override
  String get calmSub => 'Desactiva las animaciones decorativas';

  @override
  String get canYouBeatMe => '¿Puedes ganarme?';

  @override
  String get cannotOpen => 'No se pudo abrir la página. Revisa tu conexión.';

  @override
  String get challengeFriend => 'Reta a un amigo';

  @override
  String get challengeHow =>
      'Jugáis exactamente las mismas rondas, cada uno en su móvil y cuando quiera. Gana la puntuación más alta.';

  @override
  String get challengeSub => 'Mismas rondas, dos móviles, un código';

  @override
  String get close => 'Cerrar';

  @override
  String get code => 'Código';

  @override
  String get colorSymbols => 'Símbolos en los colores';

  @override
  String get colorSymbolsSub => 'Juega sin depender de los colores';

  @override
  String get copied => 'Código copiado';

  @override
  String get copyCode => 'Copiar código';

  @override
  String get customMix => 'Mezcla propia';

  @override
  String get customMixHow => 'Elige al menos dos juegos o atrévete con los quince seguidos.';

  @override
  String get customMixSub => 'Tu propia selección de juegos';

  @override
  String get dailyChallenge => 'Reto diario';

  @override
  String get disclaimer =>
      'Snapwit es un juego. Las puntuaciones no son un test de CI, una evaluación médica ni un diagnóstico.';

  @override
  String get draw => '¡Empate exacto!';

  @override
  String get duelHow =>
      'Poned el móvil entre los dos. Veis la misma ronda; la primera respuesta correcta se lleva el punto. Si fallas, esperas a la siguiente.';

  @override
  String get duelLose => 'Casi';

  @override
  String duelRule(int n) {
    return 'Gana quien llegue a $n puntos';
  }

  @override
  String get duelSub => 'Dos jugadores, un móvil';

  @override
  String get duelWin => '¡Ganaste!';

  @override
  String get firstResult => 'Primer resultado: ahora supéralo';

  @override
  String get go => 'Ir';

  @override
  String get haptics => 'Vibración';

  @override
  String get haveCode => '¿Tienes un código?';

  @override
  String get history => 'Historial';

  @override
  String historyLimit(int n) {
    return 'Últimos $n días. Premium lo muestra todo.';
  }

  @override
  String get home => 'Inicio';

  @override
  String get impossibleHow => 'Un juego distinto en cada ronda y cada vez más difícil. ¿Hasta dónde llegas?';

  @override
  String get impossibleSub => 'Un error y se acabó';

  @override
  String get inARow => 'seguidas';

  @override
  String get language => 'Idioma';

  @override
  String get licenses => 'Licencias de código abierto';

  @override
  String get marathon => 'Los 15 juegos';

  @override
  String get modeDuel => '1 contra 1';

  @override
  String get modeImpossible => 'Imposible';

  @override
  String get modeMix => 'Mezcla de 60 segundos';

  @override
  String get modes => 'Modos';

  @override
  String newBest(int n) {
    return 'Nuevo récord, $n más';
  }

  @override
  String get newChallenge => 'Crea uno nuevo';

  @override
  String get newChallengeHow => 'Juega primero y luego envía tu puntuación con el código.';

  @override
  String get newLabel => 'Nuevo';

  @override
  String get nextGame => 'Siguiente';

  @override
  String nextIn(String s) {
    return 'El próximo en $s';
  }

  @override
  String get nothingToRestore => 'No hay compras en esta cuenta de Google.';

  @override
  String get oneMistake => 'Un error termina la partida';

  @override
  String get oneTime => 'Un solo pago. Sin suscripción.';

  @override
  String passUntil(String s) {
    return 'Premium activo hasta las $s';
  }

  @override
  String get pause => 'Pausa';

  @override
  String get paused => 'En pausa';

  @override
  String get pausedHint => 'La ronda interrumpida cuenta como fallo. La siguiente empieza de cero.';

  @override
  String get perkColors => 'Todos los colores de acento';

  @override
  String get perkHistory => 'Historial completo de partidas';

  @override
  String get perkModes => 'Imposible sin límite, mezclas propias y el maratón de 15 juegos';

  @override
  String get perkNoAds => 'Sin anuncios';

  @override
  String get perkStats => 'Evolución, medias y tiempos de cada juego';

  @override
  String get play => 'Jugar';

  @override
  String get playAndSend => 'Jugar y enviar';

  @override
  String get playing => 'Juego';

  @override
  String get premium => 'Premium';

  @override
  String get premiumActive => 'Premium es tuyo';

  @override
  String get premiumForever => 'Premium para siempre';

  @override
  String get premiumSub => 'Sin anuncios, más modos, más datos';

  @override
  String get premiumTitle => 'Paga una vez y es tuyo';

  @override
  String get privacy => 'Privacidad';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get progressTitle => 'Progreso';

  @override
  String get quickPlay => 'Partida rápida';

  @override
  String get quit => 'Salir';

  @override
  String get rematch => 'Revancha';

  @override
  String get removeAds => 'Solo quitar anuncios';

  @override
  String get restore => 'Restaurar compras';

  @override
  String get restored => 'Compras restauradas';

  @override
  String get resume => 'Continuar';

  @override
  String rounds(int n) {
    return 'Rondas: $n';
  }

  @override
  String get score => 'Puntuación';

  @override
  String seconds(int n) {
    return '$n segundos';
  }

  @override
  String get settings => 'Ajustes';

  @override
  String get share => 'Compartir';

  @override
  String get shareFailed => 'No se pudo compartir. Inténtalo de nuevo.';

  @override
  String get shareHint => 'Con este código, tu amigo juega exactamente las mismas rondas.';

  @override
  String shareImpossible(int n) {
    return 'Sobreviví $n rondas de Imposible en Snapwit. ¿Puedes ganarme?';
  }

  @override
  String shareText(int n, String s) {
    return 'Hice $n/1000 en $s. ¿Puedes ganarme?';
  }

  @override
  String get sound => 'Sonido';

  @override
  String get start => 'Empezar';

  @override
  String get stats => 'Datos';

  @override
  String get statsEmpty => 'Aún no hay nada. Juega una partida y aparecerá.';

  @override
  String get storeOffline => 'Google Play no está disponible ahora. Lo demás funciona sin conexión.';

  @override
  String streakDays(int n) {
    return 'Días seguidos: $n';
  }

  @override
  String get support => 'Ayuda y contacto';

  @override
  String get terms => 'Términos de uso';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get time => 'Tiempo';

  @override
  String toBeat(int n) {
    return 'A batir: $n';
  }

  @override
  String get training => 'Práctica';

  @override
  String get trainingSub => 'Elige una habilidad. La dificultad se adapta a ti.';

  @override
  String tryPremium(int n) {
    return 'Prueba Premium $n min';
  }

  @override
  String get unlockColor => 'Desbloquear este color';

  @override
  String get unlockColorBody => 'Mira un anuncio para quedarte este color o consíguelos todos con Premium.';

  @override
  String get unlocked => 'Logro desbloqueado';

  @override
  String get watchAd => 'Ver anuncio';

  @override
  String get watchAdToPlay => 'Mira un anuncio y juega otra vez';

  @override
  String get watchAdToUnlock => 'Mira un anuncio para desbloquear';

  @override
  String get welcomeTitle => '¿Qué tan rápido eres?';

  @override
  String youLost(int n) {
    return '$n sigue imbatido';
  }

  @override
  String youWon(int n) {
    return '¡Superaste $n!';
  }

  @override
  String get rTop => 'Extraordinario.';

  @override
  String get rGreat => 'Gran partida.';

  @override
  String get rGood => 'Muy bien.';

  @override
  String get rOk => 'Vas entrando en calor.';

  @override
  String get rLow => 'Difícil. Otra vez.';

  @override
  String get sSpeed => 'Velocidad';

  @override
  String get sMemory => 'Memoria';

  @override
  String get sFocus => 'Atención';

  @override
  String get sLogic => 'Lógica';

  @override
  String get sPrecision => 'Precisión';

  @override
  String get gReaction => 'Reflejo';

  @override
  String get gVisualMemory => 'Destello';

  @override
  String get gNumberMemory => 'Caja de cifras';

  @override
  String get gColorConfusion => 'Aro o núcleo';

  @override
  String get gPattern => '¿Qué sigue?';

  @override
  String get gFastMath => 'Número perdido';

  @override
  String get gFindDiff => 'Dos escenas';

  @override
  String get gSequence => 'Eco';

  @override
  String get gPeripheral => 'De reojo';

  @override
  String get gTracking => 'Entre la multitud';

  @override
  String get gOddOneOut => 'El distinto';

  @override
  String get gPrecisionTap => 'En el blanco';

  @override
  String get gReverse => 'Al revés';

  @override
  String get gSpatial => 'A ciegas';

  @override
  String get gRhythm => 'Sigue el ritmo';

  @override
  String get hReaction => 'Toca en cuanto las mitades se unan. No antes.';

  @override
  String get hVisualMemory => 'Memoriza las casillas iluminadas y tócalas.';

  @override
  String get hNumberMemory => 'Memoriza el número y escríbelo.';

  @override
  String get hColorConfusion => 'Mira dónde apunta la aguja y toca ese color.';

  @override
  String get hPattern => 'Descubre la regla y elige lo que sigue.';

  @override
  String get hFastMath => 'Toca el número que completa la operación.';

  @override
  String get hFindDiff => 'Una figura ha cambiado. Tócala en cualquier escena.';

  @override
  String get hSequence => 'Mira el orden de las luces y repítelo.';

  @override
  String get hPeripheral => 'Mira la cruz. Toca donde brilló el punto lleno.';

  @override
  String get hTracking => 'Sigue los puntos marcados y luego tócalos.';

  @override
  String get hOddOneOut => 'Una figura es distinta. Encuéntrala.';

  @override
  String get hPrecisionTap => 'Toca cuando el aro coincida con el objetivo.';

  @override
  String get hReverse => 'Flecha llena: desliza en su dirección. Hueca: al contrario.';

  @override
  String get hSpatial => 'Sigue las flechas mentalmente desde el punto. Toca dónde acabas.';

  @override
  String get hRhythm => 'Escucha el ritmo y síguelo tocando.';

  @override
  String get aFirstGame => 'Termina tu primera partida';

  @override
  String get aAllGames => 'Juega a los 15 juegos';

  @override
  String aScore(int n) {
    return 'Consigue $n en un juego';
  }

  @override
  String aStreak(int n) {
    return 'Juega $n días seguidos';
  }

  @override
  String aGames(int n) {
    return 'Termina $n partidas';
  }

  @override
  String aBrain(int n) {
    return 'Llega a $n de Brain Score';
  }

  @override
  String aImpossible(int n) {
    return 'Sobrevive $n rondas de Imposible';
  }

  @override
  String get aDuel => 'Juega un 1 contra 1';

  @override
  String get aChallenge => 'Juega un reto con código';
}
