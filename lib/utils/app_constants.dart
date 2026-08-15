class AppConstants {
  AppConstants._();

  // Application
  static const String appName = 'SmartInterestX';
  static const String appTagline = 'Smart Loan & Interest Management';

  // Transaction Types
  static const String transactionGiven = 'Given';
  static const String transactionTaken = 'Taken';

  // Contact Types
  static const String contactBorrower = 'Borrower';
  static const String contactLender = 'Lender';

  // Payment Modes
  static const String paymentUpi = 'UPI';
  static const String paymentBankTransfer = 'Bank Transfer';
  static const String paymentCash = 'Cash';
  static const String paymentOther = 'Other';

  // Transaction Status
  static const String statusActive = 'Active';
  static const String statusPartiallyPaid = 'Partially Paid';
  static const String statusSettled = 'Settled';
  static const String statusOverdue = 'Overdue';

  // Reminder Options
  static const int reminderOneDay = 1;
  static const int reminderThreeDays = 3;
  static const int reminderSevenDays = 7;

  // Database
  static const String databaseName = 'smart_interest_x.db';
  static const int databaseVersion = 1;

  // Database Tables
  static const String contactsTable = 'contacts';
  static const String transactionsTable = 'transactions';
  static const String paymentsTable = 'payments';

  // Date Format
  static const String dateFormat = 'dd MMM yyyy';
  static const String dateTimeFormat = 'dd MMM yyyy, hh:mm a';

  // Currency
  static const String currencySymbol = '₹';

  // Validation
  static const int minimumInterestRate = 0;
  static const int maximumInterestRate = 100;
}