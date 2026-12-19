// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'Snow Village';

  @override
  String get tagline => '친구들과 만드는\n우리만의 겨울 마을';

  @override
  String get createVillage => '새 마을 만들기';

  @override
  String get openByLink => '초대 링크로 마을 열기';

  @override
  String get myVillages => '내 마을';

  @override
  String get noVillages => '아직 마을이 없어요. 새 마을을 만들거나 친구에게 받은 초대 링크를 열어 보세요.';

  @override
  String get privacyPolicy => '개인정보처리방침';

  @override
  String get createHeading => '우리 마을의 이름은?';

  @override
  String get villageNameHint => '예: 눈송이 마을';

  @override
  String get createCapacity => '친구 6명까지 무료로 입주할 수 있어요.';

  @override
  String get createButton => '마을 생성하기';

  @override
  String get creating => '만드는 중…';

  @override
  String occupancy(int count, int capacity) {
    return '$count/$capacity';
  }

  @override
  String freeHouses(int count) {
    return '$count채 더 입주할 수 있어요';
  }

  @override
  String get villageComplete => '마을이 완성됐어요';

  @override
  String get makeMyHouse => '내 집 만들기';

  @override
  String get myHouse => '내 집 보기';

  @override
  String get invite => '친구 초대';

  @override
  String get deleteVillage => '마을 삭제';

  @override
  String get deleteConfirmTitle => '마을을 삭제할까요?';

  @override
  String deleteConfirmBody(int count) {
    return '집 $count채와 사진, 메시지가 모두 지워지고 되돌릴 수 없어요.';
  }

  @override
  String get deleteButton => '마을과 모든 집 삭제하기';

  @override
  String get loadFailed => '마을을 불러오지 못했어요';

  @override
  String get retry => '다시 시도';

  @override
  String get notFoundTitle => '마을을 찾을 수 없어요';

  @override
  String get notFoundBody => '링크가 잘못되었거나 마을이 삭제되었을 수 있어요.';

  @override
  String claimTitle(int slot) {
    return '$slot번 집터에 내 집 만들기';
  }

  @override
  String get firstHouseIntro => '마을이 생겼어요! 첫 번째 집을 지어 불을 켜 볼까요?';

  @override
  String get nickname => '닉네임';

  @override
  String get nicknameHint => '친구들이 알아볼 이름';

  @override
  String get houseStyle => '집 모양';

  @override
  String get photo => '사진';

  @override
  String get optional => '(선택)';

  @override
  String get choosePhoto => '사진 고르기';

  @override
  String get changePhoto => '사진 바꾸기';

  @override
  String get addPhoto => '사진 올리기';

  @override
  String get removePhoto => '사진 빼기';

  @override
  String get message => '한마디';

  @override
  String get messageHint => '마을 친구들에게 남길 한마디';

  @override
  String get visibilityNote => '입력한 닉네임·한마디·사진은 이 마을 링크를 가진 사람에게 보여요.';

  @override
  String get submitHouse => '내 집 완성하기';

  @override
  String get submitting => '집 짓는 중…';

  @override
  String moveToSlot(int slot) {
    return '$slot번 빈 집터로 옮기기';
  }

  @override
  String frameTitle(String name) {
    return '$name의 작은 집';
  }

  @override
  String get noMessage => '남긴 메시지가 없어요.';

  @override
  String joinedOn(String date) {
    return '$date 입주';
  }

  @override
  String get report => '부적절한 내용 신고하기';

  @override
  String get reported => '신고가 접수됐어요. 확인 후 조치할게요.';

  @override
  String get removeMine => '내 집 비우기';

  @override
  String get removeAsOwner => '마을 주인으로 이 집 비우기';

  @override
  String get removeConfirm => '이 집을 비울까요? 사진과 메시지가 함께 지워져요.';

  @override
  String get cancel => '취소';

  @override
  String get removeButton => '집 비우기';

  @override
  String get photoLoadFailed => '사진을 불러오지 못했어요.';

  @override
  String get inviteTitle => '친구 초대';

  @override
  String inviteBody(int count) {
    return '빈 집이 $count채 남았어요.';
  }

  @override
  String get copyLink => '링크 복사';

  @override
  String get linkCopied => '초대 링크를 복사했어요.';

  @override
  String get shareLink => '공유하기';

  @override
  String get inviteNote => '믿을 수 있는 친구에게만 보내 주세요.';

  @override
  String shareText(String url) {
    return '우리 겨울 마을에 집을 지어 줘! $url';
  }

  @override
  String litUp(String name) {
    return '$name님의 집에 불이 켜졌어요!';
  }

  @override
  String get photoFailedAfterClaim =>
      '집은 완성됐지만 사진을 올리지 못했어요. 내 집을 눌러 다시 올려 주세요.';

  @override
  String get alreadyHaveHouse => '이미 이 마을에 내 집이 있어요.';

  @override
  String houseRemoved(String name) {
    return '$name님의 집을 비웠어요.';
  }

  @override
  String get openLinkTitle => '초대 링크로 마을 열기';

  @override
  String get openLinkHint => 'https://snow.mkideabox.com/v/?id=…';

  @override
  String get openButton => '열기';

  @override
  String get linkInvalid => '초대 링크를 확인해 주세요.';

  @override
  String get nameRequired => '마을 이름을 입력해 주세요.';

  @override
  String get nameTooLong => '마을 이름은 20자 이내로 적어 주세요.';

  @override
  String get nicknameRequired => '닉네임을 입력해 주세요.';

  @override
  String get nicknameTooLong => '닉네임은 10자 이내로 적어 주세요.';

  @override
  String get messageTooLong => '메시지는 60자 이내로 적어 주세요.';

  @override
  String get errRateLimited => '요청이 너무 많아요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errNetwork => '연결이 끊겼어요. 네트워크를 확인하고 다시 시도해 주세요.';

  @override
  String get errForbidden => '이 작업을 할 권한이 없어요.';

  @override
  String get errPhotoTooLarge => '사진 용량이 너무 커요.';

  @override
  String get errPhotoUnsupported => '지원하지 않는 사진 형식이에요.';

  @override
  String get errNotFound => '대상을 찾을 수 없어요.';

  @override
  String get errServer => '일시적인 문제가 생겼어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errSlotTaken =>
      '앗, 방금 다른 친구가 이 집터에 먼저 입주했어요. 작성한 내용은 그대로 두었으니 다른 빈 집을 골라 주세요.';

  @override
  String get errVillageFull => '마을의 열린 집터가 모두 찼어요. 마을을 넓히거나 새 마을을 만들어 보세요.';

  @override
  String get errAlreadyJoined => '이 기기에서는 이미 이 마을에 집을 만들었어요.';

  @override
  String get errNoServer => '서버 설정이 없어요. (개발용 빌드)';

  @override
  String milestoneHint(int remaining, String reward) {
    return '친구 $remaining명이 더 입주하면 「$reward」이(가) 생겨요 🎁';
  }

  @override
  String get decorAurora => '오로라 하늘';

  @override
  String get growBig => '마을 넓히기';

  @override
  String get useCredit => '보유한 이용권으로 넓히기';

  @override
  String get upgradeWaiting => '결제를 확인하는 중이에요…';

  @override
  String get purchasePendingApproval => '결제 승인을 기다리고 있어요. 승인되면 이용권이 자동으로 들어와요.';

  @override
  String get purchaseWillArrive => '결제가 확인되면 이용권이 자동으로 들어와요. 다시 시도할 수도 있어요.';

  @override
  String get purchasePassArrived => '결제가 승인돼 이용권이 들어왔어요. 마을 넓히기에서 쓸 수 있어요.';

  @override
  String get restorePurchases => '구매 복원';

  @override
  String get restored => '구매 내역을 다시 불러왔어요.';

  @override
  String get purchasesUnavailable => '결제 준비 중이에요';

  @override
  String get errNoCredit => '사용할 수 있는 이용권이 없어요.';

  @override
  String get errAlreadyBig => '이미 가장 큰 마을(60채)이에요.';

  @override
  String get errPurchaseFailed => '결제를 완료하지 못했어요. 다시 시도해 주세요.';

  @override
  String get doorDirection => '문 방향';

  @override
  String get dirFrontLeft => '왼쪽 앞';

  @override
  String get dirFrontRight => '오른쪽 앞';

  @override
  String get dirBackRight => '오른쪽 뒤';

  @override
  String get dirBackLeft => '왼쪽 뒤';

  @override
  String get dirTowardCentre => '동네 가운데 쪽';

  @override
  String districtOpened(String name) {
    return '$name에 집터 3곳이 열렸어요!';
  }

  @override
  String lockedDistrict(String name) {
    return '$name (아직 열리지 않음) · 마을 넓히기로 열기';
  }

  @override
  String get pickDistrict => '어느 동네를 열까요?';

  @override
  String get districtHalf => '반쯤 열림';

  @override
  String buyDistrict(String price) {
    return '$price에 넓히기';
  }

  @override
  String maxVillage(int max) {
    return '이미 가장 큰 마을($max채)이에요';
  }

  @override
  String get editLook => '🎨 꾸미기';

  @override
  String get editLookMenu => '마을 꾸미기 (길·장식)';

  @override
  String get pathStyleTitle => '길 모양';

  @override
  String get pathDirt => '흙길';

  @override
  String get pathStones => '디딤돌';

  @override
  String get pathBrick => '벽돌길';

  @override
  String get pathSnow => '눈길';

  @override
  String get lookHint => '장식 아래 동그라미를 끌어서 옮겨요.';

  @override
  String get resetDecor => '장식 처음 자리로';

  @override
  String get saveLook => '저장';

  @override
  String get savingLook => '저장하는 중…';

  @override
  String get lookSaved => '마을 꾸미기를 저장했어요.';

  @override
  String itemsTitle(int count, int max) {
    return '꾸미기 아이템 $count/$max';
  }

  @override
  String get removeItem => '✕ 빼기';

  @override
  String get itemsFull => '아이템을 모두 놓았어요. 하나를 빼면 더 놓을 수 있어요.';

  @override
  String get itemNoRoom => '놓을 자리가 없어요. 장식을 옮겨 자리를 만들어 주세요.';

  @override
  String get itemLamp => '가로등';

  @override
  String get itemBench => '벤치';

  @override
  String get itemSled => '썰매';

  @override
  String get itemSnowmanLantern => '눈사람 등불';

  @override
  String get itemBush => '덤불';

  @override
  String get itemSignpost => '이정표';

  @override
  String get itemFir => '작은 전나무';

  @override
  String get itemPines => '전나무 덤불';

  @override
  String get itemRock => '바위';

  @override
  String get signIn => '로그인';

  @override
  String get continueWithGoogle => 'Google로 계속하기';

  @override
  String get continueWithApple => 'Apple로 계속하기';

  @override
  String get signOut => '로그아웃';

  @override
  String get deleteAccount => '계정 삭제';

  @override
  String get deleteAccountTitle => '계정을 삭제할까요?';

  @override
  String get deleteAccountBody => '마을, 집, 사진이 모두 삭제되며 되돌릴 수 없어요.';

  @override
  String get deleteAccountButton => '삭제';

  @override
  String get accountDeleted => '계정을 삭제했어요.';

  @override
  String get errSignIn => '로그인하지 못했어요. 다시 시도해 주세요.';

  @override
  String get privateVillage => '비공개 마을';

  @override
  String get members => '멤버';

  @override
  String get requestJoin => '입주 신청';

  @override
  String get joinPending => '승인을 기다리고 있어요';

  @override
  String get approve => '승인';

  @override
  String get decline => '거절';

  @override
  String get removeMember => '내보내기';

  @override
  String get noMembers => '아직 없어요';

  @override
  String get block => '차단하기';

  @override
  String get unblock => '차단 해제';

  @override
  String get blockedHouse => '차단한 집';

  @override
  String get newVillageWithFriends => '다른 친구들과 새 마을 만들기';

  @override
  String newNeighbors(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '새 이웃 $count명이 입주했어요!',
    );
    return '$_temp0';
  }

  @override
  String get messagePrompt1 => '올해 가장 고마웠던 순간은?';

  @override
  String get messagePrompt2 => '내년에 같이 하고 싶은 일은?';

  @override
  String get messagePrompt3 => '올해 나를 웃게 한 한 가지는?';

  @override
  String get giftsTitle => '받은 선물';

  @override
  String get giveGift => '이 집 앞에 선물 두기';

  @override
  String get giftSnowman => '눈사람';

  @override
  String get giftGift => '선물상자';

  @override
  String get giftCocoa => '코코아';

  @override
  String get giftStar => '별';

  @override
  String giftSent(String name) {
    return '$name님 집 앞에 두고 왔어요!';
  }

  @override
  String get giftNeedHouse => '내 집을 먼저 지으면 이웃에게 선물을 둘 수 있어요.';

  @override
  String get seatTitle => '친구 자리 맡아 두기';

  @override
  String get seatLead =>
      '꼭 왔으면 하는 친구가 있나요? 이름을 적으면 빈 집터 하나를 그 친구 자리로 맡아 두고, 그 친구에게 보낼 링크를 만들어요.';

  @override
  String get seatName => '친구 이름';

  @override
  String get seatNamePlaceholder => '예: 하늘';

  @override
  String get seatReserve => '자리 맡기';

  @override
  String get seatCopyLink => '링크 복사';

  @override
  String get seatRelease => '자리 풀기';

  @override
  String seatCopied(String name) {
    return '$name님 링크를 복사했어요. 그 친구에게 보내 주세요.';
  }

  @override
  String get seatNoFree => '맡아 둘 빈 집터가 없어요.';

  @override
  String seatChip(String name) {
    return '$name 자리';
  }

  @override
  String seatReservedFor(String name) {
    return '$name님 자리로 맡아 둔 집터예요. 다른 빈 집터를 골라 주세요.';
  }

  @override
  String seatWelcome(String name) {
    return '$name님 자리를 맡아 뒀어요! 이름은 바꿔도 돼요.';
  }

  @override
  String get seatGone => '맡아 둔 자리가 없어졌어요. 다른 빈 집터에 지어 주세요.';

  @override
  String get seatFailed => '자리를 맡지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get seatSlotTaken => '그 집터에는 방금 다른 친구가 입주했어요.';

  @override
  String seatShareText(String name) {
    return '$name, 우리 겨울 마을에 네 자리를 맡아 뒀어 ❄️ 와서 집 지어 줘!';
  }

  @override
  String get errSeatReserved => '이 집터는 다른 친구 자리로 맡아 둔 곳이에요. 다른 빈 집을 골라 주세요.';

  @override
  String get weatherLight => '오늘 우리 마을엔 눈발이 날려요 ❄️';

  @override
  String get weatherSteady => '오늘 우리 마을엔 눈이 소복소복 내려요 ❄️';

  @override
  String get weatherHeavy => '오늘 우리 마을엔 함박눈이 펑펑 내려요 ❄️';

  @override
  String get newsSince => '지난번 이후';

  @override
  String newsJoinedOne(String name) {
    return '$name님이 새로 입주했어요';
  }

  @override
  String newsJoinedTwo(String a, String b) {
    return '$a님, $b님이 새로 입주했어요';
  }

  @override
  String newsJoinedMany(String name, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$name님 외 $count명이 새로 입주했어요',
    );
    return '$_temp0';
  }

  @override
  String newsGifts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '내 집 앞에 새 선물 $count개',
    );
    return '$_temp0';
  }

  @override
  String get seatWaitingToday => '오늘 맡아 뒀어요';

  @override
  String seatWaiting(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '아직 안 왔어요 · 기다린 지 $count일',
    );
    return '$_temp0';
  }

  @override
  String get seatResend => '다시 보내기';

  @override
  String get eventSnow => '눈 뿌리기';

  @override
  String get eventNightOn => '깊은 밤으로';

  @override
  String get eventNightOff => '저녁으로';

  @override
  String get eventBell => '종 울리기';

  @override
  String get eventFireworks => '폭죽 쏘기';

  @override
  String get knockButton => '똑똑 두드리기';

  @override
  String get knockBubble => '똑똑!';

  @override
  String get snowmanTitle => '다 같이 만드는 눈사람';

  @override
  String get snowmanLead =>
      '주민은 하루에 한 번 눈덩이를 굴릴 수 있어요. 많이 굴릴수록 커지고 모자, 코, 목도리가 생겨요.';

  @override
  String snowmanProgress(int count, int left) {
    return '눈덩이를 $count번 굴렸어요 · 완성까지 $left번';
  }

  @override
  String snowmanDone(int count) {
    return '눈사람이 완성됐어요! ⛄ 지금까지 $count번 굴렸어요';
  }

  @override
  String snowmanToday(String names) {
    return '오늘 굴린 이웃: $names';
  }

  @override
  String get snowmanNobodyToday => '오늘은 아직 아무도 굴리지 않았어요';

  @override
  String get snowmanRoll => '눈덩이 굴리기';

  @override
  String get snowmanRolled => '오늘은 굴렸어요 · 내일 또 굴려 주세요';

  @override
  String get snowmanNeedHouse => '입주하면 같이 굴릴 수 있어요';

  @override
  String get snowmanFailed => '눈덩이를 굴리지 못했어요. 잠시 후 다시 해 주세요.';

  @override
  String snowmanMapLabel(int count) {
    return '눈사람 (눈덩이 $count번 굴림)';
  }

  @override
  String get coachCreate => '여기를 눌러 우리 마을을 만들어요';

  @override
  String get coachClaim => '여기를 눌러 마을에 내 집을 지어요';

  @override
  String get coachInvite => '여기를 눌러 친구에게 초대 링크를 보내요';

  @override
  String get coachFrame => '빛나는 집을 눌러 보세요. 사진과 한마디가 열려요';

  @override
  String get coachSkip => '건너뛰기';
}
