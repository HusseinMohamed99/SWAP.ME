/// Asset paths consumed across the app.
///
/// The 3D artwork is the logo only ([logo]); every in-app icon is a
/// flat custom SVG under `assets/icons/` in the Baddilha icon language
/// (chunky rounded strokes, organic shapes, violet swap dot).
abstract final class AppAssets {
  static const String logo = 'assets/branding/baddilha_logo.webp';
  static const String logoSvg = 'assets/branding/baddilha_logo.svg';

  static const String iconHome = 'assets/icons/home.svg';
  static const String iconBell = 'assets/icons/bell.svg';
  static const String iconAdsBox = 'assets/icons/ads_box.svg';
  static const String iconUser = 'assets/icons/user.svg';
  static const String iconAdd = 'assets/icons/add.svg';
  static const String iconSearch = 'assets/icons/search.svg';
  static const String iconHeart = 'assets/icons/heart.svg';
  static const String iconSwap = 'assets/icons/swap.svg';
  static const String iconShare = 'assets/icons/share.svg';
  static const String iconEdit = 'assets/icons/edit.svg';
  static const String iconTrash = 'assets/icons/trash.svg';
  static const String iconEye = 'assets/icons/eye.svg';
  static const String iconEyeOff = 'assets/icons/eye_off.svg';
  static const String iconStar = 'assets/icons/star.svg';
  static const String iconLocation = 'assets/icons/location.svg';
  static const String iconClock = 'assets/icons/clock.svg';
  static const String iconCamera = 'assets/icons/camera.svg';
  static const String iconMore = 'assets/icons/more.svg';
  static const String iconBack = 'assets/icons/back.svg';
  static const String iconChevronDown = 'assets/icons/chevron_down.svg';
  static const String iconMail = 'assets/icons/mail.svg';
  static const String iconLock = 'assets/icons/lock.svg';
  static const String iconPerson = 'assets/icons/person.svg';
  static const String iconPhone = 'assets/icons/phone.svg';
  static const String iconCalendar = 'assets/icons/calendar.svg';
  static const String iconCategories = 'assets/icons/categories.svg';
  static const String iconSettings = 'assets/icons/settings.svg';
  static const String iconLanguage = 'assets/icons/language.svg';
  static const String iconSun = 'assets/icons/sun.svg';
  static const String iconMoon = 'assets/icons/moon.svg';
  static const String iconLogout = 'assets/icons/logout.svg';
  static const String iconImage = 'assets/icons/image.svg';
  static const String iconUpload = 'assets/icons/upload.svg';
  static const String iconCheck = 'assets/icons/check.svg';
  static const String iconTag = 'assets/icons/tag.svg';
  static const String iconPhoneDevice = 'assets/icons/phone_device.svg';
  static const String iconGift = 'assets/icons/gift.svg';
  static const String iconChat = 'assets/icons/chat.svg';
  static const String iconSend = 'assets/icons/send.svg';
  static const String iconStarFilled = 'assets/icons/star_filled.svg';
  static const String iconCash = 'assets/icons/cash.svg';
  static const String iconStats = 'assets/icons/stats.svg';
  static const String iconCondition = 'assets/icons/condition.svg';
  static const String iconFlag = 'assets/icons/flag.svg';
  static const String iconBan = 'assets/icons/ban.svg';
  static const String iconShield = 'assets/icons/shield.svg';
  static const String iconMatch = 'assets/icons/match.svg';
  static const String iconBookmark = 'assets/icons/bookmark.svg';
  static const String iconChain = 'assets/icons/chain.svg';

  /// Every custom icon asset; used by tests to prove none is missing.
  static const List<String> allIcons = [
    iconHome,
    iconBell,
    iconAdsBox,
    iconUser,
    iconAdd,
    iconSearch,
    iconHeart,
    iconSwap,
    iconShare,
    iconEdit,
    iconTrash,
    iconEye,
    iconEyeOff,
    iconStar,
    iconLocation,
    iconClock,
    iconCamera,
    iconMore,
    iconBack,
    iconChevronDown,
    iconMail,
    iconLock,
    iconPerson,
    iconPhone,
    iconCalendar,
    iconCategories,
    iconSettings,
    iconLanguage,
    iconSun,
    iconMoon,
    iconLogout,
    iconImage,
    iconUpload,
    iconCheck,
    iconTag,
    iconPhoneDevice,
    iconGift,
    iconChat,
    iconSend,
    iconStarFilled,
    iconCash,
    iconStats,
    iconCondition,
    iconFlag,
    iconBan,
    iconShield,
    iconMatch,
    iconBookmark,
    iconChain,
  ];
}
