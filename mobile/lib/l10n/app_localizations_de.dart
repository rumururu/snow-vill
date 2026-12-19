// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => 'Ein Winterdorf,\ndas du mit Freunden baust';

  @override
  String get createVillage => 'Dorf gründen';

  @override
  String get openByLink => 'Einladungslink öffnen';

  @override
  String get myVillages => 'Meine Dörfer';

  @override
  String get noVillages =>
      'Noch keine Dörfer. Gründe eins oder öffne den Einladungslink eines Freundes.';

  @override
  String get privacyPolicy => 'Datenschutzerklärung';

  @override
  String get createHeading => 'Wie soll dein Dorf heißen?';

  @override
  String get villageNameHint => 'z. B. Schneeflockendorf';

  @override
  String get createCapacity => 'Bis zu 6 Freunde ziehen kostenlos ein.';

  @override
  String get createButton => 'Dorf gründen';

  @override
  String get creating => 'Wird erstellt…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return 'Noch $count frei';
  }

  @override
  String get villageComplete => 'Dorf komplett';

  @override
  String get makeMyHouse => 'Mein Haus bauen';

  @override
  String get myHouse => 'Mein Haus';

  @override
  String get invite => 'Freunde einladen';

  @override
  String get deleteVillage => 'Dorf löschen';

  @override
  String get deleteConfirmTitle => 'Dieses Dorf löschen?';

  @override
  String deleteConfirmBody(int count) {
    return 'Alle Häuser ($count), Fotos und Nachrichten werden endgültig gelöscht.';
  }

  @override
  String get deleteButton => 'Dorf und alle Häuser löschen';

  @override
  String get loadFailed => 'Dorf konnte nicht geladen werden';

  @override
  String get retry => 'Erneut versuchen';

  @override
  String get notFoundTitle => 'Dorf nicht gefunden';

  @override
  String get notFoundBody =>
      'Der Link ist evtl. falsch oder das Dorf wurde gelöscht.';

  @override
  String claimTitle(int slot) {
    return 'Auf Grundstück $slot bauen';
  }

  @override
  String get firstHouseIntro =>
      'Dein Dorf ist bereit! Baust du das erste Haus?';

  @override
  String get nickname => 'Spitzname';

  @override
  String get nicknameHint => 'Ein Name, den deine Freunde erkennen';

  @override
  String get houseStyle => 'Hausart';

  @override
  String get photo => 'Foto';

  @override
  String get optional => '(optional)';

  @override
  String get choosePhoto => 'Foto wählen';

  @override
  String get changePhoto => 'Foto ändern';

  @override
  String get addPhoto => 'Foto hinzufügen';

  @override
  String get removePhoto => 'Foto entfernen';

  @override
  String get message => 'Nachricht';

  @override
  String get messageHint => 'Ein Gruß an deine Nachbarn';

  @override
  String get visibilityNote =>
      'Spitzname, Nachricht und Foto sieht jeder, der den Link zu diesem Dorf hat.';

  @override
  String get submitHouse => 'Mein Haus fertigstellen';

  @override
  String get submitting => 'Wird gebaut…';

  @override
  String moveToSlot(int slot) {
    return 'Auf freies Grundstück $slot umziehen';
  }

  @override
  String frameTitle(String name) {
    return 'Das kleine Haus von $name';
  }

  @override
  String get noMessage => 'Keine Nachricht.';

  @override
  String joinedOn(String date) {
    return 'Eingezogen am $date';
  }

  @override
  String get report => 'Unangemessenen Inhalt melden';

  @override
  String get reported => 'Meldung erhalten. Wir prüfen sie.';

  @override
  String get removeMine => 'Mein Haus räumen';

  @override
  String get removeAsOwner => 'Haus als Dorfgründer räumen';

  @override
  String get removeConfirm =>
      'Dieses Haus räumen? Foto und Nachricht werden gelöscht.';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get removeButton => 'Haus räumen';

  @override
  String get photoLoadFailed => 'Foto konnte nicht geladen werden.';

  @override
  String get inviteTitle => 'Freunde einladen';

  @override
  String inviteBody(int count) {
    return 'Freie Häuser: $count.';
  }

  @override
  String get copyLink => 'Link kopieren';

  @override
  String get linkCopied => 'Einladungslink kopiert.';

  @override
  String get shareLink => 'Teilen';

  @override
  String get inviteNote => 'Teile ihn nur mit Leuten, denen du vertraust.';

  @override
  String shareText(String url) {
    return 'Bau ein Haus in unserem Winterdorf! $url';
  }

  @override
  String litUp(String name) {
    return 'Bei $name brennt jetzt Licht!';
  }

  @override
  String get photoFailedAfterClaim =>
      'Dein Haus steht, aber das Foto konnte nicht hochgeladen werden. Tippe auf dein Haus, um es erneut zu versuchen.';

  @override
  String get alreadyHaveHouse => 'Du hast hier schon ein Haus.';

  @override
  String houseRemoved(String name) {
    return 'Das Haus von $name wurde geräumt.';
  }

  @override
  String get openLinkTitle => 'Einladungslink öffnen';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => 'Öffnen';

  @override
  String get linkInvalid => 'Bitte prüfe den Einladungslink.';

  @override
  String get nameRequired => 'Gib einen Dorfnamen ein.';

  @override
  String get nameTooLong => 'Höchstens 20 Zeichen.';

  @override
  String get nicknameRequired => 'Gib einen Spitznamen ein.';

  @override
  String get nicknameTooLong => 'Höchstens 10 Zeichen.';

  @override
  String get messageTooLong => 'Höchstens 60 Zeichen.';

  @override
  String get errRateLimited =>
      'Zu viele Anfragen. Versuch es gleich noch einmal.';

  @override
  String get errNetwork =>
      'Du bist offline. Prüfe deine Verbindung und versuch es erneut.';

  @override
  String get errForbidden => 'Dazu fehlt dir die Berechtigung.';

  @override
  String get errPhotoTooLarge => 'Das Foto ist zu groß.';

  @override
  String get errPhotoUnsupported => 'Fotoformat wird nicht unterstützt.';

  @override
  String get errNotFound => 'Nicht gefunden.';

  @override
  String get errServer =>
      'Etwas ist schiefgelaufen. Versuch es gleich noch einmal.';

  @override
  String get errSlotTaken =>
      'Jemand hat sich dieses Grundstück gerade geschnappt. Dein Entwurf bleibt erhalten – wähle ein anderes freies Grundstück.';

  @override
  String get errVillageFull =>
      'Alle offenen Grundstücke sind belegt. Vergrößere das Dorf oder gründe ein neues.';

  @override
  String get errAlreadyJoined =>
      'Dieses Gerät hat in diesem Dorf schon ein Haus.';

  @override
  String get errNoServer => 'Kein Server konfiguriert (Entwickler-Build).';

  @override
  String milestoneHint(int remaining, String reward) {
    return 'Fehlende Freunde bis „$reward“: $remaining 🎁';
  }

  @override
  String get decorAurora => 'Polarlichthimmel';

  @override
  String get growBig => 'Dorf vergrößern';

  @override
  String get useCredit => 'Vorhandenen Pass nutzen';

  @override
  String get upgradeWaiting => 'Kauf wird bestätigt…';

  @override
  String get purchasePendingApproval =>
      'Zahlung wartet auf Freigabe. Dein Pass wird nach der Freigabe automatisch hinzugefügt.';

  @override
  String get purchaseWillArrive =>
      'Sobald die Zahlung bestätigt ist, wird dein Pass automatisch hinzugefügt. Du kannst es auch erneut versuchen.';

  @override
  String get purchasePassArrived =>
      'Deine Zahlung wurde freigegeben und dein Pass ist da. Nutze ihn unter „Dorf vergrößern“.';

  @override
  String get restorePurchases => 'Käufe wiederherstellen';

  @override
  String get restored => 'Käufe wiederhergestellt.';

  @override
  String get purchasesUnavailable => 'Käufe bald verfügbar';

  @override
  String get errNoCredit => 'Kein Pass verfügbar.';

  @override
  String get errAlreadyBig =>
      'Dieses Dorf hat bereits die maximale Größe (60 Häuser).';

  @override
  String get errPurchaseFailed =>
      'Der Kauf wurde nicht abgeschlossen. Bitte versuch es erneut.';

  @override
  String get doorDirection => 'Türrichtung';

  @override
  String get dirFrontLeft => 'Vorne links';

  @override
  String get dirFrontRight => 'Vorne rechts';

  @override
  String get dirBackRight => 'Hinten rechts';

  @override
  String get dirBackLeft => 'Hinten links';

  @override
  String get dirTowardCentre => 'Zur Mitte';

  @override
  String districtOpened(String name) {
    return '3 neue Grundstücke in der $name geöffnet!';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (noch geschlossen) · durch Vergrößern öffnen';
  }

  @override
  String get pickDistrict => 'Welche Gasse öffnen?';

  @override
  String get districtHalf => 'Halb offen';

  @override
  String buyDistrict(String price) {
    return 'Für $price vergrößern';
  }

  @override
  String maxVillage(int max) {
    return 'Bereits das größte Dorf ($max)';
  }

  @override
  String get editLook => '🎨 Gestalten';

  @override
  String get editLookMenu => 'Dorf gestalten (Wege & Deko)';

  @override
  String get pathStyleTitle => 'Weg';

  @override
  String get pathDirt => 'Erde';

  @override
  String get pathStones => 'Trittsteine';

  @override
  String get pathBrick => 'Backstein';

  @override
  String get pathSnow => 'Schnee';

  @override
  String get lookHint =>
      'Zieh am Kreis unter einer Deko, um sie zu verschieben.';

  @override
  String get resetDecor => 'Deko zurücksetzen';

  @override
  String get saveLook => 'Speichern';

  @override
  String get savingLook => 'Wird gespeichert…';

  @override
  String get lookSaved => 'Dorfgestaltung gespeichert.';

  @override
  String itemsTitle(int count, int max) {
    return 'Deko $count/$max';
  }

  @override
  String get removeItem => '✕ Entfernen';

  @override
  String get itemsFull =>
      'Alle Deko-Teile sind platziert. Entferne eins, um ein neues hinzuzufügen.';

  @override
  String get itemNoRoom =>
      'Kein Platz mehr. Verschiebe eine Dekoration, um Platz zu schaffen.';

  @override
  String get itemLamp => 'Laterne';

  @override
  String get itemBench => 'Bank';

  @override
  String get itemSled => 'Schlitten';

  @override
  String get itemSnowmanLantern => 'Schneemann-Laterne';

  @override
  String get itemBush => 'Busch';

  @override
  String get itemSignpost => 'Wegweiser';

  @override
  String get itemFir => 'Kleine Tanne';

  @override
  String get itemPines => 'Tannengruppe';

  @override
  String get itemRock => 'Felsen';

  @override
  String get signIn => 'Anmelden';

  @override
  String get continueWithGoogle => 'Weiter mit Google';

  @override
  String get continueWithApple => 'Weiter mit Apple';

  @override
  String get signOut => 'Abmelden';

  @override
  String get deleteAccount => 'Konto löschen';

  @override
  String get deleteAccountTitle => 'Konto löschen?';

  @override
  String get deleteAccountBody =>
      'Deine Dörfer, Häuser und Fotos werden alle gelöscht. Das kann nicht rückgängig gemacht werden.';

  @override
  String get deleteAccountButton => 'Löschen';

  @override
  String get accountDeleted => 'Dein Konto wurde gelöscht.';

  @override
  String get errSignIn => 'Anmeldung fehlgeschlagen. Bitte versuche es erneut.';

  @override
  String get privateVillage => 'Privates Dorf';

  @override
  String get members => 'Mitglieder';

  @override
  String get requestJoin => 'Beitritt anfragen';

  @override
  String get joinPending => 'Wartet auf Bestätigung';

  @override
  String get approve => 'Annehmen';

  @override
  String get decline => 'Ablehnen';

  @override
  String get removeMember => 'Entfernen';

  @override
  String get noMembers => 'Noch niemand';

  @override
  String get block => 'Blockieren';

  @override
  String get unblock => 'Blockierung aufheben';

  @override
  String get blockedHouse => 'Blockiertes Haus';

  @override
  String get newVillageWithFriends =>
      'Mit anderen Freunden ein neues Dorf erstellen';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Nachbarn sind eingezogen!',
      one: 'Ein neuer Nachbar ist eingezogen!',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => 'Dein schönster Moment in diesem Jahr?';

  @override
  String get messagePrompt2 =>
      'Was möchtest du nächstes Jahr gemeinsam machen?';

  @override
  String get messagePrompt3 => 'Was hat dich dieses Jahr zum Lächeln gebracht?';

  @override
  String get giftsTitle => 'Geschenke';

  @override
  String get giveGift => 'Ein Geschenk vor diese Tür legen';

  @override
  String get giftSnowman => 'Schneemann';

  @override
  String get giftGift => 'Geschenk';

  @override
  String get giftCocoa => 'Kakao';

  @override
  String get giftStar => 'Stern';

  @override
  String giftSent(String name) {
    return 'Vor die Tür von $name gelegt!';
  }

  @override
  String get giftNeedHouse =>
      'Bau zuerst dein eigenes Haus, dann kannst du Nachbarn Geschenke dalassen.';

  @override
  String get seatTitle => 'Einen Platz für Freunde freihalten';

  @override
  String get seatLead =>
      'Gibt es jemanden, der unbedingt dabei sein soll? Gib den Namen ein, um ein freies Grundstück freizuhalten und einen Link nur für diese Person zu erstellen.';

  @override
  String get seatName => 'Name';

  @override
  String get seatNamePlaceholder => 'z. B. Himmel';

  @override
  String get seatReserve => 'Platz freihalten';

  @override
  String get seatCopyLink => 'Link kopieren';

  @override
  String get seatRelease => 'Freigeben';

  @override
  String seatCopied(String name) {
    return 'Link für $name kopiert. Schick ihn weiter.';
  }

  @override
  String get seatNoFree =>
      'Es gibt kein freies Grundstück mehr zum Freihalten.';

  @override
  String seatChip(String name) {
    return 'Platz für $name';
  }

  @override
  String seatReservedFor(String name) {
    return 'Dieses Grundstück ist für $name freigehalten. Bitte wähle ein anderes.';
  }

  @override
  String seatWelcome(String name) {
    return 'Wir haben dir einen Platz freigehalten, $name! Den Namen kannst du ändern.';
  }

  @override
  String get seatGone =>
      'Der freigehaltene Platz ist nicht mehr da. Bau bitte auf einem anderen freien Grundstück.';

  @override
  String get seatFailed =>
      'Der Platz konnte nicht freigehalten werden. Bitte versuch es gleich noch einmal.';

  @override
  String get seatSlotTaken =>
      'Gerade ist ein anderer Freund auf dieses Grundstück gezogen.';

  @override
  String seatShareText(String name) {
    return '$name, ich hab dir in unserem Winterdorf einen Platz freigehalten ❄️ Komm und bau dein Haus!';
  }

  @override
  String get errSeatReserved =>
      'Dieses Grundstück ist für jemand anderen freigehalten. Bitte wähle ein anderes.';

  @override
  String get weatherLight =>
      'Heute fliegen ein paar Flocken über unser Dorf ❄️';

  @override
  String get weatherSteady => 'Heute schneit es leise in unserem Dorf ❄️';

  @override
  String get weatherHeavy => 'Heute fallen dicke Flocken in unserem Dorf ❄️';

  @override
  String get newsSince => 'Seit deinem letzten Besuch';

  @override
  String newsJoinedOne(String name) {
    return '$name ist eingezogen';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a und $b sind eingezogen';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name und $count weitere sind eingezogen',
      one: '$name und $count weitere Person sind eingezogen',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count neue Geschenke vor deiner Tür',
      one: '$count neues Geschenk vor deiner Tür',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => 'Heute freigehalten';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Noch nicht da · wartet seit $count Tagen',
      one: 'Noch nicht da · wartet seit $count Tag',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'Erneut senden';

  @override
  String get eventSnow => 'Schnee rieseln lassen';

  @override
  String get eventNightOn => 'Tiefe Nacht';

  @override
  String get eventNightOff => 'Zurück zum Abend';

  @override
  String get eventBell => 'Glocke läuten';

  @override
  String get eventFireworks => 'Feuerwerk';

  @override
  String get knockButton => 'Klopf, klopf';

  @override
  String get knockBubble => 'Klopf, klopf!';

  @override
  String get snowmanTitle => 'Der Dorf-Schneemann';

  @override
  String get snowmanLead =>
      'Alle Bewohner können die Schneekugel einmal am Tag rollen. Je öfter sie rollt, desto größer wird sie, und sie bekommt Hut, Nase und Schal.';

  @override
  String snowmanProgress(int count, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mal gerollt',
      one: '$count Mal gerollt',
    );
    return '$_temp0 · noch $left bis fertig';
  }

  @override
  String snowmanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Mal gerollt',
      one: '$count Mal gerollt',
    );
    return 'Der Schneemann ist fertig! ⛄ Bisher $_temp0';
  }

  @override
  String snowmanToday(String names) {
    return 'Heute gerollt: $names';
  }

  @override
  String get snowmanNobodyToday => 'Heute hat noch niemand gerollt';

  @override
  String get snowmanRoll => 'Schneekugel rollen';

  @override
  String get snowmanRolled => 'Heute schon gerollt · Komm morgen wieder';

  @override
  String get snowmanNeedHouse => 'Zieh ein, um mitzurollen';

  @override
  String get snowmanFailed =>
      'Die Kugel konnte nicht gerollt werden. Bitte gleich noch einmal versuchen.';

  @override
  String snowmanMapLabel(int count) {
    return 'Schneemann ($count Mal gerollt)';
  }

  @override
  String get coachCreate => 'Tippe hier, um euer Dorf zu erstellen';

  @override
  String get coachClaim => 'Tippe hier, um dein Haus zu bauen';

  @override
  String get coachInvite => 'Tippe hier, um Freunde einzuladen';

  @override
  String get coachFrame =>
      'Tippe auf das leuchtende Haus. Foto und Nachricht öffnen sich';

  @override
  String get coachSkip => 'Überspringen';
}
