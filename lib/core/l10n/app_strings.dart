import 'package:material_ui/material_ui.dart';

class AppStrings {
  const AppStrings._(this.code);

  final String code;

  static const AppStrings en = AppStrings._('en');
  static const AppStrings tr = AppStrings._('tr');

  static AppStrings of(String langCode) => langCode == 'tr' ? tr : en;

  bool get isTr => code == 'tr';

  // Common / Header / Navigation
  String get lightMode => isTr ? 'Açık Mod' : 'Light Mode';
  String get darkMode => isTr ? 'Koyu Mod' : 'Dark Mode';
  String get refresh => isTr ? 'Yenile' : 'Refresh';
  String get addSubscription => isTr ? 'Abonelik Ekle' : 'Add Subscription';
  String get navDashboard => isTr ? 'Panel' : 'Dashboard';
  String get navSubscriptions => isTr ? 'Abonelikler' : 'Subscriptions';
  String get navCalendar => isTr ? 'Takvim' : 'Calendar';
  String get navStats => isTr ? 'İstatistik' : 'Stats';
  String get navSettings => isTr ? 'Ayarlar' : 'Settings';

  // Connect Screen
  String get connectTitle =>
      isTr ? 'Self-Hosted Wallos Bağlantısı' : 'Connect to Self-Hosted Wallos';
  String get connectSubtitle => isTr
      ? 'Sunucu adresinizi ve Wallos profilinizdeki API anahtarını girin.'
      : 'Enter your server URL and the API key from your Wallos profile.';
  String get serverUrlLabel =>
      isTr ? 'Sunucu Adresi (URL)' : 'Server Address (URL)';
  String get serverUrlHint =>
      isTr ? 'https://wallos.alanadiniz.com' : 'https://wallos.yourdomain.com';
  String get serverUrlRequired =>
      isTr ? 'Sunucu adresi gerekli' : 'Server URL is required';
  String get apiKeyLabel => isTr ? 'API Anahtarı' : 'API Key';
  String get apiKeyHint =>
      isTr ? 'Wallos -> Profil -> API Key' : 'Wallos -> Profile -> API Key';
  String get apiKeyRequired =>
      isTr ? 'API anahtarı gerekli' : 'API key is required';
  String get apiKeyEmptyError =>
      isTr ? 'API anahtarı boş olamaz' : 'API key cannot be empty';
  String get connectButton => isTr ? 'Bağlan' : 'Connect';

  // Dashboard
  String greeting(String username) =>
      isTr ? 'Merhaba, $username' : 'Hello, $username';
  String get overdueRenewals =>
      isTr ? 'Geciken Yenilemeler' : 'Overdue Renewals';
  String get upcomingPayments =>
      isTr ? 'Yaklaşan Ödemeler' : 'Upcoming Payments';
  String get viewAll => isTr ? 'Tümünü Gör' : 'View All';
  String get noUpcomingPayments =>
      isTr ? 'Yaklaşan ödeme bulunamadı.' : 'No upcoming payments found.';
  String get periodBudget => isTr ? 'Dönem Bütçesi' : 'Period Budget';
  String get monthlyBudget => isTr ? 'Aylık Bütçe' : 'Monthly Budget';
  String get usedBudget => isTr ? 'Kullanılan Bütçe' : 'Budget Used';
  String budgetExceeded(String amount) =>
      isTr ? 'Bütçe $amount aşıldı' : 'Over budget by $amount';
  String budgetRemaining(String amount) =>
      isTr ? 'Kalan bütçe: $amount' : 'Remaining budget: $amount';
  String get yourSubscriptions => isTr ? 'Aboneliklerin' : 'Your Subscriptions';
  String get activeSubscriptions =>
      isTr ? 'Aktif Abonelik' : 'Active Subscriptions';
  String get monthlyTotal => isTr ? 'Aylık Toplam' : 'Monthly Total';
  String get yearlyTotal => isTr ? 'Yıllık Toplam' : 'Yearly Total';
  String get inactiveSubscriptions =>
      isTr ? 'Pasif Abonelik' : 'Inactive Subscriptions';
  String get yourSavings => isTr ? 'Tasarrufların' : 'Your Savings';
  String perMonthAmount(String amount) =>
      isTr ? '$amount / ay' : '$amount / mo';
  String yearlySavings(String amount) =>
      isTr ? 'Yıllık $amount tasarruf' : 'Saving $amount / year';

  // Subscriptions Tab
  String get filterSubscriptions =>
      isTr ? 'Abonelikleri Filtrele' : 'Filter Subscriptions';
  String get stateLabel => isTr ? 'Durum' : 'State';
  String get all => isTr ? 'Tümü' : 'All';
  String get activeOnly => isTr ? 'Sadece Aktifler' : 'Active Only';
  String get inactiveOnly => isTr ? 'Sadece Pasifler' : 'Inactive Only';
  String get categoryLabel => isTr ? 'Kategori' : 'Category';
  String get allCategories => isTr ? 'Tüm Kategoriler' : 'All Categories';
  String get paymentMethodLabel => isTr ? 'Ödeme Yöntemi' : 'Payment Method';
  String get allPaymentMethods => isTr ? 'Tüm Yöntemler' : 'All Methods';
  String get payerLabel => isTr ? 'Ödeyen Kişi' : 'Paid By';
  String get allMembers => isTr ? 'Tüm Üyeler' : 'All Members';
  String get clearButton => isTr ? 'Temizle' : 'Clear';
  String get applyButton => isTr ? 'Uygula' : 'Apply';
  String get sortByTitle => isTr ? 'Sıralama Ölçütü' : 'Sort By';
  String get sortNextPayment =>
      isTr ? 'Sonraki Ödeme Tarihi' : 'Next Payment Date';
  String get sortName => isTr ? 'İsim (A-Z)' : 'Name (A-Z)';
  String get sortPrice =>
      isTr ? 'Aylık Fiyat (Yüksekten Düşüğe)' : 'Monthly Price (High to Low)';
  String get sortInactive =>
      isTr ? 'Durum (Aktif Önce)' : 'Status (Active First)';
  String get searchSubscriptionsHint =>
      isTr ? 'Abonelik ara...' : 'Search subscriptions...';
  String get filterTooltip => isTr ? 'Filtrele' : 'Filter';
  String get sortTooltip => isTr ? 'Sırala' : 'Sort';
  String resultsShowing(int count) =>
      isTr ? '$count sonuç gösteriliyor' : 'Showing $count results';
  String get resetFilter => isTr ? 'Filtreyi Sıfırla' : 'Reset Filters';
  String get noSubscriptionsTitle =>
      isTr ? 'Gösterilecek abonelik yok' : 'No subscriptions to show';
  String get noSubscriptionsEmptyHint => isTr
      ? 'Sağ alttaki + butonuna basarak yeni abonelik ekleyebilirsin.'
      : 'Tap the + button below to add your first subscription.';
  String get noSubscriptionsFilterHint => isTr
      ? 'Arama veya filtre kriterlerini değiştirmeyi dene.'
      : 'Try adjusting your search or filter criteria.';

  // Calendar Tab
  List<String> weekdaysShort({required bool weekStartsSunday}) {
    if (isTr) {
      return weekStartsSunday
          ? const <String>['Paz', 'Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt']
          : const <String>['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
    }
    return weekStartsSunday
        ? const <String>['Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat']
        : const <String>['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  }

  String get today => isTr ? 'Bugün' : 'Today';
  String get previousMonth => isTr ? 'Önceki Ay' : 'Previous Month';
  String get nextMonth => isTr ? 'Sonraki Ay' : 'Next Month';
  String dayPaymentsHeading(int day, String monthYear) =>
      isTr ? '$day $monthYear Ödemeleri' : 'Payments on $monthYear $day';
  String get noPaymentsOnDay =>
      isTr ? 'Seçili günde ödeme bulunmuyor.' : 'No payments on selected day.';
  String calendarOverBudgetWarning(String monthTotal, String budget) => isTr
      ? 'Bu ayki toplam tutar ($monthTotal) belirlenen bütçeyi ($budget) aşıyor.'
      : 'This month\'s total ($monthTotal) exceeds your budget ($budget).';
  String get monthlyStatsTitle =>
      isTr ? 'Aylık İstatistikler' : 'Monthly Statistics';
  String get paymentCountLabel => isTr ? 'Ödeme Adedi' : 'Payments';
  String get monthTotalLabel => isTr ? 'Bu Ay Toplam' : 'Month Total';
  String get amountDueLabel => isTr ? 'Ödenecek' : 'Remaining Due';

  // Stats Tab
  String get otherLabel => isTr ? 'Diğer' : 'Other';
  String get unspecifiedLabel => isTr ? 'Belirtilmemiş' : 'Unspecified';
  String get generalStatsTitle =>
      isTr ? 'Genel İstatistikler' : 'Overall Statistics';
  String get monthlyCostLabel => isTr ? 'Aylık Maliyet' : 'Monthly Cost';
  String get yearlyCostLabel => isTr ? 'Yıllık Maliyet' : 'Yearly Cost';
  String get dailyCostLabel => isTr ? 'Günlük Maliyet' : 'Daily Cost';
  String get averageCostLabel => isTr ? 'Ortalama Maliyet' : 'Average Cost';
  String get manualRenewalsLabel =>
      isTr ? 'Manuel Yenileme' : 'Manual Renewals';
  String mostExpensiveLabel(String name) =>
      isTr ? 'En Pahalı ($name)' : 'Most Expensive ($name)';
  String cheapestLabel(String name) =>
      isTr ? 'En Ucuz ($name)' : 'Cheapest ($name)';
  String get categoryBreakdown =>
      isTr ? 'Kategori Dağılımı' : 'Spend by Category';
  String get paymentMethodBreakdown =>
      isTr ? 'Ödeme Yöntemine Göre Dağılım' : 'Spend by Payment Method';
  String get householdBreakdown =>
      isTr ? 'Hane Üyesine Göre Dağılım' : 'Spend by Household Member';
  String savingsSummaryTitle(int count) =>
      isTr ? 'Tasarrufların ($count Pasif)' : 'Your Savings ($count Inactive)';
  String savingsMonthlyYearly(String monthly, String yearly) => isTr
      ? 'Aylık: $monthly • Yıllık: $yearly'
      : 'Monthly: $monthly • Yearly: $yearly';

  // Subscription Card & Detail Sheet
  String get paidBadge => isTr ? 'Ödendi' : 'Paid';
  String get nextPaymentLabel => isTr ? 'Sonraki Ödeme' : 'Next Payment';
  String get startDateLabel => isTr ? 'Başlangıç Tarihi' : 'Start Date';
  String get inactiveStatus => isTr ? 'Pasif' : 'Inactive';
  String get autoRenewLabel => isTr ? 'Otomatik Yenileme' : 'Auto Renew';
  String get manualRenewStatus => isTr ? 'Manuel Yenileme' : 'Manual Renewal';
  String get payerShortLabel => isTr ? 'Ödeyen' : 'Paid By';
  String get notificationLabel => isTr ? 'Bildirim' : 'Notification';
  String remindDaysBefore(int days) => isTr
      ? '$days gün önce hatırlat'
      : 'Remind $days day${days == 1 ? '' : 's'} before';
  String get notesLabel => isTr ? 'Notlar' : 'Notes';
  String get openLinkButton => isTr ? 'Bağlantıyı Aç' : 'Open Link';
  String get markPaidButton =>
      isTr ? 'Bu Dönemi Ödendi İşaretle' : 'Mark This Period Paid';
  String get editButton => isTr ? 'Düzenle' : 'Edit';
  String get cloneButton => isTr ? 'Kopyala' : 'Clone';
  String cloneName(String name) => isTr ? '$name (Kopya)' : '$name (Copy)';
  String get deleteButton => isTr ? 'Sil' : 'Delete';

  // Subscription Form Sheet
  String get editSubscriptionTitle =>
      isTr ? 'Aboneliği Düzenle' : 'Edit Subscription';
  String get addSubscriptionTitle =>
      isTr ? 'Yeni Abonelik Ekle' : 'Add Subscription';
  String get subscriptionNameLabel =>
      isTr ? 'Abonelik Adı *' : 'Subscription Name *';
  String get subscriptionNameHint =>
      isTr ? 'Örn. Bulut Depolama' : 'e.g. Cloud Storage';
  String get nameRequired => isTr ? 'Ad gerekli' : 'Name is required';
  String get priceLabel => isTr ? 'Fiyat *' : 'Price *';
  String get validAmountRequired =>
      isTr ? 'Geçerli tutar girin' : 'Enter a valid amount';
  String get currencyShortLabel => isTr ? 'Birim' : 'Currency';
  String get billingCycleFieldLabel => isTr ? 'Ödeme Döngüsü' : 'Billing Cycle';
  String get cycleDay => isTr ? 'Gün' : 'Day';
  String get cycleWeek => isTr ? 'Hafta' : 'Week';
  String get cycleMonth => isTr ? 'Ay' : 'Month';
  String get cycleYear => isTr ? 'Yıl' : 'Year';
  String get cycleOneTime => isTr ? 'Tek Seferlik' : 'One-time';
  String get frequencyLabel => isTr ? 'Sıklık' : 'Frequency';
  String startDateButton(String formatted) =>
      isTr ? 'Başlangıç: $formatted' : 'Start: $formatted';
  String nextDateButton(String formatted) =>
      isTr ? 'Sonraki: $formatted' : 'Next: $formatted';
  String get autoDetermineNextDate => isTr
      ? 'Sonraki tarihi otomatik belirle'
      : 'Auto-determine next payment date';
  String get autoCalculateButton =>
      isTr ? 'Otomatik Hesapla' : 'Auto Calculate';
  String cancellationDateButton(String formatted) =>
      isTr ? 'İptal Tarihi: $formatted' : 'Cancel Date: $formatted';
  String get pickCancellationOptional =>
      isTr ? 'İptal Tarihi Seç (İsteğe Bağlı)' : 'Cancellation Date (Optional)';
  String get clearCancellationTooltip =>
      isTr ? 'İptal Tarihini Temizle' : 'Clear Cancellation Date';
  String get webAddressLabel => isTr ? 'Web Adresi (URL)' : 'Website URL';
  String get logoUrlOptionalLabel =>
      isTr ? 'Logo URL (İsteğe Bağlı)' : 'Logo URL (Optional)';
  String get searchIconButton => isTr ? 'İkon Ara' : 'Find Icon';
  String get inactiveDisabledSwitch =>
      isTr ? 'Pasif / Devre Dışı' : 'Inactive / Disabled';
  String get paymentNotificationSwitch =>
      isTr ? 'Ödeme Bildirimi' : 'Payment Notification';
  String get notifyDaysBeforeLabel =>
      isTr ? 'Kaç Gün Önce Hatırlat' : 'Days Before Notification';
  String get savingButton => isTr ? 'Kaydediliyor...' : 'Saving...';
  String get updateButton => isTr ? 'Güncelle' : 'Update';
  String get addButton => isTr ? 'Ekle' : 'Add';

  // Icon Search Sheet
  String get iconFinderTitle =>
      isTr ? 'Wallos İkon ve Logo Bulucu' : 'Wallos Icon & Logo Finder';
  String get iconFinderSubtitle => isTr
      ? 'selfh.st, Dashboard Icons ve domain favicon kaynaklarında arar.'
      : 'Searches selfh.st, Dashboard Icons, and domain favicons.';
  String get iconSearchHint =>
      isTr ? 'Örn. nextcloud veya ornek.com' : 'e.g. nextcloud or example.com';
  String get searchButton => isTr ? 'Ara' : 'Search';
  String get iconSearchNoResults => isTr
      ? 'Eşleşen ikon bulunamadı. Farklı bir kelime veya domain (ör. site.com) dene.'
      : 'No matching icons found. Try another keyword or domain (e.g. site.com).';
  String get iconSearchEmptyPrompt => isTr
      ? 'Aramak istediğin uygulama adını veya alan adını yaz.'
      : 'Type the app name or domain you want to search.';

  // Settings Tab
  String get appearanceAndThemeTitle =>
      isTr ? 'Görünüm ve Tema' : 'Appearance & Theme';
  String get languageLabel => isTr ? 'Arayüz Dili' : 'Language';
  String get languageEnglish => 'English';
  String get languageTurkish => 'Türkçe';
  String get themeModeLabel => isTr ? 'Tema Modu' : 'Theme Mode';
  String get themeSystem => isTr ? 'Sistem' : 'System';
  String get themeLight => isTr ? 'Açık' : 'Light';
  String get themeDark => isTr ? 'Koyu' : 'Dark';
  String get accentColorLabel =>
      isTr ? 'Wallos Vurgu Rengi' : 'Wallos Accent Color';
  String accentName(String key) {
    return switch (key) {
      'blue' => isTr ? 'Mavi' : 'Blue',
      'green' => isTr ? 'Yeşil' : 'Green',
      'purple' => isTr ? 'Mor' : 'Purple',
      'red' => isTr ? 'Kırmızı' : 'Red',
      'yellow' => isTr ? 'Sarı' : 'Yellow',
      'custom' => isTr ? 'Özel' : 'Custom',
      _ => key,
    };
  }

  String get customMainColorLabel => isTr ? 'Ana Renk' : 'Main Color';
  String get customAccentColorLabel => isTr ? 'Vurgu' : 'Accent';
  String get customHoverColorLabel => 'Hover';
  String get customColorsSaved =>
      isTr ? 'Özel renkler kaydedildi' : 'Custom colors saved';
  String get saveCustomColors =>
      isTr ? 'Özel Renkleri Kaydet' : 'Save Custom Colors';
  String get customCssLabel =>
      isTr ? 'Özel CSS (Web Arayüzü)' : 'Custom CSS (Web UI)';
  String get customCssSaved =>
      isTr ? 'Özel CSS kaydedildi' : 'Custom CSS saved';
  String get saveCss => isTr ? 'CSS Kaydet' : 'Save CSS';

  String get iconLogoSettingsTitle =>
      isTr ? 'İkon ve Logo Ayarları' : 'Icon & Logo Settings';
  String get removeLogoBackground =>
      isTr ? 'Logoların Arka Planını Kaldır' : 'Remove Logo Background';
  String get squareLogoFrames =>
      isTr ? 'Kare Logo Çerçevesi' : 'Square Logo Frames';
  String get defaultIconSource =>
      isTr ? 'Varsayılan İkon Arama Kaynağı' : 'Default Icon Search Source';
  String get openIconFinder => isTr ? 'İkon Bulucuyu Aç' : 'Open Icon Finder';
  String get iconCacheCleared =>
      isTr ? 'İkon önbelleği temizlendi' : 'Icon cache cleared';
  String get clearCache => isTr ? 'Önbelleği Temizle' : 'Clear Cache';

  String get displaySettingsTitle =>
      isTr ? 'Gösterim Ayarları' : 'Display Settings';
  String get showMonthlyEquivalent =>
      isTr ? 'Aylık Eşdeğer Fiyatı Göster' : 'Show Monthly Equivalent Price';
  String get convertToMainCurrency =>
      isTr ? 'Ana Para Birimine Çevir' : 'Convert to Main Currency';
  String get showOriginalInParens => isTr
      ? 'Orijinal Fiyatı Parantezde Göster'
      : 'Show Original Price in Parentheses';
  String get showCycleProgress =>
      isTr ? 'Döngü İlerleme Çubuğu' : 'Cycle Progress Bar';
  String get webMobileNav =>
      isTr ? 'Web Mobil Navigasyon (Mobile Nav)' : 'Web Mobile Navigation';
  String get hideDisabled =>
      isTr ? 'Pasifleri Gizle' : 'Hide Disabled Subscriptions';
  String get disabledToBottom =>
      isTr ? 'Pasifleri En Alta Al' : 'Move Disabled to Bottom';
  String get weekStartsSunday =>
      isTr ? 'Takvim Haftası Pazar Başlasın' : 'Start Week on Sunday';
  String get dashboardUpcomingLimit =>
      isTr ? 'Panel Yaklaşan Ödeme Limiti' : 'Dashboard Upcoming Limit';
  String subscriptionsCountOption(int count) =>
      isTr ? '$count Abonelik' : '$count Subscriptions';

  String get budgetSectionTitle =>
      isTr ? 'Aylık ve Dönem Bütçesi' : 'Monthly & Period Budget';
  String monthlyBudgetFieldLabel(String currencyCode) =>
      isTr ? 'Aylık Bütçe ($currencyCode)' : 'Monthly Budget ($currencyCode)';
  String get mainCodeFallback => isTr ? 'Ana' : 'Main';
  String get periodTypeLabel => isTr ? 'Dönem Tipi' : 'Period Type';
  String get periodMonthly => isTr ? 'Aylık' : 'Monthly';
  String get periodFortnightly => isTr ? 'İki Haftalık' : 'Fortnightly';
  String get periodWeekly => isTr ? 'Haftalık' : 'Weekly';
  String get budgetSaved =>
      isTr ? 'Bütçe ayarları kaydedildi' : 'Budget settings saved';
  String get saveBudgetButton =>
      isTr ? 'Bütçe Ayarlarını Kaydet' : 'Save Budget Settings';

  String paymentMethodsTitle(int count) =>
      isTr ? 'Ödeme Yöntemleri ($count)' : 'Payment Methods ($count)';
  String get newPaymentMethodLabel =>
      isTr ? 'Yeni Ödeme Yöntemi Adı' : 'New Payment Method Name';
  String get newPaymentMethodHint =>
      isTr ? 'Örn. Banka Kartı' : 'e.g. Debit Card';
  String get iconUrlOptionalLabel =>
      isTr ? 'İkon URL (İsteğe Bağlı)' : 'Icon URL (Optional)';

  String currenciesSectionTitle(int count) => isTr
      ? 'Para Birimleri & Döviz Kuru ($count)'
      : 'Currencies & Exchange Rates ($count)';
  String get fixerProviderLabel =>
      isTr ? 'Döviz Kuru Sağlayıcısı' : 'Exchange Rate Provider';
  String get frankfurterFree =>
      isTr ? 'Frankfurter (Ücretsiz)' : 'Frankfurter (Free)';
  String get allRatesTodayFree =>
      isTr ? 'AllRatesToday (Ücretsiz)' : 'AllRatesToday (Free)';
  String get fixerApiKeyLabel =>
      isTr ? 'Fixer / APILayer API Anahtarı' : 'Fixer / APILayer API Key';
  String get fixerApiKeySavedHint => isTr
      ? '•••••••• (Kayıtlı anahtarı değiştirmek için yazın)'
      : '•••••••• (Type to replace saved key)';
  String get enterApiKeyHint => isTr ? 'API anahtarını girin' : 'Enter API key';
  String get providerSaved =>
      isTr ? 'Döviz sağlayıcısı kaydedildi' : 'Exchange provider saved';
  String get saveProvider => isTr ? 'Sağlayıcıyı Kaydet' : 'Save Provider';
  String get currencyNameLabel => isTr ? 'Para Birimi' : 'Currency';
  String get currencyCodeLabel => isTr ? 'Kod' : 'Code';
  String get currencySymbolLabel => isTr ? 'Sembol' : 'Symbol';
  String get currencyRateLabel => isTr ? 'Kur' : 'Rate';
  String get addCurrencyButton => isTr ? 'Birim Ekle' : 'Add Currency';

  String categoriesTitle(int count) =>
      isTr ? 'Kategoriler ($count)' : 'Categories ($count)';
  String get newCategoryLabel => isTr ? 'Yeni Kategori' : 'New Category';
  String get newCategoryHint => isTr ? 'Örn. Bulut' : 'e.g. Cloud';

  String householdTitle(int count) =>
      isTr ? 'Hane Üyeleri ($count)' : 'Household Members ($count)';
  String get memberNameLabel => isTr ? 'Üye Adı' : 'Member Name';
  String get memberNameHint => isTr ? 'Ad Soyad' : 'Full Name';
  String get emailOptionalLabel =>
      isTr ? 'E-posta (Opsiyonel)' : 'Email (Optional)';

  String get notificationsWebTitle =>
      isTr ? 'Bildirimler ve Web Ayarları' : 'Notifications & Web Settings';
  String notificationReminderSummary(int days) => isTr
      ? 'Hatırlatma: Ödemeden $days gün önce'
      : 'Reminder: $days day${days == 1 ? '' : 's'} before payment';
  String get noActiveNotificationChannels =>
      isTr ? 'Aktif bildirim kanalı yok' : 'No active notification channels';
  String activeNotificationChannels(String channels) =>
      isTr ? 'Aktif Kanallar: $channels' : 'Active Channels: $channels';
  String notificationChannelName(String channel) {
    if (channel == 'Email' || channel == 'E-posta') {
      return isTr ? 'E-posta' : 'Email';
    }
    return channel;
  }

  String get webSettingsFallbackNote => isTr
      ? 'Sunucu bildirim kanalları (Discord, Telegram, E-posta, ntfy, Pushover, Webhook), AI Önerileri ve SerpAPI ayarları için Web panelini kullanabilirsin.'
      : 'Use the Web UI for server notification channels (Discord, Telegram, Email, ntfy, Pushover, Webhook), AI Recommendations, and SerpAPI settings.';
  String get openWebSettings =>
      isTr ? 'Wallos Web Ayarlarını Aç' : 'Open Wallos Web Settings';

  String get adminSettingsTitle =>
      isTr ? 'Yönetici (Admin) Ayarları' : 'Admin Settings';
  String get allowNewRegistrations => isTr
      ? 'Yeni Kullanıcı Kayıtlarına İzin Ver'
      : 'Allow New User Registrations';
  String get requireEmailVerification =>
      isTr ? 'E-posta Doğrulaması Zorunlu' : 'Require Email Verification';
  String get versionUpdateNotifications =>
      isTr ? 'Sürüm Güncelleme Bildirimleri' : 'Update Notifications';
  String get disablePasswordLogin =>
      isTr ? 'Şifreli Girişi Devre Dışı Bırak' : 'Disable Password Login';
  String get maxUsersLabel => isTr ? 'Maksimum Kullanıcı Sayısı' : 'Max Users';
  String get adminSettingSaved =>
      isTr ? 'Yönetici ayarı kaydedildi' : 'Admin setting saved';
  String get saveButton => isTr ? 'Kaydet' : 'Save';

  String get serverConnectionTitle =>
      isTr ? 'Sunucu Bağlantısı' : 'Server Connection';
  String serverLabel(String url) => isTr ? 'Sunucu: $url' : 'Server: $url';
  String wallosVersionLabel(String version) =>
      isTr ? 'Wallos Sürümü: $version' : 'Wallos Version: $version';
  String accountLabel(String username, String email) =>
      isTr ? 'Hesap: $username ($email)' : 'Account: $username ($email)';
  String get disconnectButton => isTr ? 'Bağlantıyı Kes' : 'Disconnect';
}

class AppStringsScope extends InheritedWidget {
  const AppStringsScope({
    required this.strings,
    required super.child,
    super.key,
  });

  final AppStrings strings;

  static AppStrings of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStringsScope>();
    return scope?.strings ?? AppStrings.en;
  }

  @override
  bool updateShouldNotify(AppStringsScope oldWidget) =>
      strings.code != oldWidget.strings.code;
}

extension AppStringsContext on BuildContext {
  AppStrings get l10n => AppStringsScope.of(this);
}
