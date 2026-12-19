// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => 'Un pueblo de invierno\nque construyes con amigos';

  @override
  String get createVillage => 'Crear un pueblo';

  @override
  String get openByLink => 'Abrir un enlace de invitación';

  @override
  String get myVillages => 'Mis pueblos';

  @override
  String get noVillages =>
      'Aún no tienes pueblos. Crea uno o abre el enlace de invitación de un amigo.';

  @override
  String get privacyPolicy => 'Política de privacidad';

  @override
  String get createHeading => 'Ponle nombre a tu pueblo';

  @override
  String get villageNameHint => 'p. ej. Pueblo Copo de Nieve';

  @override
  String get createCapacity => 'Hasta 6 amigos se mudan gratis.';

  @override
  String get createButton => 'Crear pueblo';

  @override
  String get creating => 'Creando…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return 'Aún caben $count más';
  }

  @override
  String get villageComplete => '¡Pueblo completo!';

  @override
  String get makeMyHouse => 'Construir mi casa';

  @override
  String get myHouse => 'Mi casa';

  @override
  String get invite => 'Invitar amigos';

  @override
  String get deleteVillage => 'Eliminar pueblo';

  @override
  String get deleteConfirmTitle => '¿Eliminar este pueblo?';

  @override
  String deleteConfirmBody(int count) {
    return 'Se borrarán para siempre las casas ($count), las fotos y los mensajes.';
  }

  @override
  String get deleteButton => 'Eliminar pueblo y todas las casas';

  @override
  String get loadFailed => 'No se pudo cargar el pueblo';

  @override
  String get retry => 'Reintentar';

  @override
  String get notFoundTitle => 'Pueblo no encontrado';

  @override
  String get notFoundBody =>
      'Puede que el enlace esté mal o que el pueblo se haya eliminado.';

  @override
  String claimTitle(int slot) {
    return 'Construir en el lote $slot';
  }

  @override
  String get firstHouseIntro =>
      '¡Tu pueblo está listo! ¿Construyes la primera casa?';

  @override
  String get nickname => 'Apodo';

  @override
  String get nicknameHint => 'Un nombre que tus amigos reconozcan';

  @override
  String get houseStyle => 'Tipo de casa';

  @override
  String get photo => 'Foto';

  @override
  String get optional => '(opcional)';

  @override
  String get choosePhoto => 'Elegir foto';

  @override
  String get changePhoto => 'Cambiar foto';

  @override
  String get addPhoto => 'Añadir foto';

  @override
  String get removePhoto => 'Quitar foto';

  @override
  String get message => 'Mensaje';

  @override
  String get messageHint => 'Unas palabras para tus vecinos';

  @override
  String get visibilityNote =>
      'Tu apodo, mensaje y foto los verá cualquiera que tenga el enlace de este pueblo.';

  @override
  String get submitHouse => 'Terminar mi casa';

  @override
  String get submitting => 'Construyendo…';

  @override
  String moveToSlot(int slot) {
    return 'Pasar al lote vacío $slot';
  }

  @override
  String frameTitle(String name) {
    return 'La casita de $name';
  }

  @override
  String get noMessage => 'Sin mensaje.';

  @override
  String joinedOn(String date) {
    return 'Se mudó el $date';
  }

  @override
  String get report => 'Denunciar contenido inapropiado';

  @override
  String get reported => 'Denuncia recibida. La revisaremos.';

  @override
  String get removeMine => 'Vaciar mi casa';

  @override
  String get removeAsOwner => 'Vaciar esta casa (dueño)';

  @override
  String get removeConfirm =>
      '¿Vaciar esta casa? Se borrarán su foto y su mensaje.';

  @override
  String get cancel => 'Cancelar';

  @override
  String get removeButton => 'Vaciar casa';

  @override
  String get photoLoadFailed => 'No se pudo cargar la foto.';

  @override
  String get inviteTitle => 'Invitar amigos';

  @override
  String inviteBody(int count) {
    return 'Casas vacías: $count.';
  }

  @override
  String get copyLink => 'Copiar enlace';

  @override
  String get linkCopied => 'Enlace de invitación copiado.';

  @override
  String get shareLink => 'Compartir';

  @override
  String get inviteNote => 'Compártelo solo con gente de confianza.';

  @override
  String shareText(String url) {
    return '¡Construye una casa en nuestro pueblo de invierno! $url';
  }

  @override
  String litUp(String name) {
    return '¡Se encendió la casa de $name!';
  }

  @override
  String get photoFailedAfterClaim =>
      'Tu casa está lista, pero la foto no se subió. Toca tu casa para intentarlo de nuevo.';

  @override
  String get alreadyHaveHouse => 'Ya tienes una casa aquí.';

  @override
  String houseRemoved(String name) {
    return 'Se vació la casa de $name.';
  }

  @override
  String get openLinkTitle => 'Abrir un enlace de invitación';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => 'Abrir';

  @override
  String get linkInvalid => 'Revisa el enlace de invitación.';

  @override
  String get nameRequired => 'Escribe un nombre para el pueblo.';

  @override
  String get nameTooLong => 'Usa 20 caracteres o menos.';

  @override
  String get nicknameRequired => 'Escribe un apodo.';

  @override
  String get nicknameTooLong => 'Usa 10 caracteres o menos.';

  @override
  String get messageTooLong => 'Usa 60 caracteres o menos.';

  @override
  String get errRateLimited =>
      'Demasiadas solicitudes. Inténtalo en un momento.';

  @override
  String get errNetwork => 'Sin conexión. Revisa tu red e inténtalo de nuevo.';

  @override
  String get errForbidden => 'No tienes permiso para hacer eso.';

  @override
  String get errPhotoTooLarge => 'La foto es demasiado grande.';

  @override
  String get errPhotoUnsupported => 'Formato de foto no compatible.';

  @override
  String get errNotFound => 'No encontrado.';

  @override
  String get errServer => 'Algo salió mal. Inténtalo en un momento.';

  @override
  String get errSlotTaken =>
      'Alguien acaba de ocupar este lote. Guardamos tu borrador: elige otro lote vacío.';

  @override
  String get errVillageFull =>
      'Todos los lotes abiertos están ocupados. Amplía el pueblo o crea uno nuevo.';

  @override
  String get errAlreadyJoined =>
      'Este dispositivo ya tiene una casa en este pueblo.';

  @override
  String get errNoServer =>
      'No hay servidor configurado (versión de desarrollo).';

  @override
  String milestoneHint(int remaining, String reward) {
    return 'Amigos que faltan para «$reward»: $remaining 🎁';
  }

  @override
  String get decorAurora => 'Cielo con aurora';

  @override
  String get growBig => 'Ampliar el pueblo';

  @override
  String get useCredit => 'Usar un pase que tienes';

  @override
  String get upgradeWaiting => 'Confirmando tu compra…';

  @override
  String get purchasePendingApproval =>
      'Esperando la aprobación del pago. Tu pase se añadirá automáticamente cuando se apruebe.';

  @override
  String get purchaseWillArrive =>
      'Cuando se confirme el pago, tu pase se añadirá automáticamente. También puedes intentarlo de nuevo.';

  @override
  String get purchasePassArrived =>
      'Tu pago se aprobó y tu pase ya está aquí. Úsalo en «Ampliar el pueblo».';

  @override
  String get restorePurchases => 'Restaurar compras';

  @override
  String get restored => 'Compras restauradas.';

  @override
  String get purchasesUnavailable => 'Compras disponibles pronto';

  @override
  String get errNoCredit => 'No tienes pases disponibles.';

  @override
  String get errAlreadyBig =>
      'Este pueblo ya está en su tamaño máximo (60 casas).';

  @override
  String get errPurchaseFailed =>
      'La compra no se completó. Inténtalo de nuevo.';

  @override
  String get doorDirection => 'Dirección de la puerta';

  @override
  String get dirFrontLeft => 'Delante izq.';

  @override
  String get dirFrontRight => 'Delante der.';

  @override
  String get dirBackRight => 'Detrás der.';

  @override
  String get dirBackLeft => 'Detrás izq.';

  @override
  String get dirTowardCentre => 'Hacia el centro';

  @override
  String districtOpened(String name) {
    return '¡Se abrieron 3 lotes nuevos en $name!';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (aún cerrada) · ábrela ampliando el pueblo';
  }

  @override
  String get pickDistrict => '¿Qué calle abrimos?';

  @override
  String get districtHalf => 'Medio abierta';

  @override
  String buyDistrict(String price) {
    return 'Ampliar por $price';
  }

  @override
  String maxVillage(int max) {
    return 'Ya es el pueblo más grande ($max)';
  }

  @override
  String get editLook => '🎨 Decorar';

  @override
  String get editLookMenu => 'Decorar (caminos y adornos)';

  @override
  String get pathStyleTitle => 'Camino';

  @override
  String get pathDirt => 'Tierra';

  @override
  String get pathStones => 'Piedras';

  @override
  String get pathBrick => 'Ladrillo';

  @override
  String get pathSnow => 'Nieve';

  @override
  String get lookHint => 'Arrastra el aro bajo un adorno para moverlo.';

  @override
  String get resetDecor => 'Restablecer adornos';

  @override
  String get saveLook => 'Guardar';

  @override
  String get savingLook => 'Guardando…';

  @override
  String get lookSaved => 'Se guardó la decoración del pueblo.';

  @override
  String itemsTitle(int count, int max) {
    return 'Objetos $count/$max';
  }

  @override
  String get removeItem => '✕ Quitar';

  @override
  String get itemsFull =>
      'Ya colocaste todos los objetos. Quita uno para añadir otro.';

  @override
  String get itemNoRoom =>
      'No queda sitio. Mueve una decoración para hacer espacio.';

  @override
  String get itemLamp => 'Farola';

  @override
  String get itemBench => 'Banco';

  @override
  String get itemSled => 'Trineo';

  @override
  String get itemSnowmanLantern => 'Farol de muñeco de nieve';

  @override
  String get itemBush => 'Arbusto';

  @override
  String get itemSignpost => 'Señal';

  @override
  String get itemFir => 'Abeto pequeño';

  @override
  String get itemPines => 'Grupo de abetos';

  @override
  String get itemRock => 'Roca';

  @override
  String get signIn => 'Iniciar sesión';

  @override
  String get continueWithGoogle => 'Continuar con Google';

  @override
  String get continueWithApple => 'Continuar con Apple';

  @override
  String get signOut => 'Cerrar sesión';

  @override
  String get deleteAccount => 'Eliminar cuenta';

  @override
  String get deleteAccountTitle => '¿Eliminar tu cuenta?';

  @override
  String get deleteAccountBody =>
      'Se eliminarán todas tus aldeas, casas y fotos. No se puede deshacer.';

  @override
  String get deleteAccountButton => 'Eliminar';

  @override
  String get accountDeleted => 'Tu cuenta se eliminó.';

  @override
  String get errSignIn => 'No se pudo iniciar sesión. Inténtalo de nuevo.';

  @override
  String get privateVillage => 'Aldea privada';

  @override
  String get members => 'Miembros';

  @override
  String get requestJoin => 'Pedir unirse';

  @override
  String get joinPending => 'Esperando aprobación';

  @override
  String get approve => 'Aprobar';

  @override
  String get decline => 'Rechazar';

  @override
  String get removeMember => 'Quitar';

  @override
  String get noMembers => 'Nadie todavía';

  @override
  String get block => 'Bloquear';

  @override
  String get unblock => 'Desbloquear';

  @override
  String get blockedHouse => 'Casa bloqueada';

  @override
  String get newVillageWithFriends => 'Crear un pueblo nuevo con otros amigos';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '¡Se mudaron $count vecinos nuevos!',
      one: '¡Se mudó un nuevo vecino!',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => '¿Tu momento favorito del año?';

  @override
  String get messagePrompt2 =>
      '¿Algo que te gustaría hacer juntos el año que viene?';

  @override
  String get messagePrompt3 => '¿Algo que te hizo sonreír este año?';

  @override
  String get giftsTitle => 'Regalos';

  @override
  String get giveGift => 'Dejar un regalo en esta puerta';

  @override
  String get giftSnowman => 'Muñeco de nieve';

  @override
  String get giftGift => 'Regalo';

  @override
  String get giftCocoa => 'Chocolate';

  @override
  String get giftStar => 'Estrella';

  @override
  String giftSent(String name) {
    return '¡Lo dejaste en la puerta de $name!';
  }

  @override
  String get giftNeedHouse =>
      'Construye tu casa primero para dejar regalos a tus vecinos.';

  @override
  String get seatTitle => 'Guardar un sitio para un amigo';

  @override
  String get seatLead =>
      '¿Hay alguien a quien quieras sí o sí? Escribe su nombre para guardarle un solar vacío y crear un enlace solo para esa persona.';

  @override
  String get seatName => 'Nombre del amigo';

  @override
  String get seatNamePlaceholder => 'p. ej. Cielo';

  @override
  String get seatReserve => 'Guardar sitio';

  @override
  String get seatCopyLink => 'Copiar enlace';

  @override
  String get seatRelease => 'Liberar';

  @override
  String seatCopied(String name) {
    return 'Enlace de $name copiado. Envíaselo.';
  }

  @override
  String get seatNoFree => 'No queda ningún solar vacío para guardar.';

  @override
  String seatChip(String name) {
    return 'Sitio de $name';
  }

  @override
  String seatReservedFor(String name) {
    return 'Este solar está guardado para $name. Elige otro solar vacío.';
  }

  @override
  String seatWelcome(String name) {
    return '¡Te guardamos un sitio, $name! Puedes cambiar el nombre.';
  }

  @override
  String get seatGone =>
      'El sitio que te guardaron ya no existe. Construye en otro solar vacío.';

  @override
  String get seatFailed =>
      'No se pudo guardar el sitio. Inténtalo de nuevo en un momento.';

  @override
  String get seatSlotTaken => 'Otro amigo acaba de mudarse a ese solar.';

  @override
  String seatShareText(String name) {
    return '$name, te guardé un sitio en nuestro pueblo de invierno ❄️ ¡Ven a construir tu casa!';
  }

  @override
  String get errSeatReserved =>
      'Este solar está guardado para otro amigo. Elige otro vacío.';

  @override
  String get weatherLight => 'Hoy caen copos sueltos en nuestro pueblo ❄️';

  @override
  String get weatherSteady => 'Hoy nieva suavemente en nuestro pueblo ❄️';

  @override
  String get weatherHeavy => 'Hoy cae una gran nevada en nuestro pueblo ❄️';

  @override
  String get newsSince => 'Desde tu última visita';

  @override
  String newsJoinedOne(String name) {
    return '$name se mudó';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a y $b se mudaron';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name y $count personas más se mudaron',
      one: '$name y $count persona más se mudaron',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count regalos nuevos en tu puerta',
      one: '$count regalo nuevo en tu puerta',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => 'Guardado hoy';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Aún no llega · $count días esperando',
      one: 'Aún no llega · $count día esperando',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'Enviar de nuevo';

  @override
  String get eventSnow => 'Que nieve';

  @override
  String get eventNightOn => 'Noche cerrada';

  @override
  String get eventNightOff => 'Volver al atardecer';

  @override
  String get eventBell => 'Tocar la campana';

  @override
  String get eventFireworks => 'Fuegos artificiales';

  @override
  String get knockButton => 'Toc, toc';

  @override
  String get knockBubble => '¡Toc, toc!';

  @override
  String get snowmanTitle => 'El muñeco de nieve de la aldea';

  @override
  String get snowmanLead =>
      'Cada vecino puede rodar la bola de nieve una vez al día. Cuanto más rueda, más crece, y gana sombrero, nariz y bufanda.';

  @override
  String snowmanProgress(int count, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rodada $count veces',
      one: 'Rodada $count vez',
    );
    return '$_temp0 · faltan $left para terminar';
  }

  @override
  String snowmanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Rodada $count veces',
      one: 'Rodada $count vez',
    );
    return '¡El muñeco está terminado! ⛄ $_temp0 hasta ahora';
  }

  @override
  String snowmanToday(String names) {
    return 'Rodaron hoy: $names';
  }

  @override
  String get snowmanNobodyToday => 'Nadie la ha rodado hoy todavía';

  @override
  String get snowmanRoll => 'Rodar la bola';

  @override
  String get snowmanRolled => 'Ya la rodaste hoy · Vuelve mañana';

  @override
  String get snowmanNeedHouse => 'Múdate para ayudar a rodarla';

  @override
  String get snowmanFailed =>
      'No se pudo rodar la bola. Inténtalo de nuevo en un momento.';

  @override
  String snowmanMapLabel(int count) {
    return 'Muñeco de nieve (rodado $count veces)';
  }

  @override
  String get coachCreate => 'Toca aquí para crear nuestro pueblo';

  @override
  String get coachClaim => 'Toca aquí para construir tu casa en el pueblo';

  @override
  String get coachInvite => 'Toca aquí para enviar el enlace de invitación';

  @override
  String get coachFrame =>
      'Toca la casa que brilla. Se abrirá la foto y el mensaje';

  @override
  String get coachSkip => 'Omitir';
}
