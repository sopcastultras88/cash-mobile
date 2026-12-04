import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_az.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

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
    Locale('az'),
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ru, this message translates to:
  /// **'Cash Management'**
  String get appTitle;

  /// No description provided for @appSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Мобильное приложение кассира'**
  String get appSubtitle;

  /// No description provided for @loginTitle.
  ///
  /// In ru, this message translates to:
  /// **'Вход'**
  String get loginTitle;

  /// No description provided for @loginSubtitle.
  ///
  /// In ru, this message translates to:
  /// **'Войдите, чтобы увидеть задания своей бригады'**
  String get loginSubtitle;

  /// No description provided for @loginLabel.
  ///
  /// In ru, this message translates to:
  /// **'Логин'**
  String get loginLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In ru, this message translates to:
  /// **'Пароль'**
  String get passwordLabel;

  /// No description provided for @signIn.
  ///
  /// In ru, this message translates to:
  /// **'Войти'**
  String get signIn;

  /// No description provided for @demoAccounts.
  ///
  /// In ru, this message translates to:
  /// **'Демо-доступы'**
  String get demoAccounts;

  /// No description provided for @accountA.
  ///
  /// In ru, this message translates to:
  /// **'Кассир A · Бригада 1'**
  String get accountA;

  /// No description provided for @accountB.
  ///
  /// In ru, this message translates to:
  /// **'Кассир B · Бригада 2'**
  String get accountB;

  /// No description provided for @invalidCredentials.
  ///
  /// In ru, this message translates to:
  /// **'Неверный логин или пароль'**
  String get invalidCredentials;

  /// No description provided for @networkError.
  ///
  /// In ru, this message translates to:
  /// **'Сервер недоступен, данные из локальной копии'**
  String get networkError;

  /// No description provided for @language.
  ///
  /// In ru, this message translates to:
  /// **'Язык'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In ru, this message translates to:
  /// **'Оформление'**
  String get theme;

  /// No description provided for @themeBs.
  ///
  /// In ru, this message translates to:
  /// **'BS/2'**
  String get themeBs;

  /// No description provided for @themeAlt.
  ///
  /// In ru, this message translates to:
  /// **'Альтернативная'**
  String get themeAlt;

  /// No description provided for @settings.
  ///
  /// In ru, this message translates to:
  /// **'Настройки'**
  String get settings;

  /// No description provided for @logout.
  ///
  /// In ru, this message translates to:
  /// **'Выйти'**
  String get logout;

  /// No description provided for @home.
  ///
  /// In ru, this message translates to:
  /// **'Главная'**
  String get home;

  /// No description provided for @atms.
  ///
  /// In ru, this message translates to:
  /// **'Банкоматы'**
  String get atms;

  /// No description provided for @terminals.
  ///
  /// In ru, this message translates to:
  /// **'Терминалы'**
  String get terminals;

  /// No description provided for @branches.
  ///
  /// In ru, this message translates to:
  /// **'Филиалы'**
  String get branches;

  /// No description provided for @routes.
  ///
  /// In ru, this message translates to:
  /// **'Маршруты'**
  String get routes;

  /// No description provided for @newAssignment.
  ///
  /// In ru, this message translates to:
  /// **'Новое назначение'**
  String get newAssignment;

  /// No description provided for @brigade.
  ///
  /// In ru, this message translates to:
  /// **'Бригада'**
  String get brigade;

  /// No description provided for @retry.
  ///
  /// In ru, this message translates to:
  /// **'Повторить'**
  String get retry;

  /// No description provided for @loading.
  ///
  /// In ru, this message translates to:
  /// **'Загрузка'**
  String get loading;

  /// No description provided for @route.
  ///
  /// In ru, this message translates to:
  /// **'Маршрут'**
  String get route;

  /// No description provided for @notifications.
  ///
  /// In ru, this message translates to:
  /// **'Уведомления'**
  String get notifications;

  /// No description provided for @profile.
  ///
  /// In ru, this message translates to:
  /// **'Профиль'**
  String get profile;

  /// No description provided for @statusActive.
  ///
  /// In ru, this message translates to:
  /// **'Активна'**
  String get statusActive;

  /// No description provided for @statusPending.
  ///
  /// In ru, this message translates to:
  /// **'Ожидает'**
  String get statusPending;

  /// No description provided for @statusDone.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено'**
  String get statusDone;

  /// No description provided for @statusProblem.
  ///
  /// In ru, this message translates to:
  /// **'Проблема'**
  String get statusProblem;

  /// No description provided for @progressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Выполнено'**
  String get progressLabel;

  /// No description provided for @remainingLabel.
  ///
  /// In ru, this message translates to:
  /// **'Осталось'**
  String get remainingLabel;

  /// No description provided for @problemsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Проблем'**
  String get problemsLabel;

  /// No description provided for @emptyList.
  ///
  /// In ru, this message translates to:
  /// **'Список пуст'**
  String get emptyList;

  /// No description provided for @addressLabel.
  ///
  /// In ru, this message translates to:
  /// **'Адрес'**
  String get addressLabel;

  /// No description provided for @orderAmount.
  ///
  /// In ru, this message translates to:
  /// **'Заказ'**
  String get orderAmount;

  /// No description provided for @plannedTime.
  ///
  /// In ru, this message translates to:
  /// **'План'**
  String get plannedTime;

  /// No description provided for @today.
  ///
  /// In ru, this message translates to:
  /// **'Сегодня'**
  String get today;

  /// No description provided for @perBrigade.
  ///
  /// In ru, this message translates to:
  /// **'по своей бригаде'**
  String get perBrigade;

  /// No description provided for @arrived.
  ///
  /// In ru, this message translates to:
  /// **'Прибыл'**
  String get arrived;

  /// No description provided for @cashCollected.
  ///
  /// In ru, this message translates to:
  /// **'Инкассировано'**
  String get cashCollected;

  /// No description provided for @hasProblem.
  ///
  /// In ru, this message translates to:
  /// **'Есть проблема'**
  String get hasProblem;

  /// No description provided for @reasonLabel.
  ///
  /// In ru, this message translates to:
  /// **'Причина'**
  String get reasonLabel;

  /// No description provided for @noteLabel.
  ///
  /// In ru, this message translates to:
  /// **'Заметка'**
  String get noteLabel;

  /// No description provided for @addPhoto.
  ///
  /// In ru, this message translates to:
  /// **'Добавить фото'**
  String get addPhoto;

  /// No description provided for @confirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get confirm;

  /// No description provided for @pointCard.
  ///
  /// In ru, this message translates to:
  /// **'Карточка точки'**
  String get pointCard;

  /// No description provided for @orderTitle.
  ///
  /// In ru, this message translates to:
  /// **'Заказ'**
  String get orderTitle;

  /// No description provided for @nextPoint.
  ///
  /// In ru, this message translates to:
  /// **'Следующая точка'**
  String get nextPoint;

  /// No description provided for @reasonNotWorking.
  ///
  /// In ru, this message translates to:
  /// **'Банкомат не работает'**
  String get reasonNotWorking;

  /// No description provided for @reasonNoCash.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа'**
  String get reasonNoCash;

  /// No description provided for @reasonWrongAddress.
  ///
  /// In ru, this message translates to:
  /// **'Неверный адрес'**
  String get reasonWrongAddress;

  /// No description provided for @reasonOther.
  ///
  /// In ru, this message translates to:
  /// **'Другое'**
  String get reasonOther;

  /// No description provided for @doneMessage.
  ///
  /// In ru, this message translates to:
  /// **'Результат сохранён'**
  String get doneMessage;

  /// No description provided for @photoAttached.
  ///
  /// In ru, this message translates to:
  /// **'Фото прикреплено'**
  String get photoAttached;

  /// No description provided for @takePhoto.
  ///
  /// In ru, this message translates to:
  /// **'Сделайте фото'**
  String get takePhoto;

  /// No description provided for @chooseFile.
  ///
  /// In ru, this message translates to:
  /// **'Выберите файл'**
  String get chooseFile;

  /// No description provided for @incassated.
  ///
  /// In ru, this message translates to:
  /// **'Инкассировано'**
  String get incassated;

  /// No description provided for @photoAdded.
  ///
  /// In ru, this message translates to:
  /// **'Фото добавлено'**
  String get photoAdded;

  /// No description provided for @amountLabel.
  ///
  /// In ru, this message translates to:
  /// **'Сумма'**
  String get amountLabel;

  /// No description provided for @pointTitle.
  ///
  /// In ru, this message translates to:
  /// **'Точка'**
  String get pointTitle;

  /// No description provided for @resultTitle.
  ///
  /// In ru, this message translates to:
  /// **'Результат'**
  String get resultTitle;

  /// No description provided for @routeDone.
  ///
  /// In ru, this message translates to:
  /// **'Маршрут завершён'**
  String get routeDone;

  /// No description provided for @needReason.
  ///
  /// In ru, this message translates to:
  /// **'Укажите причину'**
  String get needReason;

  /// No description provided for @problemSaved.
  ///
  /// In ru, this message translates to:
  /// **'Результат сохранён'**
  String get problemSaved;

  /// No description provided for @openPoint.
  ///
  /// In ru, this message translates to:
  /// **'Открыть точку'**
  String get openPoint;

  /// No description provided for @reasonAtmDown.
  ///
  /// In ru, this message translates to:
  /// **'Банкомат не работает'**
  String get reasonAtmDown;

  /// No description provided for @reasonNoAccess.
  ///
  /// In ru, this message translates to:
  /// **'Нет доступа к точке'**
  String get reasonNoAccess;

  /// No description provided for @reasonCashDiff.
  ///
  /// In ru, this message translates to:
  /// **'Расхождение по сумме'**
  String get reasonCashDiff;

  /// No description provided for @acceptAll.
  ///
  /// In ru, this message translates to:
  /// **'Принял все'**
  String get acceptAll;

  /// No description provided for @acceptedLabel.
  ///
  /// In ru, this message translates to:
  /// **'Принято'**
  String get acceptedLabel;

  /// No description provided for @confirmTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение'**
  String get confirmTitle;

  /// No description provided for @cancel.
  ///
  /// In ru, this message translates to:
  /// **'Отмена'**
  String get cancel;

  /// No description provided for @yes.
  ///
  /// In ru, this message translates to:
  /// **'Да'**
  String get yes;

  /// No description provided for @auditRecorded.
  ///
  /// In ru, this message translates to:
  /// **'Время и пользователь записаны в аудит'**
  String get auditRecorded;

  /// No description provided for @acceptQuestion.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить приём всех терминалов?'**
  String get acceptQuestion;

  /// No description provided for @branchDelivery.
  ///
  /// In ru, this message translates to:
  /// **'Доставка'**
  String get branchDelivery;

  /// No description provided for @branchPickup.
  ///
  /// In ru, this message translates to:
  /// **'Приём'**
  String get branchPickup;

  /// No description provided for @inTransit.
  ///
  /// In ru, this message translates to:
  /// **'В пути'**
  String get inTransit;

  /// No description provided for @delivered.
  ///
  /// In ru, this message translates to:
  /// **'Доставлено'**
  String get delivered;

  /// No description provided for @inWork.
  ///
  /// In ru, this message translates to:
  /// **'В работе'**
  String get inWork;

  /// No description provided for @handOver.
  ///
  /// In ru, this message translates to:
  /// **'Сдал на складе'**
  String get handOver;

  /// No description provided for @newStatus.
  ///
  /// In ru, this message translates to:
  /// **'Новый'**
  String get newStatus;

  /// No description provided for @completedStatus.
  ///
  /// In ru, this message translates to:
  /// **'Завершено'**
  String get completedStatus;

  /// No description provided for @terminalsHint.
  ///
  /// In ru, this message translates to:
  /// **'ID и адрес, приём одной кнопкой'**
  String get terminalsHint;

  /// No description provided for @acceptFunds.
  ///
  /// In ru, this message translates to:
  /// **'Принял средства'**
  String get acceptFunds;

  /// No description provided for @confirmDelivery.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить получение'**
  String get confirmDelivery;

  /// No description provided for @nextStep.
  ///
  /// In ru, this message translates to:
  /// **'Следующий шаг'**
  String get nextStep;

  /// No description provided for @branchFlow.
  ///
  /// In ru, this message translates to:
  /// **'Движение средств'**
  String get branchFlow;

  /// No description provided for @otpHint.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение филиала: OTP или подпись'**
  String get otpHint;

  /// No description provided for @fundsHanded.
  ///
  /// In ru, this message translates to:
  /// **'Средства сданы'**
  String get fundsHanded;

  /// No description provided for @handoverDone.
  ///
  /// In ru, this message translates to:
  /// **'Сдал ответственному'**
  String get handoverDone;

  /// No description provided for @currencyLabel.
  ///
  /// In ru, this message translates to:
  /// **'Валюта'**
  String get currencyLabel;

  /// No description provided for @totalLabel.
  ///
  /// In ru, this message translates to:
  /// **'Итого'**
  String get totalLabel;

  /// No description provided for @stepDone.
  ///
  /// In ru, this message translates to:
  /// **'выполнено'**
  String get stepDone;

  /// No description provided for @stepCurrent.
  ///
  /// In ru, this message translates to:
  /// **'сейчас'**
  String get stepCurrent;

  /// No description provided for @stepNext.
  ///
  /// In ru, this message translates to:
  /// **'далее'**
  String get stepNext;

  /// No description provided for @acceptAssignment.
  ///
  /// In ru, this message translates to:
  /// **'Принять'**
  String get acceptAssignment;

  /// No description provided for @rejectAssignment.
  ///
  /// In ru, this message translates to:
  /// **'Отклонить'**
  String get rejectAssignment;

  /// No description provided for @rejectReasonTitle.
  ///
  /// In ru, this message translates to:
  /// **'Причина отказа'**
  String get rejectReasonTitle;

  /// No description provided for @reasonNotSuitable.
  ///
  /// In ru, this message translates to:
  /// **'Точка мне не подходит'**
  String get reasonNotSuitable;

  /// No description provided for @reasonOutOfRoute.
  ///
  /// In ru, this message translates to:
  /// **'Вне моего маршрута'**
  String get reasonOutOfRoute;

  /// No description provided for @reasonNoTime.
  ///
  /// In ru, this message translates to:
  /// **'Не хватает времени'**
  String get reasonNoTime;

  /// No description provided for @assignmentAccepted.
  ///
  /// In ru, this message translates to:
  /// **'Назначение принято, филиал добавлен в маршрут'**
  String get assignmentAccepted;

  /// No description provided for @assignmentRejected.
  ///
  /// In ru, this message translates to:
  /// **'Отказ отправлен администратору'**
  String get assignmentRejected;

  /// No description provided for @noAssignments.
  ///
  /// In ru, this message translates to:
  /// **'Новых назначений нет'**
  String get noAssignments;

  /// No description provided for @assignedByLabel.
  ///
  /// In ru, this message translates to:
  /// **'Назначил'**
  String get assignedByLabel;

  /// No description provided for @sendReject.
  ///
  /// In ru, this message translates to:
  /// **'Отправить отказ'**
  String get sendReject;

  /// No description provided for @amountsLabel.
  ///
  /// In ru, this message translates to:
  /// **'Суммы'**
  String get amountsLabel;

  /// No description provided for @arrivedAt.
  ///
  /// In ru, this message translates to:
  /// **'Прибыл'**
  String get arrivedAt;

  /// No description provided for @pointTypeAtm.
  ///
  /// In ru, this message translates to:
  /// **'Банкомат'**
  String get pointTypeAtm;

  /// No description provided for @pointTypeTerminal.
  ///
  /// In ru, this message translates to:
  /// **'Терминал'**
  String get pointTypeTerminal;

  /// No description provided for @pointTypeBranch.
  ///
  /// In ru, this message translates to:
  /// **'Филиал'**
  String get pointTypeBranch;

  /// No description provided for @taskType.
  ///
  /// In ru, this message translates to:
  /// **'Задание'**
  String get taskType;

  /// No description provided for @taskCollection.
  ///
  /// In ru, this message translates to:
  /// **'Инкассация'**
  String get taskCollection;

  /// No description provided for @brigadeLabel.
  ///
  /// In ru, this message translates to:
  /// **'Бригада'**
  String get brigadeLabel;

  /// No description provided for @otpTitle.
  ///
  /// In ru, this message translates to:
  /// **'Подтверждение филиала'**
  String get otpTitle;

  /// No description provided for @otpPrompt.
  ///
  /// In ru, this message translates to:
  /// **'Введите код из четырёх цифр. Демо-код: 1234'**
  String get otpPrompt;

  /// No description provided for @otpConfirm.
  ///
  /// In ru, this message translates to:
  /// **'Подтвердить'**
  String get otpConfirm;

  /// No description provided for @otpWrong.
  ///
  /// In ru, this message translates to:
  /// **'Неверный код, попробуйте снова'**
  String get otpWrong;

  /// No description provided for @otpSuccess.
  ///
  /// In ru, this message translates to:
  /// **'Филиал подтвердил получение'**
  String get otpSuccess;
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
      <String>['az', 'en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'az':
      return AppLocalizationsAz();
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
