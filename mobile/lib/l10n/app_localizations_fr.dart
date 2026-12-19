// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => 'Un village d\'hiver\nà bâtir entre amis';

  @override
  String get createVillage => 'Créer un village';

  @override
  String get openByLink => 'Ouvrir un lien d\'invitation';

  @override
  String get myVillages => 'Mes villages';

  @override
  String get noVillages =>
      'Pas encore de village. Crées-en un ou ouvre le lien d\'invitation d\'un ami.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get createHeading => 'Comment s\'appelle ton village ?';

  @override
  String get villageNameHint => 'ex. Village des Flocons';

  @override
  String get createCapacity => 'Jusqu\'à 6 amis emménagent gratuitement.';

  @override
  String get createButton => 'Créer le village';

  @override
  String get creating => 'Création…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return 'Places libres : $count';
  }

  @override
  String get villageComplete => 'Village complet';

  @override
  String get makeMyHouse => 'Bâtir ma maison';

  @override
  String get myHouse => 'Ma maison';

  @override
  String get invite => 'Inviter des amis';

  @override
  String get deleteVillage => 'Supprimer le village';

  @override
  String get deleteConfirmTitle => 'Supprimer ce village ?';

  @override
  String deleteConfirmBody(int count) {
    return 'Tout sera supprimé définitivement : maisons ($count), photos et messages.';
  }

  @override
  String get deleteButton => 'Supprimer le village et ses maisons';

  @override
  String get loadFailed => 'Impossible de charger le village';

  @override
  String get retry => 'Réessayer';

  @override
  String get notFoundTitle => 'Village introuvable';

  @override
  String get notFoundBody =>
      'Le lien est peut-être erroné ou le village a été supprimé.';

  @override
  String claimTitle(int slot) {
    return 'Construire sur le terrain $slot';
  }

  @override
  String get firstHouseIntro =>
      'Ton village est prêt ! On construit la première maison ?';

  @override
  String get nickname => 'Pseudo';

  @override
  String get nicknameHint => 'Un nom que tes amis reconnaîtront';

  @override
  String get houseStyle => 'Type de maison';

  @override
  String get photo => 'Photo';

  @override
  String get optional => '(facultatif)';

  @override
  String get choosePhoto => 'Choisir une photo';

  @override
  String get changePhoto => 'Changer la photo';

  @override
  String get addPhoto => 'Ajouter une photo';

  @override
  String get removePhoto => 'Retirer la photo';

  @override
  String get message => 'Message';

  @override
  String get messageHint => 'Un petit mot pour tes voisins';

  @override
  String get visibilityNote =>
      'Ton pseudo, ton message et ta photo sont visibles par toute personne ayant le lien du village.';

  @override
  String get submitHouse => 'Terminer ma maison';

  @override
  String get submitting => 'Construction…';

  @override
  String moveToSlot(int slot) {
    return 'Déménager sur le terrain libre $slot';
  }

  @override
  String frameTitle(String name) {
    return 'La petite maison de $name';
  }

  @override
  String get noMessage => 'Aucun message.';

  @override
  String joinedOn(String date) {
    return 'Ici depuis le $date';
  }

  @override
  String get report => 'Signaler un contenu inapproprié';

  @override
  String get reported => 'Signalement reçu. Nous allons l\'examiner.';

  @override
  String get removeMine => 'Vider ma maison';

  @override
  String get removeAsOwner => 'Vider cette maison (créateur)';

  @override
  String get removeConfirm =>
      'Vider cette maison ? Sa photo et son message seront supprimés.';

  @override
  String get cancel => 'Annuler';

  @override
  String get removeButton => 'Vider la maison';

  @override
  String get photoLoadFailed => 'Impossible de charger la photo.';

  @override
  String get inviteTitle => 'Inviter des amis';

  @override
  String inviteBody(int count) {
    return 'Maisons libres : $count.';
  }

  @override
  String get copyLink => 'Copier le lien';

  @override
  String get linkCopied => 'Lien d\'invitation copié.';

  @override
  String get shareLink => 'Partager';

  @override
  String get inviteNote => 'Ne le partage qu\'avec des gens de confiance.';

  @override
  String shareText(String url) {
    return 'Construis une maison dans notre village d\'hiver ! $url';
  }

  @override
  String litUp(String name) {
    return 'La maison de $name s\'est allumée !';
  }

  @override
  String get photoFailedAfterClaim =>
      'Ta maison est construite, mais la photo n\'a pas pu être envoyée. Touche ta maison pour réessayer.';

  @override
  String get alreadyHaveHouse => 'Tu as déjà une maison ici.';

  @override
  String houseRemoved(String name) {
    return 'La maison de $name a été vidée.';
  }

  @override
  String get openLinkTitle => 'Ouvrir un lien d\'invitation';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => 'Ouvrir';

  @override
  String get linkInvalid => 'Vérifie le lien d\'invitation.';

  @override
  String get nameRequired => 'Saisis un nom de village.';

  @override
  String get nameTooLong => '20 caractères maximum.';

  @override
  String get nicknameRequired => 'Saisis un pseudo.';

  @override
  String get nicknameTooLong => '10 caractères maximum.';

  @override
  String get messageTooLong => '60 caractères maximum.';

  @override
  String get errRateLimited => 'Trop de demandes. Réessaie dans un instant.';

  @override
  String get errNetwork =>
      'Tu es hors ligne. Vérifie ta connexion et réessaie.';

  @override
  String get errForbidden => 'Tu n\'as pas l\'autorisation de faire cela.';

  @override
  String get errPhotoTooLarge => 'La photo est trop lourde.';

  @override
  String get errPhotoUnsupported => 'Format de photo non pris en charge.';

  @override
  String get errNotFound => 'Introuvable.';

  @override
  String get errServer => 'Un problème est survenu. Réessaie dans un instant.';

  @override
  String get errSlotTaken =>
      'Quelqu\'un vient de prendre ce terrain. Ton brouillon est conservé : choisis un autre terrain libre.';

  @override
  String get errVillageFull =>
      'Tous les terrains ouverts sont pris. Agrandis le village ou crées-en un nouveau.';

  @override
  String get errAlreadyJoined =>
      'Cet appareil a déjà une maison dans ce village.';

  @override
  String get errNoServer =>
      'Aucun serveur configuré (version de développement).';

  @override
  String milestoneHint(int remaining, String reward) {
    return 'Encore $remaining ami(s) pour débloquer « $reward » 🎁';
  }

  @override
  String get decorAurora => 'Ciel d\'aurore boréale';

  @override
  String get growBig => 'Agrandir le village';

  @override
  String get useCredit => 'Utiliser un de tes pass';

  @override
  String get upgradeWaiting => 'Confirmation de l\'achat…';

  @override
  String get purchasePendingApproval =>
      'Paiement en attente d\'approbation. Ton pass sera ajouté automatiquement une fois approuvé.';

  @override
  String get purchaseWillArrive =>
      'Dès que le paiement est confirmé, ton pass est ajouté automatiquement. Tu peux aussi réessayer.';

  @override
  String get purchasePassArrived =>
      'Ton paiement est approuvé et ton pass est arrivé. Utilise-le dans « Agrandir le village ».';

  @override
  String get restorePurchases => 'Restaurer les achats';

  @override
  String get restored => 'Achats restaurés.';

  @override
  String get purchasesUnavailable => 'Achats bientôt disponibles';

  @override
  String get errNoCredit => 'Aucun pass disponible.';

  @override
  String get errAlreadyBig =>
      'Ce village est déjà à sa taille maximale (60 maisons).';

  @override
  String get errPurchaseFailed => 'L\'achat n\'a pas abouti. Réessaie.';

  @override
  String get doorDirection => 'Orientation de la porte';

  @override
  String get dirFrontLeft => 'Avant gauche';

  @override
  String get dirFrontRight => 'Avant droite';

  @override
  String get dirBackRight => 'Arrière droite';

  @override
  String get dirBackLeft => 'Arrière gauche';

  @override
  String get dirTowardCentre => 'Vers le centre';

  @override
  String districtOpened(String name) {
    return '3 nouveaux terrains ouverts : $name !';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (pas encore ouverte) · ouvre-la en agrandissant le village';
  }

  @override
  String get pickDistrict => 'Quelle rue ouvrir ?';

  @override
  String get districtHalf => 'À moitié ouverte';

  @override
  String buyDistrict(String price) {
    return 'Agrandir pour $price';
  }

  @override
  String maxVillage(int max) {
    return 'Déjà le plus grand village ($max)';
  }

  @override
  String get editLook => '🎨 Décorer';

  @override
  String get editLookMenu => 'Décorer (chemins et décorations)';

  @override
  String get pathStyleTitle => 'Chemin';

  @override
  String get pathDirt => 'Terre';

  @override
  String get pathStones => 'Pas japonais';

  @override
  String get pathBrick => 'Briques';

  @override
  String get pathSnow => 'Neige';

  @override
  String get lookHint =>
      'Fais glisser l\'anneau sous une décoration pour la déplacer.';

  @override
  String get resetDecor => 'Réinitialiser les décorations';

  @override
  String get saveLook => 'Enregistrer';

  @override
  String get savingLook => 'Enregistrement…';

  @override
  String get lookSaved => 'Décoration du village enregistrée.';

  @override
  String itemsTitle(int count, int max) {
    return 'Objets $count/$max';
  }

  @override
  String get removeItem => '✕ Retirer';

  @override
  String get itemsFull =>
      'Tous les objets sont placés. Retirez-en un pour en ajouter un autre.';

  @override
  String get itemNoRoom =>
      'Plus de place. Déplacez une décoration pour faire de la place.';

  @override
  String get itemLamp => 'Lampadaire';

  @override
  String get itemBench => 'Banc';

  @override
  String get itemSled => 'Luge';

  @override
  String get itemSnowmanLantern => 'Lanterne bonhomme de neige';

  @override
  String get itemBush => 'Buisson';

  @override
  String get itemSignpost => 'Panneau';

  @override
  String get itemFir => 'Petit sapin';

  @override
  String get itemPines => 'Bosquet de sapins';

  @override
  String get itemRock => 'Rocher';

  @override
  String get signIn => 'Se connecter';

  @override
  String get continueWithGoogle => 'Continuer avec Google';

  @override
  String get continueWithApple => 'Continuer avec Apple';

  @override
  String get signOut => 'Se déconnecter';

  @override
  String get deleteAccount => 'Supprimer le compte';

  @override
  String get deleteAccountTitle => 'Supprimer votre compte ?';

  @override
  String get deleteAccountBody =>
      'Vos villages, maisons et photos seront tous supprimés. C\'est définitif.';

  @override
  String get deleteAccountButton => 'Supprimer';

  @override
  String get accountDeleted => 'Votre compte a été supprimé.';

  @override
  String get errSignIn => 'Connexion impossible. Réessayez.';

  @override
  String get privateVillage => 'Village privé';

  @override
  String get members => 'Membres';

  @override
  String get requestJoin => 'Demander à rejoindre';

  @override
  String get joinPending => 'En attente d\'approbation';

  @override
  String get approve => 'Accepter';

  @override
  String get decline => 'Refuser';

  @override
  String get removeMember => 'Retirer';

  @override
  String get noMembers => 'Personne pour l\'instant';

  @override
  String get block => 'Bloquer';

  @override
  String get unblock => 'Débloquer';

  @override
  String get blockedHouse => 'Maison bloquée';

  @override
  String get newVillageWithFriends =>
      'Créer un nouveau village avec d’autres amis';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux voisins ont emménagé !',
      one: 'Un nouveau voisin a emménagé !',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => 'Ton plus beau moment de l’année ?';

  @override
  String get messagePrompt2 => 'Une chose à faire ensemble l’an prochain ?';

  @override
  String get messagePrompt3 => 'Une chose qui t’a fait sourire cette année ?';

  @override
  String get giftsTitle => 'Cadeaux';

  @override
  String get giveGift => 'Déposer un cadeau devant cette porte';

  @override
  String get giftSnowman => 'Bonhomme de neige';

  @override
  String get giftGift => 'Cadeau';

  @override
  String get giftCocoa => 'Chocolat';

  @override
  String get giftStar => 'Étoile';

  @override
  String giftSent(String name) {
    return 'Déposé devant la porte de $name !';
  }

  @override
  String get giftNeedHouse =>
      'Construis d’abord ta maison pour laisser des cadeaux à tes voisins.';

  @override
  String get seatTitle => 'Garder une place pour un ami';

  @override
  String get seatLead =>
      'Quelqu\'un que vous voulez vraiment voir ici ? Entrez son nom pour lui garder un terrain libre et obtenir un lien rien que pour lui.';

  @override
  String get seatName => 'Prénom de l\'ami';

  @override
  String get seatNamePlaceholder => 'ex. Ciel';

  @override
  String get seatReserve => 'Garder la place';

  @override
  String get seatCopyLink => 'Copier le lien';

  @override
  String get seatRelease => 'Libérer';

  @override
  String seatCopied(String name) {
    return 'Lien de $name copié. Envoyez-le-lui.';
  }

  @override
  String get seatNoFree => 'Il n\'y a plus de terrain libre à garder.';

  @override
  String seatChip(String name) {
    return 'Place de $name';
  }

  @override
  String seatReservedFor(String name) {
    return 'Ce terrain est gardé pour $name. Choisissez un autre terrain libre.';
  }

  @override
  String seatWelcome(String name) {
    return 'On t\'a gardé une place, $name ! Tu peux changer le prénom.';
  }

  @override
  String get seatGone =>
      'La place gardée pour vous n\'existe plus. Construisez sur un autre terrain libre.';

  @override
  String get seatFailed =>
      'Impossible de garder la place. Réessayez dans un instant.';

  @override
  String get seatSlotTaken => 'Un autre ami vient d\'emménager sur ce terrain.';

  @override
  String seatShareText(String name) {
    return '$name, je t\'ai gardé une place dans notre village d\'hiver ❄️ Viens construire ta maison !';
  }

  @override
  String get errSeatReserved =>
      'Ce terrain est gardé pour un autre ami. Choisissez-en un autre.';

  @override
  String get weatherLight =>
      'Quelques flocons volent sur notre village aujourd\'hui ❄️';

  @override
  String get weatherSteady =>
      'La neige tombe doucement sur notre village aujourd\'hui ❄️';

  @override
  String get weatherHeavy =>
      'De gros flocons tombent sur notre village aujourd\'hui ❄️';

  @override
  String get newsSince => 'Depuis ta dernière visite';

  @override
  String newsJoinedOne(String name) {
    return '$name a emménagé';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a et $b ont emménagé';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name et $count autres ont emménagé',
      one: '$name et $count autre ont emménagé',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count nouveaux cadeaux devant ta porte',
      one: '$count nouveau cadeau devant ta porte',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => 'Gardée aujourd’hui';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Pas encore là · $count jours d’attente',
      one: 'Pas encore là · $count jour d’attente',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'Renvoyer';

  @override
  String get eventSnow => 'Faire neiger';

  @override
  String get eventNightOn => 'Nuit noire';

  @override
  String get eventNightOff => 'Retour au soir';

  @override
  String get eventBell => 'Sonner la cloche';

  @override
  String get eventFireworks => 'Feu d\'artifice';

  @override
  String get knockButton => 'Toc toc';

  @override
  String get knockBubble => 'Toc toc !';

  @override
  String get snowmanTitle => 'Le bonhomme de neige du village';

  @override
  String get snowmanLead =>
      'Chaque habitant peut rouler la boule de neige une fois par jour. Plus elle roule, plus elle grossit, puis gagne un chapeau, un nez et une écharpe.';

  @override
  String snowmanProgress(int count, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Roulée $count fois',
      one: 'Roulée $count fois',
    );
    return '$_temp0 · encore $left pour finir';
  }

  @override
  String snowmanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Roulée $count fois',
      one: 'Roulée $count fois',
    );
    return 'Le bonhomme est terminé ! ⛄ $_temp0 jusqu\'ici';
  }

  @override
  String snowmanToday(String names) {
    return 'Ont roulé aujourd\'hui : $names';
  }

  @override
  String get snowmanNobodyToday =>
      'Personne ne l\'a encore roulée aujourd\'hui';

  @override
  String get snowmanRoll => 'Rouler la boule';

  @override
  String get snowmanRolled =>
      'Vous l\'avez roulée aujourd\'hui · Revenez demain';

  @override
  String get snowmanNeedHouse => 'Emménagez pour aider à la rouler';

  @override
  String get snowmanFailed =>
      'Impossible de rouler la boule. Réessayez dans un instant.';

  @override
  String snowmanMapLabel(int count) {
    return 'Bonhomme de neige (roulé $count fois)';
  }

  @override
  String get coachCreate => 'Touchez ici pour créer votre village';

  @override
  String get coachClaim => 'Touchez ici pour bâtir votre maison';

  @override
  String get coachInvite => 'Touchez ici pour envoyer le lien d\'invitation';

  @override
  String get coachFrame =>
      'Touchez la maison lumineuse pour voir la photo et le message';

  @override
  String get coachSkip => 'Passer';
}
