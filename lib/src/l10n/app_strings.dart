import 'package:material_ui/material_ui.dart';

enum AppLanguage {
  english('en', 'English', 'EN'),
  french('fr', 'Français', 'FR'),
  spanish('es', 'Español', 'ES'),
  german('de', 'Deutsch', 'DE'),
  arabic('ar', 'العربية', 'AR');

  const AppLanguage(this.code, this.nativeName, this.shortCode);
  final String code;
  final String nativeName;
  final String shortCode;

  bool get isRtl => this == AppLanguage.arabic;
  TextDirection get textDirection =>
      isRtl ? TextDirection.rtl : TextDirection.ltr;

  static AppLanguage fromCode(String? code) {
    if (code == null) return AppLanguage.english;
    for (final lang in values) {
      if (lang.code == code) return lang;
    }
    return AppLanguage.english;
  }
}

/// Centralized application strings across English (default), French, Spanish,
/// German, and Arabic. Updated reactively from [AppStateController].
@immutable
class AppStrings {
  const AppStrings._({
    required this.language,
    // Nav & Shell
    required this.navHome,
    required this.navStories,
    required this.navDaily,
    required this.navGallery,
    required this.navSettings,
    required this.openStudioFab,
    // Common
    required this.cancel,
    required this.reset,
    required this.delete,
    required this.done,
    required this.close,
    required this.send,
    required this.home,
    required this.owned,
    // Auth
    required this.authSubtitleSignUp,
    required this.authSubtitleSignIn,
    required this.signIn,
    required this.signUp,
    required this.artistName,
    required this.email,
    required this.password,
    required this.artistAvatar,
    required this.createAccount,
    required this.orStartSketching,
    required this.continueAsGuest,
    required this.languageLabel,
    required this.languageAutoEnglishHint,
    required this.errNameShort,
    required this.errInvalidEmail,
    required this.errPasswordShort,
    required this.errEmailExists,
    required this.errEmptyFields,
    required this.errNoAccountFoundPrefix,
    required this.errWrongPassword,
    // Home & Hero
    required this.heroWhatsNewTitle,
    required this.heroChristmasStoryLead,
    required this.heroChristmasStoryBody,
    required this.heroChristmasCardsLead,
    required this.heroChristmasCardsBody,
    required this.heroChristmasStickersLead,
    required this.heroChristmasStickersBody,
    required this.heroUnlockWayLead,
    required this.heroUnlockWayBody,
    required this.heroBtnPurchaseTools,
    required this.heroBtnGetPro,
    required this.heroBtnProActive,
    required this.coloringStorybooksHeading,
    required this.scenesInspoBadge,
    required this.dailyPromptPrefix,
    required this.dailyPromptDoneSub,
    required this.coloringStoreHeading,
    required this.proUnlockedBadge,
    required this.filterAllPics,
    required this.filterFree,
    required this.filterPayToColor,
    required this.filterAll,
    // Stories
    required this.coloringStoriesTitle,
    required this.interactiveStorybooks,
    required this.storiesSubtitle,
    // Daily
    required this.dailyRitualTitle,
    required this.dayStreakSuffix,
    required this.toGoldSuffix,
    required this.ritualDoneMsg,
    required this.ritualTodoMsg,
    required this.dailyRitualCalendarTitle,
    required this.midnightRevealBadge,
    required this.calendarFooterNote,
    required this.suggestedRitualPalette,
    required this.startTodaysRitual,
    required this.checkIn,
    // Gallery
    required this.myGalleryTitle,
    required this.myLibraryTab,
    required this.myWorksTab,
    required this.filterPurchased,
    required this.filterBookmarked,
    required this.emptyPurchased,
    required this.emptyBookmarked,
    required this.emptyLibrary,
    required this.emptyLibraryBody,
    required this.phoneGalleryBtn,
    required this.colorFreshBtn,
    required this.openStudioBtn,
    required this.deleteArtworkTitle,
    required this.exploreStoreBtn,
    // Settings & Account
    required this.accountTitle,
    required this.guestBadge,
    required this.memberBadge,
    required this.statArtworks,
    required this.statStreak,
    required this.statFavorites,
    required this.editProfile,
    required this.signOut,
    required this.subscriptionAndReceiptTitle,
    required this.brushHavenPlan,
    required this.proActiveBadge,
    required this.standardBadge,
    required this.planActiveDesc,
    required this.planStandardDesc,
    required this.subscribeProBtn,
    required this.accountRequiredTitle,
    required this.accountRequiredBody,
    required this.accountRequiredCta,
    required this.guestProBlockedHint,
    required this.proMonthlyToggle,
    required this.proMonthlyActiveSub,
    required this.proMonthlyFreeSub,
    required this.autoRenewToggle,
    required this.autoRenewSub,
    required this.monthlyReceiptTitle,
    required this.noMonthlyPurchases,
    required this.monthlyTotalLabel,
    required this.permanentlyOwnedArtworksSuffix,
    required this.preferencesTitle,
    required this.appLanguageTitle,
    required this.appLanguageSub,
    required this.surfaceThemeTitle,
    required this.workspaceModeTitle,
    required this.easyModeLabel,
    required this.studioModeLabel,
    required this.advancedSettingsTitle,
    required this.advancedSettingsSub,
    required this.paperTextureOverlay,
    required this.canvasPaperTone,
    required this.defaultBrushSize,
    required this.defaultOpacity,
    required this.canvasGestureShortcuts,
    required this.gestureShortcutsSub,
    required this.slidersOnRight,
    required this.slidersOnRightSub,
    required this.hapticFeedback,
    required this.hapticFeedbackSub,
    required this.confirmBeforeClear,
    required this.dailyReminders,
    required this.resetProgressBtn,
    required this.resetDialogTitle,
    required this.resetDialogBody,
    required this.editProfileTitle,
    required this.saveChanges,
    // Try & Buy Tools
    required this.tryToolsTitle,
    required this.tryToolsSub,
    required this.drawHereToTestPrefix,
    required this.allLabel,
    required this.featuresCountLabel,
    required this.proBrushesFilter,
    required this.inCartSuffix,
    required this.continueToPay,
    required this.addedCheck,
    required this.receiptSheetTitle,
    required this.receiptSheetSub,
    required this.selectedPrefix,
    required this.totalPrefix,
    required this.payAndUnlockPrefix,
    required this.selectItemToPayBtn,
    required this.changeCartBtn,
    required this.exitToHomeBtn,
    required this.addToolFirstSnack,
    // Studio
    required this.leaveStudioTitle,
    required this.leaveStudioBody,
    required this.keepColoring,
    required this.saveAndExit,
    required this.exitBtn,
    required this.clearPageTitle,
    required this.clearPageBody,
    required this.clearPageBtn,
    required this.easyModeShort,
    required this.studioModeShort,
    required this.toolsTab,
    required this.brushesTab,
    required this.effectsTab,
    required this.texturesTab,
    required this.swatchesTab,
  });

  final AppLanguage language;
  final String navHome;
  final String navStories;
  final String navDaily;
  final String navGallery;
  final String navSettings;
  final String openStudioFab;
  final String cancel;
  final String reset;
  final String delete;
  final String done;
  final String close;
  final String send;
  final String home;
  final String owned;
  final String authSubtitleSignUp;
  final String authSubtitleSignIn;
  final String signIn;
  final String signUp;
  final String artistName;
  final String email;
  final String password;
  final String artistAvatar;
  final String createAccount;
  final String orStartSketching;
  final String continueAsGuest;
  final String languageLabel;
  final String languageAutoEnglishHint;
  final String errNameShort;
  final String errInvalidEmail;
  final String errPasswordShort;
  final String errEmailExists;
  final String errEmptyFields;
  final String errNoAccountFoundPrefix;
  final String errWrongPassword;
  final String heroWhatsNewTitle;
  final String heroChristmasStoryLead;
  final String heroChristmasStoryBody;
  final String heroChristmasCardsLead;
  final String heroChristmasCardsBody;
  final String heroChristmasStickersLead;
  final String heroChristmasStickersBody;
  final String heroUnlockWayLead;
  final String heroUnlockWayBody;
  final String heroBtnPurchaseTools;
  final String heroBtnGetPro;
  final String heroBtnProActive;
  final String coloringStorybooksHeading;
  final String scenesInspoBadge;
  final String dailyPromptPrefix;
  final String dailyPromptDoneSub;
  final String coloringStoreHeading;
  final String proUnlockedBadge;
  final String filterAllPics;
  final String filterFree;
  final String filterPayToColor;
  final String filterAll;
  final String coloringStoriesTitle;
  final String interactiveStorybooks;
  final String storiesSubtitle;
  final String dailyRitualTitle;
  final String dayStreakSuffix;
  final String toGoldSuffix;
  final String ritualDoneMsg;
  final String ritualTodoMsg;
  final String dailyRitualCalendarTitle;
  final String midnightRevealBadge;
  final String calendarFooterNote;
  final String suggestedRitualPalette;
  final String startTodaysRitual;
  final String checkIn;
  final String myGalleryTitle;
  final String myLibraryTab;
  final String myWorksTab;
  final String filterPurchased;
  final String filterBookmarked;
  final String emptyPurchased;
  final String emptyBookmarked;
  final String emptyLibrary;
  final String emptyLibraryBody;
  final String phoneGalleryBtn;
  final String colorFreshBtn;
  final String openStudioBtn;
  final String deleteArtworkTitle;
  final String exploreStoreBtn;
  final String accountTitle;
  final String guestBadge;
  final String memberBadge;
  final String statArtworks;
  final String statStreak;
  final String statFavorites;
  final String editProfile;
  final String signOut;
  final String subscriptionAndReceiptTitle;
  final String brushHavenPlan;
  final String proActiveBadge;
  final String standardBadge;
  final String planActiveDesc;
  final String planStandardDesc;
  final String subscribeProBtn;
  final String accountRequiredTitle;
  final String accountRequiredBody;
  final String accountRequiredCta;
  final String guestProBlockedHint;
  final String proMonthlyToggle;
  final String proMonthlyActiveSub;
  final String proMonthlyFreeSub;
  final String autoRenewToggle;
  final String autoRenewSub;
  final String monthlyReceiptTitle;
  final String noMonthlyPurchases;
  final String monthlyTotalLabel;
  final String permanentlyOwnedArtworksSuffix;
  final String preferencesTitle;
  final String appLanguageTitle;
  final String appLanguageSub;
  final String surfaceThemeTitle;
  final String workspaceModeTitle;
  final String easyModeLabel;
  final String studioModeLabel;
  final String advancedSettingsTitle;
  final String advancedSettingsSub;
  final String paperTextureOverlay;
  final String canvasPaperTone;
  final String defaultBrushSize;
  final String defaultOpacity;
  final String canvasGestureShortcuts;
  final String gestureShortcutsSub;
  final String slidersOnRight;
  final String slidersOnRightSub;
  final String hapticFeedback;
  final String hapticFeedbackSub;
  final String confirmBeforeClear;
  final String dailyReminders;
  final String resetProgressBtn;
  final String resetDialogTitle;
  final String resetDialogBody;
  final String editProfileTitle;
  final String saveChanges;
  final String tryToolsTitle;
  final String tryToolsSub;
  final String drawHereToTestPrefix;
  final String allLabel;
  final String featuresCountLabel;
  final String proBrushesFilter;
  final String inCartSuffix;
  final String continueToPay;
  final String addedCheck;
  final String receiptSheetTitle;
  final String receiptSheetSub;
  final String selectedPrefix;
  final String totalPrefix;
  final String payAndUnlockPrefix;
  final String selectItemToPayBtn;
  final String changeCartBtn;
  final String exitToHomeBtn;
  final String addToolFirstSnack;
  final String leaveStudioTitle;
  final String leaveStudioBody;
  final String keepColoring;
  final String saveAndExit;
  final String exitBtn;
  final String clearPageTitle;
  final String clearPageBody;
  final String clearPageBtn;
  final String easyModeShort;
  final String studioModeShort;
  final String toolsTab;
  final String brushesTab;
  final String effectsTab;
  final String texturesTab;
  final String swatchesTab;

  String dayUnlocksMidnight(int day) => switch (language) {
        AppLanguage.english => 'Day $day unlocks after midnight (00:00)!',
        AppLanguage.french => 'Le jour $day se débloque après minuit (00:00) !',
        AppLanguage.spanish => '¡El día $day se desbloquea tras la medianoche (00:00)!',
        AppLanguage.german => 'Tag $day wird nach Mitternacht (00:00) freigeschaltet!',
        AppLanguage.arabic => 'يُفتح اليوم $day بعد منتصف الليل (00:00)!',
      };

  String deleteArtworkConfirm(String title) => switch (language) {
        AppLanguage.english => 'Remove "$title" from your saved Works?',
        AppLanguage.french => 'Supprimer « $title » de vos œuvres enregistrées ?',
        AppLanguage.spanish => '¿Eliminar "$title" de tus obras guardadas?',
        AppLanguage.german => '„$title“ aus deinen gespeicherten Werken entfernen?',
        AppLanguage.arabic => 'هل تريد إزالة "$title" من أعمالك المحفوظة؟',
      };

  String unlockedToolsSnack(int count) => switch (language) {
        AppLanguage.english =>
          'Unlocked $count monthly tool${count == 1 ? '' : 's'}! View your receipt anytime in Settings.',
        AppLanguage.french =>
          '$count outil${count == 1 ? '' : 's'} mensuel${count == 1 ? '' : 's'} débloqué${count == 1 ? '' : 's'} ! Consultez le reçu dans Paramètres.',
        AppLanguage.spanish =>
          '¡$count herramienta${count == 1 ? '' : 's'} mensual${count == 1 ? '' : 'es'} desbloqueada${count == 1 ? '' : 's'}! Consulta tu recibo en Ajustes.',
        AppLanguage.german =>
          '$count monatliche${count == 1 ? 's' : ''} Tool${count == 1 ? '' : 's'} freigeschaltet! Beleg jederzeit in Einstellungen ansehen.',
        AppLanguage.arabic =>
          'تم فتح $count أداة شهرية! يمكنك عرض الفاتورة في الإعدادات.',
      };

  String itemsInCartText(int count) => switch (language) {
        AppLanguage.english => '$count item${count == 1 ? '' : 's'} in cart',
        AppLanguage.french => '$count article${count == 1 ? '' : 's'} dans le panier',
        AppLanguage.spanish => '$count artículo${count == 1 ? '' : 's'} en el carrito',
        AppLanguage.german => '$count Artikel im Warenkorb',
        AppLanguage.arabic => '$count عناصر في السلة',
      };

  String get restoreLabel => switch (language) {
        AppLanguage.english => 'Restore',
        AppLanguage.french => 'Restaurer',
        AppLanguage.spanish => 'Restaurar',
        AppLanguage.german => 'Wiederherst.',
        AppLanguage.arabic => 'استعادة',
      };

  String get signInOrUpShort => switch (language) {
        AppLanguage.english => 'Sign In / Up',
        AppLanguage.french => 'Connexion',
        AppLanguage.spanish => 'Entrar',
        AppLanguage.german => 'Anmelden',
        AppLanguage.arabic => 'دخول / تسجيل',
      };

  String get rememberMeLabel => switch (language) {
        AppLanguage.english => 'Remember me',
        AppLanguage.french => 'Se souvenir de moi',
        AppLanguage.spanish => 'Recordarme',
        AppLanguage.german => 'Angemeldet bleiben',
        AppLanguage.arabic => 'تذكرني',
      };

  String get storyPaywallTitleAccent => switch (language) {
        AppLanguage.english => 'Story Packs',
        AppLanguage.french => 'Packs Histoires',
        AppLanguage.spanish => 'Packs Cuentos',
        AppLanguage.german => 'Story-Pakete',
        AppLanguage.arabic => 'حزم القصص',
      };

  String get storyPaywallSubtitle => switch (language) {
        AppLanguage.english =>
          '€1.00 per pack • Unlocked forever • Separate from Monthly PRO',
        AppLanguage.french =>
          '1,00 € par pack • Débloqué à vie • Hors abonnement PRO',
        AppLanguage.spanish =>
          '1,00 € por pack • Tuyos para siempre • Aparte de PRO',
        AppLanguage.german =>
          '1,00 € pro Paket • Für immer frei • Separat vom Monats-PRO',
        AppLanguage.arabic =>
          '€1.00 لكل حزمة • مفتوحة للأبد • منفصلة عن اشتراك PRO',
      };

  String get storyPaywallBubble => switch (language) {
        AppLanguage.english => 'Pick 1 or more story packs • Yours forever 📚',
        AppLanguage.french => 'Choisissez 1 ou plusieurs packs • À vie 📚',
        AppLanguage.spanish => 'Elige 1 o más packs • Para siempre 📚',
        AppLanguage.german => '1 oder mehrere Pakete wählen • Für immer 📚',
        AppLanguage.arabic => 'اختر حزمة أو أكثر • ملكك للأبد 📚',
      };

  String get selectAllLabel => switch (language) {
        AppLanguage.english => 'Select All',
        AppLanguage.french => 'Tout sélectionner',
        AppLanguage.spanish => 'Seleccionar todo',
        AppLanguage.german => 'Alle wählen',
        AppLanguage.arabic => 'تحديد الكل',
      };

  String get clearAllLabel => switch (language) {
        AppLanguage.english => 'Clear',
        AppLanguage.french => 'Effacer',
        AppLanguage.spanish => 'Limpiar',
        AppLanguage.german => 'Leeren',
        AppLanguage.arabic => 'مسح',
      };

  String get ownedForeverLabel => switch (language) {
        AppLanguage.english => 'OWNED',
        AppLanguage.french => 'ACQUIS',
        AppLanguage.spanish => 'TUYO',
        AppLanguage.german => 'GEKAUFT',
        AppLanguage.arabic => 'مملوكة',
      };

  String get storyPaywallTrustLine => switch (language) {
        AppLanguage.english => 'One-time €1.00/pack • No monthly fees, yours forever',
        AppLanguage.french => 'Achat unique 1,00 €/pack • Sans abonnement, à vie',
        AppLanguage.spanish => 'Pago único 1,00 €/pack • Sin cuotas, para siempre',
        AppLanguage.german => 'Einmalig 1,00 €/Paket • Kein Abo, für immer deins',
        AppLanguage.arabic => 'دفع لمرة واحدة €1.00/حزمة • بدون اشتراك شهري، للأبد',
      };

  String get selectStoryPacksCta => switch (language) {
        AppLanguage.english => 'Select 1 or more packs above',
        AppLanguage.french => 'Sélectionnez 1 ou plusieurs packs ci-dessus',
        AppLanguage.spanish => 'Selecciona 1 o más packs arriba',
        AppLanguage.german => 'Mindestens 1 Paket oben wählen',
        AppLanguage.arabic => 'اختر حزمة أو أكثر أعلاه',
      };

  String get allStoryPacksOwnedCta => switch (language) {
        AppLanguage.english => 'All Story Packs Owned Forever',
        AppLanguage.french => 'Tous les packs histoires acquis à vie',
        AppLanguage.spanish => 'Todos los packs son tuyos para siempre',
        AppLanguage.german => 'Alle Story-Pakete bereits für immer frei',
        AppLanguage.arabic => 'جميع حزم القصص مملوكة للأبد',
      };

  String get packWordSingular => switch (language) {
        AppLanguage.english => 'Pack',
        AppLanguage.french => 'Pack',
        AppLanguage.spanish => 'Pack',
        AppLanguage.german => 'Paket',
        AppLanguage.arabic => 'حزمة',
      };

  String get packWordPlural => switch (language) {
        AppLanguage.english => 'Packs',
        AppLanguage.french => 'Packs',
        AppLanguage.spanish => 'Packs',
        AppLanguage.german => 'Pakete',
        AppLanguage.arabic => 'حزم',
      };

  String get storyPaywallFooter => switch (language) {
        AppLanguage.english =>
          'Story Packs are permanent one-time purchases (€1.00 each) and are not included in BrushHaven PRO Monthly.',
        AppLanguage.french =>
          'Les packs d’histoires sont des achats définitifs (1,00 € pièce) et ne sont pas inclus dans BrushHaven PRO Mensuel.',
        AppLanguage.spanish =>
          'Los packs de cuentos son compras únicas permanentes (1,00 € cada uno) y no se incluyen en PRO Mensual.',
        AppLanguage.german =>
          'Story-Pakete sind dauerhafte Einmalkäufe (je 1,00 €) und nicht im Monats-PRO enthalten.',
        AppLanguage.arabic =>
          'حزم القصص هي مشتريات دائمة لمرة واحدة (€1.00 لكل حزمة) وليست مشمولة في اشتراك PRO الشهري.',
      };

  String get unlockStoryPackBtnLabel => switch (language) {
        AppLanguage.english => 'Unlock Story Pack • €1.00 Forever',
        AppLanguage.french => 'Débloquer le Pack • 1,00 € à vie',
        AppLanguage.spanish => 'Desbloquear Pack • 1,00 € siempre',
        AppLanguage.german => 'Paket freischalten • 1,00 € für immer',
        AppLanguage.arabic => 'افتح حزمة القصة • €1.00 للأبد',
      };

  String get ownedStoryPacksLabel => switch (language) {
        AppLanguage.english => 'Owned Story Packs (€1.00 forever each)',
        AppLanguage.french => 'Packs Histoires acquis (1,00 € à vie)',
        AppLanguage.spanish => 'Packs de Cuentos propios (1,00 € siempre)',
        AppLanguage.german => 'Eigene Story-Pakete (je 1,00 € für immer)',
        AppLanguage.arabic => 'حزم القصص المملوكة (€1.00 للأبد لكل حزمة)',
      };

  List<String> get monthNames => switch (language) {
        AppLanguage.english => const [
            'January', 'February', 'March', 'April', 'May', 'June',
            'July', 'August', 'September', 'October', 'November', 'December',
          ],
        AppLanguage.french => const [
            'Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin',
            'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre',
          ],
        AppLanguage.spanish => const [
            'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
            'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre',
          ],
        AppLanguage.german => const [
            'Januar', 'Februar', 'März', 'April', 'Mai', 'Juni',
            'Juli', 'August', 'September', 'Oktober', 'November', 'Dezember',
          ],
        AppLanguage.arabic => const [
            'يناير', 'فبراير', 'مارس', 'أبريل', 'مايو', 'يونيو',
            'يوليو', 'أغسطس', 'سبتمبر', 'أكتوبر', 'نوفمبر', 'ديسمبر',
          ],
      };

  List<String> get weekdayHeaders => switch (language) {
        AppLanguage.english => const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
        AppLanguage.french => const ['L', 'M', 'M', 'J', 'V', 'S', 'D'],
        AppLanguage.spanish => const ['L', 'M', 'X', 'J', 'V', 'S', 'D'],
        AppLanguage.german => const ['M', 'D', 'M', 'D', 'F', 'S', 'S'],
        AppLanguage.arabic => const ['إ', 'ث', 'أ', 'خ', 'ج', 'س', 'ح'],
      };

  static AppLanguage _currentLanguage = AppLanguage.english;
  static AppLanguage get currentLanguage => _currentLanguage;
  static AppStrings get current => of(_currentLanguage);

  static void setLanguage(AppLanguage lang) {
    _currentLanguage = lang;
  }

  static AppStrings of(AppLanguage lang) => switch (lang) {
        AppLanguage.english => _en,
        AppLanguage.french => _fr,
        AppLanguage.spanish => _es,
        AppLanguage.german => _de,
        AppLanguage.arabic => _ar,
      };

  static const AppStrings _en = AppStrings._(
    language: AppLanguage.english,
    navHome: 'Home',
    navStories: 'Stories',
    navDaily: 'Daily',
    navGallery: 'Gallery',
    navSettings: 'Settings',
    openStudioFab: 'Open Studio',
    cancel: 'Cancel',
    reset: 'Reset',
    delete: 'Delete',
    done: 'Done',
    close: 'Close',
    send: 'Send',
    home: 'Home',
    owned: 'Owned',
    authSubtitleSignUp: 'Craft your studio identity & save artworks forever',
    authSubtitleSignIn: 'Your calm digital coloring atelier & sticker studio',
    signIn: 'Sign In',
    signUp: 'Sign Up',
    artistName: 'Artist Name',
    email: 'Email',
    password: 'Password',
    artistAvatar: 'Artist Avatar',
    createAccount: 'Create Account',
    orStartSketching: 'or start sketching',
    continueAsGuest: 'Continue as Guest',
    languageLabel: 'Language',
    languageAutoEnglishHint: 'Defaults to English unless changed',
    errNameShort: 'Please enter your name (at least 2 characters).',
    errInvalidEmail: 'Please enter a valid email address.',
    errPasswordShort: 'Password must be at least 4 characters.',
    errEmailExists: 'An account with this email already exists. Please sign in instead.',
    errEmptyFields: 'Please enter both email and password.',
    errNoAccountFoundPrefix: 'No account found for ',
    errWrongPassword: 'Incorrect password. Please try again.',
    heroWhatsNewTitle: "What's New in This Winter Edition",
    heroChristmasStoryLead: 'Christmas Story:',
    heroChristmasStoryBody: " The Little Lantern's Journey — 10 scenes (€1.00/pack).",
    heroChristmasCardsLead: 'Christmas Cards:',
    heroChristmasCardsBody: ' 20 holiday & birthday cards to color & export.',
    heroChristmasStickersLead: 'Christmas Stickers:',
    heroChristmasStickersBody: ' 40+ chat PNG stickers & Open Canvas collages.',
    heroUnlockWayLead: 'Unlock Your Way:',
    heroUnlockWayBody: ' €4.00/mo PRO covers Store pics, cards, stickers & tools (excl. Story Packs) — or buy single pics (€0.10), tools (€0.25/mo) & Story Packs (€1.00 forever).',
    heroBtnPurchaseTools: 'Purchase Separate Tools',
    heroBtnGetPro: 'Get PRO • €4.00/mo',
    heroBtnProActive: 'PRO Active',
    coloringStorybooksHeading: 'Coloring Storybooks',
    scenesInspoBadge: 'Scenes • Inspo',
    dailyPromptPrefix: 'Daily Prompt',
    dailyPromptDoneSub: 'Completed today! Tap to paint a new variation.',
    coloringStoreHeading: 'Coloring Store',
    proUnlockedBadge: 'PRO UNLOCKED',
    filterAllPics: 'All Pics',
    filterFree: 'Free',
    filterPayToColor: 'Pay to Color',
    filterAll: 'All',
    coloringStoriesTitle: 'Coloring Stories',
    interactiveStorybooks: 'Interactive Storybooks',
    storiesSubtitle: 'Color each uncolored scene alongside its storyline, full-color Inspo artwork, and 20 colors picked from the original scene.',
    dailyRitualTitle: 'Daily Ritual',
    dayStreakSuffix: 'Day Streak',
    toGoldSuffix: 'd to Gold',
    ritualDoneMsg: 'Today’s ritual is glowing! Come back tomorrow to level up.',
    ritualTodoMsg: 'Color & save today’s prompt to grow your Atelier streak.',
    dailyRitualCalendarTitle: 'Daily Ritual Calendar',
    midnightRevealBadge: '00:00 Reveal',
    calendarFooterNote: 'Past days stay open to color. New daily artwork reveals automatically after midnight.',
    suggestedRitualPalette: 'Suggested Ritual Palette',
    startTodaysRitual: "Start Today's Ritual",
    checkIn: 'Check In',
    myGalleryTitle: 'My Gallery',
    myLibraryTab: 'My Library',
    myWorksTab: 'My Works',
    filterPurchased: 'Purchased',
    filterBookmarked: 'Bookmarked',
    emptyPurchased: 'No purchased pictures yet',
    emptyBookmarked: 'No bookmarked free pictures yet',
    emptyLibrary: 'Your personal Library is empty',
    emptyLibraryBody: 'Purchase paid pictures or bookmark free ones in the Store. Originals stay here so you can color them again anytime!',
    phoneGalleryBtn: 'Phone Gallery',
    colorFreshBtn: 'Color Fresh',
    openStudioBtn: 'Open Studio',
    deleteArtworkTitle: 'Delete artwork?',
    exploreStoreBtn: 'Browse Store',
    accountTitle: 'Account',
    guestBadge: 'Guest',
    memberBadge: 'Member',
    statArtworks: 'Artworks',
    statStreak: 'Streak',
    statFavorites: 'Favorites',
    editProfile: 'Edit Profile',
    signOut: 'Sign Out',
    subscriptionAndReceiptTitle: 'Subscription & Monthly Receipt',
    brushHavenPlan: 'BrushHaven Plan',
    proActiveBadge: 'PRO ACTIVE',
    standardBadge: 'STANDARD',
    planActiveDesc: 'All pics, stickers, cards & tools unlocked (€4.00/mo) • Stories sold in €1.00 packs',
    planStandardDesc: 'PRO (€4.00/mo) unlocks Store pics, cards & tools (Story Packs €1.00 sep.) or €0.25/tool',
    subscribeProBtn: 'Subscribe to PRO • €4.00/mo',
    accountRequiredTitle: 'Account Required',
    accountRequiredBody: 'Guests cannot become PRO or make purchases. Please sign in or create an account so your unlocks stay linked to you.',
    accountRequiredCta: 'Sign In / Sign Up',
    guestProBlockedHint: 'Guest account • Sign in or sign up to unlock PRO or purchase tools',
    proMonthlyToggle: 'BrushHaven PRO Monthly (€4.00/mo)',
    proMonthlyActiveSub: 'Active • Colored pages stay yours forever even if ended',
    proMonthlyFreeSub: 'All-access monthly plan',
    autoRenewToggle: 'Auto-Renew Monthly Subscription',
    autoRenewSub: 'When OFF, uncolored paid items & tools re-lock at month end',
    monthlyReceiptTitle: 'Monthly Purchases Receipt',
    noMonthlyPurchases: 'No separate monthly purchases yet',
    monthlyTotalLabel: 'Monthly Total',
    permanentlyOwnedArtworksSuffix: 'permanently owned artworks (€0.10 or colored under PRO)',
    preferencesTitle: 'Preferences',
    appLanguageTitle: 'App Language',
    appLanguageSub: 'Stays saved when you close the app (English by default)',
    surfaceThemeTitle: 'Surface Theme',
    workspaceModeTitle: 'Workspace Mode',
    easyModeLabel: 'Easy (Kids & Relax)',
    studioModeLabel: 'Studio (Pro Controls)',
    advancedSettingsTitle: 'Canvas & Advanced Settings',
    advancedSettingsSub: 'Paper texture, brush defaults, gestures & reset',
    paperTextureOverlay: 'Paper Texture Overlay',
    canvasPaperTone: 'Canvas Paper Tone',
    defaultBrushSize: 'Default Brush Size',
    defaultOpacity: 'Default Opacity',
    canvasGestureShortcuts: 'Canvas Gesture Shortcuts',
    gestureShortcutsSub: '2-finger tap Undo, 3-finger Redo & hold-to-eyedrop',
    slidersOnRight: 'Right-Edge Sliders (Left-Handed)',
    slidersOnRightSub: 'Place Size & Opacity sliders on the right edge',
    hapticFeedback: 'Haptic Feedback',
    hapticFeedbackSub: 'Gentle touch feedback on fills & undo',
    confirmBeforeClear: 'Confirm Before Clearing Page',
    dailyReminders: 'Daily Challenge Reminders',
    resetProgressBtn: 'Reset Saved Progress & Settings',
    resetDialogTitle: 'Reset saved progress?',
    resetDialogBody: 'This removes saved gallery artworks, streaks, event milestones, and resets progress to defaults.',
    editProfileTitle: 'Edit Profile',
    saveChanges: 'Save Changes',
    tryToolsTitle: 'Try & Buy Single Tools',
    tryToolsSub: 'Test any brush or feature live • €0.25/mo each',
    drawHereToTestPrefix: 'Draw here to test ',
    allLabel: 'All',
    featuresCountLabel: 'Features (3)',
    proBrushesFilter: 'PRO Brushes',
    inCartSuffix: 'in cart',
    continueToPay: 'Continue to Pay',
    addedCheck: 'Added ✓',
    receiptSheetTitle: 'Monthly Tools Receipt',
    receiptSheetSub: 'Unselect anything you want to skip before paying',
    selectedPrefix: 'Selected',
    totalPrefix: 'Total:',
    payAndUnlockPrefix: 'Pay & Unlock Selected',
    selectItemToPayBtn: 'Select an Item to Pay',
    changeCartBtn: 'Change Cart',
    exitToHomeBtn: 'Exit to Home',
    addToolFirstSnack: 'Add at least one brush or feature to your cart first.',
    leaveStudioTitle: 'Leave Coloring Studio?',
    leaveStudioBody: 'Your artwork stays cached while the app is open, or you can save it to My Works before leaving.',
    keepColoring: 'Keep Coloring',
    saveAndExit: 'Save & Exit',
    exitBtn: 'Exit',
    clearPageTitle: 'Clear this page?',
    clearPageBody: 'This will remove all colors on the current page. You can still tap Undo if needed.',
    clearPageBtn: 'Clear Page',
    easyModeShort: 'Easy',
    studioModeShort: 'Studio',
    toolsTab: 'Tools',
    brushesTab: 'Brushes',
    effectsTab: 'Effects',
    texturesTab: 'Textures',
    swatchesTab: 'Swatches',
  );

  static const AppStrings _fr = AppStrings._(
    language: AppLanguage.french,
    navHome: 'Accueil',
    navStories: 'Histoires',
    navDaily: 'Quotidien',
    navGallery: 'Galerie',
    navSettings: 'Paramètres',
    openStudioFab: 'Ouvrir Studio',
    cancel: 'Annuler',
    reset: 'Réinitialiser',
    delete: 'Supprimer',
    done: 'Terminé',
    close: 'Fermer',
    send: 'Partager',
    home: 'Accueil',
    owned: 'Acquis',
    authSubtitleSignUp: 'Créez votre profil et gardez vos œuvres pour toujours',
    authSubtitleSignIn: 'Votre atelier de coloriage numérique et autocollants',
    signIn: 'Connexion',
    signUp: 'Inscription',
    artistName: "Nom d'artiste",
    email: 'E-mail',
    password: 'Mot de passe',
    artistAvatar: "Avatar d'artiste",
    createAccount: 'Créer un compte',
    orStartSketching: 'ou commencer à dessiner',
    continueAsGuest: 'Continuer en invité',
    languageLabel: 'Langue',
    languageAutoEnglishHint: 'Anglais par défaut sauf modification',
    errNameShort: 'Veuillez entrer votre nom (min. 2 caractères).',
    errInvalidEmail: 'Veuillez saisir une adresse e-mail valide.',
    errPasswordShort: 'Le mot de passe doit contenir au moins 4 caractères.',
    errEmailExists: 'Un compte avec cet e-mail existe déjà.',
    errEmptyFields: 'Veuillez saisir votre e-mail et mot de passe.',
    errNoAccountFoundPrefix: 'Aucun compte trouvé pour ',
    errWrongPassword: 'Mot de passe incorrect. Veuillez réessayer.',
    heroWhatsNewTitle: 'Nouveautés de cette Édition Hiver',
    heroChristmasStoryLead: 'Histoire de Noël :',
    heroChristmasStoryBody: ' Le Voyage de la Petite Lanterne — 10 scènes (Pack 1,00 €).',
    heroChristmasCardsLead: 'Cartes de Noël :',
    heroChristmasCardsBody: ' 20 cartes de fêtes et vœux à colorier et exporter.',
    heroChristmasStickersLead: 'Stickers de Noël :',
    heroChristmasStickersBody: ' 40+ stickers PNG et collages Open Canvas.',
    heroUnlockWayLead: 'À votre rythme :',
    heroUnlockWayBody: ' PRO 4,00 €/mois couvre boutique, cartes, stickers & outils (hors Packs Histoires) — ou à l’unité (0,10 €), outils (0,25 €/mois) & Packs Histoires (1,00 € à vie).',
    heroBtnPurchaseTools: 'Acheter Outils Séparés',
    heroBtnGetPro: 'Passer PRO • 4,00 €/mois',
    heroBtnProActive: 'PRO Actif',
    coloringStorybooksHeading: 'Livres d’Histoires',
    scenesInspoBadge: 'Scènes • Inspo',
    dailyPromptPrefix: 'Défi du jour',
    dailyPromptDoneSub: 'Terminé aujourd’hui ! Touchez pour une nouvelle variante.',
    coloringStoreHeading: 'Boutique Coloriage',
    proUnlockedBadge: 'PRO DÉBLOQUÉ',
    filterAllPics: 'Toutes',
    filterFree: 'Gratuit',
    filterPayToColor: 'Payant',
    filterAll: 'Tout',
    coloringStoriesTitle: 'Histoires à Colorier',
    interactiveStorybooks: 'Histoires Interactives',
    storiesSubtitle: 'Coloriez chaque scène avec son récit, l’image d’inspiration couleur et ses 20 nuances.',
    dailyRitualTitle: 'Rituel Quotidien',
    dayStreakSuffix: 'Jours de suite',
    toGoldSuffix: 'j vers Or',
    ritualDoneMsg: 'Le rituel du jour est validé ! Revenez demain.',
    ritualTodoMsg: 'Coloriez et enregistrez le modèle du jour pour votre série.',
    dailyRitualCalendarTitle: 'Calendrier Quotidien',
    midnightRevealBadge: 'Révélation 00:00',
    calendarFooterNote: 'Les jours passés restent ouverts. Un nouveau dessin apparaît après minuit.',
    suggestedRitualPalette: 'Palette Suggérée',
    startTodaysRitual: 'Commencer le Rituel',
    checkIn: 'Valider',
    myGalleryTitle: 'Ma Galerie',
    myLibraryTab: 'Ma Bibliothèque',
    myWorksTab: 'Mes Œuvres',
    filterPurchased: 'Achetés',
    filterBookmarked: 'Favoris',
    emptyPurchased: 'Aucune image achetée pour le moment',
    emptyBookmarked: 'Aucune image gratuite en favori',
    emptyLibrary: 'Votre bibliothèque est vide',
    emptyLibraryBody: 'Achetez des images ou ajoutez des modèles gratuits depuis la Boutique pour les recolorier à tout moment !',
    phoneGalleryBtn: 'Galerie Tél.',
    colorFreshBtn: 'Recommencer',
    openStudioBtn: 'Ouvrir Studio',
    deleteArtworkTitle: 'Supprimer l’œuvre ?',
    exploreStoreBtn: 'Voir la Boutique',
    accountTitle: 'Compte & Paramètres',
    guestBadge: 'Invité',
    memberBadge: 'Membre',
    statArtworks: 'Œuvres',
    statStreak: 'Série',
    statFavorites: 'Favoris',
    editProfile: 'Modifier Profil',
    signOut: 'Déconnexion',
    subscriptionAndReceiptTitle: 'Abonnement & Reçu Mensuel',
    brushHavenPlan: 'Offre BrushHaven',
    proActiveBadge: 'PRO ACTIF',
    standardBadge: 'STANDARD',
    planActiveDesc: 'Images, cartes, stickers & outils débloqués (4,00 €/mois) • Packs Histoires 1,00 €',
    planStandardDesc: 'PRO (4,00 €/mois) débloque boutique, cartes & outils (Packs 1,00 € à part) ou 0,25 €/outil',
    subscribeProBtn: 'S’abonner PRO • 4,00 €/mois',
    accountRequiredTitle: 'Compte requis',
    accountRequiredBody: 'Les invités ne peuvent pas passer PRO ni effectuer d’achats. Connectez-vous ou créez un compte pour sauvegarder vos déblocages.',
    accountRequiredCta: 'Connexion / Inscription',
    guestProBlockedHint: 'Mode invité • Connectez-vous ou inscrivez-vous pour devenir PRO ou acheter',
    proMonthlyToggle: 'BrushHaven PRO Mensuel (4,00 €/mois)',
    proMonthlyActiveSub: 'Actif • Vos pages coloriées restent acquises à vie',
    proMonthlyFreeSub: 'Accès illimité mensuel',
    autoRenewToggle: 'Renouvellement Automatique',
    autoRenewSub: 'Si désactivé, les outils/pages non coloriés se reverrouillent en fin de mois',
    monthlyReceiptTitle: 'Reçu des Achats Mensuels',
    noMonthlyPurchases: 'Aucun achat mensuel séparé',
    monthlyTotalLabel: 'Total Mensuel',
    permanentlyOwnedArtworksSuffix: 'œuvres acquises à vie (0,10 € ou coloriées sous PRO)',
    preferencesTitle: 'Préférences',
    appLanguageTitle: 'Langue de l’application',
    appLanguageSub: 'Reste enregistrée après fermeture (Anglais par défaut)',
    surfaceThemeTitle: 'Thème de Surface',
    workspaceModeTitle: 'Mode d’Espace',
    easyModeLabel: 'Facile (Détente)',
    studioModeLabel: 'Studio (Contrôles Pro)',
    advancedSettingsTitle: 'Paramètres Canevas & Avancés',
    advancedSettingsSub: 'Texture papier, réglages pinceau, gestes & réinitialisation',
    paperTextureOverlay: 'Texture du Papier',
    canvasPaperTone: 'Teinte du Papier',
    defaultBrushSize: 'Taille Pinceau par Défaut',
    defaultOpacity: 'Opacité par Défaut',
    canvasGestureShortcuts: 'Raccourcis Gestuels',
    gestureShortcutsSub: '2 doigts Annuler, 3 doigts Rétablir & appui long pipette',
    slidersOnRight: 'Curseurs à Droite',
    slidersOnRightSub: 'Placer Taille & Opacité sur le bord droit',
    hapticFeedback: 'Retour Haptique',
    hapticFeedbackSub: 'Vibration légère sur remplissage & annulation',
    confirmBeforeClear: 'Confirmer avant d’effacer',
    dailyReminders: 'Rappels du Défi Quotidien',
    resetProgressBtn: 'Réinitialiser Progrès & Paramètres',
    resetDialogTitle: 'Réinitialiser les progrès ?',
    resetDialogBody: 'Supprime les œuvres enregistrées, séries et défis.',
    editProfileTitle: 'Modifier le Profil',
    saveChanges: 'Enregistrer',
    tryToolsTitle: 'Essayer & Acheter Outils',
    tryToolsSub: 'Testez chaque pinceau ou fonction en direct • 0,25 €/mois',
    drawHereToTestPrefix: 'Dessinez ici pour tester ',
    allLabel: 'Tout',
    featuresCountLabel: 'Fonctions (3)',
    proBrushesFilter: 'Pinceaux PRO',
    inCartSuffix: 'au panier',
    continueToPay: 'Passer au Reçu',
    addedCheck: 'Ajouté ✓',
    receiptSheetTitle: 'Reçu Outils Mensuels',
    receiptSheetSub: 'Décochez tout élément avant de payer',
    selectedPrefix: 'Sélectionnés',
    totalPrefix: 'Total :',
    payAndUnlockPrefix: 'Payer & Débloquer',
    selectItemToPayBtn: 'Sélectionnez un article',
    changeCartBtn: 'Modifier Panier',
    exitToHomeBtn: 'Retour Accueil',
    addToolFirstSnack: 'Ajoutez d’abord un pinceau ou une fonction au panier.',
    leaveStudioTitle: 'Quitter le Studio ?',
    leaveStudioBody: 'Votre dessin reste en mémoire pendant la session ou vous pouvez l’enregistrer dans Mes Œuvres.',
    keepColoring: 'Continuer',
    saveAndExit: 'Sauver & Quitter',
    exitBtn: 'Quitter',
    clearPageTitle: 'Effacer cette page ?',
    clearPageBody: 'Toutes les couleurs de cette page seront supprimées (Annuler reste disponible).',
    clearPageBtn: 'Effacer',
    easyModeShort: 'Facile',
    studioModeShort: 'Studio',
    toolsTab: 'Outils',
    brushesTab: 'Pinceaux',
    effectsTab: 'Effets',
    texturesTab: 'Textures',
    swatchesTab: 'Nuances',
  );

  static const AppStrings _es = AppStrings._(
    language: AppLanguage.spanish,
    navHome: 'Inicio',
    navStories: 'Cuentos',
    navDaily: 'Diario',
    navGallery: 'Galería',
    navSettings: 'Ajustes',
    openStudioFab: 'Abrir Estudio',
    cancel: 'Cancelar',
    reset: 'Restablecer',
    delete: 'Eliminar',
    done: 'Listo',
    close: 'Cerrar',
    send: 'Enviar',
    home: 'Inicio',
    owned: 'Tuyo',
    authSubtitleSignUp: 'Crea tu perfil artístico y guarda tus obras para siempre',
    authSubtitleSignIn: 'Tu estudio digital de coloreado y stickers',
    signIn: 'Iniciar Sesión',
    signUp: 'Registrarse',
    artistName: 'Nombre de artista',
    email: 'Correo',
    password: 'Contraseña',
    artistAvatar: 'Avatar artístico',
    createAccount: 'Crear Cuenta',
    orStartSketching: 'o empieza a dibujar',
    continueAsGuest: 'Continuar como Invitado',
    languageLabel: 'Idioma',
    languageAutoEnglishHint: 'Inglés por defecto salvo que lo cambies',
    errNameShort: 'Ingresa tu nombre (mínimo 2 caracteres).',
    errInvalidEmail: 'Ingresa un correo electrónico válido.',
    errPasswordShort: 'La contraseña debe tener al menos 4 caracteres.',
    errEmailExists: 'Ya existe una cuenta con este correo.',
    errEmptyFields: 'Ingresa tu correo y contraseña.',
    errNoAccountFoundPrefix: 'No se encontró cuenta para ',
    errWrongPassword: 'Contraseña incorrecta. Inténtalo de nuevo.',
    heroWhatsNewTitle: 'Novedades de esta Edición Invierno',
    heroChristmasStoryLead: 'Cuento de Navidad:',
    heroChristmasStoryBody: ' El Viaje de la Pequeña Linterna — 10 escenas (Pack 1,00 €).',
    heroChristmasCardsLead: 'Tarjetas Navideñas:',
    heroChristmasCardsBody: ' 20 tarjetas festivas y de cumpleaños para colorear.',
    heroChristmasStickersLead: 'Stickers de Navidad:',
    heroChristmasStickersBody: ' 40+ stickers PNG para chat y lienzo libre.',
    heroUnlockWayLead: 'Desbloquea a tu modo:',
    heroUnlockWayBody: ' PRO 4,00 €/mes cubre tienda, tarjetas, stickers y herramientas (sin Packs Cuentos) — o suelto (0,10 €), herramientas (0,25 €/mes) y Packs (1,00 €).',
    heroBtnPurchaseTools: 'Comprar Herramientas',
    heroBtnGetPro: 'Hazte PRO • 4,00 €/mes',
    heroBtnProActive: 'PRO Activo',
    coloringStorybooksHeading: 'Cuentos para Colorear',
    scenesInspoBadge: 'Escenas • Inspo',
    dailyPromptPrefix: 'Reto del día',
    dailyPromptDoneSub: '¡Completado hoy! Toca para crear otra variación.',
    coloringStoreHeading: 'Tienda de Coloreado',
    proUnlockedBadge: 'PRO DESBLOQUEADO',
    filterAllPics: 'Todas',
    filterFree: 'Gratis',
    filterPayToColor: 'De pago',
    filterAll: 'Todo',
    coloringStoriesTitle: 'Historias para Colorear',
    interactiveStorybooks: 'Libros Interactivos',
    storiesSubtitle: 'Colorea cada escena con su historia, imagen Inspo a todo color y 20 tonos seleccionados.',
    dailyRitualTitle: 'Ritual Diario',
    dayStreakSuffix: 'Días seguidos',
    toGoldSuffix: 'd para Oro',
    ritualDoneMsg: '¡Ritual de hoy listo! Vuelve mañana para subir de nivel.',
    ritualTodoMsg: 'Colorea y guarda el reto de hoy para ampliar tu racha.',
    dailyRitualCalendarTitle: 'Calendario Diario',
    midnightRevealBadge: '00:00 Revelar',
    calendarFooterNote: 'Los días pasados siguen abiertos. Un nuevo dibujo aparece tras la medianoche.',
    suggestedRitualPalette: 'Paleta Sugerida',
    startTodaysRitual: 'Iniciar Ritual de Hoy',
    checkIn: 'Registrar',
    myGalleryTitle: 'Mi Galería',
    myLibraryTab: 'Mi Biblioteca',
    myWorksTab: 'Mis Obras',
    filterPurchased: 'Comprados',
    filterBookmarked: 'Guardados',
    emptyPurchased: 'Aún no hay dibujos comprados',
    emptyBookmarked: 'Aún no hay dibujos gratis guardados',
    emptyLibrary: 'Tu Biblioteca está vacía',
    emptyLibraryBody: 'Compra dibujos o guarda modelos gratis desde la Tienda para colorearlos cuando quieras.',
    phoneGalleryBtn: 'Galería Móvil',
    colorFreshBtn: 'Repintar',
    openStudioBtn: 'Abrir Estudio',
    deleteArtworkTitle: '¿Eliminar obra?',
    exploreStoreBtn: 'Explorar Tienda',
    accountTitle: 'Cuenta y Ajustes',
    guestBadge: 'Invitado',
    memberBadge: 'Miembro',
    statArtworks: 'Obras',
    statStreak: 'Racha',
    statFavorites: 'Favoritas',
    editProfile: 'Editar Perfil',
    signOut: 'Cerrar Sesión',
    subscriptionAndReceiptTitle: 'Suscripción y Recibo Mensual',
    brushHavenPlan: 'Plan BrushHaven',
    proActiveBadge: 'PRO ACTIVO',
    standardBadge: 'ESTÁNDAR',
    planActiveDesc: 'Dibujos, tarjetas, stickers y herramientas (4,00 €/mes) • Packs Cuentos 1,00 €',
    planStandardDesc: 'PRO (4,00 €/mes) abre tienda, tarjetas y herramientas (Packs 1,00 € aparte) o 0,25 €/herram.',
    subscribeProBtn: 'Suscribirse PRO • 4,00 €/mes',
    accountRequiredTitle: 'Cuenta requerida',
    accountRequiredBody: 'Los invitados no pueden hacerse PRO ni realizar compras. Inicia sesión o crea una cuenta para guardar tus desbloqueos.',
    accountRequiredCta: 'Iniciar Sesión / Registro',
    guestProBlockedHint: 'Modo invitado • Inicia sesión o regístrate para ser PRO o comprar',
    proMonthlyToggle: 'BrushHaven PRO Mensual (4,00 €/mes)',
    proMonthlyActiveSub: 'Activo • Los dibujos pintados quedan tuyos para siempre',
    proMonthlyFreeSub: 'Plan mensual acceso total',
    autoRenewToggle: 'Renovación Automática',
    autoRenewSub: 'Si está OFF, herramientas y páginas sin pintar se bloquean al final del mes',
    monthlyReceiptTitle: 'Recibo de Compras Mensuales',
    noMonthlyPurchases: 'Sin compras mensuales separadas aún',
    monthlyTotalLabel: 'Total Mensual',
    permanentlyOwnedArtworksSuffix: 'obras tuyas para siempre (0,10 € o pintadas con PRO)',
    preferencesTitle: 'Preferencias',
    appLanguageTitle: 'Idioma de la App',
    appLanguageSub: 'Se mantiene al cerrar la app (Inglés por defecto)',
    surfaceThemeTitle: 'Tema Visual',
    workspaceModeTitle: 'Modo de Estudio',
    easyModeLabel: 'Fácil (Relax)',
    studioModeLabel: 'Estudio (Controles Pro)',
    advancedSettingsTitle: 'Lienzo y Ajustes Avanzados',
    advancedSettingsSub: 'Textura de papel, pinceles, gestos y reinicio',
    paperTextureOverlay: 'Textura de Papel',
    canvasPaperTone: 'Tono de Papel',
    defaultBrushSize: 'Tamaño de Pincel',
    defaultOpacity: 'Opacidad Predeterminada',
    canvasGestureShortcuts: 'Atajos Gestuales',
    gestureShortcutsSub: '2 dedos Deshacer, 3 dedos Rehacer y mantener cuentagotas',
    slidersOnRight: 'Controles a la Derecha',
    slidersOnRightSub: 'Colocar tamaño y opacidad en el borde derecho',
    hapticFeedback: 'Vibración Háptica',
    hapticFeedbackSub: 'Respuesta suave al rellenar y deshacer',
    confirmBeforeClear: 'Confirmar al Limpiar Página',
    dailyReminders: 'Recordatorios Diarios',
    resetProgressBtn: 'Restablecer Progreso',
    resetDialogTitle: '¿Restablecer progreso?',
    resetDialogBody: 'Elimina las obras guardadas, rachas y retos.',
    editProfileTitle: 'Editar Perfil',
    saveChanges: 'Guardar Cambios',
    tryToolsTitle: 'Probar y Comprar Herramientas',
    tryToolsSub: 'Prueba pinceles y funciones en vivo • 0,25 €/mes c/u',
    drawHereToTestPrefix: 'Dibuja aquí para probar ',
    allLabel: 'Todo',
    featuresCountLabel: 'Funciones (3)',
    proBrushesFilter: 'Pinceles PRO',
    inCartSuffix: 'en carrito',
    continueToPay: 'Ir al Recibo',
    addedCheck: 'Añadido ✓',
    receiptSheetTitle: 'Recibo Mensual',
    receiptSheetSub: 'Desmarca lo que no quieras antes de pagar',
    selectedPrefix: 'Seleccionados',
    totalPrefix: 'Total:',
    payAndUnlockPrefix: 'Pagar y Desbloquear',
    selectItemToPayBtn: 'Elige un artículo',
    changeCartBtn: 'Modificar',
    exitToHomeBtn: 'Salir a Inicio',
    addToolFirstSnack: 'Añade primero un pincel o función al carrito.',
    leaveStudioTitle: '¿Salir del Estudio?',
    leaveStudioBody: 'Tu dibujo sigue en memoria o puedes guardarlo en Mis Obras antes de salir.',
    keepColoring: 'Seguir Coloreando',
    saveAndExit: 'Guardar y Salir',
    exitBtn: 'Salir',
    clearPageTitle: '¿Limpiar página?',
    clearPageBody: 'Se borrarán todos los colores de esta página (puedes usar Deshacer).',
    clearPageBtn: 'Limpiar',
    easyModeShort: 'Fácil',
    studioModeShort: 'Estudio',
    toolsTab: 'Herram.',
    brushesTab: 'Pinceles',
    effectsTab: 'Efectos',
    texturesTab: 'Texturas',
    swatchesTab: 'Colores',
  );

  static const AppStrings _de = AppStrings._(
    language: AppLanguage.german,
    navHome: 'Start',
    navStories: 'Geschichten',
    navDaily: 'Täglich',
    navGallery: 'Galerie',
    navSettings: 'Einstellungen',
    openStudioFab: 'Studio öffnen',
    cancel: 'Abbrechen',
    reset: 'Zurücksetzen',
    delete: 'Löschen',
    done: 'Fertig',
    close: 'Schließen',
    send: 'Teilen',
    home: 'Start',
    owned: 'Frei',
    authSubtitleSignUp: 'Erstelle dein Profil und speichere Kunstwerke für immer',
    authSubtitleSignIn: 'Dein ruhiges digitales Mal- & Sticker-Atelier',
    signIn: 'Anmelden',
    signUp: 'Registrieren',
    artistName: 'Künstlername',
    email: 'E-Mail',
    password: 'Passwort',
    artistAvatar: 'Künstler-Avatar',
    createAccount: 'Konto erstellen',
    orStartSketching: 'oder direkt loszeichnen',
    continueAsGuest: 'Als Gast fortfahren',
    languageLabel: 'Sprache',
    languageAutoEnglishHint: 'Standardmäßig Englisch bis geändert',
    errNameShort: 'Bitte Namen eingeben (mind. 2 Zeichen).',
    errInvalidEmail: 'Bitte gültige E-Mail-Adresse eingeben.',
    errPasswordShort: 'Passwort muss mind. 4 Zeichen lang sein.',
    errEmailExists: 'Ein Konto mit dieser E-Mail existiert bereits.',
    errEmptyFields: 'Bitte E-Mail und Passwort eingeben.',
    errNoAccountFoundPrefix: 'Kein Konto gefunden für ',
    errWrongPassword: 'Falsches Passwort. Bitte erneut versuchen.',
    heroWhatsNewTitle: 'Neu in dieser Winter-Edition',
    heroChristmasStoryLead: 'Weihnachtsgeschichte:',
    heroChristmasStoryBody: ' Die Reise der kleinen Laterne — 10 Szenen (Paket 1,00 €).',
    heroChristmasCardsLead: 'Weihnachtskarten:',
    heroChristmasCardsBody: ' 20 Fest- & Geburtstagskarten zum Ausmalen.',
    heroChristmasStickersLead: 'Weihnachts-Sticker:',
    heroChristmasStickersBody: ' 40+ Chat-PNG-Sticker & Open-Canvas-Collagen.',
    heroUnlockWayLead: 'Flexibel freischalten:',
    heroUnlockWayBody: ' 4,00 €/Monat PRO gilt für Shop-Bilder, Karten, Sticker & Tools (ohne Story-Pakete) — oder einzeln (0,10 €), Tools (0,25 €/Mon.) & Pakete (1,00 €).',
    heroBtnPurchaseTools: 'Einzelne Tools kaufen',
    heroBtnGetPro: 'PRO holen • 4,00 €/Mon.',
    heroBtnProActive: 'PRO Aktiv',
    coloringStorybooksHeading: 'Malgeschichten',
    scenesInspoBadge: 'Szenen • Inspo',
    dailyPromptPrefix: 'Tagesmotiv',
    dailyPromptDoneSub: 'Heute erledigt! Tippen für eine neue Variante.',
    coloringStoreHeading: 'Mal-Shop',
    proUnlockedBadge: 'PRO FREI',
    filterAllPics: 'Alle',
    filterFree: 'Gratis',
    filterPayToColor: 'Premium',
    filterAll: 'Alle',
    coloringStoriesTitle: 'Malgeschichten',
    interactiveStorybooks: 'Interaktive Geschichten',
    storiesSubtitle: 'Male jede Szene passend zur Geschichte mit Vorlage und 20 abgestimmten Farben aus.',
    dailyRitualTitle: 'Tagesritual',
    dayStreakSuffix: 'Tage Serie',
    toGoldSuffix: 'T bis Gold',
    ritualDoneMsg: 'Heutiges Ritual abgeschlossen! Morgen geht es weiter.',
    ritualTodoMsg: 'Male und speichere das heutige Motiv für deine Serie.',
    dailyRitualCalendarTitle: 'Tageskalender',
    midnightRevealBadge: '00:00 Neu',
    calendarFooterNote: 'Vergangene Tage bleiben offen. Neue Motive erscheinen nach Mitternacht.',
    suggestedRitualPalette: 'Empfohlene Palette',
    startTodaysRitual: 'Heutiges Ritual starten',
    checkIn: 'Abhaken',
    myGalleryTitle: 'Meine Galerie',
    myLibraryTab: 'Bibliothek',
    myWorksTab: 'Meine Werke',
    filterPurchased: 'Gekauft',
    filterBookmarked: 'Gemerkt',
    emptyPurchased: 'Noch keine gekauften Bilder',
    emptyBookmarked: 'Noch keine gemerkten Gratisbilder',
    emptyLibrary: 'Deine Bibliothek ist leer',
    emptyLibraryBody: 'Kaufe Bilder oder merke dir kostenlose Vorlagen im Shop, um sie jederzeit neu zu bemalen!',
    phoneGalleryBtn: 'Geräte-Galerie',
    colorFreshBtn: 'Neu malen',
    openStudioBtn: 'Studio öffnen',
    deleteArtworkTitle: 'Kunstwerk löschen?',
    exploreStoreBtn: 'Zum Shop',
    accountTitle: 'Konto & Einstellungen',
    guestBadge: 'Gast',
    memberBadge: 'Mitglied',
    statArtworks: 'Werke',
    statStreak: 'Serie',
    statFavorites: 'Favoriten',
    editProfile: 'Profil bearbeiten',
    signOut: 'Abmelden',
    subscriptionAndReceiptTitle: 'Abo & Monatsbeleg',
    brushHavenPlan: 'BrushHaven Tarif',
    proActiveBadge: 'PRO AKTIV',
    standardBadge: 'STANDARD',
    planActiveDesc: 'Bilder, Karten, Sticker & Tools frei (4,00 €/Monat) • Story-Pakete 1,00 €',
    planStandardDesc: 'PRO (4,00 €/Mon.) öffnet Shop, Karten & Tools (Story-Pakete 1,00 € extra) oder 0,25 €/Tool',
    subscribeProBtn: 'PRO abonnieren • 4,00 €/Mon.',
    accountRequiredTitle: 'Konto erforderlich',
    accountRequiredBody: 'Gäste können kein PRO abschließen oder Artikel kaufen. Bitte melde dich an oder erstelle ein Konto.',
    accountRequiredCta: 'Anmelden / Registrieren',
    guestProBlockedHint: 'Gastmodus • Zum Kaufen oder für PRO bitte anmelden oder Konto erstellen',
    proMonthlyToggle: 'BrushHaven PRO Monatlich (4,00 €/Mon.)',
    proMonthlyActiveSub: 'Aktiv • Bemalte Seiten bleiben dir für immer',
    proMonthlyFreeSub: 'Monatlicher Vollzugriff',
    autoRenewToggle: 'Abo automatisch verlängern',
    autoRenewSub: 'Wenn AUS, sperren unbemalte Tools/Seiten am Monatsende',
    monthlyReceiptTitle: 'Monatlicher Kaufbeleg',
    noMonthlyPurchases: 'Noch keine monatlichen Einzelkäufe',
    monthlyTotalLabel: 'Monatssumme',
    permanentlyOwnedArtworksSuffix: 'dauerhaft eigene Bilder (0,10 € oder mit PRO bemalt)',
    preferencesTitle: 'Präferenzen',
    appLanguageTitle: 'App-Sprache',
    appLanguageSub: 'Bleibt beim Schließen gespeichert (Standard: Englisch)',
    surfaceThemeTitle: 'Oberflächen-Design',
    workspaceModeTitle: 'Arbeitsmodus',
    easyModeLabel: 'Einfach (Entspannt)',
    studioModeLabel: 'Studio (Profi)',
    advancedSettingsTitle: 'Leinwand & Erweiterte Optionen',
    advancedSettingsSub: 'Papiertextur, Pinsel-Standard, Gesten & Reset',
    paperTextureOverlay: 'Papiertextur-Overlay',
    canvasPaperTone: 'Leinwand-Papierton',
    defaultBrushSize: 'Standard-Pinselgröße',
    defaultOpacity: 'Standard-Deckkraft',
    canvasGestureShortcuts: 'Leinwand-Gesten',
    gestureShortcutsSub: '2-Finger Rückgängig, 3-Finger Wiederholen & Pipette',
    slidersOnRight: 'Regler rechts (Linkshänder)',
    slidersOnRightSub: 'Größe & Deckkraft auf die rechte Seite legen',
    hapticFeedback: 'Haptisches Feedback',
    hapticFeedbackSub: 'Sanfte Vibration beim Füllen & Rückgängig',
    confirmBeforeClear: 'Vor dem Leeren bestätigen',
    dailyReminders: 'Tages-Erinnerungen',
    resetProgressBtn: 'Fortschritt zurücksetzen',
    resetDialogTitle: 'Fortschritt zurücksetzen?',
    resetDialogBody: 'Entfernt gespeicherte Werke, Serien und Herausforderungen.',
    editProfileTitle: 'Profil bearbeiten',
    saveChanges: 'Speichern',
    tryToolsTitle: 'Tools testen & kaufen',
    tryToolsSub: 'Teste jeden Pinsel oder Effekt live • 0,25 €/Monat',
    drawHereToTestPrefix: 'Hier zeichnen zum Testen: ',
    allLabel: 'Alle',
    featuresCountLabel: 'Funktionen (3)',
    proBrushesFilter: 'PRO Pinsel',
    inCartSuffix: 'im Korb',
    continueToPay: 'Zum Beleg',
    addedCheck: 'Im Korb ✓',
    receiptSheetTitle: 'Monatsbeleg Tools',
    receiptSheetSub: 'Abwählen, was du vor dem Bezahlen überspringen möchtest',
    selectedPrefix: 'Ausgewählt',
    totalPrefix: 'Summe:',
    payAndUnlockPrefix: 'Bezahlen & Freischalten',
    selectItemToPayBtn: 'Artikel auswählen',
    changeCartBtn: 'Korb ändern',
    exitToHomeBtn: 'Zum Start',
    addToolFirstSnack: 'Füge zuerst einen Pinsel oder eine Funktion hinzu.',
    leaveStudioTitle: 'Studio verlassen?',
    leaveStudioBody: 'Dein Bild bleibt während der Sitzung erhalten oder speichere es unter Meine Werke.',
    keepColoring: 'Weitermalen',
    saveAndExit: 'Speichern & Raus',
    exitBtn: 'Verlassen',
    clearPageTitle: 'Seite leeren?',
    clearPageBody: 'Alle Farben auf dieser Seite werden entfernt (Rückgängig möglich).',
    clearPageBtn: 'Leeren',
    easyModeShort: 'Einfach',
    studioModeShort: 'Studio',
    toolsTab: 'Tools',
    brushesTab: 'Pinsel',
    effectsTab: 'Effekte',
    texturesTab: 'Texturen',
    swatchesTab: 'Farben',
  );

  static const AppStrings _ar = AppStrings._(
    language: AppLanguage.arabic,
    navHome: 'الرئيسية',
    navStories: 'القصص',
    navDaily: 'اليومي',
    navGallery: 'المعرض',
    navSettings: 'الإعدادات',
    openStudioFab: 'افتح الاستوديو',
    cancel: 'إلغاء',
    reset: 'إعادة ضبط',
    delete: 'حذف',
    done: 'تم',
    close: 'إغلاق',
    send: 'مشاركة',
    home: 'الرئيسية',
    owned: 'مملوك',
    authSubtitleSignUp: 'أنشئ هويتك الفنية واحفظ أعمالك للأبد',
    authSubtitleSignIn: 'استوديو التلوين الرقمي والملصقات الخاص بك',
    signIn: 'تسجيل الدخول',
    signUp: 'إنشاء حساب',
    artistName: 'اسم الفنان',
    email: 'البريد الإلكتروني',
    password: 'كلمة المرور',
    artistAvatar: 'الصورة الرمزية',
    createAccount: 'إنشاء الحساب',
    orStartSketching: 'أو ابدأ الرسم فوراً',
    continueAsGuest: 'المتابعة كضيف',
    languageLabel: 'اللغة',
    languageAutoEnglishHint: 'تعمل بالإنجليزية افتراضياً ما لم يتم تغييرها',
    errNameShort: 'يرجى إدخال الاسم (حرفين على الأقل).',
    errInvalidEmail: 'يرجى إدخال بريد إلكتروني صحيح.',
    errPasswordShort: 'يجب أن تكون كلمة المرور 4 أحرف على الأقل.',
    errEmailExists: 'يوجد حساب مسجل بهذا البريد بالفعل.',
    errEmptyFields: 'يرجى إدخال البريد الإلكتروني وكلمة المرور.',
    errNoAccountFoundPrefix: 'لم يتم العثور على حساب لـ ',
    errWrongPassword: 'كلمة المرور غير صحيحة. حاول مرة أخرى.',
    heroWhatsNewTitle: 'الجديد في إصدار الشتاء',
    heroChristmasStoryLead: 'قصة الشتاء:',
    heroChristmasStoryBody: ' رحلة الفانوس الصغير — 10 مشاهد (حزمة بـ €1.00 للأبد).',
    heroChristmasCardsLead: 'بطاقات تهنئة:',
    heroChristmasCardsBody: ' 20 بطاقة أعياد وميلاد للتلوين والمشاركة.',
    heroChristmasStickersLead: 'ملصقات PNG:',
    heroChristmasStickersBody: ' أكثر من 40 ملصقاً للمحادثات ولوحة الرسم الحر.',
    heroUnlockWayLead: 'اختر طريقتك:',
    heroUnlockWayBody: ' €4.00/شهر PRO يشمل المتجر والبطاقات والملصقات والأدوات (باستثناء حزم القصص) — أو الشراء الفردي (€0.10)، الأدوات (€0.25/شهر) وحزم القصص (€1.00 للأبد).',
    heroBtnPurchaseTools: 'شراء أدوات منفصلة',
    heroBtnGetPro: 'اشترك PRO • €4.00/شهر',
    heroBtnProActive: 'اشتراك PRO نشط',
    coloringStorybooksHeading: 'كتب القصص',
    scenesInspoBadge: 'مشاهد • إلهام',
    dailyPromptPrefix: 'تحدي اليوم',
    dailyPromptDoneSub: 'اكتمل اليوم! اضغط لعمل نسخة جديدة.',
    coloringStoreHeading: 'متجر التلوين',
    proUnlockedBadge: 'PRO مفتوح',
    filterAllPics: 'الكل',
    filterFree: 'مجاني',
    filterPayToColor: 'مدفوع',
    filterAll: 'الكل',
    coloringStoriesTitle: 'قصص التلوين',
    interactiveStorybooks: 'قصص تفاعلية',
    storiesSubtitle: 'لوّن كل مشهد مع القصة وصورة الإلهام الكاملة ولوحة الألوان.',
    dailyRitualTitle: 'التحدي اليومي',
    dayStreakSuffix: 'أيام متتالية',
    toGoldSuffix: 'يوم للذهب',
    ritualDoneMsg: 'أنهيت تحدي اليوم بنجاح! عد غداً.',
    ritualTodoMsg: 'لوّن واحفظ تحدي اليوم لزيادة سلسلتك.',
    dailyRitualCalendarTitle: 'التقويم اليومي',
    midnightRevealBadge: 'يُفتح 00:00',
    calendarFooterNote: 'الأيام السابقة متاحة للتلوين. تظهر الرسمة الجديدة تلقائياً بعد منتصف الليل.',
    suggestedRitualPalette: 'الألوان المقترحة',
    startTodaysRitual: 'ابدأ تحدي اليوم',
    checkIn: 'تسجيل',
    myGalleryTitle: 'معرضي',
    myLibraryTab: 'مكتبتي',
    myWorksTab: 'أعمالي',
    filterPurchased: 'المشتراة',
    filterBookmarked: 'المحفوظة',
    emptyPurchased: 'لا توجد رسومات مشتراة بعد',
    emptyBookmarked: 'لا توجد رسومات مجانية محفوظة بعد',
    emptyLibrary: 'مكتبتك الشخصية فارغة',
    emptyLibraryBody: 'اشترِ رسومات أو احفظ المجانية من المتجر لتلوينها مجدداً في أي وقت!',
    phoneGalleryBtn: 'حفظ بالهاتف',
    colorFreshBtn: 'تلوين جديد',
    openStudioBtn: 'فتح الاستوديو',
    deleteArtworkTitle: 'حذف العمل؟',
    exploreStoreBtn: 'تصفح المتجر',
    accountTitle: 'الحساب والإعدادات',
    guestBadge: 'ضيف',
    memberBadge: 'عضو',
    statArtworks: 'الأعمال',
    statStreak: 'السلسلة',
    statFavorites: 'المفضلة',
    editProfile: 'تعديل الملف',
    signOut: 'تسجيل الخروج',
    subscriptionAndReceiptTitle: 'الاشتراك والفاتورة الشهرية',
    brushHavenPlan: 'باقة BrushHaven',
    proActiveBadge: 'PRO نشط',
    standardBadge: 'عادي',
    planActiveDesc: 'جميع الرسومات والملصقات والأدوات مفتوحة (€4.00/شهر) • حزم القصص €1.00',
    planStandardDesc: 'PRO (€4.00/شهر) يفتح المتجر والبطاقات والأدوات (حزم القصص €1.00 منفصلة) أو €0.25/أداة',
    subscribeProBtn: 'اشترك في PRO • €4.00/شهر',
    accountRequiredTitle: 'مطلوب حساب',
    accountRequiredBody: 'لا يمكن للضيف الاشتراك في PRO أو الشراء. يرجى تسجيل الدخول أو إنشاء حساب أولاً.',
    accountRequiredCta: 'تسجيل الدخول / حساب جديد',
    guestProBlockedHint: 'وضع الضيف • سجل الدخول أو أنشئ حساباً للاشتراك في PRO أو الشراء',
    proMonthlyToggle: 'اشتراك PRO الشهري (€4.00/شهر)',
    proMonthlyActiveSub: 'نشط • الصفحات التي لونتها تبقى ملكك للأبد',
    proMonthlyFreeSub: 'خطة شاملة شهرية',
    autoRenewToggle: 'التجديد التلقائي للاشتراك',
    autoRenewSub: 'عند الإيقاف، تُقفل الأدوات والصفحات غير الملونة بنهاية الشهر',
    monthlyReceiptTitle: 'فاتورة المشتريات الشهرية',
    noMonthlyPurchases: 'لا توجد مشتريات شهرية منفصلة',
    monthlyTotalLabel: 'الإجمالي الشهري',
    permanentlyOwnedArtworksSuffix: 'لوحات مملوكة للأبد (€0.10 أو ملونة عبر PRO)',
    preferencesTitle: 'التفضيلات',
    appLanguageTitle: 'لغة التطبيق',
    appLanguageSub: 'تبقى محفوظة عند إغلاق التطبيق (الإنجليزية افتراضياً)',
    surfaceThemeTitle: 'مظهر التطبيق',
    workspaceModeTitle: 'وضع الاستوديو',
    easyModeLabel: 'سهل (مبسط)',
    studioModeLabel: 'استوديو (متقدم)',
    advancedSettingsTitle: 'إعدادات اللوحة المتقدمة',
    advancedSettingsSub: 'ملمس الورق، حجم الفرشاة، الإيماءات وإعادة الضبط',
    paperTextureOverlay: 'ملمس الورق',
    canvasPaperTone: 'لون الورق',
    defaultBrushSize: 'حجم الفرشاة الافتراضي',
    defaultOpacity: 'الشفافية الافتراضية',
    canvasGestureShortcuts: 'اختصارات اللمس',
    gestureShortcutsSub: 'لمس بإصبعين للتراجع، 3 للإعادة وضغط مطوّل للقطارة',
    slidersOnRight: 'أشرطة القياس يميناً',
    slidersOnRightSub: 'وضع أشرطة الحجم والشفافية على الحافة اليمنى',
    hapticFeedback: 'الاهتزاز التفاعلي',
    hapticFeedbackSub: 'اهتزاز لطيف عند التعبئة والتراجع',
    confirmBeforeClear: 'التأكيد قبل مسح الصفحة',
    dailyReminders: 'تذكيرات التحدي اليومي',
    resetProgressBtn: 'إعادة ضبط التقدم والإعدادات',
    resetDialogTitle: 'إعادة ضبط التقدم؟',
    resetDialogBody: 'سيحذف هذا الأعمال المحفوظة والسلاسل والتحديات.',
    editProfileTitle: 'تعديل الملف الشخصي',
    saveChanges: 'حفظ التغييرات',
    tryToolsTitle: 'جرب واشترِ الأدوات',
    tryToolsSub: 'اختبر كل فرشاة وميزة مباشرة • €0.25/شهر للواحدة',
    drawHereToTestPrefix: 'ارسم هنا لتجربة ',
    allLabel: 'الكل',
    featuresCountLabel: 'الميزات (3)',
    proBrushesFilter: 'فرش PRO',
    inCartSuffix: 'في السلة',
    continueToPay: 'متابعة للدفع',
    addedCheck: 'مضاف ✓',
    receiptSheetTitle: 'فاتورة الأدوات الشهرية',
    receiptSheetSub: 'أزل تحديد أي عنصر لا تريده قبل الدفع',
    selectedPrefix: 'المحدد',
    totalPrefix: 'المجموع:',
    payAndUnlockPrefix: 'ادفع وافتح المحدد',
    selectItemToPayBtn: 'اختر عنصراً للدفع',
    changeCartBtn: 'تعديل السلة',
    exitToHomeBtn: 'خروج للرئيسية',
    addToolFirstSnack: 'أضف فرشاة أو ميزة واحدة على الأقل أولاً.',
    leaveStudioTitle: 'مغادرة الاستوديو؟',
    leaveStudioBody: 'تبقى لوحتك محفوظة مؤقتاً، أو يمكنك حفظها في أعمالي قبل الخروج.',
    keepColoring: 'مواصلة التلوين',
    saveAndExit: 'حفظ وخروج',
    exitBtn: 'خروج',
    clearPageTitle: 'مسح هذه الصفحة؟',
    clearPageBody: 'سيتم إزالة جميع الألوان من الصفحة (يمكنك استخدام تراجع).',
    clearPageBtn: 'مسح',
    easyModeShort: 'سهل',
    studioModeShort: 'استوديو',
    toolsTab: 'أدوات',
    brushesTab: 'فرش',
    effectsTab: 'تأثيرات',
    texturesTab: 'خامات',
    swatchesTab: 'ألوان',
  );
}
