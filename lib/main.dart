import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shipping/Features/Other/global_shortcut.dart';
import 'package:shipping/Features/PrintSettings/bloc/Language/print_language_cubit.dart';
import 'package:shipping/Routes/Auth/bloc/auth_bloc.dart';
import 'package:shipping/Routes/Auth/login.dart';
import 'package:shipping/Routes/Home/View/Dashboard/DailyPnL/bloc/pnl_stats_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/View/Currencies/bloc/currencies_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/View/EOY/bloc/eoy_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/View/ExchangeRate/bloc/exchange_rate_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/View/GlAccounts/GlCategories/bloc/gl_category_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/View/GlAccounts/bloc/gl_accounts_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/View/Reminder/bloc/reminder_bloc.dart';
import 'package:shipping/Routes/Home/View/Finance/bloc/financial_tab_bloc.dart';
import 'package:shipping/Routes/Home/View/HR/View/Attendance/bloc/attendance_bloc.dart';
import 'package:shipping/Routes/Home/View/HR/View/Employees/bloc/employee_bloc.dart';
import 'package:shipping/Routes/Home/View/HR/View/Users/bloc/users_bloc.dart';
import 'package:shipping/Routes/Home/View/HR/bloc/hrtab_bloc.dart';
import 'package:shipping/Routes/Home/View/Products/SingleProduct/single_product_bloc.dart';
import 'package:shipping/Routes/Home/View/Products/bloc/products_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/AccountStatement/acc_statement.dart';
import 'package:shipping/Routes/Home/View/Report/AccountStatement/bloc/acc_statement_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/AllBalances/bloc/all_balances_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/ArAndAp/bloc/ar_ap_report_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/BalanceSheet/balance_sheet.dart';
import 'package:shipping/Routes/Home/View/Report/CashBalances/bloc/cash_balances_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/ExpenseReport/bloc/expense_report_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/IncomeStatement/bloc/income_statement_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/Inventory/Cardx/bloc/stock_record_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/Inventory/StockAvailability/bloc/product_report_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/Shipping/ContainerInvoices/bloc/container_invoices_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/TrialBalance/bloc/trial_balance_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/TxnByReference/bloc/txn_ref_report_bloc.dart';
import 'package:shipping/Routes/Home/View/Report/TxnByReference/transaction_ref.dart';
import 'package:shipping/Routes/Home/View/Report/UserLog/bloc/user_log_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Backup/bloc/backup_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Company/Branch/Ui/BranchLimits/bloc/branch_limit_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Company/Branch/bloc/brc_tab_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Company/Branches/bloc/branch_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Company/CompanyProfile/bloc/company_profile_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Company/Storage/bloc/storage_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/Company/bloc/company_settings_menu_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/General/DefaultPermissions/bloc/permission_settings_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/General/Security/bloc/password_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/General/UserRole/bloc/user_role_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/General/bloc/general_tab_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/View/ProductCategory/bloc/pro_cat_bloc.dart';
import 'package:shipping/Routes/Home/View/Settings/Visibility/bloc/settings_visible_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/bloc/shptab_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/bloc/goods_receipt_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/GoodsReceipt/features/items_checker.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/ShpExpenses/bloc/shp_expense_bloc.dart';
import 'package:shipping/Routes/Home/View/Shipments/routes/StorageGoods/bloc/storage_items_bloc.dart';
import 'package:shipping/Routes/Home/View/Stakeholder/View/Security/bloc/stk_security_bloc.dart';
import 'package:shipping/Routes/Home/View/Stakeholder/View/StkAccount/bloc/stk_accounts_bloc.dart';
import 'package:shipping/Routes/Home/View/Stakeholder/bloc/stakeholder_bloc.dart';
import 'package:shipping/Routes/Home/View/Stock/GoodsShift/bloc/goods_shift_bloc.dart';
import 'package:shipping/Routes/Home/View/Stock/Orders/bloc/orders_bloc.dart';
import 'package:shipping/Routes/Home/View/Stock/Purchase/bloc/purchase_invoice_bloc.dart';
import 'package:shipping/Routes/Home/View/Stock/Sale/bloc/sale_invoice_bloc.dart';
import 'package:shipping/Routes/Home/View/Transactions/View/Bulk/bloc/bulk_transfer_bloc.dart';
import 'package:shipping/Routes/Home/View/Transactions/View/Exchange/bloc/exchange_bloc.dart';
import 'package:shipping/Routes/Home/View/Transactions/View/FundTransfer/bloc/fund_transfer_bloc.dart';
import 'package:shipping/Routes/Home/View/Transactions/View/OrdersTxn/bloc/orders_txn_bloc.dart';
import 'package:shipping/Routes/Home/View/Transactions/bloc/transactions_bloc.dart';
import 'Features/PrintSettings/bloc/PageOrientation/page_orientation_cubit.dart';
import 'Features/PrintSettings/bloc/PageSize/paper_size_cubit.dart';
import 'Features/PrintSettings/bloc/Printer/printer_cubit.dart';
import 'Features/PrintSettings/print_services.dart';
import 'Features/Widgets/znavigator.dart';
import 'Routes/Home/View/Dashboard/DailyPnL/bloc/pnl_stats_event.dart';
import 'Routes/Home/View/Dashboard/bloc/dashboard_stats_bloc.dart';
import 'Routes/Home/View/Products/Features/stock_overlay.dart';
import 'Routes/Home/View/Report/BalanceSheet/bloc/balance_sheet_bloc.dart';
import 'Routes/Home/View/Report/GLStatement/bloc/gl_statement_bloc.dart';
import 'Routes/Home/View/Report/Inventory/OrdersReport/bloc/order_report_bloc.dart';
import 'Routes/Home/View/Report/AllTransactions/TxnTypes/bloc/txn_types_bloc.dart';
import 'Routes/Home/View/Report/AllTransactions/bloc/txn_report_bloc.dart';
import 'Routes/Home/View/Report/TrialBalance/trial_balance.dart';
import 'Routes/Home/View/Settings/View/General/UserProfile/bloc/user_profile_bloc.dart';
import 'Routes/Home/View/Settings/bloc/settings_tab_bloc.dart';
import 'Routes/Home/View/Shipments/routes/Shipping/bloc/shipment_bloc.dart';
import 'Routes/Home/View/Stakeholder/View/StakeholderById/bloc/stakeholder_by_id_bloc.dart';
import 'Routes/Home/bloc/menu_bloc.dart';
import 'Routes/Home/home.dart';
import 'Services/api_services.dart';
import 'Services/localization_services.dart';
import 'Services/repository.dart';
import 'Themes/Bloc/themes_bloc.dart';
import 'Themes/Ui/theme.dart';
import 'l10n/Bloc/localizations_bloc.dart';
import 'l10n/app_localizations.dart';

// void main() async{
//   WidgetsFlutterBinding.ensureInitialized();
//   await PrintServices.initializeFonts();
//   runApp(const MyApp());
// }


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await PrintServices.initializeFonts();

  final api = ApiServices();

  // Initialize Dio first.
  api.init();

  final prefs = await SharedPreferences.getInstance();

  // Determine whether this computer hosts the local API.
  final isServer = await api.isServerDevice();

  await prefs.setBool('is_server_device', isServer);

  if (isServer) {
    // Server computer always uses its own local API.
    await api.setServerIP('localhost');
    debugPrint('Running as SERVER device.');
  } else {
    // Client: restore the configured server address.
    final savedIP = prefs.getString('server_ip');
    final savedPort = prefs.getString('server_port') ?? '80';

    if (savedIP != null && savedIP.isNotEmpty) {
      await api.setServerIP(savedIP, port: savedPort);

      debugPrint('Restored server: $savedIP:$savedPort');
    } else {
      debugPrint('No server configured. Waiting for connection setup.');
    }
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {

    return RepositoryProvider(
      create: (_) => Repositories(ApiServices()),
      child: MultiBlocProvider(
        providers: [

          ///Settings and other
          BlocProvider(create: (_) => ThemeBloc()),
          BlocProvider(create: (_) => LocalizationBloc()),
          BlocProvider(create: (_) => MenuBloc()),
          BlocProvider(create: (_) => SettingsTabBloc()),
          BlocProvider(create: (_) => FinanceTabBloc()),
          BlocProvider(create: (_) => BranchTabBloc()),
          BlocProvider(create: (_) => CompanySettingsMenuBloc()),
          BlocProvider(create: (_) => HrTabBloc()),
          BlocProvider(create: (_) => ShpTabBloc()),
          BlocProvider(create: (_) => GeneralTabBloc()),
          BlocProvider(create: (_) => SettingsVisibleBloc()..add(LoadSettingsEvent())),
          BlocProvider(create: (_) => BackupBloc(Repositories(ApiServices()))..add(LoadBackupsEvent())),
          BlocProvider(create: (_) => GoodsReceiptBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => StorageItemsBloc(Repositories(ApiServices()))),
          ///Print Services ............................................................
          BlocProvider(create: (context) => PrintLanguageCubit()),
          BlocProvider(create: (context) => PageOrientationCubit()),
          BlocProvider(create: (context) => PaperSizeCubit()),
          BlocProvider(create: (context) => PrinterCubit()),

          ///Auth
          BlocProvider(create: (_) => AuthBloc(Repositories(ApiServices()))..add(RestoreSessionEvent())),
          BlocProvider(create: (_) => UsersBloc(Repositories(ApiServices()))..add(LoadUsersEvent())),
          BlocProvider(create: (_) => UserRoleBloc(Repositories(ApiServices()))..add(LoadUserRolesEvent())),
          BlocProvider(create: (_) => PasswordBloc(Repositories(ApiServices()))),

          ///Stakeholders
          BlocProvider(create: (_) => StakeholderBloc(Repositories(ApiServices()))..add(GetStakeholdersEvent())),
          BlocProvider(create: (_) => StakeholderByIdBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => StkAccountsBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => EmployeeBloc(Repositories(ApiServices()))..add(LoadEmployeeEvent())),
          BlocProvider(create: (_) => AttendanceBloc(Repositories(ApiServices()))..add(LoadAttendanceEvent())),
           BlocProvider(create: (_) => UserProfileBloc(Repositories(ApiServices()))),
          ///Currencies
          BlocProvider(create: (_) => CurrenciesBloc(Repositories(ApiServices()))..add(LoadCurrenciesEvent())),
          BlocProvider(create: (_) => TransactionsBloc(Repositories(ApiServices()))..add(LoadTransactionsEvent())),
          BlocProvider(create: (_) => ExchangeRateBloc(Repositories(ApiServices()))),

          ///GL Accounts
          BlocProvider(create: (_) => GlAccountsBloc(Repositories(ApiServices()))..add(LoadGlAccountEvent())),
          BlocProvider(create: (_) => GlCategoryBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => ReminderBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => PermissionSettingsBloc(Repositories(ApiServices()))..add(LoadPermissionsSettingsEvent())),

          ///Company Bloc
          BlocProvider(create: (_) => CompanyProfileBloc(Repositories(ApiServices()))..add(LoadCompanyProfileEvent())),
          BlocProvider(create: (_) => StorageBloc(Repositories(ApiServices()))..add(LoadStorageEvent())),
          BlocProvider(create: (_) => BranchBloc(Repositories(ApiServices()))..add(LoadBranchesEvent())),
          BlocProvider(create: (_) => BranchLimitBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => EoyBloc(Repositories(ApiServices()))..add(LoadPLEvent())),

          ///Transactions
          BlocProvider(create: (_) => BulkTransferBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => FundTransferBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => ExchangeBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => OrdersTxnBloc(Repositories(ApiServices()))),

          ///Report
          BlocProvider(create: (_) => AccStatementBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => GlStatementBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => DashboardStatsBloc(Repositories(ApiServices()))..add(DashboardStatsLoadRequested())),
          BlocProvider(create: (_) => BalanceSheetBloc(Repositories(ApiServices()))..add(LoadBalanceSheet())),
          BlocProvider(create: (_) => TrialBalanceBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => TxnRefReportBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => CashBalancesBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => IncomeStatementBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => ArApReportBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => AllBalancesBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => TxnReportBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => UserLogBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => TxnTypesBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => StkSecurityBloc(Repositories(ApiServices()))),
          ///Stock Report
          BlocProvider(create: (_) => StockRecordBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => OrderReportBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => ProductReportBloc(Repositories(ApiServices()))),
          ///Orders Bloc
          BlocProvider(create: (_) => OrdersBloc(Repositories(ApiServices()))..add(LoadOrdersEvent())),
          BlocProvider(create: (_) => ProductsBloc(Repositories(ApiServices()))..add(LoadProductsEvent())),
          BlocProvider(create: (_) => ProCatBloc(Repositories(ApiServices()))..add(LoadProCatEvent())),
          BlocProvider(create: (_) => PurchaseInvoiceBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => SaleInvoiceBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => SingleProductBloc(Repositories(ApiServices()))),
          BlocProvider(create: (_) => GoodsShiftBloc(Repositories(ApiServices()))),
          BlocProvider(create: (context) => PnLChartBloc(Repositories(ApiServices()))..add(const LoadPnLChartEvent(days: 30))),
          BlocProvider(create: (context) => ShipmentBloc(Repositories(ApiServices()))),
          BlocProvider(create: (context) => ExpenseReportBloc(Repositories(ApiServices()))),
          BlocProvider(create: (context) => ContainerInvoicesBloc(Repositories(ApiServices()))),
          BlocProvider(create: (context) => ShpExpenseBloc(Repositories(ApiServices()))),
        ],
        child: BlocBuilder<LocalizationBloc, Locale>(
         builder: (context, locale) {
           return BlocBuilder<ThemeBloc, ThemeMode>(
             builder: (context, themeMode) {
               final theme = AppThemes(TextTheme.of(context),locale: locale);
               return GlobalShortcuts(
                 shortcuts: {
                   const SingleActivator(LogicalKeyboardKey.keyF, shift: true, control: true): () => ZNavigator.goto(TxnByReferenceView()),
                   const SingleActivator(LogicalKeyboardKey.keyS, shift: true, control: true): () => ZNavigator.goto(AccountStatementView()),
                   const SingleActivator(LogicalKeyboardKey.f9, shift: true, control: true): () => ZNavigator.goto(BalanceSheetView()),
                   const SingleActivator(LogicalKeyboardKey.f10, shift: true, control: true): () => ZNavigator.goto(TrialBalanceView()),
                 },
                 child: MaterialApp(
                   themeMode: themeMode,
                   navigatorKey: ZNavigator.navigatorKey,
                   locale: locale,
                   title: 'Zaitoon System',
                   darkTheme: theme.dark(),
                   theme: theme.light(),
                   debugShowCheckedModeBanner: false,
                   localizationsDelegates:
                   AppLocalizations.localizationsDelegates,
                   supportedLocales: AppLocalizations.supportedLocales,
                   home: BlocBuilder<AuthBloc, AuthState>(
                     builder: (context, state) {
                       if (state is AuthenticatedState) {
                         return const HomeView();
                       }
                       return const LoginView();
                     },
                   ),
                   builder: (context, child) {
                     localizationService.update(AppLocalizations.of(context)!);
                     return GlobalShortcuts(
                       shortcuts: {
                         const SingleActivator(
                           LogicalKeyboardKey.keyR,
                           shift: true,
                           control: true,
                         ): () {
                           final ctx = ZNavigator.navigatorKey.currentContext;
                           if (ctx != null) showProductPriceChecker(ctx);
                         },

                         const SingleActivator(
                           LogicalKeyboardKey.keyG,
                           shift: true,
                           control: true,
                         ): () {
                           final ctx = ZNavigator.navigatorKey.currentContext;
                           if (ctx != null) showStorageItemsChecker(ctx);
                         },
                       },
                       child: child ?? const SizedBox.shrink(),
                     );
                   },
                 ),
               );
             },
           );
         },
        ),
      ),
    );
  }
}


