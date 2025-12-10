// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Param Cepte';

  @override
  String get welcome => 'Welcome';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String get thisMonth => 'Paid This Month';

  @override
  String get addNew => 'Add New';

  @override
  String get settings => 'Settings';

  @override
  String get dashboardTitle => 'Param Cepte';

  @override
  String get budgetWarningTitle => 'Budget Exceeded!';

  @override
  String budgetWarningMessage(Object categories) {
    return 'Limit exceeded in $categories category.';
  }

  @override
  String get categoryDistribution => 'Category Distribution';

  @override
  String get upcomingPayments => 'Upcoming Payments';

  @override
  String get allSubscriptions => 'All Subscriptions';

  @override
  String get noSubscriptions => 'No subscriptions added yet';

  @override
  String get clickForCategoryDistribution => 'Click for category distribution';

  @override
  String get statusPaid => 'Paid';

  @override
  String get statusOverdue => 'Overdue';

  @override
  String get statusUpcoming => 'Upcoming';

  @override
  String statusDaysLeft(Object days) {
    return '$days days';
  }

  @override
  String get alreadyPaidMessage => 'This subscription is already paid.';

  @override
  String get actionPay => 'Pay';

  @override
  String get actionEdit => 'Edit';

  @override
  String get actionDelete => 'Delete';

  @override
  String get deleteSubscriptionTitle => 'Delete Subscription';

  @override
  String deleteSubscriptionMessage(Object name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String get delete => 'Delete';

  @override
  String get navSummary => 'Summary';

  @override
  String get navCalendar => 'Calendar';

  @override
  String get navStats => 'Stats';

  @override
  String get navSettings => 'Settings';

  @override
  String get categoryEntertainment => 'Entertainment';

  @override
  String get categoryBills => 'Bills';

  @override
  String get categoryTransportation => 'Transportation';

  @override
  String get categoryShopping => 'Shopping';

  @override
  String get categoryHealth => 'Health';

  @override
  String get categoryEducation => 'Education';

  @override
  String get categorySubscriptions => 'Digital Services';

  @override
  String get categoryOther => 'Other';

  @override
  String get platformOptional => 'Platform (Optional)';

  @override
  String get noPlatformForCategory =>
      'No predefined platform for this category';

  @override
  String get other => 'Other';

  @override
  String get newSubscription => 'New Subscription';

  @override
  String get editSubscription => 'Edit Subscription';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get lightMode => 'Light Mode';

  @override
  String get dataManagement => 'Data Management';

  @override
  String get backupData => 'Backup';

  @override
  String get backupDesc => 'Export data';

  @override
  String get restoreData => 'Restore';

  @override
  String get restoreDesc => 'Import data';

  @override
  String get deleteAllData => 'Delete All Data';

  @override
  String get deleteAllDesc => 'Reset application';

  @override
  String get about => 'About';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get developer => 'Developer';

  @override
  String get version => 'Version';

  @override
  String get backupSuccessTitle => 'Backup Created';

  @override
  String backupSuccessMessage(Object path) {
    return 'Backup successfully created: $path';
  }

  @override
  String get restoreSuccessTitle => 'Restore Successful';

  @override
  String get restoreSuccessMessage => 'Data successfully restored.';

  @override
  String get errorTitle => 'Error';

  @override
  String get deleteAllConfirmTitle => 'Delete All Data?';

  @override
  String get deleteAllConfirmMessage =>
      'All subscriptions and settings will be deleted. This action cannot be undone.';

  @override
  String get confirmDelete => 'Yes, Delete';

  @override
  String get themeDesc => 'Change app theme';

  @override
  String get security => 'Security';

  @override
  String get appLock => 'App Lock';

  @override
  String get securityDesc => 'Require FaceID/Fingerprint';

  @override
  String get financial => 'Financial';

  @override
  String get budgetSettings => 'Budget Settings';

  @override
  String get budgetDesc => 'Category based spending limits';

  @override
  String get notifications => 'Notifications';

  @override
  String get notificationsEnable => 'Enable Notifications';

  @override
  String get notificationsDesc => 'Get payment reminders';

  @override
  String get testNotification => 'Test Notification';

  @override
  String get testNotificationDesc => 'Send a sample notification';

  @override
  String get application => 'Application';

  @override
  String get rateUs => 'Rate Us';

  @override
  String get rateUsDesc => 'Rate the app';

  @override
  String get privacyDesc => 'About data security';

  @override
  String get otherApps => 'Our Other Apps';

  @override
  String get otherAppsDesc => 'Discover our other apps';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get estimatedMonthlyExpense => 'Estimated Monthly Expense';

  @override
  String get averageMonthlyExpense => 'Average Monthly Expense';

  @override
  String get highestCategory => 'Highest Category';

  @override
  String get highestSubscription => 'Highest Subscription';

  @override
  String get noData => 'No data';

  @override
  String get calendarTitle => 'Calendar';

  @override
  String get today => 'Today';

  @override
  String get budgetLimit => 'Budget Limit';

  @override
  String get setBudgetLimit => 'Set budget limit';

  @override
  String get totalPayments => 'Total Payments';

  @override
  String get totalAmount => 'Total Amount';

  @override
  String get statisticsMotto => 'Only Keep Statistics';

  @override
  String get subscriptionDetails => 'Subscription Details';

  @override
  String get pay => 'Pay';

  @override
  String deleteSubscriptionConfirm(Object name) {
    return 'Are you sure you want to delete $name?';
  }

  @override
  String get paymentCount => 'Payment Count';

  @override
  String get average => 'Average';

  @override
  String get lastPayment => 'Last Payment';

  @override
  String get none => 'None';

  @override
  String markedAsPaid(Object name) {
    return '$name marked as paid';
  }

  @override
  String get selectDate => 'Select Date';

  @override
  String get payments => 'Payments';

  @override
  String get noPaymentsDate => 'No payments on this date';

  @override
  String get save => 'Save';

  @override
  String get budgetDescription =>
      'Set monthly spending limits for categories. You will be warned if you exceed the limit.';

  @override
  String limitDisplay(Object amount) {
    return 'Limit: $amount';
  }

  @override
  String get noLimit => 'No Limit';

  @override
  String get close => 'Close';

  @override
  String categoryLimit(Object category) {
    return '$category Limit';
  }

  @override
  String get enterAmountHint => 'Enter amount (e.g. 500)';

  @override
  String get reset => 'Reset';

  @override
  String get catEntertainment => 'Entertainment';

  @override
  String get catBills => 'Bills';

  @override
  String get catSubscriptions => 'Subscriptions';

  @override
  String get catOther => 'Other';

  @override
  String get payCash => 'Cash';

  @override
  String get payCreditCard => 'Credit Card';

  @override
  String get payDebitCard => 'Debit Card';

  @override
  String get payBank => 'Bank Account';

  @override
  String get payDigital => 'Digital Wallet';

  @override
  String get authRequired => 'Authentication Required';

  @override
  String get authDescription =>
      'Please authenticate to access the application.';

  @override
  String get retry => 'Try Again';

  @override
  String get tagline => 'Your Financial Freedom';

  @override
  String get selectPaymentMethodHint => 'Select or Type Payment Method';

  @override
  String get labelCategory => 'Category';

  @override
  String get payOther => 'Other';

  @override
  String get subscriptionName => 'Subscription Name';

  @override
  String get subscriptionNameHint => 'Ex: Netflix, Spotify';

  @override
  String get amount => 'Amount';

  @override
  String get dueDate => 'Due Date';

  @override
  String get recurringFrequency => 'Recurring Frequency';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get notes => 'Notes';

  @override
  String get notesHint => 'Any extra notes...';

  @override
  String get platformParams => 'Platform Name';

  @override
  String get platformParamsHint => 'Ex: Digital Platform';

  @override
  String get ok => 'OK';

  @override
  String get requiredField => 'Required field';
}
