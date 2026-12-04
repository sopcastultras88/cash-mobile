// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get appTitle => 'Cash Management';

  @override
  String get appSubtitle => 'Мобильное приложение кассира';

  @override
  String get loginTitle => 'Вход';

  @override
  String get loginSubtitle => 'Войдите, чтобы увидеть задания своей бригады';

  @override
  String get loginLabel => 'Логин';

  @override
  String get passwordLabel => 'Пароль';

  @override
  String get signIn => 'Войти';

  @override
  String get demoAccounts => 'Демо-доступы';

  @override
  String get accountA => 'Кассир A · Бригада 1';

  @override
  String get accountB => 'Кассир B · Бригада 2';

  @override
  String get invalidCredentials => 'Неверный логин или пароль';

  @override
  String get networkError => 'Сервер недоступен, данные из локальной копии';

  @override
  String get language => 'Язык';

  @override
  String get theme => 'Оформление';

  @override
  String get themeBs => 'BS/2';

  @override
  String get themeAlt => 'Альтернативная';

  @override
  String get settings => 'Настройки';

  @override
  String get logout => 'Выйти';

  @override
  String get home => 'Главная';

  @override
  String get atms => 'Банкоматы';

  @override
  String get terminals => 'Терминалы';

  @override
  String get branches => 'Филиалы';

  @override
  String get routes => 'Маршруты';

  @override
  String get newAssignment => 'Новое назначение';

  @override
  String get brigade => 'Бригада';

  @override
  String get retry => 'Повторить';

  @override
  String get loading => 'Загрузка';

  @override
  String get route => 'Маршрут';

  @override
  String get notifications => 'Уведомления';

  @override
  String get profile => 'Профиль';

  @override
  String get statusActive => 'Активна';

  @override
  String get statusPending => 'Ожидает';

  @override
  String get statusDone => 'Выполнено';

  @override
  String get statusProblem => 'Проблема';

  @override
  String get progressLabel => 'Выполнено';

  @override
  String get remainingLabel => 'Осталось';

  @override
  String get problemsLabel => 'Проблем';

  @override
  String get emptyList => 'Список пуст';

  @override
  String get addressLabel => 'Адрес';

  @override
  String get orderAmount => 'Заказ';

  @override
  String get plannedTime => 'План';

  @override
  String get today => 'Сегодня';

  @override
  String get perBrigade => 'по своей бригаде';

  @override
  String get arrived => 'Прибыл';

  @override
  String get cashCollected => 'Инкассировано';

  @override
  String get hasProblem => 'Есть проблема';

  @override
  String get reasonLabel => 'Причина';

  @override
  String get noteLabel => 'Заметка';

  @override
  String get addPhoto => 'Добавить фото';

  @override
  String get confirm => 'Подтвердить';

  @override
  String get pointCard => 'Карточка точки';

  @override
  String get orderTitle => 'Заказ';

  @override
  String get nextPoint => 'Следующая точка';

  @override
  String get reasonNotWorking => 'Банкомат не работает';

  @override
  String get reasonNoCash => 'Нет доступа';

  @override
  String get reasonWrongAddress => 'Неверный адрес';

  @override
  String get reasonOther => 'Другое';

  @override
  String get doneMessage => 'Результат сохранён';

  @override
  String get photoAttached => 'Фото прикреплено';

  @override
  String get takePhoto => 'Сделайте фото';

  @override
  String get chooseFile => 'Выберите файл';

  @override
  String get incassated => 'Инкассировано';

  @override
  String get photoAdded => 'Фото добавлено';

  @override
  String get amountLabel => 'Сумма';

  @override
  String get pointTitle => 'Точка';

  @override
  String get resultTitle => 'Результат';

  @override
  String get routeDone => 'Маршрут завершён';

  @override
  String get needReason => 'Укажите причину';

  @override
  String get problemSaved => 'Результат сохранён';

  @override
  String get openPoint => 'Открыть точку';

  @override
  String get reasonAtmDown => 'Банкомат не работает';

  @override
  String get reasonNoAccess => 'Нет доступа к точке';

  @override
  String get reasonCashDiff => 'Расхождение по сумме';

  @override
  String get acceptAll => 'Принял все';

  @override
  String get acceptedLabel => 'Принято';

  @override
  String get confirmTitle => 'Подтверждение';

  @override
  String get cancel => 'Отмена';

  @override
  String get yes => 'Да';

  @override
  String get auditRecorded => 'Время и пользователь записаны в аудит';

  @override
  String get acceptQuestion => 'Подтвердить приём всех терминалов?';

  @override
  String get branchDelivery => 'Доставка';

  @override
  String get branchPickup => 'Приём';

  @override
  String get inTransit => 'В пути';

  @override
  String get delivered => 'Доставлено';

  @override
  String get inWork => 'В работе';

  @override
  String get handOver => 'Сдал на складе';

  @override
  String get newStatus => 'Новый';

  @override
  String get completedStatus => 'Завершено';

  @override
  String get terminalsHint => 'ID и адрес, приём одной кнопкой';

  @override
  String get acceptFunds => 'Принял средства';

  @override
  String get confirmDelivery => 'Подтвердить получение';

  @override
  String get nextStep => 'Следующий шаг';

  @override
  String get branchFlow => 'Движение средств';

  @override
  String get otpHint => 'Подтверждение филиала: OTP или подпись';

  @override
  String get fundsHanded => 'Средства сданы';

  @override
  String get handoverDone => 'Сдал ответственному';

  @override
  String get currencyLabel => 'Валюта';

  @override
  String get totalLabel => 'Итого';

  @override
  String get stepDone => 'выполнено';

  @override
  String get stepCurrent => 'сейчас';

  @override
  String get stepNext => 'далее';

  @override
  String get acceptAssignment => 'Принять';

  @override
  String get rejectAssignment => 'Отклонить';

  @override
  String get rejectReasonTitle => 'Причина отказа';

  @override
  String get reasonNotSuitable => 'Точка мне не подходит';

  @override
  String get reasonOutOfRoute => 'Вне моего маршрута';

  @override
  String get reasonNoTime => 'Не хватает времени';

  @override
  String get assignmentAccepted =>
      'Назначение принято, филиал добавлен в маршрут';

  @override
  String get assignmentRejected => 'Отказ отправлен администратору';

  @override
  String get noAssignments => 'Новых назначений нет';

  @override
  String get assignedByLabel => 'Назначил';

  @override
  String get sendReject => 'Отправить отказ';

  @override
  String get amountsLabel => 'Суммы';

  @override
  String get arrivedAt => 'Прибыл';

  @override
  String get pointTypeAtm => 'Банкомат';

  @override
  String get pointTypeTerminal => 'Терминал';

  @override
  String get pointTypeBranch => 'Филиал';

  @override
  String get taskType => 'Задание';

  @override
  String get taskCollection => 'Инкассация';

  @override
  String get brigadeLabel => 'Бригада';

  @override
  String get otpTitle => 'Подтверждение филиала';

  @override
  String get otpPrompt => 'Введите код из четырёх цифр. Демо-код: 1234';

  @override
  String get otpConfirm => 'Подтвердить';

  @override
  String get otpWrong => 'Неверный код, попробуйте снова';

  @override
  String get otpSuccess => 'Филиал подтвердил получение';
}
