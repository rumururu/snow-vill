// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => '和朋友一起打造的\n专属冬日小镇';

  @override
  String get createVillage => '创建新小镇';

  @override
  String get openByLink => '用邀请链接打开小镇';

  @override
  String get myVillages => '我的小镇';

  @override
  String get noVillages => '还没有小镇哦。创建一个新的，或打开朋友发来的邀请链接吧。';

  @override
  String get privacyPolicy => '隐私政策';

  @override
  String get createHeading => '给小镇起个名字吧';

  @override
  String get villageNameHint => '例如：雪花小镇';

  @override
  String get createCapacity => '最多 6 位朋友可免费入住。';

  @override
  String get createButton => '创建小镇';

  @override
  String get creating => '创建中…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return '还能入住 $count 栋';
  }

  @override
  String get villageComplete => '小镇建成啦';

  @override
  String get makeMyHouse => '建造我的家';

  @override
  String get myHouse => '查看我的家';

  @override
  String get invite => '邀请朋友';

  @override
  String get deleteVillage => '删除小镇';

  @override
  String get deleteConfirmTitle => '要删除这个小镇吗？';

  @override
  String deleteConfirmBody(int count) {
    return '$count 栋房子及所有照片、留言都将被永久删除，无法恢复。';
  }

  @override
  String get deleteButton => '删除小镇和所有房子';

  @override
  String get loadFailed => '无法加载小镇';

  @override
  String get retry => '重试';

  @override
  String get notFoundTitle => '找不到这个小镇';

  @override
  String get notFoundBody => '链接可能有误，或小镇已被删除。';

  @override
  String claimTitle(int slot) {
    return '在 $slot 号地块建造我的家';
  }

  @override
  String get firstHouseIntro => '小镇建好啦！要建第一栋房子，点亮灯光吗？';

  @override
  String get nickname => '昵称';

  @override
  String get nicknameHint => '朋友能认出你的名字';

  @override
  String get houseStyle => '房屋类型';

  @override
  String get photo => '照片';

  @override
  String get optional => '（可选）';

  @override
  String get choosePhoto => '选择照片';

  @override
  String get changePhoto => '更换照片';

  @override
  String get addPhoto => '上传照片';

  @override
  String get removePhoto => '移除照片';

  @override
  String get message => '留言';

  @override
  String get messageHint => '给小镇朋友们的一句话';

  @override
  String get visibilityNote => '你填写的昵称、留言和照片，所有拥有此小镇链接的人都能看到。';

  @override
  String get submitHouse => '完成我的家';

  @override
  String get submitting => '建造中…';

  @override
  String moveToSlot(int slot) {
    return '搬到 $slot 号空地';
  }

  @override
  String frameTitle(String name) {
    return '$name的小房子';
  }

  @override
  String get noMessage => '没有留言。';

  @override
  String joinedOn(String date) {
    return '$date 入住';
  }

  @override
  String get report => '举报不当内容';

  @override
  String get reported => '已收到举报，我们会尽快核实处理。';

  @override
  String get removeMine => '清空我的家';

  @override
  String get removeAsOwner => '以镇主身份清空此房子';

  @override
  String get removeConfirm => '要清空这栋房子吗？照片和留言也会一并删除。';

  @override
  String get cancel => '取消';

  @override
  String get removeButton => '清空房子';

  @override
  String get photoLoadFailed => '无法加载照片。';

  @override
  String get inviteTitle => '邀请朋友';

  @override
  String inviteBody(int count) {
    return '还剩 $count 栋空房子。';
  }

  @override
  String get copyLink => '复制链接';

  @override
  String get linkCopied => '邀请链接已复制。';

  @override
  String get shareLink => '分享';

  @override
  String get inviteNote => '请只发给信任的朋友。';

  @override
  String shareText(String url) {
    return '来我们的冬日小镇盖房子吧！$url';
  }

  @override
  String litUp(String name) {
    return '$name的房子亮灯啦！';
  }

  @override
  String get photoFailedAfterClaim => '房子已建好，但照片上传失败。点一下你的家再试一次吧。';

  @override
  String get alreadyHaveHouse => '你在这个小镇已经有家了。';

  @override
  String houseRemoved(String name) {
    return '已清空$name的房子。';
  }

  @override
  String get openLinkTitle => '用邀请链接打开小镇';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => '打开';

  @override
  String get linkInvalid => '请检查邀请链接。';

  @override
  String get nameRequired => '请输入小镇名称。';

  @override
  String get nameTooLong => '小镇名称请不超过 20 个字。';

  @override
  String get nicknameRequired => '请输入昵称。';

  @override
  String get nicknameTooLong => '昵称请不超过 10 个字。';

  @override
  String get messageTooLong => '留言请不超过 60 个字。';

  @override
  String get errRateLimited => '请求过于频繁，请稍后再试。';

  @override
  String get errNetwork => '网络已断开，请检查网络后重试。';

  @override
  String get errForbidden => '你没有执行此操作的权限。';

  @override
  String get errPhotoTooLarge => '照片太大了。';

  @override
  String get errPhotoUnsupported => '不支持该照片格式。';

  @override
  String get errNotFound => '未找到。';

  @override
  String get errServer => '出了点问题，请稍后再试。';

  @override
  String get errSlotTaken => '哎呀，刚刚有朋友抢先入住了这块地。你填写的内容已保留，请换一个空房子吧。';

  @override
  String get errVillageFull => '已开放的地块都住满了。扩建小镇或创建新小镇吧。';

  @override
  String get errAlreadyJoined => '这台设备已经在这个小镇建过房子了。';

  @override
  String get errNoServer => '未配置服务器（开发版本）。';

  @override
  String milestoneHint(int remaining, String reward) {
    return '再有 $remaining 位朋友入住，就会出现「$reward」🎁';
  }

  @override
  String get decorAurora => '极光夜空';

  @override
  String get growBig => '扩建小镇';

  @override
  String get useCredit => '使用已有的扩建券';

  @override
  String get upgradeWaiting => '正在确认购买…';

  @override
  String get purchasePendingApproval => '正在等待付款批准。批准后，扩建券会自动添加。';

  @override
  String get purchaseWillArrive => '付款确认后，扩建券会自动添加。你也可以再试一次。';

  @override
  String get purchasePassArrived => '付款已批准，扩建券已到账。可在“扩建小镇”中使用。';

  @override
  String get restorePurchases => '恢复购买';

  @override
  String get restored => '已恢复购买记录。';

  @override
  String get purchasesUnavailable => '购买功能即将上线';

  @override
  String get errNoCredit => '没有可用的扩建券。';

  @override
  String get errAlreadyBig => '已经是最大的小镇了（60 栋）。';

  @override
  String get errPurchaseFailed => '购买未完成，请重试。';

  @override
  String get doorDirection => '门的朝向';

  @override
  String get dirFrontLeft => '左前';

  @override
  String get dirFrontRight => '右前';

  @override
  String get dirBackRight => '右后';

  @override
  String get dirBackLeft => '左后';

  @override
  String get dirTowardCentre => '朝向巷子中央';

  @override
  String districtOpened(String name) {
    return '$name开放了 3 块地！';
  }

  @override
  String lockedDistrict(String name) {
    return '$name（尚未开放）· 扩建小镇即可开放';
  }

  @override
  String get pickDistrict => '要开放哪条巷子？';

  @override
  String get districtHalf => '已开放一半';

  @override
  String buyDistrict(String price) {
    return '$price 扩建';
  }

  @override
  String maxVillage(int max) {
    return '已经是最大的小镇了（$max 栋）';
  }

  @override
  String get editLook => '🎨 装饰';

  @override
  String get editLookMenu => '装饰小镇（道路·装饰）';

  @override
  String get pathStyleTitle => '道路';

  @override
  String get pathDirt => '土路';

  @override
  String get pathStones => '踏脚石';

  @override
  String get pathBrick => '砖路';

  @override
  String get pathSnow => '雪路';

  @override
  String get lookHint => '拖动装饰下方的圆圈来移动它。';

  @override
  String get resetDecor => '装饰恢复原位';

  @override
  String get saveLook => '保存';

  @override
  String get savingLook => '保存中…';

  @override
  String get lookSaved => '小镇装饰已保存。';

  @override
  String itemsTitle(int count, int max) {
    return '装饰物品 $count/$max';
  }

  @override
  String get removeItem => '✕ 移除';

  @override
  String get itemsFull => '物品已全部放置。移除一个即可再添加。';

  @override
  String get itemNoRoom => '没有空位了。请移动装饰腾出位置。';

  @override
  String get itemLamp => '路灯';

  @override
  String get itemBench => '长椅';

  @override
  String get itemSled => '雪橇';

  @override
  String get itemSnowmanLantern => '雪人灯笼';

  @override
  String get itemBush => '灌木';

  @override
  String get itemSignpost => '路标';

  @override
  String get itemFir => '小冷杉';

  @override
  String get itemPines => '冷杉丛';

  @override
  String get itemRock => '岩石';

  @override
  String get signIn => '登录';

  @override
  String get continueWithGoogle => '通过 Google 继续';

  @override
  String get continueWithApple => '通过 Apple 继续';

  @override
  String get signOut => '退出登录';

  @override
  String get deleteAccount => '删除账号';

  @override
  String get deleteAccountTitle => '要删除账号吗？';

  @override
  String get deleteAccountBody => '村庄、房子和照片都会被删除，且无法恢复。';

  @override
  String get deleteAccountButton => '删除';

  @override
  String get accountDeleted => '账号已删除。';

  @override
  String get errSignIn => '登录失败，请重试。';

  @override
  String get privateVillage => '私密村庄';

  @override
  String get members => '成员';

  @override
  String get requestJoin => '申请入住';

  @override
  String get joinPending => '正在等待批准';

  @override
  String get approve => '批准';

  @override
  String get decline => '拒绝';

  @override
  String get removeMember => '移出';

  @override
  String get noMembers => '还没有人';

  @override
  String get block => '屏蔽';

  @override
  String get unblock => '取消屏蔽';

  @override
  String get blockedHouse => '已屏蔽的房子';

  @override
  String get newVillageWithFriends => '和其他朋友创建新村庄';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '有 $count 位新邻居搬来了！',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => '今年最感激的时刻是？';

  @override
  String get messagePrompt2 => '明年想一起做的事是？';

  @override
  String get messagePrompt3 => '今年让你开心的一件事是？';

  @override
  String get giftsTitle => '收到的礼物';

  @override
  String get giveGift => '在这家门口放礼物';

  @override
  String get giftSnowman => '雪人';

  @override
  String get giftGift => '礼物';

  @override
  String get giftCocoa => '可可';

  @override
  String get giftStar => '星星';

  @override
  String giftSent(String name) {
    return '已放在 $name 的门口！';
  }

  @override
  String get giftNeedHouse => '先建好自己的房子，就能给邻居送礼物。';

  @override
  String get seatTitle => '为朋友留个位置';

  @override
  String get seatLead => '有特别想邀请的朋友吗?输入名字,就会为TA留一块空地,并生成一个专属链接。';

  @override
  String get seatName => '朋友的名字';

  @override
  String get seatNamePlaceholder => '例如:小天';

  @override
  String get seatReserve => '留位置';

  @override
  String get seatCopyLink => '复制链接';

  @override
  String get seatRelease => '取消保留';

  @override
  String seatCopied(String name) {
    return '已复制$name的链接,发给TA吧。';
  }

  @override
  String get seatNoFree => '没有可以保留的空地了。';

  @override
  String seatChip(String name) {
    return '$name的位置';
  }

  @override
  String seatReservedFor(String name) {
    return '这块空地是为$name留的,请选择其他空地。';
  }

  @override
  String seatWelcome(String name) {
    return '$name,我们为你留好位置啦!名字可以修改。';
  }

  @override
  String get seatGone => '为你保留的位置已经没有了,请在其他空地上建房子。';

  @override
  String get seatFailed => '没能留下位置,请稍后再试。';

  @override
  String get seatSlotTaken => '刚刚有其他朋友搬进了那块空地。';

  @override
  String seatShareText(String name) {
    return '$name,我在我们的冬日小村给你留了位置 ❄️ 快来盖房子吧!';
  }

  @override
  String get errSeatReserved => '这块空地是为其他朋友留的,请选择别的空地。';

  @override
  String get weatherLight => '今天村里飘着小雪 ❄️';

  @override
  String get weatherSteady => '今天村里静静地下着雪 ❄️';

  @override
  String get weatherHeavy => '今天村里下着鹅毛大雪 ❄️';

  @override
  String get newsSince => '自上次以来';

  @override
  String newsJoinedOne(String name) {
    return '$name 搬进来了';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a 和 $b 搬进来了';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name 等 $count 人搬进来了',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '你家门口有 $count 份新礼物',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => '今天留的位置';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '还没来 · 已等 $count 天',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => '再发一次';

  @override
  String get eventSnow => '下雪吧';

  @override
  String get eventNightOn => '深夜';

  @override
  String get eventNightOff => '回到傍晚';

  @override
  String get eventBell => '敲钟';

  @override
  String get eventFireworks => '放烟花';

  @override
  String get knockButton => '咚咚敲门';

  @override
  String get knockBubble => '咚咚！';

  @override
  String get snowmanTitle => '大家一起堆的雪人';

  @override
  String get snowmanLead => '每位居民每天可以滚一次雪球。滚得越多，雪人越大，还会戴上帽子、鼻子和围巾。';

  @override
  String snowmanProgress(int count, int left) {
    return '雪球已滚$count次 · 还差$left次完成';
  }

  @override
  String snowmanDone(int count) {
    return '雪人完成啦！⛄ 至今滚了$count次';
  }

  @override
  String snowmanToday(String names) {
    return '今天滚过的邻居：$names';
  }

  @override
  String get snowmanNobodyToday => '今天还没有人滚过';

  @override
  String get snowmanRoll => '滚雪球';

  @override
  String get snowmanRolled => '今天已经滚过了 · 明天再来吧';

  @override
  String get snowmanNeedHouse => '入住后就能一起滚';

  @override
  String get snowmanFailed => '没能滚动雪球，请稍后再试。';

  @override
  String snowmanMapLabel(int count) {
    return '雪人（已滚$count次）';
  }

  @override
  String get coachCreate => '点这里，创建我们的小镇';

  @override
  String get coachClaim => '点这里，在小镇建我的房子';

  @override
  String get coachInvite => '点这里，给朋友发送邀请链接';

  @override
  String get coachFrame => '点一下发光的房子，就能看到照片和留言';

  @override
  String get coachSkip => '跳过';
}
