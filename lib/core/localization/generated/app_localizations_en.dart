// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Azure Chat';

  @override
  String get catalogTitle => 'Design Catalog';

  @override
  String get navHome => 'Home';

  @override
  String get navActivities => 'Activities';

  @override
  String get navRoom => 'Room';

  @override
  String get navMessages => 'Messages';

  @override
  String get navMe => 'Me';

  @override
  String get tabPopular => 'Popular';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabFollowing => 'Following';

  @override
  String get tabHashtag => 'Hashtag';

  @override
  String get filterAll => 'All';

  @override
  String get filterRecommended => 'For you';

  @override
  String get filterNew => 'New';

  @override
  String get filterPopular => 'Popular';

  @override
  String get filterParty => 'Party';

  @override
  String get filterMusic => 'Music';

  @override
  String get filterGames => 'Games';

  @override
  String get rankingCp => 'CP';

  @override
  String get rankingClub => 'Club';

  @override
  String get rankingWealth => 'Wealth';

  @override
  String onlineCount(int count) {
    return '$count online';
  }

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get rankingEmpty => 'No data on this board yet';

  @override
  String get errorSubtitle => 'Check your connection and try again';

  @override
  String get retry => 'Retry';

  @override
  String get emptyRoomsTitle => 'No rooms here';

  @override
  String get emptyRoomsSubtitle => 'Try other filters or another country';

  @override
  String get comingSoon => 'Coming soon…';

  @override
  String get comingSoonSubtitle =>
      'This screen is being built in upcoming phases';

  @override
  String get pipListening => 'Now listening';

  @override
  String get languageTitle => 'Choose your language';

  @override
  String get languageSubtitle => 'You can change it later in settings';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageEnglish => 'English';

  @override
  String get continueLabel => 'Continue';

  @override
  String get skip => 'Skip';

  @override
  String get onboarding1Tag => 'Live voice';

  @override
  String get onboarding1Title => 'Feel the live audio rooms';

  @override
  String get onboarding1Subtitle =>
      'Vibrant rooms, new friends, and a seat on stage waiting for you';

  @override
  String get onboarding2Tag => 'Legendary gifts';

  @override
  String get onboarding2Title => 'Send gifts that light up the screen';

  @override
  String get onboarding2Subtitle =>
      'Dazzling effects, ×99 combos, and shine at the top of the rankings';

  @override
  String get onboarding3Tag => 'Challenge your friends';

  @override
  String get onboarding3Title => 'Group games inside the room';

  @override
  String get onboarding3Subtitle => 'Ludo, Uno and more — play while you talk';

  @override
  String get startNow => 'Start now';

  @override
  String get loginWelcome => 'Welcome to Azure Chat';

  @override
  String get loginSubtitle => 'Sign in to continue';

  @override
  String get loginWithPhone => 'Continue with phone';

  @override
  String get loginWithGoogle => 'Continue with Google';

  @override
  String get loginWithApple => 'Continue with Apple';

  @override
  String get loginWithFacebook => 'Continue with Facebook';

  @override
  String get loginAsGuest => 'Continue as guest';

  @override
  String get orContinueWith => 'Or continue with';

  @override
  String get loginTerms =>
      'By continuing you agree to our Terms of Use and Privacy Policy';

  @override
  String get phoneTitle => 'Your phone number';

  @override
  String get phoneSubtitle => 'We will send you a verification code';

  @override
  String get phoneHint => '5X XXX XXXX';

  @override
  String get phoneInvalid => 'Invalid phone number';

  @override
  String get sendCode => 'Send code';

  @override
  String get otpTitle => 'Verification code';

  @override
  String otpSubtitle(String phone) {
    return 'Enter the code sent to $phone';
  }

  @override
  String get otpHintMock => 'Preview: the code is 123456';

  @override
  String get otpWrong => 'Wrong code, try again';

  @override
  String get otpResend => 'Resend';

  @override
  String otpResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get verify => 'Verify';

  @override
  String get profileSetupTitle => 'Create your profile';

  @override
  String get profileSetupSubtitle => 'Tell others about yourself';

  @override
  String get nicknameLabel => 'Nickname';

  @override
  String get nicknameHint => 'e.g. Nour';

  @override
  String get nicknameRequired => 'Nickname is required';

  @override
  String get genderLabel => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get birthDateLabel => 'Birth date';

  @override
  String get birthDatePick => 'Pick your birth date';

  @override
  String get countryLabel => 'Country';

  @override
  String get adultOnlyNote => 'Azure Chat is for users aged 18 and over';

  @override
  String get teenModeBlocked =>
      'Teen mode is on — purchases and gifts are disabled 🛡️';

  @override
  String get permissionsTitle => 'Before we start';

  @override
  String get permissionsSubtitle =>
      'We need a few permissions for the full experience';

  @override
  String get permissionMicTitle => 'Microphone';

  @override
  String get permissionMicSubtitle =>
      'To talk in audio rooms with your friends';

  @override
  String get permissionNotifTitle => 'Notifications';

  @override
  String get permissionNotifSubtitle =>
      'To receive room invites and friend messages';

  @override
  String get allowAndContinue => 'Allow and continue';

  @override
  String get later => 'Later';

  @override
  String roomIdLabel(String id) {
    return 'ID: $id';
  }

  @override
  String get follow => 'Follow';

  @override
  String get following => 'Following';

  @override
  String get chatHint => 'Type a message…';

  @override
  String get giftDrawerTitle => 'Gifts';

  @override
  String get giftTabNormal => 'Classic';

  @override
  String get giftTabLuxury => 'Luxury';

  @override
  String get giftTabCp => 'CP';

  @override
  String get giftTabLucky => 'Lucky';

  @override
  String get giftTabBag => 'My bag';

  @override
  String get bagEmpty => 'Your bag is empty';

  @override
  String get recipientLabel => 'To';

  @override
  String get recipientHost => 'Host';

  @override
  String get recipientAll => 'Everyone';

  @override
  String get sendGift => 'Send';

  @override
  String get recharge => 'Top up';

  @override
  String get insufficientCoins => 'Not enough coins — top up now 🪙';

  @override
  String luckyOddsLabel(String odds) {
    return 'Odds: $odds';
  }

  @override
  String get miniGift => 'Gift';

  @override
  String get miniMention => 'Mention';

  @override
  String get miniProfile => 'Profile';

  @override
  String get hostMute => 'Mute';

  @override
  String get hostUnmute => 'Unmute';

  @override
  String get hostKick => 'Kick';

  @override
  String get hostLock => 'Lock seat';

  @override
  String get hostUnlock => 'Unlock seat';

  @override
  String get report => 'Report';

  @override
  String vipEntry(String name, int level) {
    return '$name · VIP$level entered in style';
  }

  @override
  String get hostBadge => 'Host';

  @override
  String get hostPanelTitle => 'Room management';

  @override
  String get roomSettings => 'Room settings';

  @override
  String get announcement => 'Announcement';

  @override
  String get music => 'Music';

  @override
  String get luckyBag => 'Lucky bag';

  @override
  String get muteAll => 'Mute all';

  @override
  String get micModeFree => 'Open mic';

  @override
  String get micModeInvite => 'Invite only';

  @override
  String get pkStart => 'Start PK';

  @override
  String get pkStop => 'Stop PK';

  @override
  String get roomNameLabel => 'Room name';

  @override
  String get roomNameRequired => 'Room name is required';

  @override
  String get welcomeMessageLabel => 'Welcome message';

  @override
  String get announcementLabel => 'Announcement text';

  @override
  String get lockRoomLabel => 'Locked room';

  @override
  String get tagsLabel => 'Tags';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get stopMusic => 'Stop music';

  @override
  String get nowPlaying => 'Now playing';

  @override
  String get luckyBagAmount => 'Bag amount';

  @override
  String get luckyBagClaims => 'Number of shares';

  @override
  String get dropBag => 'Drop the bag';

  @override
  String get claimBag => 'Tap to claim your share!';

  @override
  String get pkOurRoom => 'Our room';

  @override
  String get pkRivalRoom => 'Rival';

  @override
  String get gamesTitle => 'Games';

  @override
  String get gameLudo => 'Ludo';

  @override
  String get gameUno => 'Uno';

  @override
  String get gameSdkNote => 'SDK integration — UI preview only';

  @override
  String get gameLaunch => 'Launch game';

  @override
  String get gameAddAi => 'Play vs bots 🤖';

  @override
  String get gameQuit => 'Leave game';

  @override
  String get gameWinnerLabel => 'Winner';

  @override
  String get gameTableWaiting => 'Players are joining the table…';

  @override
  String get createRoomTitle => 'Create your room';

  @override
  String get createRoomSubtitle => 'Become a host and invite your friends';

  @override
  String get createRoom => 'Create room';

  @override
  String get categoryLabel => 'Category';

  @override
  String get categoryFriends => 'Friends';

  @override
  String get categoryParty => 'Party';

  @override
  String get categoryMusic => 'Music';

  @override
  String get categoryGames => 'Games';

  @override
  String get passwordLabel => 'Password';

  @override
  String get walletTitle => 'My wallet';

  @override
  String get coinsLabel => 'Gold coins';

  @override
  String get diamondsLabel => 'Diamonds';

  @override
  String get rechargeTitle => 'Top up coins';

  @override
  String get exchange => 'Exchange';

  @override
  String get withdraw => 'Withdraw';

  @override
  String get transactionsTitle => 'History';

  @override
  String get firstRechargeBonus => 'First top-up bonus ×2 🎁';

  @override
  String get payWithStore => 'Pay via the app store';

  @override
  String get confirmPurchase => 'Confirm purchase';

  @override
  String get purchaseSuccess => 'Success! 🎉';

  @override
  String get doneLabel => 'Done';

  @override
  String get shopTitle => 'Shop';

  @override
  String get shopFrames => 'Frames';

  @override
  String get shopEntry => 'Entry';

  @override
  String get shopVehicles => 'Vehicles';

  @override
  String get shopBubbles => 'Bubbles';

  @override
  String get shopThemes => 'Themes';

  @override
  String get shopCards => 'Cards';

  @override
  String get shopIds => 'Special ID';

  @override
  String get shopPlates => 'Plates';

  @override
  String get buy => 'Buy';

  @override
  String get owned => 'Owned';

  @override
  String get permanent => 'Permanent';

  @override
  String durationDays(int days) {
    return '$days days';
  }

  @override
  String get bagTitle => 'My bag';

  @override
  String get equip => 'Equip';

  @override
  String get unequip => 'Unequip';

  @override
  String get equipped => 'Equipped';

  @override
  String get exchangeTitle => 'Exchange diamonds';

  @override
  String get exchangeRate => 'Every 100 diamonds = 80 gold coins';

  @override
  String get exchangeNow => 'Exchange now';

  @override
  String get withdrawTitle => 'Withdrawal request';

  @override
  String get withdrawBalanceLabel => 'Your diamond balance';

  @override
  String withdrawRateLabel(String usd) {
    return '1000 diamonds = $usd USD';
  }

  @override
  String withdrawMinLabel(int n) {
    return 'Minimum withdrawal: $n diamonds';
  }

  @override
  String get withdrawAmountHint => 'Diamonds amount';

  @override
  String get withdrawSubmit => 'Submit request';

  @override
  String get withdrawSuccess => 'Request received — under review 🕐';

  @override
  String get withdrawKycNeeded =>
      'Identity verification required — contact your agency';

  @override
  String get withdrawErrorMin => 'Below the minimum amount';

  @override
  String get withdrawErrorBalance => 'Not enough diamonds';

  @override
  String get withdrawMyRequests => 'My requests';

  @override
  String get withdrawStatusPending => 'Under review';

  @override
  String get withdrawStatusApproved => 'Approved';

  @override
  String get withdrawStatusPaid => 'Paid ✅';

  @override
  String get withdrawStatusRejected => 'Rejected (diamonds refunded)';

  @override
  String get withdrawNote =>
      'Withdrawals are for verified hosts via agencies — coming soon';

  @override
  String get insufficientDiamonds => 'Not enough diamonds';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get bioLabel => 'About me';

  @override
  String get fansLabel => 'Fans';

  @override
  String get followingLabel => 'Following';

  @override
  String get friendsLabel => 'Friends';

  @override
  String get visitorsLabel => 'Visitors';

  @override
  String get giftWallTitle => 'Gift wall';

  @override
  String get medalsTitle => 'Medals';

  @override
  String get seeAll => 'See all';

  @override
  String get levelsCenter => 'Levels center';

  @override
  String get vipCenter => 'VIP center';

  @override
  String get cpCenter => 'CP center';

  @override
  String get wealthTitle => 'Wealth';

  @override
  String get charmTitle => 'Charm';

  @override
  String levelN(int n) {
    return 'Level $n';
  }

  @override
  String toNextLevel(int n) {
    return '$n points to next level';
  }

  @override
  String get howToWealth =>
      'How to level up? Send gifts, top up coins, join events';

  @override
  String get howToCharm =>
      'How to level up? Receive gifts and be loved in rooms';

  @override
  String get vipPrivileges => 'Privileges';

  @override
  String get vipActivate => 'Activate / renew';

  @override
  String get vipPerkEntry => 'Premium room entry';

  @override
  String get vipPerkFrame => 'Exclusive frame';

  @override
  String get vipPerkBadge => 'VIP badge by your name';

  @override
  String get vipPerkGifts => 'Exclusive gifts';

  @override
  String get vipPerkSeat => 'Seat priority';

  @override
  String get vipPerkShield => 'Kick protection';

  @override
  String get cpNoPartner => 'No partner yet — pick your soulmate 💞';

  @override
  String get cpInvitePartner => 'Invite a partner';

  @override
  String get cpAnniversary => 'Anniversary';

  @override
  String cpDaysTogether(int n) {
    return '$n days together';
  }

  @override
  String get sendMessageAction => 'Message';

  @override
  String get addFriend => 'Add friend';

  @override
  String get inviteCp => 'Invite CP';

  @override
  String get block => 'Block';

  @override
  String get blockedToast => 'Blocked 🚫';

  @override
  String get messagesEmpty => 'No conversations yet — pull to refresh';

  @override
  String get chatToday => 'Today';

  @override
  String get chatYesterday => 'Yesterday';

  @override
  String get contentBlocked => 'Content violates community guidelines 🛡️';

  @override
  String get reportedToast => 'Report sent, thank you 🛡️';

  @override
  String get cpLinked => 'Congrats! You are now a CP couple 💞';

  @override
  String get momentsTab => 'Moments';

  @override
  String get newMoment => 'New moment';

  @override
  String get momentHint => 'What\'s on your mind? Share your moment…';

  @override
  String get publish => 'Publish';

  @override
  String get attachPhoto => 'Attach a photo';

  @override
  String get commentsTitle => 'Comments';

  @override
  String get writeComment => 'Write a comment…';

  @override
  String get shareAction => 'Share';

  @override
  String get sharedToast => 'Shared ✨';

  @override
  String get chatsTab => 'Chats';

  @override
  String get interactionsTab => 'Interactions';

  @override
  String get systemTab => 'System';

  @override
  String get voiceMessage => 'Voice message';

  @override
  String get imageMessage => 'Photo 🖼️';

  @override
  String get giftDmText => 'Sent you a gift';

  @override
  String get eventOngoing => 'Live now';

  @override
  String get eventUpcoming => 'Upcoming';

  @override
  String get eventRules => 'Rules';

  @override
  String get eventRewards => 'Rewards';

  @override
  String get participate => 'Join now';

  @override
  String get checkInTitle => 'Daily check-in';

  @override
  String get checkInClaim => 'Claim today\'s reward';

  @override
  String get checkInDone => 'Today\'s reward claimed ✔';

  @override
  String dayN(int n) {
    return 'Day $n';
  }

  @override
  String get questsTitle => 'Quests';

  @override
  String get questDaily => 'Daily';

  @override
  String get questWeekly => 'Weekly';

  @override
  String get claim => 'Claim';

  @override
  String get claimedLabel => 'Done ✔';

  @override
  String get wheelTitle => 'Lucky wheel';

  @override
  String spinLabel(int cost) {
    return 'Spin · $cost 🪙';
  }

  @override
  String get wheelOddsNote => 'Published odds: each segment 12.5%';

  @override
  String youWon(String prize) {
    return 'You won $prize';
  }

  @override
  String get rankingsTitle => 'Rankings';

  @override
  String get scopeDay => 'Day';

  @override
  String get scopeWeek => 'Week';

  @override
  String get scopeMonth => 'Month';

  @override
  String get scopeAll => 'All';

  @override
  String get rankRooms => 'Rooms';

  @override
  String get rankDonors => 'Donors';

  @override
  String get rankReceivers => 'Receivers';

  @override
  String get rankStars => 'Stars';

  @override
  String get rankAgencies => 'Agencies';

  @override
  String get agencyTitle => 'Agency';

  @override
  String get agencyHosts => 'Hosts';

  @override
  String get agencyJoin => 'Join as a host';

  @override
  String get agencyJoined => 'Request received — we will contact you ✨';

  @override
  String get agencyManage => 'Manage hosts';

  @override
  String get agencyRevenue => 'This month\'s revenue';

  @override
  String agencyHours(int n) {
    return '$n h';
  }

  @override
  String get clubTitle => 'Club';

  @override
  String get clubMembers => 'Members';

  @override
  String get clubRoom => 'Club room';

  @override
  String get clubJoinRoom => 'Enter room';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsAccount => 'Account & security';

  @override
  String get settingsLinkedAccounts => 'Linked accounts';

  @override
  String get settingsPhone => 'Phone number';

  @override
  String get settingsPrivacy => 'Privacy';

  @override
  String get settingsWhoCanMessage => 'Who can message me';

  @override
  String get everyone => 'Everyone';

  @override
  String get friendsOnly => 'Friends only';

  @override
  String get nobody => 'Nobody';

  @override
  String get settingsBlockList => 'Block list';

  @override
  String get unblock => 'Unblock';

  @override
  String get blockListEmpty => 'No blocked users';

  @override
  String get settingsInvisible => 'Invisible mode';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get notifRooms => 'Room invites';

  @override
  String get notifMessages => 'Private messages';

  @override
  String get notifEvents => 'Events & offers';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsSeasonalTheme => 'Seasonal theme';

  @override
  String get themeRoyal => 'Royal night';

  @override
  String get themeRamadan => 'Ramadan nights';

  @override
  String get settingsTeenMode => 'Teen mode';

  @override
  String get settingsHelp => 'Help & feedback';

  @override
  String get settingsReportProblem => 'Report a problem';

  @override
  String get settingsAbout => 'About';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirm => 'Do you want to log out?';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'Your account will be permanently deleted. Are you sure?';

  @override
  String get confirm => 'Confirm';

  @override
  String get offlineBanner => 'No internet connection 📡';

  @override
  String get maintenanceTitle => 'Scheduled maintenance';

  @override
  String get maintenanceBody =>
      'We\'ll be back soon with a better experience 🛠️';

  @override
  String get statesSection => 'Global states';

  @override
  String get sitHere => 'Sit here 🎤';
}
