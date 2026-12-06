import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_id.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('id')];

  /// No description provided for @appName.
  ///
  /// In id, this message translates to:
  /// **'Prompt Generator'**
  String get appName;

  /// No description provided for @navCreate.
  ///
  /// In id, this message translates to:
  /// **'Buat'**
  String get navCreate;

  /// No description provided for @navLibrary.
  ///
  /// In id, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navMemories.
  ///
  /// In id, this message translates to:
  /// **'Memories'**
  String get navMemories;

  /// No description provided for @navSearch.
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get navSearch;

  /// No description provided for @navSettings.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get navSettings;

  /// No description provided for @recentLabel.
  ///
  /// In id, this message translates to:
  /// **'TERAKHIR'**
  String get recentLabel;

  /// No description provided for @newPrompt.
  ///
  /// In id, this message translates to:
  /// **'Prompt baru'**
  String get newPrompt;

  /// No description provided for @menu.
  ///
  /// In id, this message translates to:
  /// **'Menu'**
  String get menu;

  /// No description provided for @createHeadline.
  ///
  /// In id, this message translates to:
  /// **'Ubah ide asal jadi prompt hebat'**
  String get createHeadline;

  /// No description provided for @createSub.
  ///
  /// In id, this message translates to:
  /// **'Tulis satu kalimat, kami susun sisanya'**
  String get createSub;

  /// No description provided for @createPlaceholder1.
  ///
  /// In id, this message translates to:
  /// **'Bantu saya menulis proposal bisnis untuk startup baru…'**
  String get createPlaceholder1;

  /// No description provided for @createPlaceholder2.
  ///
  /// In id, this message translates to:
  /// **'Ringkas artikel ini untuk pembaca awam…'**
  String get createPlaceholder2;

  /// No description provided for @createPlaceholder3.
  ///
  /// In id, this message translates to:
  /// **'Buat rencana belajar Flutter selama 30 hari…'**
  String get createPlaceholder3;

  /// No description provided for @build.
  ///
  /// In id, this message translates to:
  /// **'Buat'**
  String get build;

  /// No description provided for @modePrompt.
  ///
  /// In id, this message translates to:
  /// **'Prompt'**
  String get modePrompt;

  /// No description provided for @modeTemplate.
  ///
  /// In id, this message translates to:
  /// **'Template'**
  String get modeTemplate;

  /// No description provided for @useMemories.
  ///
  /// In id, this message translates to:
  /// **'Pakai memori'**
  String get useMemories;

  /// No description provided for @promptTypeLabel.
  ///
  /// In id, this message translates to:
  /// **'Tipe'**
  String get promptTypeLabel;

  /// No description provided for @manualMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Manual'**
  String get manualMode;

  /// No description provided for @manualModeHint.
  ///
  /// In id, this message translates to:
  /// **'Isi enam bagian sendiri, tanpa AI'**
  String get manualModeHint;

  /// No description provided for @quickMode.
  ///
  /// In id, this message translates to:
  /// **'Mode Cepat'**
  String get quickMode;

  /// No description provided for @quickModeHint.
  ///
  /// In id, this message translates to:
  /// **'Susun kerangka otomatis dari templat, tanpa AI dan tanpa internet'**
  String get quickModeHint;

  /// No description provided for @quickModeLabel.
  ///
  /// In id, this message translates to:
  /// **'Mode Cepat (offline)'**
  String get quickModeLabel;

  /// No description provided for @useQuick.
  ///
  /// In id, this message translates to:
  /// **'Pakai Mode Cepat'**
  String get useQuick;

  /// No description provided for @typeAuto.
  ///
  /// In id, this message translates to:
  /// **'Auto'**
  String get typeAuto;

  /// No description provided for @typeAutoDesc.
  ///
  /// In id, this message translates to:
  /// **'AI memilih tipe yang cocok'**
  String get typeAutoDesc;

  /// No description provided for @typeStandard.
  ///
  /// In id, this message translates to:
  /// **'Standard'**
  String get typeStandard;

  /// No description provided for @typeStandardDesc.
  ///
  /// In id, this message translates to:
  /// **'Serba guna untuk tugas apa pun'**
  String get typeStandardDesc;

  /// No description provided for @typeResearch.
  ///
  /// In id, this message translates to:
  /// **'Research'**
  String get typeResearch;

  /// No description provided for @typeResearchDesc.
  ///
  /// In id, this message translates to:
  /// **'Analisis, investigasi, ringkasan'**
  String get typeResearchDesc;

  /// No description provided for @typeWriting.
  ///
  /// In id, this message translates to:
  /// **'Writing'**
  String get typeWriting;

  /// No description provided for @typeWritingDesc.
  ///
  /// In id, this message translates to:
  /// **'Blog, email, artikel'**
  String get typeWritingDesc;

  /// No description provided for @typePlanning.
  ///
  /// In id, this message translates to:
  /// **'Planning'**
  String get typePlanning;

  /// No description provided for @typePlanningDesc.
  ///
  /// In id, this message translates to:
  /// **'Eksplorasi dan strategi'**
  String get typePlanningDesc;

  /// No description provided for @typeAgent.
  ///
  /// In id, this message translates to:
  /// **'Agent'**
  String get typeAgent;

  /// No description provided for @typeAgentDesc.
  ///
  /// In id, this message translates to:
  /// **'Persona, asisten, custom GPT'**
  String get typeAgentDesc;

  /// No description provided for @typeImage.
  ///
  /// In id, this message translates to:
  /// **'Image'**
  String get typeImage;

  /// No description provided for @typeImageDesc.
  ///
  /// In id, this message translates to:
  /// **'Gambar dan visual'**
  String get typeImageDesc;

  /// No description provided for @typeVideo.
  ///
  /// In id, this message translates to:
  /// **'Video'**
  String get typeVideo;

  /// No description provided for @typeVideoDesc.
  ///
  /// In id, this message translates to:
  /// **'Klip dan adegan'**
  String get typeVideoDesc;

  /// No description provided for @typeCode.
  ///
  /// In id, this message translates to:
  /// **'Code'**
  String get typeCode;

  /// No description provided for @typeCodeDesc.
  ///
  /// In id, this message translates to:
  /// **'Pengembangan, debugging, refactor'**
  String get typeCodeDesc;

  /// No description provided for @typeAutomation.
  ///
  /// In id, this message translates to:
  /// **'Automation'**
  String get typeAutomation;

  /// No description provided for @typeAutomationDesc.
  ///
  /// In id, this message translates to:
  /// **'Alur Zapier, n8n, Make'**
  String get typeAutomationDesc;

  /// No description provided for @sectionRole.
  ///
  /// In id, this message translates to:
  /// **'Peran'**
  String get sectionRole;

  /// No description provided for @sectionContext.
  ///
  /// In id, this message translates to:
  /// **'Konteks'**
  String get sectionContext;

  /// No description provided for @sectionTask.
  ///
  /// In id, this message translates to:
  /// **'Tugas'**
  String get sectionTask;

  /// No description provided for @sectionFormat.
  ///
  /// In id, this message translates to:
  /// **'Format'**
  String get sectionFormat;

  /// No description provided for @sectionExamples.
  ///
  /// In id, this message translates to:
  /// **'Contoh'**
  String get sectionExamples;

  /// No description provided for @sectionConstraints.
  ///
  /// In id, this message translates to:
  /// **'Batasan'**
  String get sectionConstraints;

  /// No description provided for @hintRole.
  ///
  /// In id, this message translates to:
  /// **'Siapa yang harus diperankan AI? Contoh: \"Editor berita senior\"'**
  String get hintRole;

  /// No description provided for @hintContext.
  ///
  /// In id, this message translates to:
  /// **'Latar belakang yang perlu AI ketahui'**
  String get hintContext;

  /// No description provided for @hintTask.
  ///
  /// In id, this message translates to:
  /// **'Apa yang harus dikerjakan? (wajib)'**
  String get hintTask;

  /// No description provided for @hintFormat.
  ///
  /// In id, this message translates to:
  /// **'Bentuk keluaran: panjang, struktur, gaya bahasa'**
  String get hintFormat;

  /// No description provided for @hintExamples.
  ///
  /// In id, this message translates to:
  /// **'Satu atau dua contoh masukan dan keluaran'**
  String get hintExamples;

  /// No description provided for @hintConstraints.
  ///
  /// In id, this message translates to:
  /// **'Hal yang harus dihindari atau dibatasi'**
  String get hintConstraints;

  /// No description provided for @sectionEmpty.
  ///
  /// In id, this message translates to:
  /// **'Kosong'**
  String get sectionEmpty;

  /// No description provided for @sectionAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah'**
  String get sectionAdd;

  /// No description provided for @sectionEdit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get sectionEdit;

  /// No description provided for @resultTitle.
  ///
  /// In id, this message translates to:
  /// **'Hasil'**
  String get resultTitle;

  /// No description provided for @previewTitle.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau'**
  String get previewTitle;

  /// No description provided for @tabCards.
  ///
  /// In id, this message translates to:
  /// **'Kartu'**
  String get tabCards;

  /// No description provided for @tabPreview.
  ///
  /// In id, this message translates to:
  /// **'Pratinjau'**
  String get tabPreview;

  /// No description provided for @filledOf.
  ///
  /// In id, this message translates to:
  /// **'{n} dari {total} bagian terisi'**
  String filledOf(int n, int total);

  /// No description provided for @characters.
  ///
  /// In id, this message translates to:
  /// **'{n} karakter'**
  String characters(int n);

  /// No description provided for @copyPrompt.
  ///
  /// In id, this message translates to:
  /// **'Salin prompt'**
  String get copyPrompt;

  /// No description provided for @copied.
  ///
  /// In id, this message translates to:
  /// **'Prompt tersalin'**
  String get copied;

  /// No description provided for @copySection.
  ///
  /// In id, this message translates to:
  /// **'Salin bagian'**
  String get copySection;

  /// No description provided for @exportMd.
  ///
  /// In id, this message translates to:
  /// **'Ekspor .md'**
  String get exportMd;

  /// No description provided for @exportTxt.
  ///
  /// In id, this message translates to:
  /// **'Ekspor .txt'**
  String get exportTxt;

  /// No description provided for @share.
  ///
  /// In id, this message translates to:
  /// **'Bagikan'**
  String get share;

  /// No description provided for @exported.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan: {path}'**
  String exported(String path);

  /// No description provided for @exportFailed.
  ///
  /// In id, this message translates to:
  /// **'Gagal menyimpan berkas'**
  String get exportFailed;

  /// No description provided for @savedIndicator.
  ///
  /// In id, this message translates to:
  /// **'Tersimpan'**
  String get savedIndicator;

  /// No description provided for @favorite.
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get favorite;

  /// No description provided for @undo.
  ///
  /// In id, this message translates to:
  /// **'Urungkan'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In id, this message translates to:
  /// **'Ulangi'**
  String get redo;

  /// No description provided for @cancel.
  ///
  /// In id, this message translates to:
  /// **'Batal'**
  String get cancel;

  /// No description provided for @ok.
  ///
  /// In id, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @save.
  ///
  /// In id, this message translates to:
  /// **'Simpan'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In id, this message translates to:
  /// **'Hapus'**
  String get delete;

  /// No description provided for @duplicate.
  ///
  /// In id, this message translates to:
  /// **'Duplikat'**
  String get duplicate;

  /// No description provided for @open.
  ///
  /// In id, this message translates to:
  /// **'Buka'**
  String get open;

  /// No description provided for @edit.
  ///
  /// In id, this message translates to:
  /// **'Ubah'**
  String get edit;

  /// No description provided for @retry.
  ///
  /// In id, this message translates to:
  /// **'Coba lagi'**
  String get retry;

  /// No description provided for @titleLabel.
  ///
  /// In id, this message translates to:
  /// **'Judul'**
  String get titleLabel;

  /// No description provided for @untitled.
  ///
  /// In id, this message translates to:
  /// **'Tanpa judul'**
  String get untitled;

  /// No description provided for @emptyPromptHint.
  ///
  /// In id, this message translates to:
  /// **'Prompt masih kosong'**
  String get emptyPromptHint;

  /// No description provided for @refineHint.
  ///
  /// In id, this message translates to:
  /// **'Minta perubahan, mis. \"buat lebih singkat\"'**
  String get refineHint;

  /// No description provided for @refineShorter.
  ///
  /// In id, this message translates to:
  /// **'Lebih singkat'**
  String get refineShorter;

  /// No description provided for @refineExample.
  ///
  /// In id, this message translates to:
  /// **'Tambah contoh'**
  String get refineExample;

  /// No description provided for @refineFormal.
  ///
  /// In id, this message translates to:
  /// **'Lebih formal'**
  String get refineFormal;

  /// No description provided for @refineShorterPrompt.
  ///
  /// In id, this message translates to:
  /// **'Buat prompt ini lebih singkat dan padat'**
  String get refineShorterPrompt;

  /// No description provided for @refineExamplePrompt.
  ///
  /// In id, this message translates to:
  /// **'Tambahkan satu contoh yang jelas'**
  String get refineExamplePrompt;

  /// No description provided for @refineFormalPrompt.
  ///
  /// In id, this message translates to:
  /// **'Gunakan nada yang lebih formal'**
  String get refineFormalPrompt;

  /// No description provided for @generating.
  ///
  /// In id, this message translates to:
  /// **'Menyusun prompt…'**
  String get generating;

  /// No description provided for @stopGenerating.
  ///
  /// In id, this message translates to:
  /// **'Hentikan'**
  String get stopGenerating;

  /// No description provided for @detectedType.
  ///
  /// In id, this message translates to:
  /// **'Tipe terdeteksi: {type}'**
  String detectedType(String type);

  /// No description provided for @rawFallbackNote.
  ///
  /// In id, this message translates to:
  /// **'Respons tidak berformat standar. Teks ditampilkan apa adanya, silakan edit.'**
  String get rawFallbackNote;

  /// No description provided for @varsTitle.
  ///
  /// In id, this message translates to:
  /// **'Isi variabel'**
  String get varsTitle;

  /// No description provided for @varsBody.
  ///
  /// In id, this message translates to:
  /// **'Prompt ini punya variabel. Isi nilainya sebelum disalin.'**
  String get varsBody;

  /// No description provided for @varsSkip.
  ///
  /// In id, this message translates to:
  /// **'Salin apa adanya'**
  String get varsSkip;

  /// No description provided for @varsCopy.
  ///
  /// In id, this message translates to:
  /// **'Salin'**
  String get varsCopy;

  /// No description provided for @libraryTitle.
  ///
  /// In id, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @libraryEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada prompt. Mulai dari satu kalimat.'**
  String get libraryEmpty;

  /// No description provided for @searchHint.
  ///
  /// In id, this message translates to:
  /// **'Cari…'**
  String get searchHint;

  /// No description provided for @tabAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get tabAll;

  /// No description provided for @tabFavorites.
  ///
  /// In id, this message translates to:
  /// **'Favorit'**
  String get tabFavorites;

  /// No description provided for @tabTemplates.
  ///
  /// In id, this message translates to:
  /// **'Template'**
  String get tabTemplates;

  /// No description provided for @deleted.
  ///
  /// In id, this message translates to:
  /// **'Prompt dihapus'**
  String get deleted;

  /// No description provided for @noResults.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada hasil'**
  String get noResults;

  /// No description provided for @saveAsTemplate.
  ///
  /// In id, this message translates to:
  /// **'Simpan sebagai template'**
  String get saveAsTemplate;

  /// No description provided for @templateSaved.
  ///
  /// In id, this message translates to:
  /// **'Template disimpan'**
  String get templateSaved;

  /// No description provided for @timeNow.
  ///
  /// In id, this message translates to:
  /// **'baru saja'**
  String get timeNow;

  /// No description provided for @timeMinutes.
  ///
  /// In id, this message translates to:
  /// **'{n} menit lalu'**
  String timeMinutes(int n);

  /// No description provided for @timeHours.
  ///
  /// In id, this message translates to:
  /// **'{n} jam lalu'**
  String timeHours(int n);

  /// No description provided for @timeDays.
  ///
  /// In id, this message translates to:
  /// **'{n} hari lalu'**
  String timeDays(int n);

  /// No description provided for @discoverTitle.
  ///
  /// In id, this message translates to:
  /// **'Discover'**
  String get discoverTitle;

  /// No description provided for @discoverSub.
  ///
  /// In id, this message translates to:
  /// **'Prompt siap pakai untuk berbagai peran. Pilih satu lalu sesuaikan.'**
  String get discoverSub;

  /// No description provided for @discoverAll.
  ///
  /// In id, this message translates to:
  /// **'Semua'**
  String get discoverAll;

  /// No description provided for @memoriesTitle.
  ///
  /// In id, this message translates to:
  /// **'Memories'**
  String get memoriesTitle;

  /// No description provided for @memoriesHint.
  ///
  /// In id, this message translates to:
  /// **'Memori disertakan saat menyusun prompt dan dikirim ke penyedia LLM Anda.'**
  String get memoriesHint;

  /// No description provided for @memoriesEmpty.
  ///
  /// In id, this message translates to:
  /// **'Belum ada memori.'**
  String get memoriesEmpty;

  /// No description provided for @memoriesAdd.
  ///
  /// In id, this message translates to:
  /// **'Tambah memori'**
  String get memoriesAdd;

  /// No description provided for @memoryPlaceholder.
  ///
  /// In id, this message translates to:
  /// **'Contoh: Saya mahasiswa teknik, suka penjelasan singkat dengan contoh'**
  String get memoryPlaceholder;

  /// No description provided for @memoryEnabled.
  ///
  /// In id, this message translates to:
  /// **'Aktif'**
  String get memoryEnabled;

  /// No description provided for @searchTitle.
  ///
  /// In id, this message translates to:
  /// **'Cari'**
  String get searchTitle;

  /// No description provided for @searchGroupLibrary.
  ///
  /// In id, this message translates to:
  /// **'Library'**
  String get searchGroupLibrary;

  /// No description provided for @searchGroupDiscover.
  ///
  /// In id, this message translates to:
  /// **'Discover'**
  String get searchGroupDiscover;

  /// No description provided for @searchGroupMemories.
  ///
  /// In id, this message translates to:
  /// **'Memories'**
  String get searchGroupMemories;

  /// No description provided for @settingsTitle.
  ///
  /// In id, this message translates to:
  /// **'Pengaturan'**
  String get settingsTitle;

  /// No description provided for @settingsProvider.
  ///
  /// In id, this message translates to:
  /// **'Penyedia LLM'**
  String get settingsProvider;

  /// No description provided for @providerAnthropic.
  ///
  /// In id, this message translates to:
  /// **'Anthropic'**
  String get providerAnthropic;

  /// No description provided for @providerOpenAi.
  ///
  /// In id, this message translates to:
  /// **'Kompatibel OpenAI'**
  String get providerOpenAi;

  /// No description provided for @settingsBaseUrl.
  ///
  /// In id, this message translates to:
  /// **'Base URL'**
  String get settingsBaseUrl;

  /// No description provided for @settingsApiKey.
  ///
  /// In id, this message translates to:
  /// **'API key'**
  String get settingsApiKey;

  /// No description provided for @settingsApiKeyHint.
  ///
  /// In id, this message translates to:
  /// **'Disimpan aman di perangkat ini'**
  String get settingsApiKeyHint;

  /// No description provided for @settingsApiKeySaved.
  ///
  /// In id, this message translates to:
  /// **'API key tersimpan'**
  String get settingsApiKeySaved;

  /// No description provided for @settingsApiKeyNone.
  ///
  /// In id, this message translates to:
  /// **'Belum ada API key'**
  String get settingsApiKeyNone;

  /// No description provided for @settingsApiKeyRemove.
  ///
  /// In id, this message translates to:
  /// **'Hapus key'**
  String get settingsApiKeyRemove;

  /// No description provided for @settingsApiKeyShow.
  ///
  /// In id, this message translates to:
  /// **'Tampilkan atau sembunyikan'**
  String get settingsApiKeyShow;

  /// No description provided for @settingsModelHint.
  ///
  /// In id, this message translates to:
  /// **'ID model, mis. claude-sonnet-5-5'**
  String get settingsModelHint;

  /// No description provided for @settingsModel.
  ///
  /// In id, this message translates to:
  /// **'Model'**
  String get settingsModel;

  /// No description provided for @settingsTest.
  ///
  /// In id, this message translates to:
  /// **'Uji koneksi'**
  String get settingsTest;

  /// No description provided for @settingsTesting.
  ///
  /// In id, this message translates to:
  /// **'Menguji…'**
  String get settingsTesting;

  /// No description provided for @settingsTestOk.
  ///
  /// In id, this message translates to:
  /// **'Koneksi berhasil'**
  String get settingsTestOk;

  /// No description provided for @settingsTestFail.
  ///
  /// In id, this message translates to:
  /// **'Koneksi gagal: {reason}'**
  String settingsTestFail(String reason);

  /// No description provided for @settingsPrivacy.
  ///
  /// In id, this message translates to:
  /// **'Privasi'**
  String get settingsPrivacy;

  /// No description provided for @settingsPrivacyBody.
  ///
  /// In id, this message translates to:
  /// **'Aplikasi tidak punya server dan tidak melacak Anda. Ide dan memori hanya dikirim ke penyedia LLM pilihan Anda saat menekan Buat atau Perhalus. API key disimpan di penyimpanan aman perangkat.'**
  String get settingsPrivacyBody;

  /// No description provided for @settingsTheme.
  ///
  /// In id, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In id, this message translates to:
  /// **'Ikuti sistem'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In id, this message translates to:
  /// **'Terang'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In id, this message translates to:
  /// **'Gelap'**
  String get themeDark;

  /// No description provided for @settingsDeleteAll.
  ///
  /// In id, this message translates to:
  /// **'Hapus semua data'**
  String get settingsDeleteAll;

  /// No description provided for @settingsDeleteAllBody.
  ///
  /// In id, this message translates to:
  /// **'Semua prompt, memori, pengaturan, dan API key akan dihapus. Tindakan ini tidak bisa dibatalkan.'**
  String get settingsDeleteAllBody;

  /// No description provided for @settingsDeleteAllDone.
  ///
  /// In id, this message translates to:
  /// **'Semua data dihapus'**
  String get settingsDeleteAllDone;

  /// No description provided for @settingsAbout.
  ///
  /// In id, this message translates to:
  /// **'Tentang'**
  String get settingsAbout;

  /// No description provided for @settingsVersion.
  ///
  /// In id, this message translates to:
  /// **'Versi {v}'**
  String settingsVersion(String v);

  /// No description provided for @privacyNoticeTitle.
  ///
  /// In id, this message translates to:
  /// **'Sebelum mulai'**
  String get privacyNoticeTitle;

  /// No description provided for @privacyNotice.
  ///
  /// In id, this message translates to:
  /// **'Ide dan memori Anda dikirim ke penyedia LLM pilihan Anda saat menekan Buat. Lanjutkan?'**
  String get privacyNotice;

  /// No description provided for @privacyContinue.
  ///
  /// In id, this message translates to:
  /// **'Lanjutkan'**
  String get privacyContinue;

  /// No description provided for @needKeyTitle.
  ///
  /// In id, this message translates to:
  /// **'API key belum diatur'**
  String get needKeyTitle;

  /// No description provided for @needKeyBody.
  ///
  /// In id, this message translates to:
  /// **'Untuk menyusun prompt dengan AI, masukkan API key penyedia LLM Anda di Pengaturan. Atau pakai Mode Cepat (kerangka otomatis, offline) atau Mode Manual, keduanya tanpa AI.'**
  String get needKeyBody;

  /// No description provided for @openSettings.
  ///
  /// In id, this message translates to:
  /// **'Buka Pengaturan'**
  String get openSettings;

  /// No description provided for @useManual.
  ///
  /// In id, this message translates to:
  /// **'Pakai Mode Manual'**
  String get useManual;

  /// No description provided for @errNetwork.
  ///
  /// In id, this message translates to:
  /// **'Tidak ada koneksi internet.'**
  String get errNetwork;

  /// No description provided for @errKey.
  ///
  /// In id, this message translates to:
  /// **'API key salah atau tidak berhak. Periksa di Pengaturan.'**
  String get errKey;

  /// No description provided for @errQuota.
  ///
  /// In id, this message translates to:
  /// **'Kuota atau batas permintaan tercapai. Coba lagi nanti.'**
  String get errQuota;

  /// No description provided for @errTimeout.
  ///
  /// In id, this message translates to:
  /// **'Permintaan terlalu lama. Coba lagi.'**
  String get errTimeout;

  /// No description provided for @errInvalid.
  ///
  /// In id, this message translates to:
  /// **'Respons tidak bisa dibaca.'**
  String get errInvalid;

  /// No description provided for @errGeneric.
  ///
  /// In id, this message translates to:
  /// **'Terjadi kesalahan saat menyusun prompt.'**
  String get errGeneric;

  /// No description provided for @emptyIdea.
  ///
  /// In id, this message translates to:
  /// **'Tulis ide dulu'**
  String get emptyIdea;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['id'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'id':
      return AppLocalizationsId();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
