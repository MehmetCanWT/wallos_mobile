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
      ? 'Sunucu adresinizi girin ve hesap bilgileriniz veya API anahtarı ile bağlanın.'
      : 'Enter your server URL and sign in with your account or API key.';
  String get authModePassword => isTr ? 'Hesap Girişi' : 'Sign In';
  String get authModeApiKey => isTr ? 'API Anahtarı' : 'API Key';
  String get usernameLabel => isTr ? 'Kullanıcı Adı' : 'Username';
  String get usernameRequired =>
      isTr ? 'Kullanıcı adı gerekli' : 'Username is required';
  String get passwordLabel => isTr ? 'Şifre' : 'Password';
  String get passwordRequired =>
      isTr ? 'Şifre gerekli' : 'Password is required';
  String get totpCodeLabel =>
      isTr ? '2FA Doğrulama Kodu (TOTP)' : '2FA Code (TOTP / Backup)';
  String get totpRequiredHint => isTr
      ? 'Bu hesapta iki faktörlü doğrulama (2FA) etkin. Doğrulama kodunu girin.'
      : 'Two-factor authentication is enabled. Enter your authenticator code.';
  String get credentialsRequiredError => isTr
      ? 'Kullanıcı adı ve şifre gerekli'
      : 'Username and password are required';
  String ssoAvailableNote(String provider) => isTr
      ? 'Bu sunucuda $provider SSO etkin. Şifreli giriş kapalıysa API Anahtarı kullanın.'
      : '$provider SSO is enabled on this server. Use API Key if password login is disabled.';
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

  // Common Actions & Badges
  String get adminBadge => isTr ? 'Yönetici' : 'Admin';
  String get cancelButton => isTr ? 'İptal' : 'Cancel';
  String get confirmButton => isTr ? 'Onayla' : 'Confirm';
  String get closeButton => isTr ? 'Kapat' : 'Close';
  String get copyButton => isTr ? 'Kopyala' : 'Copy';
  String get copiedToClipboard =>
      isTr ? 'Panoya kopyalandı' : 'Copied to clipboard';
  String get confirmDeleteTitle => isTr ? 'Silmeyi Onayla' : 'Confirm Delete';
  String confirmDeleteMessage(String name) => isTr
      ? '"$name" kalıcı olarak silinecek. Devam edilsin mi?'
      : 'Delete "$name"? This action cannot be undone.';
  String get dueToday => isTr ? 'Bugün' : 'Today';
  String dueOverdueDays(int days) =>
      isTr ? '$days gün gecikti' : '${days}d overdue';
  String dueInDays(int days) => isTr ? '$days gün sonra' : 'in ${days}d';
  String get renewButton => isTr ? 'Yenile' : 'Renew';
  String get unmarkPaidButton =>
      isTr ? 'Ödendi İşaretini Kaldır' : 'Unmark Paid';
  String get markedPaidMsg =>
      isTr ? 'Dönem ödendi olarak işaretlendi' : 'Marked as paid';
  String get renewedMsg =>
      isTr ? 'Sonraki ödeme tarihi yenilendi' : 'Subscription renewed';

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
  String get folderLabel => isTr ? 'Klasör' : 'Folder';
  String get allFolders => isTr ? 'Tüm Klasörler' : 'All Folders';
  String get noFolderOption => isTr ? 'Klasörsüz' : 'No Folder';
  String get selectModeTooltip => isTr ? 'Toplu Seçim' : 'Bulk Select';
  String selectedCountLabel(int count) =>
      isTr ? '$count seçili' : '$count selected';
  String get selectAllButton => isTr ? 'Tümünü Seç' : 'Select All';
  String get bulkActionsButton => isTr ? 'Toplu İşlemler' : 'Bulk Actions';
  String get bulkEnableNotifications =>
      isTr ? 'Bildirimleri Aç' : 'Enable Notifications';
  String get bulkDisableNotifications =>
      isTr ? 'Bildirimleri Kapat' : 'Disable Notifications';
  String get bulkSetCategory => isTr ? 'Kategori Ata' : 'Assign Category';
  String get bulkSetPaymentMethod =>
      isTr ? 'Ödeme Yöntemi Ata' : 'Assign Payment Method';
  String get bulkDeleteSelected => isTr ? 'Seçilenleri Sil' : 'Delete Selected';
  String confirmBulkDeleteMessage(int count) => isTr
      ? '$count abonelik kalıcı olarak silinecek. Devam edilsin mi?'
      : 'Delete $count selected subscriptions? This cannot be undone.';
  String monthlySummaryShort(int count, String total) =>
      isTr ? '$count abonelik • Aylık $total' : '$count items • $total/mo';
  String get replacementSubLabel =>
      isTr ? 'Yerine Geçen Abonelik' : 'Replacement Subscription';
  String get noneOption => isTr ? 'Yok' : 'None';
  String get removeLogoButton => isTr ? 'Logoyu Kaldır' : 'Remove Logo';
  String get categoriesMultiHint => isTr ? 'Kategoriler' : 'Categories';
  String get payersMultiHint => isTr ? 'Ödeyen Üyeler' : 'Paid By Members';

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
  String get copyIcalTooltip =>
      isTr ? 'iCal Akış URL Kopyala' : 'Copy iCal Feed URL';
  String get icalCopied =>
      isTr ? 'iCal takvim URL panoya kopyalandı' : 'iCal feed URL copied';
  String get icalUnavailable => isTr
      ? 'iCal bağlantısı bu sunucuda alınamadı'
      : 'Could not retrieve iCal URL from server';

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
  String get sixMonthProjectionTitle =>
      isTr ? '6 Aylık Harcama Tahmini' : '6-Month Spend Projection';
  String get budgetRemainingCardLabel =>
      isTr ? 'Kalan Bütçe' : 'Budget Remaining';
  String get aiRecommendationsTitle =>
      isTr ? 'AI Tasarruf Önerileri' : 'AI Recommendations';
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
      ? 'Sunucu bildirim kanalları (Discord, Telegram, E-posta, ntfy, Pushover, Webhook), AI Önerileri ve SerpAPI ayarlarını buradan yönetebilirsin.'
      : 'Manage notification channels (Discord, Telegram, Email, ntfy, Pushover, Webhook), AI Recommendations, and SerpAPI settings.';
  String get openWebSettings =>
      isTr ? 'Wallos Web Ayarlarını Aç' : 'Open Wallos Web Settings';
  String get manageNotificationsButton =>
      isTr ? 'Bildirim Kanallarını Yönet' : 'Manage Notification Channels';

  // Profile, Folders, Currencies & AI Hub
  String get accountAndProfileTitle =>
      isTr ? 'Profil & Hesap Yönetimi' : 'Profile & Account';
  String get profileSubtitle => isTr
      ? 'Ad, e-posta, şifre, API anahtarı ve veri dışa aktarma'
      : 'Name, email, password, API key & data export';
  String get notificationsHubSubtitle => isTr
      ? '10+ bildirim kanalını yapılandır ve test et'
      : 'Configure and test 10+ notification channels';
  String get aiAssistantTitle =>
      isTr ? 'Yapay Zeka (AI) Önerileri' : 'AI Recommendations';
  String get aiHubSubtitle => isTr
      ? 'ChatGPT, Gemini, OpenRouter, Ollama sağlayıcıları'
      : 'ChatGPT, Gemini, OpenRouter, Ollama providers';
  String get firstNameLabel => isTr ? 'Ad' : 'First Name';
  String get lastNameLabel => isTr ? 'Soyad' : 'Last Name';
  String get emailLabel => isTr ? 'E-posta' : 'Email';
  String get mainCurrencyLabel => isTr ? 'Ana Para Birimi' : 'Main Currency';
  String get newPasswordOptional =>
      isTr ? 'Yeni Şifre (İsteğe Bağlı)' : 'New Password (Optional)';
  String get confirmPasswordLabel =>
      isTr ? 'Yeni Şifre Tekrar' : 'Confirm New Password';
  String get currentPasswordLabel => isTr
      ? 'Mevcut Şifre (E-posta/şifre değişimi için)'
      : 'Current Password (for email/password change)';
  String get profileSavedMsg => isTr ? 'Profil güncellendi' : 'Profile updated';
  String get passwordMismatchError =>
      isTr ? 'Yeni şifreler eşleşmiyor' : 'New passwords do not match';
  String get apiKeySectionTitle =>
      isTr ? 'API Anahtarı Yönetimi' : 'API Key Management';
  String get regenerateApiKeyButton =>
      isTr ? 'API Anahtarını Yenile' : 'Regenerate API Key';
  String get regenerateApiKeyConfirm => isTr
      ? 'Mevcut API anahtarı geçersiz kılınacak ve yeni anahtar uygulamaya otomatik kaydedilecek. Devam edilsin mi?'
      : 'Your old API key will stop working immediately and the new key will be saved automatically. Continue?';
  String get apiKeyRegeneratedMsg =>
      isTr ? 'API anahtarı yenilendi' : 'API key regenerated';
  String get exportDataTitle =>
      isTr ? 'Hesap Verisi Dışa Aktarma' : 'Export Account Data';
  String get exportJsonButton =>
      isTr ? 'JSON Verisini Panoya Kopyala' : 'Copy Export JSON to Clipboard';
  String get exportCopiedMsg => isTr
      ? 'Wallos dışa aktarma JSON panoya kopyalandı'
      : 'Wallos export JSON copied to clipboard';

  String foldersSectionTitle(int count) =>
      isTr ? 'Klasörler ($count)' : 'Folders ($count)';
  String get newFolderLabel => isTr ? 'Yeni Klasör Adı' : 'New Folder Name';
  String get newFolderHint => isTr ? 'Örn. İş Araçları' : 'e.g. Work Tools';
  String get updateRatesNowButton =>
      isTr ? 'Kurları Şimdi Güncelle' : 'Update Rates Now';
  String get ratesUpdatedMsg =>
      isTr ? 'Döviz kurları güncellendi' : 'Exchange rates updated';
  String get useCustomPeriodLabel => isTr
      ? 'İstatistikleri Özel Döneme Göre Filtrele'
      : 'Scope Stats to Custom Period';
  String get periodSemimonthly => isTr ? 'Ayda İki Kez' : 'Semimonthly';
  String get secondPaydayLabel =>
      isTr ? '2. Ödeme Günü (1-31)' : '2nd Payday (1-31)';
  String get serpApiKeyLabel => isTr
      ? 'SerpAPI Anahtarı (Google Görsel Arama)'
      : 'SerpAPI Key (Google Image Search)';
  String get serpApiSavedHint => isTr
      ? 'Kayıtlı (değiştirmek için yeni anahtar yazın)'
      : 'Configured (type to replace or clear)';
  String get saveSerpApiButton => isTr ? 'SerpAPI Kaydet' : 'Save SerpAPI Key';
  String get serpApiSavedMsg =>
      isTr ? 'SerpAPI anahtarı güncellendi' : 'SerpAPI key updated';

  // Notifications Screen
  String get notificationSettingsTitle =>
      isTr ? 'Bildirim Ayarları' : 'Notification Settings';
  String get generalNotificationsTitle =>
      isTr ? 'Genel Bildirim Kuralları' : 'General Notification Rules';
  String get daysBeforePaymentLabel =>
      isTr ? 'Ödemeden Kaç Gün Önce' : 'Days Before Payment';
  String get periodSummarySwitch => isTr
      ? 'Dönem Başında Özet Gönder'
      : 'Send Period Summary at Period Start';
  String get notificationChannelsTitle =>
      isTr ? 'Bildirim Kanalları' : 'Notification Channels';
  String get testNotificationButton => isTr ? 'Test Gönder' : 'Send Test';
  String get notificationSavedMsg =>
      isTr ? 'Bildirim ayarı kaydedildi' : 'Notification settings saved';
  String get secretMaskedHelper => isTr
      ? 'Sunucuda kayıtlı. Değiştirmek için yeni değer girin.'
      : 'Saved on server. Enter a new value to replace.';
  String get configureChannelFirst => isTr
      ? 'Önce bu kanalın ayarlarını kaydedin'
      : 'Save this channel configuration first';

  // AI Screen
  String get enableAiSwitch =>
      isTr ? 'Yapay Zeka Önerilerini Etkinleştir' : 'Enable AI Recommendations';
  String get aiRunScheduleLabel => isTr ? 'Çalışma Takvimi' : 'Run Schedule';
  String get scheduleManual => isTr ? 'Manuel' : 'Manual';
  String get scheduleWeekly => isTr ? 'Haftalık' : 'Weekly';
  String get scheduleMonthly => isTr ? 'Aylık' : 'Monthly';
  String get aiProvidersTitle => isTr ? 'AI Sağlayıcıları' : 'AI Providers';
  String get addProviderButton => isTr ? 'Sağlayıcı Ekle' : 'Add Provider';
  String get aiProviderTypeLabel => isTr ? 'Sağlayıcı Tipi' : 'Provider Type';
  String get aiModelLabel => isTr ? 'Model' : 'Model';
  String get aiHostUrlLabel => isTr
      ? 'Sunucu URL (Ollama / OpenAI-uyumlu)'
      : 'Host URL (Ollama / OpenAI-compatible)';
  String get fetchModelsButton => isTr ? 'Modelleri Getir' : 'Fetch Models';
  String get generateRecommendationsButton =>
      isTr ? 'Şimdi Öneri Oluştur' : 'Generate Recommendations';
  String get noAiRecommendations => isTr
      ? 'Henüz AI önerisi yok. Sağlayıcı kaydedip öneri oluşturabilirsiniz.'
      : 'No AI recommendations yet. Save a provider and generate insights.';

  // Admin Settings & Full Admin Panel
  String get adminSettingsTitle =>
      isTr ? 'Yönetici (Admin) Ayarları' : 'Admin Settings';
  String get openFullAdminPanel =>
      isTr ? 'Tam Admin Panelini Aç' : 'Open Full Admin Panel';
  String get adminTabGeneral => isTr ? 'Genel' : 'General';
  String get adminTabUsers => isTr ? 'Kullanıcılar' : 'Users';
  String get adminTabSmtp => 'SMTP';
  String get adminTabOidc => 'OIDC / SSO';
  String get adminTabMaintenance => isTr ? 'Bakım & Görevler' : 'Maintenance';
  String managedByEnvLabel(String envName) => isTr
      ? 'Ortam değişkeni ile yönetiliyor: $envName'
      : 'Managed by env: $envName';
  String get serverUrlAdminLabel => isTr
      ? 'Wallos Sunucu URL (E-posta doğrulama/şifre sıfırlama için)'
      : 'Wallos Server URL (for verification & reset links)';
  String get localWebhookAllowlistLabel => isTr
      ? 'Yerel Webhook İzin Listesi (virgülle ayırın)'
      : 'Local Webhook Allowlist (comma-separated)';
  String get allowStandardUsersLocalWebhooksLabel => isTr
      ? 'Standart Kullanıcılara İzinli Yerel Webhook Aç'
      : 'Allow Standard Users to Use Allowlisted Local Webhooks';
  String get instanceNotificationsAdminTitle => isTr
      ? 'Sunucu Geneli Bildirim Servisleri'
      : 'Instance-wide Notification Services';
  String get addUserButton => isTr ? 'Kullanıcı Ekle' : 'Add User';
  String get deleteUserTooltip => isTr ? 'Kullanıcıyı Sil' : 'Delete User';
  String get adminCurrentPasswordConfirm => isTr
      ? 'Admin Mevcut Şifresi (Doğrulama İçin)'
      : 'Admin Current Password (Required)';
  String get userAddedMsg => isTr ? 'Kullanıcı eklendi' : 'User added';
  String get userDeletedMsg => isTr ? 'Kullanıcı silindi' : 'User deleted';
  String get smtpAddressLabel => isTr ? 'SMTP Sunucu Adresi' : 'SMTP Address';
  String get smtpPortLabel => isTr ? 'SMTP Port' : 'SMTP Port';
  String get smtpUsernameLabel => isTr ? 'SMTP Kullanıcı Adı' : 'SMTP Username';
  String get smtpPasswordLabel => isTr ? 'SMTP Şifresi' : 'SMTP Password';
  String get smtpFromEmailLabel => isTr ? 'Gönderici E-posta' : 'From Email';
  String get smtpEncryptionLabel => isTr ? 'Şifreleme' : 'Encryption';
  String get testSmtpButton =>
      isTr ? 'Test E-postası Gönder' : 'Send Test Email';
  String get oidcEnableLabel =>
      isTr ? 'OIDC / SSO Girişini Etkinleştir' : 'Enable OIDC / SSO Login';
  String get oidcProviderNameLabel => isTr
      ? 'Sağlayıcı Adı (örn. Authentik)'
      : 'Provider Name (e.g. Authentik)';
  String get oidcAutoCreateLabel => isTr
      ? 'Yeni OIDC Kullanıcılarını Otomatik Oluştur'
      : 'Auto-create New OIDC Users';
  String get oidcRequireVerifiedEmailLabel => isTr
      ? 'Doğrulanmamış E-postaları Reddet'
      : 'Require Verified Email from OIDC';
  String get unusedLogosTitle =>
      isTr ? 'Kullanılmayan Yüklenmiş Logolar' : 'Unused Uploaded Logos';
  String unusedLogosCount(int count) => isTr
      ? '$count kullanılmayan logo dosyası bulundu'
      : '$count unused logo files found';
  String get deleteUnusedLogosButton =>
      isTr ? 'Kullanılmayan Logoları Temizle' : 'Delete Unused Logos';
  String deletedUnusedLogosMsg(int count) => isTr
      ? '$count kullanılmayan logo silindi'
      : 'Deleted $count unused logo files';
  String get cronjobsTitle =>
      isTr ? 'Bakım ve Zamanlanmış Görevler' : 'Maintenance & Cronjobs';
  String get runJobButton => isTr ? 'Çalıştır' : 'Run';
  String get jobOutputTitle => isTr ? 'Görev Çıktısı' : 'Job Output';
  String get openWebAdminButton => isTr
      ? 'Web Admin Panelini Aç (Yedek/Geri Yükleme)'
      : 'Open Web Admin (Backup / Restore)';
  String get adminLegacyFallbackNote => isTr
      ? 'Bu sunucu API üzerinden tam yönetici ayarlarını desteklemiyor olabilir; web admin panelini açabilirsiniz.'
      : 'This server may not expose full admin APIs; you can open the web admin panel directly.';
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

  static const String appVersion = '1.1.0';

  String get serverConnectionTitle =>
      isTr ? 'Sunucu Bağlantısı' : 'Server Connection';
  String serverLabel(String url) => isTr ? 'Sunucu: $url' : 'Server: $url';
  String appVersionLabel(String version) =>
      isTr ? 'Uygulama Sürümü: v$version' : 'App Version: v$version';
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
