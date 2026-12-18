import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_aa.dart';
import 'app_localizations_ab.dart';
import 'app_localizations_ae.dart';
import 'app_localizations_af.dart';
import 'app_localizations_ak.dart';
import 'app_localizations_am.dart';
import 'app_localizations_an.dart';
import 'app_localizations_ar.dart';
import 'app_localizations_as.dart';
import 'app_localizations_av.dart';
import 'app_localizations_ay.dart';
import 'app_localizations_az.dart';
import 'app_localizations_ba.dart';
import 'app_localizations_be.dart';
import 'app_localizations_bg.dart';
import 'app_localizations_bi.dart';
import 'app_localizations_bm.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_bo.dart';
import 'app_localizations_br.dart';
import 'app_localizations_bs.dart';
import 'app_localizations_ca.dart';
import 'app_localizations_ce.dart';
import 'app_localizations_ch.dart';
import 'app_localizations_co.dart';
import 'app_localizations_cr.dart';
import 'app_localizations_cs.dart';
import 'app_localizations_cu.dart';
import 'app_localizations_cv.dart';
import 'app_localizations_cy.dart';
import 'app_localizations_da.dart';
import 'app_localizations_de.dart';
import 'app_localizations_dv.dart';
import 'app_localizations_dz.dart';
import 'app_localizations_ee.dart';
import 'app_localizations_el.dart';
import 'app_localizations_en.dart';
import 'app_localizations_eo.dart';
import 'app_localizations_es.dart';
import 'app_localizations_et.dart';
import 'app_localizations_eu.dart';
import 'app_localizations_fa.dart';
import 'app_localizations_ff.dart';
import 'app_localizations_fi.dart';
import 'app_localizations_fj.dart';
import 'app_localizations_fo.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_fy.dart';
import 'app_localizations_ga.dart';
import 'app_localizations_gd.dart';
import 'app_localizations_gl.dart';
import 'app_localizations_gn.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_gv.dart';
import 'app_localizations_ha.dart';
import 'app_localizations_he.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_ho.dart';
import 'app_localizations_hr.dart';
import 'app_localizations_ht.dart';
import 'app_localizations_hu.dart';
import 'app_localizations_hy.dart';
import 'app_localizations_hz.dart';
import 'app_localizations_ia.dart';
import 'app_localizations_id.dart';
import 'app_localizations_ie.dart';
import 'app_localizations_ig.dart';
import 'app_localizations_ii.dart';
import 'app_localizations_ik.dart';
import 'app_localizations_io.dart';
import 'app_localizations_is.dart';
import 'app_localizations_it.dart';
import 'app_localizations_iu.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_jv.dart';
import 'app_localizations_ka.dart';
import 'app_localizations_kg.dart';
import 'app_localizations_ki.dart';
import 'app_localizations_kj.dart';
import 'app_localizations_kk.dart';
import 'app_localizations_kl.dart';
import 'app_localizations_km.dart';
import 'app_localizations_kn.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_kr.dart';
import 'app_localizations_ks.dart';
import 'app_localizations_ku.dart';
import 'app_localizations_kv.dart';
import 'app_localizations_kw.dart';
import 'app_localizations_ky.dart';
import 'app_localizations_la.dart';
import 'app_localizations_lb.dart';
import 'app_localizations_lg.dart';
import 'app_localizations_li.dart';
import 'app_localizations_ln.dart';
import 'app_localizations_lo.dart';
import 'app_localizations_lt.dart';
import 'app_localizations_lu.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_mg.dart';
import 'app_localizations_mh.dart';
import 'app_localizations_mi.dart';
import 'app_localizations_mk.dart';
import 'app_localizations_ml.dart';
import 'app_localizations_mn.dart';
import 'app_localizations_mr.dart';
import 'app_localizations_ms.dart';
import 'app_localizations_mt.dart';
import 'app_localizations_my.dart';
import 'app_localizations_na.dart';
import 'app_localizations_nb.dart';
import 'app_localizations_nd.dart';
import 'app_localizations_ne.dart';
import 'app_localizations_ng.dart';
import 'app_localizations_nl.dart';
import 'app_localizations_nn.dart';
import 'app_localizations_no.dart';
import 'app_localizations_nr.dart';
import 'app_localizations_nv.dart';
import 'app_localizations_ny.dart';
import 'app_localizations_oc.dart';
import 'app_localizations_oj.dart';
import 'app_localizations_om.dart';
import 'app_localizations_or.dart';
import 'app_localizations_os.dart';
import 'app_localizations_pa.dart';
import 'app_localizations_pi.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_ps.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_qu.dart';
import 'app_localizations_rm.dart';
import 'app_localizations_rn.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_rw.dart';
import 'app_localizations_sa.dart';
import 'app_localizations_sc.dart';
import 'app_localizations_sd.dart';
import 'app_localizations_se.dart';
import 'app_localizations_sg.dart';
import 'app_localizations_si.dart';
import 'app_localizations_sk.dart';
import 'app_localizations_sl.dart';
import 'app_localizations_sm.dart';
import 'app_localizations_sn.dart';
import 'app_localizations_so.dart';
import 'app_localizations_sq.dart';
import 'app_localizations_sr.dart';
import 'app_localizations_ss.dart';
import 'app_localizations_st.dart';
import 'app_localizations_su.dart';
import 'app_localizations_sv.dart';
import 'app_localizations_sw.dart';
import 'app_localizations_ta.dart';
import 'app_localizations_te.dart';
import 'app_localizations_tg.dart';
import 'app_localizations_th.dart';
import 'app_localizations_ti.dart';
import 'app_localizations_tk.dart';
import 'app_localizations_tl.dart';
import 'app_localizations_tn.dart';
import 'app_localizations_to.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_ts.dart';
import 'app_localizations_tt.dart';
import 'app_localizations_tw.dart';
import 'app_localizations_ty.dart';
import 'app_localizations_ug.dart';
import 'app_localizations_uk.dart';
import 'app_localizations_ur.dart';
import 'app_localizations_uz.dart';
import 'app_localizations_ve.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_vo.dart';
import 'app_localizations_wa.dart';
import 'app_localizations_wo.dart';
import 'app_localizations_xh.dart';
import 'app_localizations_yi.dart';
import 'app_localizations_yo.dart';
import 'app_localizations_za.dart';
import 'app_localizations_zh.dart';
import 'app_localizations_zu.dart';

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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('aa'),
    Locale('ab'),
    Locale('ae'),
    Locale('af'),
    Locale('ak'),
    Locale('am'),
    Locale('an'),
    Locale('ar'),
    Locale('as'),
    Locale('av'),
    Locale('ay'),
    Locale('az'),
    Locale('ba'),
    Locale('be'),
    Locale('bg'),
    Locale('bi'),
    Locale('bm'),
    Locale('bn'),
    Locale('bo'),
    Locale('br'),
    Locale('bs'),
    Locale('ca'),
    Locale('ce'),
    Locale('ch'),
    Locale('co'),
    Locale('cr'),
    Locale('cs'),
    Locale('cu'),
    Locale('cv'),
    Locale('cy'),
    Locale('da'),
    Locale('de'),
    Locale('dv'),
    Locale('dz'),
    Locale('ee'),
    Locale('el'),
    Locale('en'),
    Locale('eo'),
    Locale('es'),
    Locale('et'),
    Locale('eu'),
    Locale('fa'),
    Locale('ff'),
    Locale('fi'),
    Locale('fj'),
    Locale('fo'),
    Locale('fr'),
    Locale('fy'),
    Locale('ga'),
    Locale('gd'),
    Locale('gl'),
    Locale('gn'),
    Locale('gu'),
    Locale('gv'),
    Locale('ha'),
    Locale('he'),
    Locale('hi'),
    Locale('ho'),
    Locale('hr'),
    Locale('ht'),
    Locale('hu'),
    Locale('hy'),
    Locale('hz'),
    Locale('ia'),
    Locale('id'),
    Locale('ie'),
    Locale('ig'),
    Locale('ii'),
    Locale('ik'),
    Locale('io'),
    Locale('is'),
    Locale('it'),
    Locale('iu'),
    Locale('ja'),
    Locale('jv'),
    Locale('ka'),
    Locale('kg'),
    Locale('ki'),
    Locale('kj'),
    Locale('kk'),
    Locale('kl'),
    Locale('km'),
    Locale('kn'),
    Locale('ko'),
    Locale('kr'),
    Locale('ks'),
    Locale('ku'),
    Locale('kv'),
    Locale('kw'),
    Locale('ky'),
    Locale('la'),
    Locale('lb'),
    Locale('lg'),
    Locale('li'),
    Locale('ln'),
    Locale('lo'),
    Locale('lt'),
    Locale('lu'),
    Locale('lv'),
    Locale('mg'),
    Locale('mh'),
    Locale('mi'),
    Locale('mk'),
    Locale('ml'),
    Locale('mn'),
    Locale('mr'),
    Locale('ms'),
    Locale('mt'),
    Locale('my'),
    Locale('na'),
    Locale('nb'),
    Locale('nd'),
    Locale('ne'),
    Locale('ng'),
    Locale('nl'),
    Locale('nn'),
    Locale('no'),
    Locale('nr'),
    Locale('nv'),
    Locale('ny'),
    Locale('oc'),
    Locale('oj'),
    Locale('om'),
    Locale('or'),
    Locale('os'),
    Locale('pa'),
    Locale('pi'),
    Locale('pl'),
    Locale('ps'),
    Locale('pt'),
    Locale('qu'),
    Locale('rm'),
    Locale('rn'),
    Locale('ro'),
    Locale('ru'),
    Locale('rw'),
    Locale('sa'),
    Locale('sc'),
    Locale('sd'),
    Locale('se'),
    Locale('sg'),
    Locale('si'),
    Locale('sk'),
    Locale('sl'),
    Locale('sm'),
    Locale('sn'),
    Locale('so'),
    Locale('sq'),
    Locale('sr'),
    Locale('ss'),
    Locale('st'),
    Locale('su'),
    Locale('sv'),
    Locale('sw'),
    Locale('ta'),
    Locale('te'),
    Locale('tg'),
    Locale('th'),
    Locale('ti'),
    Locale('tk'),
    Locale('tl'),
    Locale('tn'),
    Locale('to'),
    Locale('tr'),
    Locale('ts'),
    Locale('tt'),
    Locale('tw'),
    Locale('ty'),
    Locale('ug'),
    Locale('uk'),
    Locale('ur'),
    Locale('uz'),
    Locale('ve'),
    Locale('vi'),
    Locale('vo'),
    Locale('wa'),
    Locale('wo'),
    Locale('xh'),
    Locale('yi'),
    Locale('yo'),
    Locale('za'),
    Locale('zh'),
    Locale('zu'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Master Document Reader'**
  String get appName;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @open.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get open;

  /// No description provided for @share.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// No description provided for @details.
  ///
  /// In en, this message translates to:
  /// **'Details'**
  String get details;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @redo.
  ///
  /// In en, this message translates to:
  /// **'Redo'**
  String get redo;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @duplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get duplicate;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @rotate.
  ///
  /// In en, this message translates to:
  /// **'Rotate'**
  String get rotate;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @discard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get discard;

  /// No description provided for @keepEditing.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get keepEditing;

  /// No description provided for @gotIt.
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get gotIt;

  /// No description provided for @allow.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get allow;

  /// No description provided for @openSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get openSettings;

  /// No description provided for @moreOptions.
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get moreOptions;

  /// No description provided for @exitPrompt.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to quit?'**
  String get exitPrompt;

  /// No description provided for @permissionRequiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Permission Required'**
  String get permissionRequiredTitle;

  /// No description provided for @permissionRequiredBodyBefore.
  ///
  /// In en, this message translates to:
  /// **'To read and edit documents on your device, please allow '**
  String get permissionRequiredBodyBefore;

  /// No description provided for @permissionRequiredBodyAfter.
  ///
  /// In en, this message translates to:
  /// **' to access all your files'**
  String get permissionRequiredBodyAfter;

  /// No description provided for @couldNotOpenPermissionSettings.
  ///
  /// In en, this message translates to:
  /// **'Could not open Android permission settings'**
  String get couldNotOpenPermissionSettings;

  /// No description provided for @languageTitle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageTitle;

  /// No description provided for @searchLanguages.
  ///
  /// In en, this message translates to:
  /// **'Search languages'**
  String get searchLanguages;

  /// No description provided for @confirmLanguage.
  ///
  /// In en, this message translates to:
  /// **'Confirm language'**
  String get confirmLanguage;

  /// No description provided for @applyLanguage.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get applyLanguage;

  /// No description provided for @systemDefault.
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get systemDefault;

  /// No description provided for @systemDefaultSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Use system language'**
  String get systemDefaultSubtitle;

  /// No description provided for @currentlyApplied.
  ///
  /// In en, this message translates to:
  /// **'Current'**
  String get currentlyApplied;

  /// No description provided for @noMatchingLanguages.
  ///
  /// In en, this message translates to:
  /// **'No matching languages'**
  String get noMatchingLanguages;

  /// No description provided for @translationComplete.
  ///
  /// In en, this message translates to:
  /// **'Full translation'**
  String get translationComplete;

  /// No description provided for @translationPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial translation (English fallback)'**
  String get translationPartial;

  /// No description provided for @translationAwaiting.
  ///
  /// In en, this message translates to:
  /// **'English fallback (translation pending)'**
  String get translationAwaiting;

  /// No description provided for @translationAwaitingNotice.
  ///
  /// In en, this message translates to:
  /// **'Full translation is not available yet for {language}. The app interface will use English until translated resources are added.'**
  String translationAwaitingNotice(String language);

  /// No description provided for @allFiles.
  ///
  /// In en, this message translates to:
  /// **'All Files'**
  String get allFiles;

  /// No description provided for @directories.
  ///
  /// In en, this message translates to:
  /// **'Directories'**
  String get directories;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @toolsSection.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get toolsSection;

  /// No description provided for @filesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} files'**
  String filesCount(String count);

  /// No description provided for @accessNeeded.
  ///
  /// In en, this message translates to:
  /// **'Access needed'**
  String get accessNeeded;

  /// No description provided for @waitingForStorageAccess.
  ///
  /// In en, this message translates to:
  /// **'Waiting for storage access…'**
  String get waitingForStorageAccess;

  /// No description provided for @allowStorageAccessToCount.
  ///
  /// In en, this message translates to:
  /// **'Allow storage access to count files'**
  String get allowStorageAccessToCount;

  /// No description provided for @cameraPermissionRequired.
  ///
  /// In en, this message translates to:
  /// **'Camera permission required'**
  String get cameraPermissionRequired;

  /// No description provided for @cameraPermissionMessage.
  ///
  /// In en, this message translates to:
  /// **'Allow camera access in Settings to scan documents.'**
  String get cameraPermissionMessage;

  /// No description provided for @cameraAccessNeeded.
  ///
  /// In en, this message translates to:
  /// **'Camera access is needed to scan documents.'**
  String get cameraAccessNeeded;

  /// No description provided for @couldNotOpenCamera.
  ///
  /// In en, this message translates to:
  /// **'Could not open the camera. Try again.'**
  String get couldNotOpenCamera;

  /// No description provided for @categoryAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get categoryAll;

  /// No description provided for @categoryPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get categoryPdf;

  /// No description provided for @categoryWord.
  ///
  /// In en, this message translates to:
  /// **'Word'**
  String get categoryWord;

  /// No description provided for @categoryExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get categoryExcel;

  /// No description provided for @categoryPpt.
  ///
  /// In en, this message translates to:
  /// **'PPT'**
  String get categoryPpt;

  /// No description provided for @categoryTxt.
  ///
  /// In en, this message translates to:
  /// **'TXT'**
  String get categoryTxt;

  /// No description provided for @categoryBookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get categoryBookmark;

  /// No description provided for @categoryRecent.
  ///
  /// In en, this message translates to:
  /// **'Recent'**
  String get categoryRecent;

  /// No description provided for @toolImageToPdf.
  ///
  /// In en, this message translates to:
  /// **'Image to PDF'**
  String get toolImageToPdf;

  /// No description provided for @toolScanToPdf.
  ///
  /// In en, this message translates to:
  /// **'Scan to PDF'**
  String get toolScanToPdf;

  /// No description provided for @toolCreatePdf.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get toolCreatePdf;

  /// No description provided for @toolPdfToWord.
  ///
  /// In en, this message translates to:
  /// **'PDF to Word'**
  String get toolPdfToWord;

  /// No description provided for @toolWordToPdf.
  ///
  /// In en, this message translates to:
  /// **'Word to PDF'**
  String get toolWordToPdf;

  /// No description provided for @toolPdfToImage.
  ///
  /// In en, this message translates to:
  /// **'PDF to Image'**
  String get toolPdfToImage;

  /// No description provided for @toolPptToPdf.
  ///
  /// In en, this message translates to:
  /// **'PPT to PDF'**
  String get toolPptToPdf;

  /// No description provided for @toolEditText.
  ///
  /// In en, this message translates to:
  /// **'Edit Text'**
  String get toolEditText;

  /// No description provided for @toolAnnotatePdf.
  ///
  /// In en, this message translates to:
  /// **'Annotate PDF'**
  String get toolAnnotatePdf;

  /// No description provided for @toolAddText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get toolAddText;

  /// No description provided for @toolFillSignPdf.
  ///
  /// In en, this message translates to:
  /// **'Fill & Sign PDF'**
  String get toolFillSignPdf;

  /// No description provided for @toolMergePdf.
  ///
  /// In en, this message translates to:
  /// **'Merge PDF'**
  String get toolMergePdf;

  /// No description provided for @toolSplitPdf.
  ///
  /// In en, this message translates to:
  /// **'Split PDF'**
  String get toolSplitPdf;

  /// No description provided for @toolManagePages.
  ///
  /// In en, this message translates to:
  /// **'Manage Pages'**
  String get toolManagePages;

  /// No description provided for @toolCompressPdf.
  ///
  /// In en, this message translates to:
  /// **'Compress PDF'**
  String get toolCompressPdf;

  /// No description provided for @sortFiles.
  ///
  /// In en, this message translates to:
  /// **'Sort files'**
  String get sortFiles;

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get sortOrder;

  /// No description provided for @sortName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get sortName;

  /// No description provided for @sortDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get sortDate;

  /// No description provided for @sortFileSize.
  ///
  /// In en, this message translates to:
  /// **'File Size'**
  String get sortFileSize;

  /// No description provided for @sortFileType.
  ///
  /// In en, this message translates to:
  /// **'File Type'**
  String get sortFileType;

  /// No description provided for @sortAscending.
  ///
  /// In en, this message translates to:
  /// **'Ascending'**
  String get sortAscending;

  /// No description provided for @sortDescending.
  ///
  /// In en, this message translates to:
  /// **'Descending'**
  String get sortDescending;

  /// No description provided for @storageAccessNeededToShowFiles.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show files'**
  String get storageAccessNeededToShowFiles;

  /// No description provided for @waitingForAccess.
  ///
  /// In en, this message translates to:
  /// **'Waiting for access…'**
  String get waitingForAccess;

  /// No description provided for @allowStorageAccess.
  ///
  /// In en, this message translates to:
  /// **'Allow storage access'**
  String get allowStorageAccess;

  /// No description provided for @noRecentFiles.
  ///
  /// In en, this message translates to:
  /// **'No recent files'**
  String get noRecentFiles;

  /// No description provided for @noBookmarkedFiles.
  ///
  /// In en, this message translates to:
  /// **'No bookmarked files'**
  String get noBookmarkedFiles;

  /// No description provided for @noCategoryFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No {category} files found'**
  String noCategoryFilesFound(String category);

  /// No description provided for @searchForFiles.
  ///
  /// In en, this message translates to:
  /// **'Search for files...'**
  String get searchForFiles;

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @storageAccessNeededToSearch.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to search files'**
  String get storageAccessNeededToSearch;

  /// No description provided for @noFilesFound.
  ///
  /// In en, this message translates to:
  /// **'No files found'**
  String get noFilesFound;

  /// No description provided for @noMatchingFiles.
  ///
  /// In en, this message translates to:
  /// **'No matching files'**
  String get noMatchingFiles;

  /// No description provided for @searchFolders.
  ///
  /// In en, this message translates to:
  /// **'Search folders'**
  String get searchFolders;

  /// No description provided for @internalStorage.
  ///
  /// In en, this message translates to:
  /// **'Internal Storage'**
  String get internalStorage;

  /// No description provided for @storageAccessNeededDirectories.
  ///
  /// In en, this message translates to:
  /// **'Storage access is needed to show directories'**
  String get storageAccessNeededDirectories;

  /// No description provided for @noMatchingFoldersOrFiles.
  ///
  /// In en, this message translates to:
  /// **'No matching folders or files'**
  String get noMatchingFoldersOrFiles;

  /// No description provided for @emptyDirectory.
  ///
  /// In en, this message translates to:
  /// **'No folders or documents here'**
  String get emptyDirectory;

  /// No description provided for @generalSection.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get generalSection;

  /// No description provided for @othersSection.
  ///
  /// In en, this message translates to:
  /// **'Others'**
  String get othersSection;

  /// No description provided for @appTheme.
  ///
  /// In en, this message translates to:
  /// **'App Theme'**
  String get appTheme;

  /// No description provided for @appLanguage.
  ///
  /// In en, this message translates to:
  /// **'App Language'**
  String get appLanguage;

  /// No description provided for @rateUs.
  ///
  /// In en, this message translates to:
  /// **'Rate Us'**
  String get rateUs;

  /// No description provided for @feedbackOrSuggestions.
  ///
  /// In en, this message translates to:
  /// **'Feedback or Suggestions'**
  String get feedbackOrSuggestions;

  /// No description provided for @moreApps.
  ///
  /// In en, this message translates to:
  /// **'More Apps'**
  String get moreApps;

  /// No description provided for @privacyAndPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy and Policy'**
  String get privacyAndPolicy;

  /// No description provided for @shareApp.
  ///
  /// In en, this message translates to:
  /// **'Share App'**
  String get shareApp;

  /// No description provided for @searchSettings.
  ///
  /// In en, this message translates to:
  /// **'Search settings...'**
  String get searchSettings;

  /// No description provided for @closeSearch.
  ///
  /// In en, this message translates to:
  /// **'Close search'**
  String get closeSearch;

  /// No description provided for @noMatchingSettings.
  ///
  /// In en, this message translates to:
  /// **'No matching settings'**
  String get noMatchingSettings;

  /// No description provided for @themeSystemDefault.
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get themeSystemDefault;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @applyTheme.
  ///
  /// In en, this message translates to:
  /// **'Apply theme'**
  String get applyTheme;

  /// No description provided for @unableOpenFileAccessSettings.
  ///
  /// In en, this message translates to:
  /// **'Unable to open Android file access settings.'**
  String get unableOpenFileAccessSettings;

  /// No description provided for @noEmailAppAvailable.
  ///
  /// In en, this message translates to:
  /// **'No email app is available on this device.'**
  String get noEmailAppAvailable;

  /// No description provided for @unableOpenEmailApp.
  ///
  /// In en, this message translates to:
  /// **'Unable to open email application.'**
  String get unableOpenEmailApp;

  /// No description provided for @selectAFile.
  ///
  /// In en, this message translates to:
  /// **'Select a file'**
  String get selectAFile;

  /// No description provided for @searchPdfs.
  ///
  /// In en, this message translates to:
  /// **'Search PDFs'**
  String get searchPdfs;

  /// No description provided for @searchWordDocuments.
  ///
  /// In en, this message translates to:
  /// **'Search Word documents'**
  String get searchWordDocuments;

  /// No description provided for @searchPowerPointFiles.
  ///
  /// In en, this message translates to:
  /// **'Search PowerPoint files'**
  String get searchPowerPointFiles;

  /// No description provided for @couldNotAccessDeviceFiles.
  ///
  /// In en, this message translates to:
  /// **'Could not access device files.'**
  String get couldNotAccessDeviceFiles;

  /// No description provided for @couldNotScanEditableText.
  ///
  /// In en, this message translates to:
  /// **'Could not scan this PDF for editable text.'**
  String get couldNotScanEditableText;

  /// No description provided for @noEditingTextFound.
  ///
  /// In en, this message translates to:
  /// **'No editing text found. Please select another file'**
  String get noEditingTextFound;

  /// No description provided for @couldNotOpenManagePages.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for page management.'**
  String get couldNotOpenManagePages;

  /// No description provided for @couldNotOpenAnnotate.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for annotation.'**
  String get couldNotOpenAnnotate;

  /// No description provided for @couldNotOpenFillSign.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for Fill & Sign.'**
  String get couldNotOpenFillSign;

  /// No description provided for @couldNotOpenAddText.
  ///
  /// In en, this message translates to:
  /// **'Could not open this PDF for editing.'**
  String get couldNotOpenAddText;

  /// No description provided for @pdfPagesUpdatedNotice.
  ///
  /// In en, this message translates to:
  /// **'PDF pages updated and saved in Downloads.'**
  String get pdfPagesUpdatedNotice;

  /// No description provided for @fileName.
  ///
  /// In en, this message translates to:
  /// **'File Name'**
  String get fileName;

  /// No description provided for @enterFileName.
  ///
  /// In en, this message translates to:
  /// **'Enter file name'**
  String get enterFileName;

  /// No description provided for @validPdfFilename.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid PDF filename.'**
  String get validPdfFilename;

  /// No description provided for @clearFilename.
  ///
  /// In en, this message translates to:
  /// **'Clear filename'**
  String get clearFilename;

  /// No description provided for @pageSize.
  ///
  /// In en, this message translates to:
  /// **'Page size'**
  String get pageSize;

  /// No description provided for @pageColor.
  ///
  /// In en, this message translates to:
  /// **'Page Color'**
  String get pageColor;

  /// No description provided for @orientation.
  ///
  /// In en, this message translates to:
  /// **'Orientation'**
  String get orientation;

  /// No description provided for @pageCount.
  ///
  /// In en, this message translates to:
  /// **'Page Count'**
  String get pageCount;

  /// No description provided for @portrait.
  ///
  /// In en, this message translates to:
  /// **'Portrait'**
  String get portrait;

  /// No description provided for @landscape.
  ///
  /// In en, this message translates to:
  /// **'Landscape'**
  String get landscape;

  /// No description provided for @addPage.
  ///
  /// In en, this message translates to:
  /// **'Add Page'**
  String get addPage;

  /// No description provided for @addText.
  ///
  /// In en, this message translates to:
  /// **'Add Text'**
  String get addText;

  /// No description provided for @addImage.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get addImage;

  /// No description provided for @annotate.
  ///
  /// In en, this message translates to:
  /// **'Annotate'**
  String get annotate;

  /// No description provided for @fillAndSign.
  ///
  /// In en, this message translates to:
  /// **'Fill & Sign'**
  String get fillAndSign;

  /// No description provided for @closeEditor.
  ///
  /// In en, this message translates to:
  /// **'Close editor'**
  String get closeEditor;

  /// No description provided for @help.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get help;

  /// No description provided for @createPdf.
  ///
  /// In en, this message translates to:
  /// **'Create PDF'**
  String get createPdf;

  /// No description provided for @addSelectedImages.
  ///
  /// In en, this message translates to:
  /// **'Add selected images'**
  String get addSelectedImages;

  /// No description provided for @useSignature.
  ///
  /// In en, this message translates to:
  /// **'Use signature'**
  String get useSignature;

  /// No description provided for @tapToAddSymbol.
  ///
  /// In en, this message translates to:
  /// **'Tap anywhere to add a symbol'**
  String get tapToAddSymbol;

  /// No description provided for @textCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied to clipboard'**
  String get textCopied;

  /// No description provided for @pdfEditedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'PDF edited successfully'**
  String get pdfEditedSuccessfully;

  /// No description provided for @pdfFilledSignedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'PDF Filled & Signed Successfully'**
  String get pdfFilledSignedSuccessfully;

  /// No description provided for @enterText.
  ///
  /// In en, this message translates to:
  /// **'Enter text'**
  String get enterText;

  /// No description provided for @autoFit.
  ///
  /// In en, this message translates to:
  /// **'Auto fit'**
  String get autoFit;

  /// No description provided for @bold.
  ///
  /// In en, this message translates to:
  /// **'Bold'**
  String get bold;

  /// No description provided for @italic.
  ///
  /// In en, this message translates to:
  /// **'Italic'**
  String get italic;

  /// No description provided for @underline.
  ///
  /// In en, this message translates to:
  /// **'Underline'**
  String get underline;

  /// No description provided for @strikethrough.
  ///
  /// In en, this message translates to:
  /// **'Strikethrough'**
  String get strikethrough;

  /// No description provided for @chooseColor.
  ///
  /// In en, this message translates to:
  /// **'Choose color'**
  String get chooseColor;

  /// No description provided for @useColor.
  ///
  /// In en, this message translates to:
  /// **'Use color'**
  String get useColor;

  /// No description provided for @customColor.
  ///
  /// In en, this message translates to:
  /// **'Custom color'**
  String get customColor;

  /// No description provided for @eraser.
  ///
  /// In en, this message translates to:
  /// **'Eraser'**
  String get eraser;

  /// No description provided for @clearAnnotationsOnPage.
  ///
  /// In en, this message translates to:
  /// **'Clear annotations on this page'**
  String get clearAnnotationsOnPage;

  /// No description provided for @smallSize.
  ///
  /// In en, this message translates to:
  /// **'Small size'**
  String get smallSize;

  /// No description provided for @mediumSize.
  ///
  /// In en, this message translates to:
  /// **'Medium size'**
  String get mediumSize;

  /// No description provided for @largeSize.
  ///
  /// In en, this message translates to:
  /// **'Large size'**
  String get largeSize;

  /// No description provided for @lowQuality.
  ///
  /// In en, this message translates to:
  /// **'Low quality'**
  String get lowQuality;

  /// No description provided for @goodQuality.
  ///
  /// In en, this message translates to:
  /// **'Good quality'**
  String get goodQuality;

  /// No description provided for @bestQuality.
  ///
  /// In en, this message translates to:
  /// **'Best quality'**
  String get bestQuality;

  /// No description provided for @customRange.
  ///
  /// In en, this message translates to:
  /// **'Custom range'**
  String get customRange;

  /// No description provided for @customRangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Split by custom range'**
  String get customRangeSubtitle;

  /// No description provided for @fixedRange.
  ///
  /// In en, this message translates to:
  /// **'Fixed range'**
  String get fixedRange;

  /// No description provided for @fixedRangeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Split by fixed page interval'**
  String get fixedRangeSubtitle;

  /// No description provided for @addPdfs.
  ///
  /// In en, this message translates to:
  /// **'Add PDFs'**
  String get addPdfs;

  /// No description provided for @removeItem.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String removeItem(String name);

  /// No description provided for @removeOutput.
  ///
  /// In en, this message translates to:
  /// **'Remove output'**
  String get removeOutput;

  /// No description provided for @editFilename.
  ///
  /// In en, this message translates to:
  /// **'Edit filename'**
  String get editFilename;

  /// No description provided for @renameType.
  ///
  /// In en, this message translates to:
  /// **'Rename {fileType}'**
  String renameType(String fileType);

  /// No description provided for @backToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get backToDashboard;

  /// No description provided for @viewLocally.
  ///
  /// In en, this message translates to:
  /// **'View locally'**
  String get viewLocally;

  /// No description provided for @compress.
  ///
  /// In en, this message translates to:
  /// **'Compress'**
  String get compress;

  /// No description provided for @compressingPdf.
  ///
  /// In en, this message translates to:
  /// **'Compressing PDF...'**
  String get compressingPdf;

  /// No description provided for @convertToWord.
  ///
  /// In en, this message translates to:
  /// **'Convert to Word'**
  String get convertToWord;

  /// No description provided for @convertToPdf.
  ///
  /// In en, this message translates to:
  /// **'Convert to PDF'**
  String get convertToPdf;

  /// No description provided for @viewOptions.
  ///
  /// In en, this message translates to:
  /// **'View Options'**
  String get viewOptions;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to Page'**
  String get goToPage;

  /// No description provided for @printAction.
  ///
  /// In en, this message translates to:
  /// **'Print'**
  String get printAction;

  /// No description provided for @presentInFullscreen.
  ///
  /// In en, this message translates to:
  /// **'Present in fullscreen'**
  String get presentInFullscreen;

  /// No description provided for @exitPresentation.
  ///
  /// In en, this message translates to:
  /// **'Exit presentation'**
  String get exitPresentation;

  /// No description provided for @searchInDocument.
  ///
  /// In en, this message translates to:
  /// **'Search in document'**
  String get searchInDocument;

  /// No description provided for @searchInPdf.
  ///
  /// In en, this message translates to:
  /// **'Search in PDF'**
  String get searchInPdf;

  /// No description provided for @searchInPresentation.
  ///
  /// In en, this message translates to:
  /// **'Search in presentation'**
  String get searchInPresentation;

  /// No description provided for @storagePath.
  ///
  /// In en, this message translates to:
  /// **'Storage path'**
  String get storagePath;

  /// No description provided for @lastModified.
  ///
  /// In en, this message translates to:
  /// **'Last Modified'**
  String get lastModified;

  /// No description provided for @lastViewed.
  ///
  /// In en, this message translates to:
  /// **'Last Viewed'**
  String get lastViewed;

  /// No description provided for @unableToOpenFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to open this file.'**
  String get unableToOpenFile;

  /// No description provided for @unableToShareFile.
  ///
  /// In en, this message translates to:
  /// **'Unable to share this file.'**
  String get unableToShareFile;

  /// No description provided for @unableToUpdateBookmark.
  ///
  /// In en, this message translates to:
  /// **'Unable to update bookmark.'**
  String get unableToUpdateBookmark;

  /// No description provided for @sharingNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'Sharing is not available on this device.'**
  String get sharingNotAvailable;

  /// No description provided for @printingNotAvailablePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF printing is available on Android.'**
  String get printingNotAvailablePdf;

  /// No description provided for @sharingNotAvailablePdf.
  ///
  /// In en, this message translates to:
  /// **'PDF sharing is available on Android.'**
  String get sharingNotAvailablePdf;

  /// No description provided for @printingNotAvailableExcel.
  ///
  /// In en, this message translates to:
  /// **'Printing Excel files is not available yet.'**
  String get printingNotAvailableExcel;

  /// No description provided for @printingNotAvailablePpt.
  ///
  /// In en, this message translates to:
  /// **'Printing PowerPoint files is not available yet.'**
  String get printingNotAvailablePpt;

  /// No description provided for @printingNotAvailableTxt.
  ///
  /// In en, this message translates to:
  /// **'Printing text files is not available yet.'**
  String get printingNotAvailableTxt;

  /// No description provided for @printingNotAvailableWord.
  ///
  /// In en, this message translates to:
  /// **'Printing Word documents is not available yet.'**
  String get printingNotAvailableWord;

  /// No description provided for @couldNotSaveConvertedPdf.
  ///
  /// In en, this message translates to:
  /// **'Could not save the converted PDF.'**
  String get couldNotSaveConvertedPdf;

  /// No description provided for @crop.
  ///
  /// In en, this message translates to:
  /// **'Crop'**
  String get crop;

  /// No description provided for @doodle.
  ///
  /// In en, this message translates to:
  /// **'Doodle'**
  String get doodle;

  /// No description provided for @textTool.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get textTool;

  /// No description provided for @leftLabel.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get leftLabel;

  /// No description provided for @rightLabel.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get rightLabel;

  /// No description provided for @removePage.
  ///
  /// In en, this message translates to:
  /// **'Remove page'**
  String get removePage;

  /// No description provided for @addPagesCount.
  ///
  /// In en, this message translates to:
  /// **'Add {count} page(s)'**
  String addPagesCount(int count);

  /// No description provided for @couldNotLoadImage.
  ///
  /// In en, this message translates to:
  /// **'Could not load this image.'**
  String get couldNotLoadImage;

  /// No description provided for @couldNotCropImages.
  ///
  /// In en, this message translates to:
  /// **'Could not crop the selected images.'**
  String get couldNotCropImages;

  /// No description provided for @couldNotExportDoodle.
  ///
  /// In en, this message translates to:
  /// **'Could not export the doodle.'**
  String get couldNotExportDoodle;

  /// No description provided for @couldNotFinishProcessingImages.
  ///
  /// In en, this message translates to:
  /// **'Could not finish processing images.'**
  String get couldNotFinishProcessingImages;

  /// No description provided for @couldNotOpenDoodleEditor.
  ///
  /// In en, this message translates to:
  /// **'Could not open the doodle editor.'**
  String get couldNotOpenDoodleEditor;

  /// No description provided for @couldNotOpenTextEditor.
  ///
  /// In en, this message translates to:
  /// **'Could not open the text editor.'**
  String get couldNotOpenTextEditor;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'aa',
    'ab',
    'ae',
    'af',
    'ak',
    'am',
    'an',
    'ar',
    'as',
    'av',
    'ay',
    'az',
    'ba',
    'be',
    'bg',
    'bi',
    'bm',
    'bn',
    'bo',
    'br',
    'bs',
    'ca',
    'ce',
    'ch',
    'co',
    'cr',
    'cs',
    'cu',
    'cv',
    'cy',
    'da',
    'de',
    'dv',
    'dz',
    'ee',
    'el',
    'en',
    'eo',
    'es',
    'et',
    'eu',
    'fa',
    'ff',
    'fi',
    'fj',
    'fo',
    'fr',
    'fy',
    'ga',
    'gd',
    'gl',
    'gn',
    'gu',
    'gv',
    'ha',
    'he',
    'hi',
    'ho',
    'hr',
    'ht',
    'hu',
    'hy',
    'hz',
    'ia',
    'id',
    'ie',
    'ig',
    'ii',
    'ik',
    'io',
    'is',
    'it',
    'iu',
    'ja',
    'jv',
    'ka',
    'kg',
    'ki',
    'kj',
    'kk',
    'kl',
    'km',
    'kn',
    'ko',
    'kr',
    'ks',
    'ku',
    'kv',
    'kw',
    'ky',
    'la',
    'lb',
    'lg',
    'li',
    'ln',
    'lo',
    'lt',
    'lu',
    'lv',
    'mg',
    'mh',
    'mi',
    'mk',
    'ml',
    'mn',
    'mr',
    'ms',
    'mt',
    'my',
    'na',
    'nb',
    'nd',
    'ne',
    'ng',
    'nl',
    'nn',
    'no',
    'nr',
    'nv',
    'ny',
    'oc',
    'oj',
    'om',
    'or',
    'os',
    'pa',
    'pi',
    'pl',
    'ps',
    'pt',
    'qu',
    'rm',
    'rn',
    'ro',
    'ru',
    'rw',
    'sa',
    'sc',
    'sd',
    'se',
    'sg',
    'si',
    'sk',
    'sl',
    'sm',
    'sn',
    'so',
    'sq',
    'sr',
    'ss',
    'st',
    'su',
    'sv',
    'sw',
    'ta',
    'te',
    'tg',
    'th',
    'ti',
    'tk',
    'tl',
    'tn',
    'to',
    'tr',
    'ts',
    'tt',
    'tw',
    'ty',
    'ug',
    'uk',
    'ur',
    'uz',
    've',
    'vi',
    'vo',
    'wa',
    'wo',
    'xh',
    'yi',
    'yo',
    'za',
    'zh',
    'zu',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'aa':
      return AppLocalizationsAa();
    case 'ab':
      return AppLocalizationsAb();
    case 'ae':
      return AppLocalizationsAe();
    case 'af':
      return AppLocalizationsAf();
    case 'ak':
      return AppLocalizationsAk();
    case 'am':
      return AppLocalizationsAm();
    case 'an':
      return AppLocalizationsAn();
    case 'ar':
      return AppLocalizationsAr();
    case 'as':
      return AppLocalizationsAs();
    case 'av':
      return AppLocalizationsAv();
    case 'ay':
      return AppLocalizationsAy();
    case 'az':
      return AppLocalizationsAz();
    case 'ba':
      return AppLocalizationsBa();
    case 'be':
      return AppLocalizationsBe();
    case 'bg':
      return AppLocalizationsBg();
    case 'bi':
      return AppLocalizationsBi();
    case 'bm':
      return AppLocalizationsBm();
    case 'bn':
      return AppLocalizationsBn();
    case 'bo':
      return AppLocalizationsBo();
    case 'br':
      return AppLocalizationsBr();
    case 'bs':
      return AppLocalizationsBs();
    case 'ca':
      return AppLocalizationsCa();
    case 'ce':
      return AppLocalizationsCe();
    case 'ch':
      return AppLocalizationsCh();
    case 'co':
      return AppLocalizationsCo();
    case 'cr':
      return AppLocalizationsCr();
    case 'cs':
      return AppLocalizationsCs();
    case 'cu':
      return AppLocalizationsCu();
    case 'cv':
      return AppLocalizationsCv();
    case 'cy':
      return AppLocalizationsCy();
    case 'da':
      return AppLocalizationsDa();
    case 'de':
      return AppLocalizationsDe();
    case 'dv':
      return AppLocalizationsDv();
    case 'dz':
      return AppLocalizationsDz();
    case 'ee':
      return AppLocalizationsEe();
    case 'el':
      return AppLocalizationsEl();
    case 'en':
      return AppLocalizationsEn();
    case 'eo':
      return AppLocalizationsEo();
    case 'es':
      return AppLocalizationsEs();
    case 'et':
      return AppLocalizationsEt();
    case 'eu':
      return AppLocalizationsEu();
    case 'fa':
      return AppLocalizationsFa();
    case 'ff':
      return AppLocalizationsFf();
    case 'fi':
      return AppLocalizationsFi();
    case 'fj':
      return AppLocalizationsFj();
    case 'fo':
      return AppLocalizationsFo();
    case 'fr':
      return AppLocalizationsFr();
    case 'fy':
      return AppLocalizationsFy();
    case 'ga':
      return AppLocalizationsGa();
    case 'gd':
      return AppLocalizationsGd();
    case 'gl':
      return AppLocalizationsGl();
    case 'gn':
      return AppLocalizationsGn();
    case 'gu':
      return AppLocalizationsGu();
    case 'gv':
      return AppLocalizationsGv();
    case 'ha':
      return AppLocalizationsHa();
    case 'he':
      return AppLocalizationsHe();
    case 'hi':
      return AppLocalizationsHi();
    case 'ho':
      return AppLocalizationsHo();
    case 'hr':
      return AppLocalizationsHr();
    case 'ht':
      return AppLocalizationsHt();
    case 'hu':
      return AppLocalizationsHu();
    case 'hy':
      return AppLocalizationsHy();
    case 'hz':
      return AppLocalizationsHz();
    case 'ia':
      return AppLocalizationsIa();
    case 'id':
      return AppLocalizationsId();
    case 'ie':
      return AppLocalizationsIe();
    case 'ig':
      return AppLocalizationsIg();
    case 'ii':
      return AppLocalizationsIi();
    case 'ik':
      return AppLocalizationsIk();
    case 'io':
      return AppLocalizationsIo();
    case 'is':
      return AppLocalizationsIs();
    case 'it':
      return AppLocalizationsIt();
    case 'iu':
      return AppLocalizationsIu();
    case 'ja':
      return AppLocalizationsJa();
    case 'jv':
      return AppLocalizationsJv();
    case 'ka':
      return AppLocalizationsKa();
    case 'kg':
      return AppLocalizationsKg();
    case 'ki':
      return AppLocalizationsKi();
    case 'kj':
      return AppLocalizationsKj();
    case 'kk':
      return AppLocalizationsKk();
    case 'kl':
      return AppLocalizationsKl();
    case 'km':
      return AppLocalizationsKm();
    case 'kn':
      return AppLocalizationsKn();
    case 'ko':
      return AppLocalizationsKo();
    case 'kr':
      return AppLocalizationsKr();
    case 'ks':
      return AppLocalizationsKs();
    case 'ku':
      return AppLocalizationsKu();
    case 'kv':
      return AppLocalizationsKv();
    case 'kw':
      return AppLocalizationsKw();
    case 'ky':
      return AppLocalizationsKy();
    case 'la':
      return AppLocalizationsLa();
    case 'lb':
      return AppLocalizationsLb();
    case 'lg':
      return AppLocalizationsLg();
    case 'li':
      return AppLocalizationsLi();
    case 'ln':
      return AppLocalizationsLn();
    case 'lo':
      return AppLocalizationsLo();
    case 'lt':
      return AppLocalizationsLt();
    case 'lu':
      return AppLocalizationsLu();
    case 'lv':
      return AppLocalizationsLv();
    case 'mg':
      return AppLocalizationsMg();
    case 'mh':
      return AppLocalizationsMh();
    case 'mi':
      return AppLocalizationsMi();
    case 'mk':
      return AppLocalizationsMk();
    case 'ml':
      return AppLocalizationsMl();
    case 'mn':
      return AppLocalizationsMn();
    case 'mr':
      return AppLocalizationsMr();
    case 'ms':
      return AppLocalizationsMs();
    case 'mt':
      return AppLocalizationsMt();
    case 'my':
      return AppLocalizationsMy();
    case 'na':
      return AppLocalizationsNa();
    case 'nb':
      return AppLocalizationsNb();
    case 'nd':
      return AppLocalizationsNd();
    case 'ne':
      return AppLocalizationsNe();
    case 'ng':
      return AppLocalizationsNg();
    case 'nl':
      return AppLocalizationsNl();
    case 'nn':
      return AppLocalizationsNn();
    case 'no':
      return AppLocalizationsNo();
    case 'nr':
      return AppLocalizationsNr();
    case 'nv':
      return AppLocalizationsNv();
    case 'ny':
      return AppLocalizationsNy();
    case 'oc':
      return AppLocalizationsOc();
    case 'oj':
      return AppLocalizationsOj();
    case 'om':
      return AppLocalizationsOm();
    case 'or':
      return AppLocalizationsOr();
    case 'os':
      return AppLocalizationsOs();
    case 'pa':
      return AppLocalizationsPa();
    case 'pi':
      return AppLocalizationsPi();
    case 'pl':
      return AppLocalizationsPl();
    case 'ps':
      return AppLocalizationsPs();
    case 'pt':
      return AppLocalizationsPt();
    case 'qu':
      return AppLocalizationsQu();
    case 'rm':
      return AppLocalizationsRm();
    case 'rn':
      return AppLocalizationsRn();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'rw':
      return AppLocalizationsRw();
    case 'sa':
      return AppLocalizationsSa();
    case 'sc':
      return AppLocalizationsSc();
    case 'sd':
      return AppLocalizationsSd();
    case 'se':
      return AppLocalizationsSe();
    case 'sg':
      return AppLocalizationsSg();
    case 'si':
      return AppLocalizationsSi();
    case 'sk':
      return AppLocalizationsSk();
    case 'sl':
      return AppLocalizationsSl();
    case 'sm':
      return AppLocalizationsSm();
    case 'sn':
      return AppLocalizationsSn();
    case 'so':
      return AppLocalizationsSo();
    case 'sq':
      return AppLocalizationsSq();
    case 'sr':
      return AppLocalizationsSr();
    case 'ss':
      return AppLocalizationsSs();
    case 'st':
      return AppLocalizationsSt();
    case 'su':
      return AppLocalizationsSu();
    case 'sv':
      return AppLocalizationsSv();
    case 'sw':
      return AppLocalizationsSw();
    case 'ta':
      return AppLocalizationsTa();
    case 'te':
      return AppLocalizationsTe();
    case 'tg':
      return AppLocalizationsTg();
    case 'th':
      return AppLocalizationsTh();
    case 'ti':
      return AppLocalizationsTi();
    case 'tk':
      return AppLocalizationsTk();
    case 'tl':
      return AppLocalizationsTl();
    case 'tn':
      return AppLocalizationsTn();
    case 'to':
      return AppLocalizationsTo();
    case 'tr':
      return AppLocalizationsTr();
    case 'ts':
      return AppLocalizationsTs();
    case 'tt':
      return AppLocalizationsTt();
    case 'tw':
      return AppLocalizationsTw();
    case 'ty':
      return AppLocalizationsTy();
    case 'ug':
      return AppLocalizationsUg();
    case 'uk':
      return AppLocalizationsUk();
    case 'ur':
      return AppLocalizationsUr();
    case 'uz':
      return AppLocalizationsUz();
    case 've':
      return AppLocalizationsVe();
    case 'vi':
      return AppLocalizationsVi();
    case 'vo':
      return AppLocalizationsVo();
    case 'wa':
      return AppLocalizationsWa();
    case 'wo':
      return AppLocalizationsWo();
    case 'xh':
      return AppLocalizationsXh();
    case 'yi':
      return AppLocalizationsYi();
    case 'yo':
      return AppLocalizationsYo();
    case 'za':
      return AppLocalizationsZa();
    case 'zh':
      return AppLocalizationsZh();
    case 'zu':
      return AppLocalizationsZu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
