// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => 'Зимняя деревня,\nкоторую строишь с друзьями';

  @override
  String get createVillage => 'Создать деревню';

  @override
  String get openByLink => 'Открыть ссылку-приглашение';

  @override
  String get myVillages => 'Мои деревни';

  @override
  String get noVillages =>
      'Деревень пока нет. Создай свою или открой приглашение от друга.';

  @override
  String get privacyPolicy => 'Политика конфиденциальности';

  @override
  String get createHeading => 'Как назовём деревню?';

  @override
  String get villageNameHint => 'напр. Снежинкино';

  @override
  String get createCapacity => 'До 6 друзей заселятся бесплатно.';

  @override
  String get createButton => 'Создать деревню';

  @override
  String get creating => 'Создаём…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return 'Свободно мест: $count';
  }

  @override
  String get villageComplete => 'Деревня готова';

  @override
  String get makeMyHouse => 'Построить дом';

  @override
  String get myHouse => 'Мой дом';

  @override
  String get invite => 'Позвать друзей';

  @override
  String get deleteVillage => 'Удалить деревню';

  @override
  String get deleteConfirmTitle => 'Удалить эту деревню?';

  @override
  String deleteConfirmBody(int count) {
    return 'Все дома ($count), фото и сообщения будут удалены навсегда.';
  }

  @override
  String get deleteButton => 'Удалить деревню и все дома';

  @override
  String get loadFailed => 'Не удалось загрузить деревню';

  @override
  String get retry => 'Повторить';

  @override
  String get notFoundTitle => 'Деревня не найдена';

  @override
  String get notFoundBody => 'Возможно, ссылка неверна или деревня удалена.';

  @override
  String claimTitle(int slot) {
    return 'Строим на участке $slot';
  }

  @override
  String get firstHouseIntro => 'Деревня готова! Построим первый дом?';

  @override
  String get nickname => 'Никнейм';

  @override
  String get nicknameHint => 'Имя, по которому тебя узнают друзья';

  @override
  String get houseStyle => 'Тип дома';

  @override
  String get photo => 'Фото';

  @override
  String get optional => '(необязательно)';

  @override
  String get choosePhoto => 'Выбрать фото';

  @override
  String get changePhoto => 'Сменить фото';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get removePhoto => 'Убрать фото';

  @override
  String get message => 'Сообщение';

  @override
  String get messageHint => 'Пара слов соседям по деревне';

  @override
  String get visibilityNote =>
      'Твой никнейм, сообщение и фото видны всем, у кого есть ссылка на эту деревню.';

  @override
  String get submitHouse => 'Достроить дом';

  @override
  String get submitting => 'Строим…';

  @override
  String moveToSlot(int slot) {
    return 'Переехать на свободный участок $slot';
  }

  @override
  String frameTitle(String name) {
    return 'Домик: $name';
  }

  @override
  String get noMessage => 'Сообщения нет.';

  @override
  String joinedOn(String date) {
    return 'Заселение: $date';
  }

  @override
  String get report => 'Пожаловаться на контент';

  @override
  String get reported => 'Жалоба получена. Мы её проверим.';

  @override
  String get removeMine => 'Освободить мой дом';

  @override
  String get removeAsOwner => 'Освободить дом (владелец)';

  @override
  String get removeConfirm =>
      'Освободить этот дом? Фото и сообщение будут удалены.';

  @override
  String get cancel => 'Отмена';

  @override
  String get removeButton => 'Освободить дом';

  @override
  String get photoLoadFailed => 'Не удалось загрузить фото.';

  @override
  String get inviteTitle => 'Позвать друзей';

  @override
  String inviteBody(int count) {
    return 'Свободно домов: $count.';
  }

  @override
  String get copyLink => 'Копировать ссылку';

  @override
  String get linkCopied => 'Ссылка-приглашение скопирована.';

  @override
  String get shareLink => 'Поделиться';

  @override
  String get inviteNote => 'Отправляй её только тем, кому доверяешь.';

  @override
  String shareText(String url) {
    return 'Построй дом в нашей зимней деревне! $url';
  }

  @override
  String litUp(String name) {
    return '$name: в доме зажёгся свет!';
  }

  @override
  String get photoFailedAfterClaim =>
      'Дом построен, но фото не загрузилось. Нажми на свой дом, чтобы попробовать ещё раз.';

  @override
  String get alreadyHaveHouse => 'У тебя уже есть дом в этой деревне.';

  @override
  String houseRemoved(String name) {
    return '$name: дом освобождён.';
  }

  @override
  String get openLinkTitle => 'Открыть ссылку-приглашение';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => 'Открыть';

  @override
  String get linkInvalid => 'Проверь ссылку-приглашение.';

  @override
  String get nameRequired => 'Введи название деревни.';

  @override
  String get nameTooLong => 'Не более 20 символов.';

  @override
  String get nicknameRequired => 'Введи никнейм.';

  @override
  String get nicknameTooLong => 'Не более 10 символов.';

  @override
  String get messageTooLong => 'Не более 60 символов.';

  @override
  String get errRateLimited => 'Слишком много запросов. Попробуй чуть позже.';

  @override
  String get errNetwork => 'Нет соединения. Проверь сеть и попробуй снова.';

  @override
  String get errForbidden => 'У тебя нет прав на это действие.';

  @override
  String get errPhotoTooLarge => 'Фото слишком большое.';

  @override
  String get errPhotoUnsupported => 'Формат фото не поддерживается.';

  @override
  String get errNotFound => 'Не найдено.';

  @override
  String get errServer => 'Что-то пошло не так. Попробуй чуть позже.';

  @override
  String get errSlotTaken =>
      'Этот участок только что заняли. Черновик сохранён — выбери другой свободный участок.';

  @override
  String get errVillageFull =>
      'Все открытые участки заняты. Расширь деревню или создай новую.';

  @override
  String get errAlreadyJoined =>
      'С этого устройства уже построен дом в этой деревне.';

  @override
  String get errNoServer => 'Сервер не настроен (сборка для разработки).';

  @override
  String milestoneHint(int remaining, String reward) {
    return 'До награды «$reward» осталось друзей: $remaining 🎁';
  }

  @override
  String get decorAurora => 'Северное сияние';

  @override
  String get growBig => 'Расширить деревню';

  @override
  String get useCredit => 'Использовать свой пропуск';

  @override
  String get upgradeWaiting => 'Подтверждаем покупку…';

  @override
  String get purchasePendingApproval =>
      'Ожидаем подтверждения оплаты. Пропуск добавится автоматически после подтверждения.';

  @override
  String get purchaseWillArrive =>
      'Когда оплата подтвердится, пропуск добавится автоматически. Можно также попробовать ещё раз.';

  @override
  String get purchasePassArrived =>
      'Оплата подтверждена, пропуск добавлен. Используйте его в разделе «Расширить деревню».';

  @override
  String get restorePurchases => 'Восстановить покупки';

  @override
  String get restored => 'Покупки восстановлены.';

  @override
  String get purchasesUnavailable => 'Покупки скоро появятся';

  @override
  String get errNoCredit => 'Нет доступных пропусков.';

  @override
  String get errAlreadyBig => 'Деревня уже максимального размера (60 домов).';

  @override
  String get errPurchaseFailed => 'Покупка не завершена. Попробуй ещё раз.';

  @override
  String get doorDirection => 'Направление двери';

  @override
  String get dirFrontLeft => 'Спереди слева';

  @override
  String get dirFrontRight => 'Спереди справа';

  @override
  String get dirBackRight => 'Сзади справа';

  @override
  String get dirBackLeft => 'Сзади слева';

  @override
  String get dirTowardCentre => 'К центру';

  @override
  String districtOpened(String name) {
    return '$name: открыто 3 новых участка!';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (ещё закрыт) · открой, расширив деревню';
  }

  @override
  String get pickDistrict => 'Какой переулок открыть?';

  @override
  String get districtHalf => 'Открыт наполовину';

  @override
  String buyDistrict(String price) {
    return 'Расширить за $price';
  }

  @override
  String maxVillage(int max) {
    return 'Это уже самая большая деревня ($max)';
  }

  @override
  String get editLook => '🎨 Украсить';

  @override
  String get editLookMenu => 'Украсить (дорожки и декор)';

  @override
  String get pathStyleTitle => 'Дорожка';

  @override
  String get pathDirt => 'Грунт';

  @override
  String get pathStones => 'Камни';

  @override
  String get pathBrick => 'Кирпич';

  @override
  String get pathSnow => 'Снег';

  @override
  String get lookHint => 'Перетащи кольцо под украшением, чтобы его сдвинуть.';

  @override
  String get resetDecor => 'Сбросить украшения';

  @override
  String get saveLook => 'Сохранить';

  @override
  String get savingLook => 'Сохраняем…';

  @override
  String get lookSaved => 'Оформление деревни сохранено.';

  @override
  String itemsTitle(int count, int max) {
    return 'Украшения $count/$max';
  }

  @override
  String get removeItem => '✕ Убрать';

  @override
  String get itemsFull =>
      'Все украшения расставлены. Уберите одно, чтобы добавить другое.';

  @override
  String get itemNoRoom =>
      'Нет места. Передвиньте украшение, чтобы освободить место.';

  @override
  String get itemLamp => 'Фонарь';

  @override
  String get itemBench => 'Скамейка';

  @override
  String get itemSled => 'Санки';

  @override
  String get itemSnowmanLantern => 'Фонарь-снеговик';

  @override
  String get itemBush => 'Куст';

  @override
  String get itemSignpost => 'Указатель';

  @override
  String get itemFir => 'Маленькая ель';

  @override
  String get itemPines => 'Ельник';

  @override
  String get itemRock => 'Камень';

  @override
  String get signIn => 'Войти';

  @override
  String get continueWithGoogle => 'Продолжить с Google';

  @override
  String get continueWithApple => 'Продолжить с Apple';

  @override
  String get signOut => 'Выйти';

  @override
  String get deleteAccount => 'Удалить аккаунт';

  @override
  String get deleteAccountTitle => 'Удалить аккаунт?';

  @override
  String get deleteAccountBody =>
      'Все ваши деревни, дома и фото будут удалены. Это нельзя отменить.';

  @override
  String get deleteAccountButton => 'Удалить';

  @override
  String get accountDeleted => 'Аккаунт удалён.';

  @override
  String get errSignIn => 'Не удалось войти. Попробуйте ещё раз.';

  @override
  String get privateVillage => 'Закрытая деревня';

  @override
  String get members => 'Участники';

  @override
  String get requestJoin => 'Попроситься в деревню';

  @override
  String get joinPending => 'Ждём одобрения';

  @override
  String get approve => 'Принять';

  @override
  String get decline => 'Отклонить';

  @override
  String get removeMember => 'Удалить из деревни';

  @override
  String get noMembers => 'Пока никого';

  @override
  String get block => 'Заблокировать';

  @override
  String get unblock => 'Разблокировать';

  @override
  String get blockedHouse => 'Заблокированный дом';

  @override
  String get newVillageWithFriends =>
      'Создать новую деревню с другими друзьями';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Заселились $count новых соседей!',
      many: 'Заселились $count новых соседей!',
      few: 'Заселились $count новых соседа!',
      one: 'Заселился $count новый сосед!',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => 'Самый тёплый момент этого года?';

  @override
  String get messagePrompt2 => 'Что хочется сделать вместе в следующем году?';

  @override
  String get messagePrompt3 => 'Что порадовало тебя в этом году?';

  @override
  String get giftsTitle => 'Подарки';

  @override
  String get giveGift => 'Оставить подарок у этой двери';

  @override
  String get giftSnowman => 'Снеговик';

  @override
  String get giftGift => 'Подарок';

  @override
  String get giftCocoa => 'Какао';

  @override
  String get giftStar => 'Звезда';

  @override
  String giftSent(String name) {
    return 'Оставлено у двери $name!';
  }

  @override
  String get giftNeedHouse =>
      'Сначала постройте свой дом, чтобы оставлять подарки соседям.';

  @override
  String get seatTitle => 'Оставить место для друга';

  @override
  String get seatLead =>
      'Хотите, чтобы кто-то обязательно пришёл? Впишите имя — мы оставим для него пустой участок и сделаем ссылку только для него.';

  @override
  String get seatName => 'Имя друга';

  @override
  String get seatNamePlaceholder => 'например, Небо';

  @override
  String get seatReserve => 'Оставить место';

  @override
  String get seatCopyLink => 'Копировать ссылку';

  @override
  String get seatRelease => 'Освободить';

  @override
  String seatCopied(String name) {
    return 'Ссылка для $name скопирована. Отправьте её.';
  }

  @override
  String get seatNoFree => 'Свободных участков, чтобы оставить, нет.';

  @override
  String seatChip(String name) {
    return 'Место $name';
  }

  @override
  String seatReservedFor(String name) {
    return 'Этот участок оставлен для $name. Выберите другой свободный участок.';
  }

  @override
  String seatWelcome(String name) {
    return '$name, мы оставили для тебя место! Имя можно изменить.';
  }

  @override
  String get seatGone =>
      'Оставленного для вас места больше нет. Постройте дом на другом свободном участке.';

  @override
  String get seatFailed =>
      'Не удалось оставить место. Попробуйте ещё раз чуть позже.';

  @override
  String get seatSlotTaken => 'На этот участок только что заехал другой друг.';

  @override
  String seatShareText(String name) {
    return '$name, я оставил(а) тебе место в нашей зимней деревне ❄️ Приходи строить дом!';
  }

  @override
  String get errSeatReserved =>
      'Этот участок оставлен для другого друга. Выберите другой.';

  @override
  String get weatherLight => 'Сегодня в нашей деревне летят снежинки ❄️';

  @override
  String get weatherSteady => 'Сегодня в нашей деревне тихо идёт снег ❄️';

  @override
  String get weatherHeavy => 'Сегодня в нашей деревне валит пушистый снег ❄️';

  @override
  String get newsSince => 'С вашего прошлого визита';

  @override
  String newsJoinedOne(String name) {
    return '$name заселился';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a и $b заселились';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name и ещё $count человека заселились',
      many: '$name и ещё $count человек заселились',
      few: '$name и ещё $count человека заселились',
      one: '$name и ещё $count человек заселились',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count новых подарка у вашей двери',
      many: '$count новых подарков у вашей двери',
      few: '$count новых подарка у вашей двери',
      one: '$count новый подарок у вашей двери',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => 'Место придержано сегодня';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Ещё не пришёл · ждём $count дня',
      many: 'Ещё не пришёл · ждём $count дней',
      few: 'Ещё не пришёл · ждём $count дня',
      one: 'Ещё не пришёл · ждём $count день',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'Отправить снова';

  @override
  String get eventSnow => 'Пусть идёт снег';

  @override
  String get eventNightOn => 'Глубокая ночь';

  @override
  String get eventNightOff => 'Вернуть вечер';

  @override
  String get eventBell => 'Позвонить в колокол';

  @override
  String get eventFireworks => 'Фейерверк';

  @override
  String get knockButton => 'Тук-тук';

  @override
  String get knockBubble => 'Тук-тук!';

  @override
  String get snowmanTitle => 'Общий снеговик деревни';

  @override
  String get snowmanLead =>
      'Каждый житель может катить снежный ком раз в день. Чем больше катят, тем он больше, а потом у него появляются шляпа, нос и шарф.';

  @override
  String snowmanProgress(int count, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Покатили $count раза',
      many: 'Покатили $count раз',
      few: 'Покатили $count раза',
      one: 'Покатили $count раз',
    );
    return '$_temp0 · до конца ещё $left';
  }

  @override
  String snowmanDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Покатили $count раза',
      many: 'Покатили $count раз',
      few: 'Покатили $count раза',
      one: 'Покатили $count раз',
    );
    return 'Снеговик готов! ⛄ $_temp0';
  }

  @override
  String snowmanToday(String names) {
    return 'Сегодня катили: $names';
  }

  @override
  String get snowmanNobodyToday => 'Сегодня ещё никто не катил';

  @override
  String get snowmanRoll => 'Покатить ком';

  @override
  String get snowmanRolled => 'Сегодня вы уже катили · Приходите завтра';

  @override
  String get snowmanNeedHouse => 'Заселитесь, чтобы катить вместе';

  @override
  String get snowmanFailed => 'Не удалось покатить ком. Попробуйте чуть позже.';

  @override
  String snowmanMapLabel(int count) {
    return 'Снеговик (покатили $count)';
  }

  @override
  String get coachCreate => 'Нажмите здесь, чтобы создать деревню';

  @override
  String get coachClaim => 'Нажмите здесь, чтобы построить свой дом';

  @override
  String get coachInvite => 'Нажмите здесь и отправьте друзьям ссылку';

  @override
  String get coachFrame =>
      'Нажмите на светящийся дом: откроются фото и сообщение';

  @override
  String get coachSkip => 'Пропустить';
}
