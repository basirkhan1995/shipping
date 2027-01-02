// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get hello_world => 'Hi! You set up intl!';

  @override
  String get lightMode => 'Light';

  @override
  String get darkMode => 'Dark';

  @override
  String get systemMode => 'System';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get selectAll => 'Select all';

  @override
  String get selectYear => 'Select year';

  @override
  String get selectKeyword => 'Select';

  @override
  String get today => 'Today';

  @override
  String get selectDate => 'Select Date';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get lastweek => 'Last week';

  @override
  String get lastMonth => 'Last month';

  @override
  String get allTime => 'All time';

  @override
  String get thisYear => 'This year';

  @override
  String get lastYear => 'Last year';

  @override
  String get lastThreeMonth => 'Last 90 Days';

  @override
  String get thisMonth => 'This month';

  @override
  String get current => 'Current';

  @override
  String get loginTitle => 'Login';

  @override
  String get usrName => 'Username';

  @override
  String get usrPass => 'Password';

  @override
  String required(String name) {
    return '$name is required';
  }

  @override
  String get rememberMe => 'Remember me';

  @override
  String get logout => 'Logout';

  @override
  String get accessDenied => 'Access Denied';

  @override
  String get confirmLogout => 'Are you sure you want to logout?';

  @override
  String get settings => 'Settings';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get prescription => 'Prescription';

  @override
  String get medicine => 'Medicine';

  @override
  String get report => 'Report';

  @override
  String get organization => 'Organization';

  @override
  String get update => 'Update';

  @override
  String get create => 'Create';

  @override
  String get editMedicine => 'Edit Medicine';

  @override
  String get newMedicine => 'New Medicine';

  @override
  String get medicineName => 'Medicine name';

  @override
  String get unit => 'Unit';

  @override
  String get dosage => 'Dosage';

  @override
  String get brand => 'Brand';

  @override
  String get category => 'Category';

  @override
  String get selectCategory => 'Select category';

  @override
  String get successTitle => 'Success';

  @override
  String get failed => 'Failed';

  @override
  String get noStock => 'Out of stock';

  @override
  String get dispense => 'Dispense';

  @override
  String get stock => 'Stock';

  @override
  String get patient => 'Patient';

  @override
  String get regNo => 'Register No';

  @override
  String get patientName => 'Patient name';

  @override
  String get age => 'Age';

  @override
  String get days => 'Days';

  @override
  String get instruction => 'Instruction';

  @override
  String get qty => 'Qty';

  @override
  String get prescriptions => 'Prescriptions';

  @override
  String get noPrescriptionToday => 'No prescription for today';

  @override
  String get systemSettings => 'System';

  @override
  String get am => 'AM';

  @override
  String get pm => 'PM';

  @override
  String get emailOrUsername => 'Username or email';

  @override
  String get zaitoonTitle => 'Zaitoon';

  @override
  String get softwareCompany => 'Software company';

  @override
  String get welcomeBack => 'Welcome Back';

  @override
  String get signIn => 'Sign In';

  @override
  String get shippingManagement => 'Shipping Management';

  @override
  String get sign_in_subtitle => 'Please sign in to continue.';

  @override
  String get email => 'Email';

  @override
  String get show_password => 'Show';

  @override
  String get hide_password => 'Hide';

  @override
  String get invalid_email => 'Invalid email';

  @override
  String get password_min_length => 'At least 4 characters';

  @override
  String get fill_all_fields => 'Please fill in all fields.';

  @override
  String get dont_have_account => 'Don\'t have an account?';

  @override
  String get contact_admin => 'Contact admin';

  @override
  String copyright(Object year) {
    return '© $year Zaitoon Software Company';
  }

  @override
  String get shipping_management => 'Shipping Management';

  @override
  String get shipping_subtitle => 'Sign in to manage shipments and routes.';

  @override
  String get software_company => 'Software Company';

  @override
  String get finance => 'Finance';

  @override
  String get hr => 'HR';

  @override
  String get stakeholders => 'Stakeholders';

  @override
  String get transactions => 'Transactions';

  @override
  String get shipment => 'Shipments';

  @override
  String get settingsHint => 'Manage your settings';

  @override
  String get noInternet =>
      'No internet connection. Please check your connection.';

  @override
  String get timeOutMessage => 'The request timed out. Please try again.';

  @override
  String get requestCancelMessage => 'The request was cancelled.';

  @override
  String get badRequest => 'Bad request. Please check your input.';

  @override
  String get unAuthorized => 'You are not authorized. Please log in again.';

  @override
  String get forbidden => 'Access forbidden. You don\'t have permission.';

  @override
  String get url404 => 'The requested resource was not found.';

  @override
  String get notAllowedError => 'Method not allowed.';

  @override
  String get internalServerError =>
      'Internal server error. Please try again later.';

  @override
  String get serviceUnavailable =>
      'Service unavailable. Please try again later.';

  @override
  String get serverError => 'Server error';

  @override
  String get networkError => 'Network error. Please try again.';

  @override
  String get incorrectCredential => 'username or password is incorrect';

  @override
  String get delete => 'Delete';

  @override
  String get submit => 'Submit';

  @override
  String get crop => 'Crop';

  @override
  String get rate => 'Rate';

  @override
  String get currencyTitle => 'Currency';

  @override
  String get refresh => 'Refresh';

  @override
  String get newKeyword => 'New';

  @override
  String get fxRate => 'Exchange Rate';

  @override
  String get accountExistMsg => 'Account already exist, try another name.';

  @override
  String get operationFailedMsg => 'Operation failed, try again later';

  @override
  String get glDependingMsg =>
      'Account has already been link with transactions.';

  @override
  String get asset => 'Asset';

  @override
  String get liability => 'Liability';

  @override
  String get income => 'Income';

  @override
  String get expense => 'Expense';

  @override
  String get accountCategory => 'Account Category';

  @override
  String get all => 'All';

  @override
  String get noDataFound => 'No data found';

  @override
  String get accountNumber => 'Account number';

  @override
  String get accountName => 'Account name';

  @override
  String get edit => 'Edit';

  @override
  String get subCategory => 'Subcateogry';

  @override
  String get glAccount => 'GL Accounts';

  @override
  String get areYouSure => 'Are you sure?';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get overview => 'Overview';

  @override
  String get branchLimit => 'Branch Limit';

  @override
  String get amount => 'Amount';

  @override
  String get unlimited => 'Unlimited';

  @override
  String get branchName => 'Branch name';

  @override
  String get branchCode => 'Branch code';

  @override
  String get mobile1 => 'Mobile 1';

  @override
  String get zipCode => 'Zip code';

  @override
  String get country => 'Country';

  @override
  String get province => 'Province';

  @override
  String get address => 'Address';

  @override
  String get city => 'City';

  @override
  String get profile => 'Profile';

  @override
  String get branch => 'Branch';

  @override
  String get storage => 'Storage';

  @override
  String get successMsg => 'Operation was successful.';

  @override
  String get whatsApp => 'WhatsApp';

  @override
  String get baseCurrency => 'Base Currency';

  @override
  String get socialMedia => 'Social media';

  @override
  String get website => 'Website';

  @override
  String get facebook => 'Facebook';

  @override
  String get instagram => 'Instagram';

  @override
  String get location => 'Location';

  @override
  String get details => 'Details';

  @override
  String get status => 'Status';

  @override
  String get active => 'Active';

  @override
  String get inactive => 'Inactive';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get comDetails => 'Company details';

  @override
  String get addressHint => 'Manage your company address';

  @override
  String get socialMediaHint => 'Manage Social Profiles';

  @override
  String get companyDetailsHint => 'Manage company details';

  @override
  String get companyLicence => 'Company Licence';

  @override
  String get payableDue => 'Payable due';

  @override
  String get receivableDue => 'Receiveable due';

  @override
  String get dueType => 'Due type';

  @override
  String get filterByStatus => 'Filter by status';

  @override
  String get reminders => 'Reminders';

  @override
  String get dueDate => 'Due date';

  @override
  String get accounts => 'Accounts';

  @override
  String get accNameOrNumber => 'Account Name or Number';

  @override
  String get amountGreaterZero => 'Amount must greater than zero';

  @override
  String get account => 'Account';

  @override
  String get dueToday => 'Due today';

  @override
  String get dueTomorrow => 'Due tomorrow';

  @override
  String get day => 'Day';

  @override
  String get overdueBy => 'Overdue by';

  @override
  String get overdueByOne => 'Overdue by one day';

  @override
  String get noReminder => 'No reminder';

  @override
  String get done => 'Done';

  @override
  String get aboat => 'About';

  @override
  String get company => 'Company';

  @override
  String get backup => 'Backup';

  @override
  String get generalSettings => 'General';

  @override
  String get fiscalYear => 'End of year';

  @override
  String get payroll => 'Payroll';

  @override
  String get manageFinance => 'Manage Company Finances';

  @override
  String get profitAndLoss => 'Profit & Loss';

  @override
  String get eoyClosing => 'Close Fiscal Year';

  @override
  String get summary => 'Financial Summary';

  @override
  String get noPandLMessage => 'No Profit & Loss';

  @override
  String get proceed => 'Proceed';

  @override
  String get retainedEarnings => 'Retained Earnings';

  @override
  String get remark => 'Remark';

  @override
  String get debit => 'Debit';

  @override
  String get credit => 'Credit';

  @override
  String get total => 'Total';

  @override
  String get attention => 'Attention';

  @override
  String get plMessage =>
      'Close Profit & Loss and transfer the balance to Retained Earnings?';

  @override
  String get goodMorning => 'Good Morning';

  @override
  String get profileOverview => 'Profile Overview';

  @override
  String get search => 'Search';

  @override
  String get narration => 'Narration';

  @override
  String get date => 'Date';

  @override
  String get reference => 'Reference';

  @override
  String get type => 'Type';

  @override
  String get maker => 'Maker';

  @override
  String get cashDeposit => 'Cash Receipt';

  @override
  String get cashWithdraw => 'Cash Payment';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get noTransaction => 'No transactions';

  @override
  String get noTransactionMsg => 'There are no transactions to display';

  @override
  String get dateRange => 'Date range';

  @override
  String get branches => 'Branches';

  @override
  String get branchLimitHint => 'Auto transactions allowance of branch';

  @override
  String get fxTransaction => 'Exchange';

  @override
  String get bulkTransaction => 'Bulk Transfer';

  @override
  String get pending => 'Pending';

  @override
  String get authorized => 'Authorized';

  @override
  String get reversed => 'Reversed';

  @override
  String get deleted => 'Deleted';

  @override
  String get glDebit => 'GL Debit';

  @override
  String get glCredit => 'GL Credit';

  @override
  String get exchange => 'Exchange';

  @override
  String get fundTransfer => 'Fund Transfer';

  @override
  String get journal => 'Fund Transfer & Exchange';

  @override
  String get cashFlow => 'Cash flow';

  @override
  String get tryAgain => 'Try again';

  @override
  String get newTransaction => 'New Transaction';

  @override
  String get noPermission => 'No Permission';

  @override
  String get selected => 'Selected';

  @override
  String selectedCount(int count) {
    return 'Selected · $count';
  }

  @override
  String get addRow => 'Add Row';

  @override
  String get diff => 'Diff';

  @override
  String get bulkTransfer => 'Bulk Transfer';

  @override
  String get editBulkTransfer => 'Edit Bulk Transfer';

  @override
  String get authorize => 'Authorize';

  @override
  String get reverse => 'Reverse';

  @override
  String get print => 'Print';

  @override
  String get unauthorize => 'Unauthorize';

  @override
  String get setReminder => 'Set reminder';

  @override
  String get sameAccount => 'Same account transfer is not allowed.';

  @override
  String get currencyMismatch =>
      'Currency doesn\'t match, both must same currency';

  @override
  String get debitAccount => 'Debit Account';

  @override
  String get creditAccount => 'Credit Account';

  @override
  String get balance => 'Balance';

  @override
  String get blocked => 'Blocked';

  @override
  String get newFundTransfer => 'New Fund Transfer';

  @override
  String get sameCurrencyForExchange =>
      'Debit and credit currencies must differ.';

  @override
  String get recentTransactions => 'Recent Transactions';

  @override
  String get gender => 'Gender';

  @override
  String get dob => 'Date of birth';

  @override
  String get nationalId => 'National ID';

  @override
  String get debitor => 'Debitor';

  @override
  String get creditor => 'Creditor';

  @override
  String get noBalance => 'No Balance';

  @override
  String get statement => 'Statement';

  @override
  String get addAccount => 'Add Account';

  @override
  String get accountLimit => 'Account Limit';

  @override
  String get accountStatus => 'Account Status';

  @override
  String get accountActiveMsg => 'Account is available for transactions';

  @override
  String get accountBlockMsg => 'Account is blocked for transactions.';

  @override
  String get ccyChangeWarnings =>
      'Currency cannot be changed if the account has recorded transactions.';

  @override
  String get permissions => 'Permissions';

  @override
  String get userProfile => 'User Profile';

  @override
  String get password8Char => 'Password must be at least 8 characters';

  @override
  String get passwordUpperCase =>
      'Password must contain at least one uppercase letter';

  @override
  String get passwordLowerCase =>
      'Password must contain at least one lowercase letter';

  @override
  String get passwordWithDigit => 'Password must contain at least one digit';

  @override
  String get passwordWithSpecialChar =>
      'Password must contain at least one special character';

  @override
  String get usernameMinLength => 'Username must be at least 4 characters';

  @override
  String get usernameNoStartDigit => 'Username cannot start with a number';

  @override
  String get usernameInvalidChars =>
      'Username can only contain letters, numbers, . or _';

  @override
  String get usernameNoSpaces => 'Username cannot contain spaces';

  @override
  String get changePassowrd => 'Change Password';

  @override
  String get oldPassword => 'Old Passwor';

  @override
  String get newPassword => 'New Password';

  @override
  String get confirmPassword => 'Re-enter password';

  @override
  String get passwordNotMatch => 'Passwords don\'t match.';

  @override
  String get users => 'Users';

  @override
  String get attendance => 'Attendance';

  @override
  String get employees => 'Employees';

  @override
  String get hrTitle => 'Human Resources Management';

  @override
  String get emailExists => 'Email already exists, try another';

  @override
  String get usernameExists => 'Username already exists, try another';

  @override
  String get addUser => 'Add User';

  @override
  String get userOwner => 'User owner';

  @override
  String get editRole => 'Edit Role';

  @override
  String get addRole => 'Add Role';

  @override
  String get roleName => 'Role name';

  @override
  String get userRole => 'User Role';

  @override
  String get errorTitle => 'Error';

  @override
  String get retry => 'Retry';

  @override
  String get forceChangePassword => 'Change Password after login';

  @override
  String get forceEmailVerification => 'Email Verification';

  @override
  String get view => 'View';

  @override
  String get editUser => 'Edit User';

  @override
  String get block => 'Block';

  @override
  String get unblock => 'Activate';

  @override
  String get transport => 'Transport';

  @override
  String get inventory => 'Inventory';

  @override
  String get reports => 'Reports';

  @override
  String get actions => 'Actions';

  @override
  String get roleActions => 'Role Actions';

  @override
  String get grantAll => 'Grant All';

  @override
  String get revokeAll => 'Revoke All';

  @override
  String get restoreDefault => 'Restore Default';

  @override
  String get counts => 'Counts';

  @override
  String get exchangeRateGraph => 'Exchange Rate Graph';

  @override
  String get dailyTransactionsGraph => 'Daily Transactions Graph';

  @override
  String get dailyTransactionTotals => 'Daily Transaction Totals';

  @override
  String get digitalClock => 'Digital Clock';

  @override
  String get exchangeRates => 'Exchange Rates';

  @override
  String get profitLossGraph => 'Profit Loss Graph';

  @override
  String get reminderNotifications => 'Reminder Notifications';

  @override
  String get currencyTab => 'Currency Tab';

  @override
  String get currency => 'Currency';

  @override
  String get glAccounts => 'GL Accounts';

  @override
  String get allTransactions => 'All Transactions';

  @override
  String get authorizedTransaction => 'Authorized Transaction';

  @override
  String get pendingTransaction => 'Pending Transaction';

  @override
  String get incomeEntry => 'Income Entry';

  @override
  String get expenseEntry => 'Expense Entry';

  @override
  String get ftSingleAccount => 'FT Single Account';

  @override
  String get ftMultiAccount => 'FT Multi Account';

  @override
  String get fxTransactions => 'FX Transactions';

  @override
  String get individuals => 'Individuals';

  @override
  String get allUsers => 'All Users';

  @override
  String get userLog => 'User Log';

  @override
  String get shipping => 'Shipping';

  @override
  String get drivers => 'Drivers';

  @override
  String get vehicles => 'Vehicles';

  @override
  String get ordersTab => 'Orders Tab';

  @override
  String get estimateTab => 'Estimate Tab';

  @override
  String get goodsShiftTab => 'Goods Shift Tab';

  @override
  String get adjustmentTab => 'Adjustment Tab';

  @override
  String get purchase => 'Purchase';

  @override
  String get sale => 'Sale';

  @override
  String get estimate => 'Estimate';

  @override
  String get goodsShift => 'Goods Shift';

  @override
  String get adjustment => 'Adjustment';

  @override
  String get findInvoice => 'Find Invoice';

  @override
  String get generalTab => 'General Tab';

  @override
  String get passwordChange => 'Password Change';

  @override
  String get rolesAndPermissions => 'Roles and Permissions';

  @override
  String get companyTab => 'Company Tab';

  @override
  String get transactionType => 'Transaction Type';

  @override
  String get products => 'Products';

  @override
  String get about => 'About';

  @override
  String get accountStatementSingleDate => 'Account Statement Single Date';

  @override
  String get glStatementSingleDate => 'GL Statement Single Date';

  @override
  String get glStatementPeriodicDate => 'GL Statement Periodic Date';

  @override
  String get creditors => 'Creditors';

  @override
  String get debtors => 'Debtors';

  @override
  String get stockAvailability => 'Stock Availability';

  @override
  String get productMovement => 'Product Movement';

  @override
  String get purchaseInvoices => 'Purchase Invoices';

  @override
  String get saleInvoices => 'Sale Invoices';

  @override
  String get allInvoices => 'All Invoices';

  @override
  String get cashBalanceAllBranch => 'Cash Balance All Branch';

  @override
  String get cashBalanceSingleBranch => 'Cash Balance Single Branch';

  @override
  String get trialBalance => 'Trial Balance';

  @override
  String get transactionDetails => 'Transaction Details';

  @override
  String get transactionsReport => 'Transactions Report';

  @override
  String get allBalances => 'All Balances';

  @override
  String get userRoleAndPermission => 'User Role and Permission';

  @override
  String get stakeholderAccount => 'Stakeholder Account';

  @override
  String get currencies => 'Currencies';

  @override
  String get balanceSheet => 'Balance Sheet';

  @override
  String get read => 'Read';

  @override
  String get language => 'Language';

  @override
  String get printers => 'Printers';

  @override
  String get portrait => 'Portrait';

  @override
  String get landscape => 'Landscape';

  @override
  String get orientation => 'Orientation';

  @override
  String get paper => 'Paper';

  @override
  String get printPreview => 'Print Preview';

  @override
  String get copies => 'Copies';

  @override
  String get share => 'Share';

  @override
  String get fromDate => 'From date';

  @override
  String get toDate => 'To date';

  @override
  String get currentBalance => 'Current Balance';

  @override
  String get availableBalance => 'Available Balance';

  @override
  String get accountStatement => 'Account Statement';

  @override
  String get copied => 'Copied';

  @override
  String get copyClipboard => 'Copy clipboard';

  @override
  String get typeMessageHere => 'Type message here';

  @override
  String get signatory => 'Signatory';

  @override
  String get dearCustomer => 'Dear Customer';

  @override
  String get regardsTitle => 'Regards,';

  @override
  String get balanceMessageShare => 'Please find your balance here';

  @override
  String get accountPosition => 'Account Position';

  @override
  String get yes => 'Yes';

  @override
  String get glStatement => 'GL Statement';

  @override
  String get assets => 'ASSETS';

  @override
  String get liabilitiesEquity => 'LIABILITIES AND EQUITY';

  @override
  String get currentAssets => 'Current Assets';

  @override
  String get fixedAssets => 'Fixed Assets';

  @override
  String get intangibleAssets => 'Intangible Assets';

  @override
  String get currentLiabilities => 'Current Liabilities';

  @override
  String get ownerEquity => 'Owner\'s Equity';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get totalAssets => 'TOTAL ASSETS';

  @override
  String get totalLiabilitiesEquity => 'TOTAL LIABILITIES & EQUITY';

  @override
  String get totalTitle => 'Total';

  @override
  String get currentYear => 'Current Year';

  @override
  String get noData => 'No data available';

  @override
  String get totalCredit => 'Total Credit';

  @override
  String get totalDebit => 'Total Debit';

  @override
  String get difference => 'Difference';

  @override
  String get actualBalance => 'Actual Balance';

  @override
  String get outOfBalance => 'Out of balance';

  @override
  String get authorizer => 'Authorizer';

  @override
  String get cashBalance => 'Cash Balance';

  @override
  String get branchId => 'Branch ID';

  @override
  String get currencyBalances => 'Currency Balances';

  @override
  String get openingBalance => 'Opening Balance';

  @override
  String get closingBalance => 'Closing Balance';

  @override
  String get systemEquivalent => 'System Equivalent';

  @override
  String get grandTotal => 'Grand Total';

  @override
  String get grandTotalCashFlow => 'Grand Total Cash flow';

  @override
  String get incomeStatement => 'Income Statement';

  @override
  String get totalIncome => 'Total Income';

  @override
  String get totalExpense => 'Total Expense';

  @override
  String get applyFilter => 'Apply Filter';

  @override
  String get expenses => 'Expenses';

  @override
  String get profit => 'Profit';

  @override
  String get loss => 'Loss';

  @override
  String get financialPeriod => 'Financial Period';

  @override
  String get loading => 'Loading...';

  @override
  String get searchAccounts => 'Search accounts';

  @override
  String get balanceFilter => 'Balance Filter';

  @override
  String get filters => 'Filters';

  @override
  String get apply => 'Apply';

  @override
  String get databaseBackup => 'Database Backup';

  @override
  String get browse => 'Browse';

  @override
  String get recentBackup => 'Recent Backup';

  @override
  String get restoreBackup => 'Restore backup';

  @override
  String get renameTitle => 'Rename';

  @override
  String get openInExplorer => 'Open in folder';

  @override
  String get restoreComplete => 'Restore Completed';

  @override
  String get restoreSuccessMsg => 'Database has been successfully restored.';

  @override
  String get downloadBackup => 'Download Backup';

  @override
  String get downloadBackupMsg => 'Keep your data safe & prevent data loss.';

  @override
  String get creatingBackupMsg => 'Backing up data before restore...';

  @override
  String get saving => 'Saving…';

  @override
  String get updating => 'Updating…';

  @override
  String get authorizing => 'Authorizing…';

  @override
  String get reversing => 'Reversing...';

  @override
  String get unauthorizing => 'Unauthorizing...';

  @override
  String get deleting => 'Deleting...';

  @override
  String get addStakeholder => 'Add Stakeholder';

  @override
  String get searchStakeholders => 'Search Stakeholders';

  @override
  String get stakeholderHint =>
      'Manage people and organizations involved in your business';

  @override
  String get employeeHint => 'View and manage all employees';

  @override
  String get searchEmployees => 'Search Employees';

  @override
  String get addEmployee => 'Add Employee';

  @override
  String get department => 'Department';

  @override
  String get executiveManagement => 'Executive Management';

  @override
  String get operation => 'Operations';

  @override
  String get it => 'Information Technology';

  @override
  String get audit => 'Audit';

  @override
  String get procurement => 'Procurement';

  @override
  String get marketing => 'Marketing';

  @override
  String get sales => 'Sales';

  @override
  String get customerService => 'Customer Service';

  @override
  String get legal => 'Legal';

  @override
  String get daily => 'Daily';

  @override
  String get monthly => 'Monthly';

  @override
  String get paymentMethod => 'Payment Method';

  @override
  String get hourly => 'Hourly';

  @override
  String get salaryBased => 'Salary Based';

  @override
  String get editEmployee => 'Edit Employee';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get phone => 'Phone';

  @override
  String get position => 'Position';

  @override
  String get salaryAccount => 'Salary account';

  @override
  String get salary => 'Salary';

  @override
  String get hireDate => 'Hire date';

  @override
  String get endDate => 'End date';

  @override
  String get taxInfo => 'Tax info (TIN)';

  @override
  String get fingerprint => 'Fingerprint';

  @override
  String get alreadyEmployed => 'This person is already employed';

  @override
  String get fieldsRequired => 'Please fill all required fields';

  @override
  String get fieldRequired => 'Please fill all required fields';

  @override
  String get salaryMustBeNumber => 'Salary must be a valid number';

  @override
  String get usersHint =>
      'Manage user accounts, roles, and access permissions.';

  @override
  String get ccyName => 'Name';

  @override
  String get code => 'Code';

  @override
  String get allCurrencies => 'All Currencies';

  @override
  String get localName => 'Local name';

  @override
  String get symbol => 'Symbol';

  @override
  String get flag => 'Flag';

  @override
  String get transactionHint =>
      'View and manage all your financial transactions';

  @override
  String get accountDetails => 'Account Details';

  @override
  String get inTitle => 'IN';

  @override
  String get outTitle => 'OUT';

  @override
  String get systemDate => 'System Date';

  @override
  String get gregorian => 'Gregorian';

  @override
  String get shamsi => 'Hijri Shamsi';

  @override
  String get theme => 'Theme';

  @override
  String get financialReports => 'Financial Reports';

  @override
  String get accountStatementHint =>
      'Ledger activity for a single account with running balance.';

  @override
  String get glStatementHint =>
      'General ledger activity and balances for a chosen account.';

  @override
  String get balanceSheetHint =>
      'Assets, liabilities and equity as of a chosen date.';

  @override
  String get trialBalanceHint =>
      'Debit and credit totals with automatic balance check.';

  @override
  String get transactionDetailsHint =>
      'Look up any transaction by its reference number.';

  @override
  String get cashBalanceHint => 'Cash position for the current branch.';

  @override
  String get treasuryHint => 'Cash position across all branches.';

  @override
  String get profitAndLossHint => 'Income & expense statement.';

  @override
  String get receivables => 'Receivables';

  @override
  String get receivablesHint =>
      'Accounts where customers owe money to the business.';

  @override
  String get payables => 'Payables';

  @override
  String get payablesHint =>
      'Accounts where the business owes money to suppliers.';

  @override
  String get allBalancesHint => 'All accounts balances report.';

  @override
  String get allTransactionsHint => 'All transactions records.';

  @override
  String get userLogHint => 'Users activities & logs.';

  @override
  String get attendanceHint => 'Present & Absent records.';

  @override
  String get transportCargo => 'Transport & Cargo';

  @override
  String get shipments => 'Shipments';

  @override
  String get shipmentsHint => 'List of Containers imported.';

  @override
  String get shipmentInvoice => 'Shipment Invoice';

  @override
  String get shipmentInvoiceHint =>
      'PDF or EXCEL Invoice for customer out of containers.';

  @override
  String get reportHint => 'Choose a report to view.';

  @override
  String get authorizationMakerOnly =>
      'Only the maker of this transaction can unauthorize or reverse it.';

  @override
  String get authorizationInvalidState =>
      'This transaction is not in the right state to be authorized.';

  @override
  String get authorizationPending => 'This transaction is already pending.';

  @override
  String get authorizationFailedProcess =>
      'The transaction could not be processed.';

  @override
  String get authorizationFailed => 'Authorization failed.';

  @override
  String get newExchange => 'New Exchange';

  @override
  String get atLeastTwoRow =>
      'Add at least two rows — one debit and one credit — with the same total.';

  @override
  String get totalDebitEqualCredit => 'Total debit must equal total credit.';

  @override
  String get rowsSameCcy =>
      'Rows use different currencies. Pick one currency for all rows.';

  @override
  String get fileInfo => 'File Info';

  @override
  String get profilePhoto => 'Profile Photo';

  @override
  String get editProfileHint =>
      'Update your name, phone, email, date of birth and address.';

  @override
  String get changePasswordHint =>
      'Change the password used to sign in to your account.';

  @override
  String get profilePhotoHint => 'Update your profile photo';

  @override
  String get uploading => 'Uploading...';

  @override
  String get transfer => 'Money Transfer';

  @override
  String get completed => 'Completed';

  @override
  String get confirm => 'Confirm';

  @override
  String get orders => 'Orders';

  @override
  String get orderSubtitle => 'Manage purchase & sale';

  @override
  String get party => 'Party';

  @override
  String get invoiceType => 'Invoice';

  @override
  String get totalInvoice => 'Total Invoice';

  @override
  String get deselectAll => 'Deselect All';

  @override
  String get newSale => 'New Sale';

  @override
  String get newPurchase => 'New Purchase';

  @override
  String get goodShift => 'Goods Shift';

  @override
  String get productName => 'Product name';

  @override
  String get batchTitle => 'Batch';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get searchProducts => 'Search Products';

  @override
  String get pricing => 'Prices';

  @override
  String get avgPrice => 'Average';

  @override
  String get recentPrice => 'Recent';

  @override
  String get sellPrice => 'Sell Price';

  @override
  String get landedCost => 'Landed Cost';

  @override
  String get productDetails => 'Details';

  @override
  String get available => 'Available';

  @override
  String get productCode => 'Product Code';

  @override
  String get madeIn => 'Made in';

  @override
  String get totalItems => 'Total Items';

  @override
  String get productImages => 'Images';

  @override
  String get nameAndDescriptions => 'Name & Descriptions';

  @override
  String get newProduct => 'New Product';

  @override
  String get productAlreadyExist => 'Product already exists.';

  @override
  String get stockPaper => 'Stock Paper';

  @override
  String get saleEntry => 'Sale Entry';

  @override
  String get customers => 'Customers';

  @override
  String get paymentSummary => 'Payment Summary';

  @override
  String get newBalance => 'New Balance';

  @override
  String get cash => 'Cash';

  @override
  String get cashPayment => 'Cash Payment';

  @override
  String get cashAmount => 'Cash Amount';

  @override
  String get fullCashPayment => 'Full Cash Payment';

  @override
  String get payment => 'Payment';

  @override
  String get selectAccount => 'Select Account';

  @override
  String get discount => 'Discount';

  @override
  String get addItem => 'Add Item';

  @override
  String get selectCustomer => 'Please select a customer';

  @override
  String get invalidCashAmount => 'Invalid cash payment amount';

  @override
  String get selectCreditAccountMsg => 'Please select a credit account';

  @override
  String get addItemMsg => 'Please add at least one item';

  @override
  String get addProductMsg => 'Please select a product for all items';

  @override
  String get addValidPrice => 'Please enter a valid sale price';

  @override
  String get addValidQty => 'Please enter a valid quantity';

  @override
  String get notEnoughMsg => 'Not enough stock:';

  @override
  String get overLimitMessage => 'Transaction amount exceeds the allowed limit';

  @override
  String get accountBlockedMessage => 'The account is blocked';

  @override
  String get invoiceSummary => 'Invoice Summary';

  @override
  String get subtotal => 'Subtotal';

  @override
  String get itemDiscounts => 'Item Discounts';

  @override
  String get afterItemDiscount => 'After Item Discount';

  @override
  String get generalDiscount => 'General Discount';

  @override
  String get extraCharges => 'Extra Charges';

  @override
  String get accountInformation => 'Account Information';

  @override
  String get amountAddedToAr => 'Receivable amount';

  @override
  String get localAmount => 'Local Amount';

  @override
  String get addAgain => 'Add Again';

  @override
  String get duplicateEntry => 'Duplicate Entry';

  @override
  String get combinedPayment => 'Combined Payment';

  @override
  String get orderSummary => 'Order Summary';

  @override
  String get applyDiscount => 'Apply Discount';

  @override
  String get mixTitle => 'AR & Cash';

  @override
  String get totalQty => 'Total QTY';

  @override
  String get grade => 'Grade';

  @override
  String get model => 'Model';

  @override
  String get basicInformation => 'Basic Information';

  @override
  String get addNewProduct => 'Add New Producd';

  @override
  String get supplier => 'Supplier';

  @override
  String get purchaseEntry => 'Purchase Entry';

  @override
  String get invoiceNumber => 'Invoice No';

  @override
  String get payableAmount => 'Payable Amount';

  @override
  String get accountPayable => 'Account Payable';

  @override
  String get excelTitle => 'EXCEL';

  @override
  String get manageProducts => 'Manage your products';

  @override
  String get importComplete => 'Import has been successfully completed.';

  @override
  String get inserted => 'Inserted';

  @override
  String get skipped => 'Skipped';

  @override
  String get errored => 'Errored';

  @override
  String get productCategory => 'Product Categories';

  @override
  String get invoiceBatch => 'Invoice Batch';

  @override
  String get invoiceBatchHint => 'Active batch in invoices';

  @override
  String get invoiceSettings => 'Invoice Settings';

  @override
  String get invoiceProfitHint =>
      'Enable profit & loss widget inside the sale invoice';

  @override
  String get inventoryHint =>
      'Enable stock to access purchase, sale invoices & goods shifting';

  @override
  String get stockReport => 'Stock';

  @override
  String get stockInOut => 'IN | OUT';

  @override
  String get stockActions => 'Stock Actions';

  @override
  String get fromStorage => 'From Storage';

  @override
  String get toStorage => 'To Storage';

  @override
  String get totalIn => 'Total IN';

  @override
  String get totalOut => 'Total OUT';

  @override
  String get stockBalance => 'Stock Balance';

  @override
  String get inAndOut => 'IN | OUT';

  @override
  String get movement => 'Movement';

  @override
  String get stockRecord => 'Stock Record';

  @override
  String get noProductSelectedTitle => 'No product';

  @override
  String get noProductSelectedMsg => 'No product is selected to report';

  @override
  String get invoice => 'Invoice';

  @override
  String get orderId => 'Order ID';

  @override
  String get clear => 'Clear';

  @override
  String get allProducts => 'All Products';

  @override
  String get mostSold => 'Most Sold';

  @override
  String get lessSold => 'Least Sold';

  @override
  String get notSold => 'Not Sold';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get lowStock => 'Low stock';

  @override
  String get marketValue => 'Markel Value';

  @override
  String get shippingAndTransfer => 'Shipping & Money Transfer';

  @override
  String get shippingHint =>
      'Manage shipments, track deliveries, and monitor shipping operations.';

  @override
  String get moneyTransferHint =>
      'Send, receive, and manage money transfers securely.';

  @override
  String get noPermissionMessage =>
      'You don\'t have permission to access this feature.';

  @override
  String get lock => 'Lock';

  @override
  String get unlock => 'Unlock';

  @override
  String get lockVerifyTitle => 'Verification';

  @override
  String get lockVerifyLockTitle => 'Lock';

  @override
  String get lockVerifyUnlockTitle => 'Unlock';

  @override
  String get lockVerifyLockExplanation =>
      'Locking will hide this stakeholder\'s financial data from all users until an admin unlocks it.';

  @override
  String get lockVerifyUnlockExplanation =>
      'Enter your admin password to unlock this stakeholder.';

  @override
  String get lockVerifyVerifyExplanation =>
      'This stakeholder is locked. Enter your admin password to view it.';

  @override
  String get lockVerifyLockAction => 'Lock';

  @override
  String get lockVerifyUnlockAction => 'Unlock';

  @override
  String get lockVerifyContinueAction => 'Continue';

  @override
  String get lockVerifyCancel => 'Cancel';

  @override
  String get lockVerifyPasswordLabel => 'Admin password';

  @override
  String get lockVerifyPasswordHint => 'Enter your password';

  @override
  String get lockVerifySignedInAs => 'Signed in as';

  @override
  String get lockVerifyVerifiedTitle => 'Verified';

  @override
  String get lockVerifyVerifiedSubtitle => 'Access granted';

  @override
  String get lockVerifyRelockingIn => 'Re-locking in';

  @override
  String get lockVerifyRequired => 'Required';

  @override
  String get lockVerifyFailed => 'Verification failed';

  @override
  String get lockVerifyWrongPassword => 'Wrong password';

  @override
  String get lockedBalancesNotice =>
      'Balances are hidden. Ask an admin to unlock this profile.';

  @override
  String get lockVerifyDeniedWrongPassword => 'Invalid username or password.';

  @override
  String get lockVerifyDeniedWrongRole =>
      'Your role is not allowed to modify stakeholder locks.';

  @override
  String get lockVerifyDeniedServerError =>
      'Verification failed. Please try again.';

  @override
  String get lockVerifyDeniedNetwork =>
      'Network error. Please check your connection.';

  @override
  String get lockVerifyDeniedMissingUser =>
      'You must be signed in to perform this action.';

  @override
  String get lockVerifyDeniedPasswordRequired => 'Please enter your password.';

  @override
  String get perCode => 'Code';

  @override
  String get editStakeholder => 'Edit Stakeholder';

  @override
  String get personal => 'Personal';

  @override
  String get proColor => 'Product Color';

  @override
  String get minimumStock => 'Minimum Stock';

  @override
  String get moreDetails => 'More Details';

  @override
  String get noBatch => 'No Batch Available';

  @override
  String get dateFilter => 'Date filter';

  @override
  String get txnStatus => 'Txn Status';

  @override
  String get txnType => 'Txn Type';

  @override
  String get productCatHint => 'Manage product categories';

  @override
  String get termsAndConditions => 'Terms & Conditions';

  @override
  String get termsAndConditonsHint =>
      'Enable terms and conditions in sale invoices print';

  @override
  String get logoPrint => 'Logo Print';

  @override
  String get textTermsAndConditionsHint =>
      'Leave empty to use the default terms';

  @override
  String get customTermsHint =>
      'Shown instead of the default terms when filled.';

  @override
  String get resetToDefault => 'Reset';

  @override
  String get logoPrintHint => 'Show logo in invoice & statement print';

  @override
  String get productMovementHint => 'Products In & Out reports';

  @override
  String get stockBalanceHint =>
      'Stock balance to report products in all inventories';

  @override
  String get saleInvoiceReportHint => 'Sale Invoices report';

  @override
  String get purchaseInvoiceReportHint => 'Purchase invoices report';

  @override
  String get watermark => 'Watermark';

  @override
  String get no => 'No';

  @override
  String get avgPurchasePrice => 'Average Purchased';

  @override
  String get recentPurchasePrice => 'Recent Purchased';

  @override
  String get productId => 'Pro ID';

  @override
  String get customer => 'Customer';

  @override
  String get recentSales => 'Recent Sales';

  @override
  String get invoices => 'Invoices';

  @override
  String get goodEvening => 'Good Evening';

  @override
  String get goodAfternoon => 'Good Afternoon';

  @override
  String get goodNight => 'Good Night';

  @override
  String get totalSales => 'Total Sales';

  @override
  String get totalPurchase => 'Total Purchase';

  @override
  String get invoiceNo => 'Invoice';

  @override
  String get saleInvoice => 'Sale Invoice';

  @override
  String get purchaseInvoice => 'Purchase Invioce';

  @override
  String get usd => 'USD';

  @override
  String get afn => 'AFN';

  @override
  String get yen => 'YEN';

  @override
  String get batchCode => 'Batch No';

  @override
  String get cogs => 'COGS';

  @override
  String get productStock => 'Stock';

  @override
  String get purchasePrice => 'Purchase Price';

  @override
  String get batchPurPrice => 'Batch Purchased';

  @override
  String get item => 'Item';

  @override
  String get warning => 'Warning';

  @override
  String get info => 'Info';

  @override
  String get loadingDate => 'Loading Date';

  @override
  String get containerNo => 'Container No.';

  @override
  String get sequence => 'Sequence';

  @override
  String get port => 'Port';

  @override
  String get totalRent => 'Total Rent';

  @override
  String get items => 'Items';

  @override
  String get customerAndAccount => 'Customer | Account';

  @override
  String get cbm => 'CBM';

  @override
  String get weight => 'Weight';

  @override
  String get weightAvg => 'Weight AVG';

  @override
  String get cbmRate => 'Rate/CBM';

  @override
  String get weightRate => 'Rate/KG';

  @override
  String get extra => 'Extra';

  @override
  String get entryUpdated => 'Entry/Updated';

  @override
  String get description => 'Description';

  @override
  String get unloadingDate => 'Unloading Date';

  @override
  String get editContainer => 'Edit Container';

  @override
  String get addContainer => 'Add Container';

  @override
  String get addItemDescription => 'Add Item';

  @override
  String get seq => 'Seq';

  @override
  String get rent => 'Rent';

  @override
  String get partial => 'Partial';

  @override
  String get delivered => 'Delivered';

  @override
  String get totalShipmentRent => 'Total Shipment Rent';

  @override
  String get notDeliveredYet => 'Not Delivered';

  @override
  String get totalItemsTitle => 'Total Items';

  @override
  String get editItem => 'Edit Item';

  @override
  String get deleteItem => 'Delete item';

  @override
  String get shipmentHint => 'Containers & Shipment Management';

  @override
  String get addShipment => 'Add Shipment';

  @override
  String get shipped => 'Shipped';

  @override
  String get markAsPending => 'Mark as Pending';

  @override
  String get markAsDelivered => 'Mark as Delivered';

  @override
  String get itemDescription => 'Item Description';

  @override
  String get entryDate => 'Entry Date';

  @override
  String get noItems => 'Items';

  @override
  String get revenue => 'Revenue';

  @override
  String get shippingPrintHint =>
      'Choose a customer and container/seq, then press PDF / PRINT.';

  @override
  String get printPdf => 'PRINT | PDF';

  @override
  String get copyPath => 'Copy path';

  @override
  String get ok => 'Ok';

  @override
  String get allInviocePrint => 'Generate All Invoices';

  @override
  String get printSingleInvioce => 'Print Invoice';

  @override
  String fileSaved(Object file) {
    return 'File saved: $file';
  }

  @override
  String exportFailed(Object error) {
    return 'Export failed: $error';
  }

  @override
  String itemStatusUpdated(Object status) {
    return 'Item status updated to $status';
  }

  @override
  String failedUpdateItemStatus(Object error) {
    return 'Failed to update item status: $error';
  }

  @override
  String get itemAdded => 'Item added';

  @override
  String reloadFailed(Object error) {
    return 'Reload failed: $error';
  }

  @override
  String get overLimitAdd => 'Account has reached its debit limit.';

  @override
  String get blockedAdd => 'This account is blocked. The item was not added.';

  @override
  String operationFailed(Object error) {
    return 'Operation failed: $error';
  }

  @override
  String failedAddItem(Object error) {
    return 'Failed to add item: $error';
  }

  @override
  String get itemUpdated => 'Item updated';

  @override
  String get overLimitUpdate => 'Account has reached its debit limit.';

  @override
  String get blockedUpdate =>
      'This account is blocked. The item was not updated.';

  @override
  String failedUpdateItem(Object error) {
    return 'Failed to update item: $error';
  }

  @override
  String get itemDeleted => 'Item deleted';

  @override
  String failedDeleteItem(Object error) {
    return 'Failed to delete item: $error';
  }

  @override
  String get accountRequired => 'Account is required';

  @override
  String get itemDescriptionRequired => 'Item description is required';

  @override
  String get qtyMustBeGreaterThanZero => 'Qty must be greater than 0';

  @override
  String get onlyOneRateAllowed =>
      'Only one rate is allowed — pick either Rate/CBM or Rate/kg';

  @override
  String get failedSaveItem => 'Failed to save item. Please try again.';

  @override
  String unexpectedError(Object error) {
    return 'Unexpected error: $error';
  }

  @override
  String get disabledRateKgSet => 'Disabled (Rate/kg is set)';

  @override
  String get disabledRateCbmSet => 'Disabled (Rate/CBM is set)';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get printContainer => 'Print Container';

  @override
  String get goodsReceipt => 'Goods Receipt';

  @override
  String get referralCode => 'Referral Code';

  @override
  String get qtyPcs => 'QTY/PCS';

  @override
  String get totalWeight => 'Total Weight';

  @override
  String get length => 'L (cm)';

  @override
  String get width => 'W (cm)';

  @override
  String get height => 'H (cm)';

  @override
  String get itemName => 'Item name';

  @override
  String get pcs => 'Pcs';

  @override
  String get find => 'Find';

  @override
  String get fetching => 'Fetching...';

  @override
  String get addNew => 'Add New';

  @override
  String get receiptNo => 'Receipt No.';

  @override
  String get totalCbm => 'Total CBM';

  @override
  String get goodsReceiptHint => 'Goods receipts registered in storages.';

  @override
  String get notFound => 'Not Found';

  @override
  String get min => 'Min';

  @override
  String get max => 'Max';

  @override
  String get average => 'Average';

  @override
  String get noExpenses => 'No Expenses';

  @override
  String get closeContainer => 'Closing';

  @override
  String get accountOwner => 'Account Owner';

  @override
  String get totalReceivables => 'Total Receivables';

  @override
  String get totalPayables => 'Total Payables';

  @override
  String get storageItems => 'Storage Items';

  @override
  String get itemId => 'Item ID';

  @override
  String get specification => 'Item Specification';

  @override
  String get receiptDetails => 'Receipt Details';

  @override
  String get unitWeight => 'Unit Weight';

  @override
  String get unitCbm => 'Unit CBM';

  @override
  String get totals => 'Totals';

  @override
  String get weightAverage => 'Weight Average';

  @override
  String get rateType => 'Rate Type';

  @override
  String get agreedRate => 'Rate';

  @override
  String get itemAlreadyExists =>
      'This Item is already in the invoice, do you wanna add it again.';

  @override
  String get sku => 'SKU';

  @override
  String get priority => 'Priority';

  @override
  String get loadingReceipt => 'Loading Receipt';

  @override
  String get onboard =>
      'One of the item in this receiving is in a shipping & cannot be deleted.';

  @override
  String get goods => 'Goods';

  @override
  String get goodsHint => 'Items list for shipping with quantity and condition';

  @override
  String get receipt => 'Receipt';

  @override
  String get noExpensesFound => 'No expenses yet recorded.';

  @override
  String get invoiceAmount => 'Invoice Amount';

  @override
  String get connectToServer => 'Connect to Server';

  @override
  String get connectingTitle => 'Connecting...';

  @override
  String get connectionFailed => 'Connection Failed';

  @override
  String get connectionFailedMessage =>
      'Could not connect. Is the server running?';

  @override
  String get connected => 'Connected';

  @override
  String get connectedTo => 'Connected to';

  @override
  String get connectedToLocal => 'Connected to localhost';

  @override
  String get disconnected => 'Disconnected';

  @override
  String get notConnected => 'Not connected';

  @override
  String get connect => 'Connect';

  @override
  String get disconnect => 'Disconnect';

  @override
  String get searching => 'Searching...';

  @override
  String get autoFind => 'Auto Find';

  @override
  String get quickConnect => 'Quick Connect';

  @override
  String get localhost => 'Localhost';

  @override
  String get noServerFound => 'No Server Found';

  @override
  String get noServerFoundMessage =>
      'Could not find any server. Please check if the server is running and try again.';

  @override
  String get remoteServerIp => 'Remote Server IP';

  @override
  String get deviceIp => 'Device IP';

  @override
  String get serverIp =>
      'This device is the server. Other devices on the same network can connect to it using this IP.';

  @override
  String get connectToDevice => 'This Device';

  @override
  String get savedIp => 'Saved IP';

  @override
  String get ipRequired => 'IP Required';

  @override
  String get ipRequiredMessage => 'Please enter the server address.';

  @override
  String get scanFailed => 'Scan Failed';

  @override
  String get scanFailedMessage =>
      'An error occurred while scanning the network.';

  @override
  String get error => 'Error';

  @override
  String get failedToResetConnection => 'Failed to reset connection.';

  @override
  String get online => 'Online';

  @override
  String get offline => 'Offline';

  @override
  String get zaitoonHint =>
      'Smart Management, Accurate Accounting, Total Control.';

  @override
  String get fromCurrency => 'From - CCY';

  @override
  String get toCurrency => 'To - CCY';

  @override
  String get newIndividual => 'New Individual';

  @override
  String get projects => 'Projects';

  @override
  String get newProject => 'New Project';

  @override
  String get modifyProject => 'Modify Project';

  @override
  String get projectServices => 'Project Services';

  @override
  String get projectPayments => 'Project Payments';

  @override
  String get allProjects => 'All Projects';

  @override
  String get projectServicesReports => 'Project Services Reports';

  @override
  String get cashFlowWidget => 'Cash Flow';

  @override
  String get incomeExpenseFlow => 'Income Expense Flow';

  @override
  String get totalPurchased => 'Total Purchased';

  @override
  String get exchangeRatesWidget => 'Exchange Rates Widget';

  @override
  String get backupWidget => 'Backup Widget';

  @override
  String get cashReceipt => 'Cash Receipt';

  @override
  String get authorization => 'Authorization';

  @override
  String get editTransaction => 'Edit Transaction';

  @override
  String get deleteTransaction => 'Delete Transaction';

  @override
  String get unAuthorization => 'UnAuthorization';

  @override
  String get reprint => 'Reprint';

  @override
  String get newStakeholder => 'New Stakeholder';

  @override
  String get deleteStakeholder => 'Delete Stakeholder';

  @override
  String get lockStakeholder => 'Lock Stakeholder';

  @override
  String get newEmployee => 'New Employee';

  @override
  String get deleteEmployee => 'Delete Employee';

  @override
  String get newUser => 'New User';

  @override
  String get deleteUser => 'Delete User';

  @override
  String get managePermissions => 'Manage Permissions';

  @override
  String get addAttendance => 'Add Attendance';

  @override
  String get newShipping => 'New Shipping';

  @override
  String get editShipping => 'Edit Shipping';

  @override
  String get deleteShipping => 'Delete Shipping';

  @override
  String get closeShipping => 'Close Shipping';

  @override
  String get shippingDetailsView => 'Shipping Details View';

  @override
  String get newItem => 'New Item';

  @override
  String get shippingWinLoss => 'Shipping Win Loss';

  @override
  String get shippingExpenses => 'Shipping Expenses';

  @override
  String get newExpense => 'New Expense';

  @override
  String get editExpense => 'Edit Expense';

  @override
  String get deleteExpense => 'Delete Expense';

  @override
  String get newReceipt => 'New Receipt';

  @override
  String get editReceipt => 'Edit Receipt';

  @override
  String get deleteReceipt => 'Delete Receipt';

  @override
  String get editSale => 'Edit Sale';

  @override
  String get deleteSale => 'Delete Sale';

  @override
  String get invoiceBenefit => 'Invoice Benefit';

  @override
  String get editPurchase => 'Edit Purchase';

  @override
  String get deletePurchase => 'Delete Purchase';

  @override
  String get editProduct => 'Edit Product';

  @override
  String get deleteProduct => 'Delete Product';

  @override
  String get companySettings => 'Company Settings';

  @override
  String get newBranch => 'New Branch';

  @override
  String get editBranch => 'Edit Branch';

  @override
  String get newStorage => 'New Storage';

  @override
  String get editStorage => 'Edit Storage';

  @override
  String get deleteStorage => 'Delete Storage';

  @override
  String get newCategory => 'New Category';

  @override
  String get editCategory => 'Edit Category';

  @override
  String get deleteCategory => 'Delete Category';

  @override
  String get createBackup => 'Create Backup';

  @override
  String get cashBalanceBranchWise => 'Cash Balance Branch Wise';

  @override
  String get exchangeRateHistory => 'Exchange Rate History';

  @override
  String get productMovements => 'Product Movements';

  @override
  String get attendanceReport => 'Attendance Report';

  @override
  String get shippingReport => 'Shipping Report';

  @override
  String get shippingInventoryItems => 'Shipping Inventory Items';

  @override
  String get shippingInvoices => 'Shipping Invoices';

  @override
  String get shippingItemsReport => 'Shipping Items Report';

  @override
  String get changed => 'Changed';
}
