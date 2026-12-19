// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => '友だちとつくる\nわたしたちの冬の村';

  @override
  String get createVillage => '新しい村をつくる';

  @override
  String get openByLink => '招待リンクで村を開く';

  @override
  String get myVillages => 'わたしの村';

  @override
  String get noVillages => 'まだ村がありません。新しい村をつくるか、友だちからの招待リンクを開いてみてください。';

  @override
  String get privacyPolicy => 'プライバシーポリシー';

  @override
  String get createHeading => '村の名前は？';

  @override
  String get villageNameHint => '例：雪の結晶村';

  @override
  String get createCapacity => '友だち6人まで無料で入居できます。';

  @override
  String get createButton => '村をつくる';

  @override
  String get creating => '作成中…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return 'あと$count軒入居できます';
  }

  @override
  String get villageComplete => '村が完成しました';

  @override
  String get makeMyHouse => '自分の家をつくる';

  @override
  String get myHouse => '自分の家を見る';

  @override
  String get invite => '友だちを招待';

  @override
  String get deleteVillage => '村を削除';

  @override
  String get deleteConfirmTitle => '村を削除しますか？';

  @override
  String deleteConfirmBody(int count) {
    return '$count軒の家と写真、メッセージがすべて消え、元に戻せません。';
  }

  @override
  String get deleteButton => '村とすべての家を削除';

  @override
  String get loadFailed => '村を読み込めませんでした';

  @override
  String get retry => 'もう一度';

  @override
  String get notFoundTitle => '村が見つかりません';

  @override
  String get notFoundBody => 'リンクが間違っているか、村が削除された可能性があります。';

  @override
  String claimTitle(int slot) {
    return '$slot番の区画に家をつくる';
  }

  @override
  String get firstHouseIntro => '村ができました！最初の家を建てて、明かりをつけてみませんか？';

  @override
  String get nickname => 'ニックネーム';

  @override
  String get nicknameHint => '友だちがわかる名前';

  @override
  String get houseStyle => '家の形';

  @override
  String get photo => '写真';

  @override
  String get optional => '（任意）';

  @override
  String get choosePhoto => '写真を選ぶ';

  @override
  String get changePhoto => '写真を変える';

  @override
  String get addPhoto => '写真を追加';

  @override
  String get removePhoto => '写真を外す';

  @override
  String get message => 'ひとこと';

  @override
  String get messageHint => '村の友だちへのひとこと';

  @override
  String get visibilityNote => 'ニックネーム・ひとこと・写真は、この村のリンクを持つ人に表示されます。';

  @override
  String get submitHouse => '家を完成させる';

  @override
  String get submitting => '建設中…';

  @override
  String moveToSlot(int slot) {
    return '$slot番の空き区画へ移る';
  }

  @override
  String frameTitle(String name) {
    return '$nameの小さな家';
  }

  @override
  String get noMessage => 'メッセージはありません。';

  @override
  String joinedOn(String date) {
    return '$date 入居';
  }

  @override
  String get report => '不適切な内容を通報';

  @override
  String get reported => '通報を受け付けました。確認のうえ対応します。';

  @override
  String get removeMine => '自分の家を空ける';

  @override
  String get removeAsOwner => '村のオーナーとしてこの家を空ける';

  @override
  String get removeConfirm => 'この家を空けますか？写真とメッセージも消えます。';

  @override
  String get cancel => 'キャンセル';

  @override
  String get removeButton => '家を空ける';

  @override
  String get photoLoadFailed => '写真を読み込めませんでした。';

  @override
  String get inviteTitle => '友だちを招待';

  @override
  String inviteBody(int count) {
    return '空き家はあと$count軒です。';
  }

  @override
  String get copyLink => 'リンクをコピー';

  @override
  String get linkCopied => '招待リンクをコピーしました。';

  @override
  String get shareLink => '共有';

  @override
  String get inviteNote => '信頼できる友だちにだけ送ってください。';

  @override
  String shareText(String url) {
    return 'わたしたちの冬の村に家を建てて！ $url';
  }

  @override
  String litUp(String name) {
    return '$nameさんの家に明かりがともりました！';
  }

  @override
  String get photoFailedAfterClaim =>
      '家は完成しましたが、写真をアップロードできませんでした。自分の家をタップして、もう一度アップロードしてください。';

  @override
  String get alreadyHaveHouse => 'この村にはもう自分の家があります。';

  @override
  String houseRemoved(String name) {
    return '$nameさんの家を空けました。';
  }

  @override
  String get openLinkTitle => '招待リンクで村を開く';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => '開く';

  @override
  String get linkInvalid => '招待リンクを確認してください。';

  @override
  String get nameRequired => '村の名前を入力してください。';

  @override
  String get nameTooLong => '村の名前は20文字以内にしてください。';

  @override
  String get nicknameRequired => 'ニックネームを入力してください。';

  @override
  String get nicknameTooLong => 'ニックネームは10文字以内にしてください。';

  @override
  String get messageTooLong => 'メッセージは60文字以内にしてください。';

  @override
  String get errRateLimited => 'リクエストが多すぎます。少し待ってからもう一度お試しください。';

  @override
  String get errNetwork => '接続が切れました。ネットワークを確認してもう一度お試しください。';

  @override
  String get errForbidden => 'この操作を行う権限がありません。';

  @override
  String get errPhotoTooLarge => '写真のサイズが大きすぎます。';

  @override
  String get errPhotoUnsupported => '対応していない写真形式です。';

  @override
  String get errNotFound => '見つかりません。';

  @override
  String get errServer => '一時的な問題が発生しました。少し待ってからもう一度お試しください。';

  @override
  String get errSlotTaken =>
      'あっ、たった今ほかの友だちがこの区画に入居しました。入力内容はそのまま残っているので、別の空き家を選んでください。';

  @override
  String get errVillageFull => '開いている区画はすべて埋まりました。村を広げるか、新しい村をつくってみてください。';

  @override
  String get errAlreadyJoined => 'この端末では、すでにこの村に家をつくっています。';

  @override
  String get errNoServer => 'サーバーが設定されていません（開発用ビルド）。';

  @override
  String milestoneHint(int remaining, String reward) {
    return 'あと$remaining人入居すると「$reward」が登場 🎁';
  }

  @override
  String get decorAurora => 'オーロラの空';

  @override
  String get growBig => '村を広げる';

  @override
  String get useCredit => '持っている利用券で広げる';

  @override
  String get upgradeWaiting => '購入を確認しています…';

  @override
  String get purchasePendingApproval => '支払いの承認を待っています。承認されると利用券が自動で追加されます。';

  @override
  String get purchaseWillArrive => '支払いが確認されると利用券が自動で追加されます。もう一度試すこともできます。';

  @override
  String get purchasePassArrived => '支払いが承認され、利用券が届きました。「村を広げる」で使えます。';

  @override
  String get restorePurchases => '購入を復元';

  @override
  String get restored => '購入履歴を復元しました。';

  @override
  String get purchasesUnavailable => '購入は準備中です';

  @override
  String get errNoCredit => '使える利用券がありません。';

  @override
  String get errAlreadyBig => 'すでに最大の村（60軒）です。';

  @override
  String get errPurchaseFailed => '購入を完了できませんでした。もう一度お試しください。';

  @override
  String get doorDirection => 'ドアの向き';

  @override
  String get dirFrontLeft => '左前';

  @override
  String get dirFrontRight => '右前';

  @override
  String get dirBackRight => '右奥';

  @override
  String get dirBackLeft => '左奥';

  @override
  String get dirTowardCentre => '通りの中心へ';

  @override
  String districtOpened(String name) {
    return '$nameに区画が3つ開きました！';
  }

  @override
  String lockedDistrict(String name) {
    return '$name（未開放）· 村を広げると開きます';
  }

  @override
  String get pickDistrict => 'どの通りを開きますか？';

  @override
  String get districtHalf => '半分開放';

  @override
  String buyDistrict(String price) {
    return '$priceで広げる';
  }

  @override
  String maxVillage(int max) {
    return 'すでに最大の村（$max軒）です';
  }

  @override
  String get editLook => '🎨 飾る';

  @override
  String get editLookMenu => '村を飾る（道・飾り）';

  @override
  String get pathStyleTitle => '道';

  @override
  String get pathDirt => '土の道';

  @override
  String get pathStones => '飛び石';

  @override
  String get pathBrick => 'レンガ道';

  @override
  String get pathSnow => '雪道';

  @override
  String get lookHint => '飾りの下の丸をドラッグして動かします。';

  @override
  String get resetDecor => '飾りを元の位置に';

  @override
  String get saveLook => '保存';

  @override
  String get savingLook => '保存中…';

  @override
  String get lookSaved => '村の飾りを保存しました。';

  @override
  String itemsTitle(int count, int max) {
    return 'かざりアイテム $count/$max';
  }

  @override
  String get removeItem => '✕ はずす';

  @override
  String get itemsFull => 'アイテムをすべて置きました。ひとつはずすと追加できます。';

  @override
  String get itemNoRoom => '置ける場所がありません。かざりを動かして場所を空けてください。';

  @override
  String get itemLamp => '街灯';

  @override
  String get itemBench => 'ベンチ';

  @override
  String get itemSled => 'そり';

  @override
  String get itemSnowmanLantern => '雪だるまランタン';

  @override
  String get itemBush => 'しげみ';

  @override
  String get itemSignpost => '道しるべ';

  @override
  String get itemFir => '小さなモミの木';

  @override
  String get itemPines => 'モミの木の茂み';

  @override
  String get itemRock => '岩';

  @override
  String get signIn => 'ログイン';

  @override
  String get continueWithGoogle => 'Googleで続ける';

  @override
  String get continueWithApple => 'Appleで続ける';

  @override
  String get signOut => 'ログアウト';

  @override
  String get deleteAccount => 'アカウント削除';

  @override
  String get deleteAccountTitle => 'アカウントを削除しますか？';

  @override
  String get deleteAccountBody => '村・家・写真がすべて削除され、元に戻せません。';

  @override
  String get deleteAccountButton => '削除';

  @override
  String get accountDeleted => 'アカウントを削除しました。';

  @override
  String get errSignIn => 'ログインできませんでした。もう一度お試しください。';

  @override
  String get privateVillage => '非公開の村';

  @override
  String get members => 'メンバー';

  @override
  String get requestJoin => '入居を申請';

  @override
  String get joinPending => '承認を待っています';

  @override
  String get approve => '承認';

  @override
  String get decline => '断る';

  @override
  String get removeMember => '退去させる';

  @override
  String get noMembers => 'まだいません';

  @override
  String get block => 'ブロック';

  @override
  String get unblock => 'ブロック解除';

  @override
  String get blockedHouse => 'ブロックした家';

  @override
  String get newVillageWithFriends => 'ほかの友だちと新しい村をつくる';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '新しいご近所さんが$count人引っ越してきました！',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => '今年いちばん感謝した瞬間は？';

  @override
  String get messagePrompt2 => '来年いっしょにやりたいことは？';

  @override
  String get messagePrompt3 => '今年あなたを笑顔にしたことは？';

  @override
  String get giftsTitle => 'もらったプレゼント';

  @override
  String get giveGift => 'この家の前にプレゼントを置く';

  @override
  String get giftSnowman => '雪だるま';

  @override
  String get giftGift => 'プレゼント';

  @override
  String get giftCocoa => 'ココア';

  @override
  String get giftStar => '星';

  @override
  String giftSent(String name) {
    return '$nameさんの家の前に置いてきました！';
  }

  @override
  String get giftNeedHouse => '自分の家を建てると、ご近所さんにプレゼントを置けます。';

  @override
  String get seatTitle => '友だちの場所をとっておく';

  @override
  String get seatLead =>
      'ぜひ来てほしい友だちはいますか?名前を入れると空き地をひとつその人の場所にして、その人だけに送るリンクを作ります。';

  @override
  String get seatName => '友だちの名前';

  @override
  String get seatNamePlaceholder => '例: そら';

  @override
  String get seatReserve => '場所をとる';

  @override
  String get seatCopyLink => 'リンクをコピー';

  @override
  String get seatRelease => '解除';

  @override
  String seatCopied(String name) {
    return '$nameさんのリンクをコピーしました。送ってあげてください。';
  }

  @override
  String get seatNoFree => 'とっておける空き地がありません。';

  @override
  String seatChip(String name) {
    return '$nameの場所';
  }

  @override
  String seatReservedFor(String name) {
    return '$nameさんのためにとってある空き地です。ほかの空き地を選んでください。';
  }

  @override
  String seatWelcome(String name) {
    return '$nameさんの場所をとっておきました!名前は変えてもOKです。';
  }

  @override
  String get seatGone => 'とってあった場所がなくなりました。ほかの空き地に建ててください。';

  @override
  String get seatFailed => '場所をとれませんでした。少ししてからもう一度お試しください。';

  @override
  String get seatSlotTaken => 'その空き地にはたった今ほかの友だちが入居しました。';

  @override
  String seatShareText(String name) {
    return '$name、冬の村にきみの場所をとっておいたよ ❄️ 家を建てに来て!';
  }

  @override
  String get errSeatReserved => 'この空き地はほかの友だちのためにとってあります。別の空き地を選んでください。';

  @override
  String get weatherLight => '今日の村は粉雪が舞っています ❄️';

  @override
  String get weatherSteady => '今日の村はしんしんと雪が降っています ❄️';

  @override
  String get weatherHeavy => '今日の村はぼたん雪がたくさん降っています ❄️';

  @override
  String get newsSince => '前回から';

  @override
  String newsJoinedOne(String name) {
    return '$nameさんが引っ越してきました';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$aさんと$bさんが引っ越してきました';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$nameさんほか$count人が引っ越してきました',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '家の前に新しいプレゼント$count個',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => '今日とっておきました';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'まだ来ていません · $count日目',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => 'もう一度送る';

  @override
  String get eventSnow => '雪を降らせる';

  @override
  String get eventNightOn => '深い夜へ';

  @override
  String get eventNightOff => '夕方に戻す';

  @override
  String get eventBell => '鐘を鳴らす';

  @override
  String get eventFireworks => '花火を上げる';

  @override
  String get knockButton => 'トントンする';

  @override
  String get knockBubble => 'トントン！';

  @override
  String get snowmanTitle => 'みんなで作る雪だるま';

  @override
  String get snowmanLead => '住人は1日1回雪玉を転がせます。転がすほど大きくなり、帽子・鼻・マフラーがつきます。';

  @override
  String snowmanProgress(int count, int left) {
    return '雪玉を$count回転がしました · 完成まであと$left回';
  }

  @override
  String snowmanDone(int count) {
    return '雪だるまが完成しました！⛄ これまで$count回転がしました';
  }

  @override
  String snowmanToday(String names) {
    return '今日転がした人：$names';
  }

  @override
  String get snowmanNobodyToday => '今日はまだ誰も転がしていません';

  @override
  String get snowmanRoll => '雪玉を転がす';

  @override
  String get snowmanRolled => '今日は転がしました · また明日転がしてね';

  @override
  String get snowmanNeedHouse => '入居すると一緒に転がせます';

  @override
  String get snowmanFailed => '雪玉を転がせませんでした。しばらくしてからもう一度お試しください。';

  @override
  String snowmanMapLabel(int count) {
    return '雪だるま（$count回転がした）';
  }

  @override
  String get coachCreate => 'ここをタップして、わたしたちの村をつくろう';

  @override
  String get coachClaim => 'ここをタップして、村にわたしの家をたてよう';

  @override
  String get coachInvite => 'ここをタップして、友だちに招待リンクを送ろう';

  @override
  String get coachFrame => '光る家をタップしてみてね。写真とひとことが開くよ';

  @override
  String get coachSkip => 'スキップ';
}
