import 'package:pdf/pdf.dart' as pw;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../../../../../Features/PrintSettings/print_services.dart';
import '../../../../../../Features/PrintSettings/report_model.dart';
import '../../../../../../Features/Widgets/extensions.dart';
import '../model/ar_ap_model.dart';

class ArApPdfServices extends PrintServices {
  // ── Palette ───────────────────────────────────────────────────────
  static const _primaryColor = pw.PdfColors.blue800;
  static const _secondaryColor = pw.PdfColors.blue50;
  static const _textPrimary = pw.PdfColors.grey900;
  static const _textSecondary = pw.PdfColors.grey700;
  static const _borderColor = pw.PdfColors.grey300;
  static const _headerBgColor = pw.PdfColors.grey50;

  // ── Column flexes (×10) ───────────────────────────────────────────
  static const _colAccount = 26;
  static const _colAccNum = 14;
  static const _colName = 18;
  static const _colCcy = 10;
  static const _colBalance = 14;
  static const _colStatus = 9;

  // ═════════════════════════════════════════════════════════════════
  // Public entry points
  // ═════════════════════════════════════════════════════════════════
  Future<pw.Document> generateArReport({
    required ReportModel report,
    required ArApReportModel data,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
  }) {
    return _generateReport(
      report: report,
      accounts: data.receivables,
      totalsByCurrency: data.totals.receivables,
      language: language,
      orientation: orientation,
      pageFormat: pageFormat,
      reportType: 'debtor',
      isAR: true,
    );
  }

  Future<pw.Document> generateApReport({
    required ReportModel report,
    required ArApReportModel data,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
  }) {
    return _generateReport(
      report: report,
      accounts: data.payables,
      totalsByCurrency: data.totals.payables,
      language: language,
      orientation: orientation,
      pageFormat: pageFormat,
      reportType: 'creditor',
      isAR: false,
    );
  }

  /// Both sides in one document — used when `type == ''`.
  Future<pw.Document> generateCombinedReport({
    required ReportModel report,
    required ArApReportModel data,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
  }) async {
    final document = pw.Document();
    final totalAccounts = data.receivables.length + data.payables.length;
    final activeAccounts =
        data.receivables.where((a) => a.accStatus == 1).length +
            data.payables.where((a) => a.accStatus == 1).length;

    document.addPage(
      pw.MultiPage(
        maxPages: 1000,
        margin: const pw.EdgeInsets.all(24),
        pageFormat: pageFormat,
        textDirection: documentLanguage(language: language),
        orientation: orientation,
        build: (context) => [
          _buildReportHeader(language, 'receivablesAndPayables'),
          pw.SizedBox(height: 10),
          _buildSimpleStats(totalAccounts, activeAccounts, language),
          pw.SizedBox(height: 14),
          _buildSectionTitle('debtor', language, _primaryColor),
          pw.SizedBox(height: 6),
          _buildCurrencySummary(data.totals.receivables, language, true),
          pw.SizedBox(height: 8),
          _buildAccountsTable(data.receivables, language),
          pw.SizedBox(height: 20),
          _buildSectionTitle('creditor', language, _primaryColor),
          pw.SizedBox(height: 6),
          _buildCurrencySummary(data.totals.payables, language, false),
          pw.SizedBox(height: 8),
          _buildAccountsTable(data.payables, language),
        ],
      ),
    );

    return document;
  }

  // ═════════════════════════════════════════════════════════════════
  // Core single-side builder
  // ═════════════════════════════════════════════════════════════════
  Future<pw.Document> _generateReport({
    required ReportModel report,
    required List<ArApAccount> accounts,
    required Map<String, double> totalsByCurrency,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
    required String reportType,
    required bool isAR,
  }) async {
    final document = pw.Document();
    final totalAccounts = accounts.length;
    final activeAccounts = accounts.where((a) => a.accStatus == 1).length;

    document.addPage(
      pw.MultiPage(
        maxPages: 1000,
        margin: const pw.EdgeInsets.all(24),
        pageFormat: pageFormat,
        textDirection: documentLanguage(language: language),
        orientation: orientation,
        build: (context) => [
          _buildReportHeader(language, reportType),
          pw.SizedBox(height: 10),
          _buildSimpleStats(totalAccounts, activeAccounts, language),
          pw.SizedBox(height: 14),
          _buildCurrencySummary(totalsByCurrency, language, isAR),
          pw.SizedBox(height: 14),
          _buildAccountsTable(accounts, language),
        ],
      ),
    );

    return document;
  }

  // ═════════════════════════════════════════════════════════════════
  // Compact header — thin stripe + small title
  // ═════════════════════════════════════════════════════════════════
  pw.Widget _buildReportHeader(String language, String reportType) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.center,
          children: [
            // Thin vertical accent
            pw.Container(width: 3, height: 24, color: _primaryColor),
            pw.SizedBox(width: 8),
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  zText(
                    text: tr(text: 'accountStatement', tr: language),
                    fontSize: 9,
                    color: _textSecondary,
                  ),
                  zText(
                    text: tr(text: reportType, tr: language),
                    fontSize: 16,
                    fontWeight: pw.FontWeight.bold,
                    color: _primaryColor,
                  ),
                ],
              ),
            ),
            pw.Container(
              padding:
              const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: pw.BoxDecoration(
                color: pw.PdfColors.white,
                borderRadius: pw.BorderRadius.circular(3),
                border: pw.Border.all(color: _borderColor),
              ),
              child: zText(
                text: DateTime.now().toIso8601String().substring(0, 10),
                fontSize: 9,
                color: _textSecondary,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 6),
        pw.Container(height: 1.5, color: _primaryColor),
      ],
    );
  }

  // ═════════════════════════════════════════════════════════════════
  // Compact stats
  // ═════════════════════════════════════════════════════════════════
  pw.Widget _buildSimpleStats(int total, int active, String language) {
    return pw.Row(
      children: [
        _statChip(
          label: tr(text: 'total', tr: language),
          value: total.toString(),
          valueColor: _primaryColor,
        ),
        pw.SizedBox(width: 6),
        _statChip(
          label: tr(text: 'active', tr: language),
          value: active.toString(),
          valueColor: pw.PdfColors.green700,
        ),
        pw.SizedBox(width: 6),
        _statChip(
          label: tr(text: 'inactive', tr: language),
          value: (total - active).toString(),
          valueColor: pw.PdfColors.grey700,
        ),
      ],
    );
  }

  pw.Widget _statChip({
    required String label,
    required String value,
    required pw.PdfColor valueColor,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: pw.BoxDecoration(
        color: pw.PdfColors.grey100,
        borderRadius: pw.BorderRadius.circular(3),
      ),
      child: pw.Row(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          zText(
            text: '$label: ',
            fontSize: 9,
            color: _textSecondary,
          ),
          zText(
            text: value,
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: valueColor,
          ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════
  // Section title (for combined report)
  // ═════════════════════════════════════════════════════════════════
  pw.Widget _buildSectionTitle(
      String key,
      String language,
      pw.PdfColor color,
      ) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: pw.BoxDecoration(
        color: _secondaryColor,
        borderRadius: pw.BorderRadius.circular(3),
        border: pw.Border.all(color: _borderColor),
      ),
      child: zText(
        text: tr(text: key, tr: language),
        fontSize: 11,
        fontWeight: pw.FontWeight.bold,
        color: color,
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════
  // Per-currency summary
  // ═════════════════════════════════════════════════════════════════
  pw.Widget _buildCurrencySummary(
      Map<String, double> totalsByCurrency,
      String language,
      bool isAR,
      ) {
    final balanceColor = isAR ? pw.PdfColors.red700 : pw.PdfColors.green700;

    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: pw.PdfColors.white,
        borderRadius: pw.BorderRadius.circular(3),
        border: pw.Border.all(color: _borderColor),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          zText(
            text: tr(text: 'currencyBreakdown', tr: language),
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: _textPrimary,
          ),
          pw.SizedBox(height: 3),
          pw.Divider(color: _borderColor, height: 1),
          pw.SizedBox(height: 3),
          if (totalsByCurrency.isEmpty)
            zText(
              text: tr(text: 'noData', tr: language),
              fontSize: 9,
              color: _textSecondary,
            )
          else
            ...totalsByCurrency.entries.map(
                  (entry) => pw.Padding(
                padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                  children: [
                    pw.Row(
                      children: [
                        pw.Container(
                          width: 3,
                          height: 3,
                          color: balanceColor,
                          margin: const pw.EdgeInsets.symmetric(horizontal: 5),
                        ),
                        zText(
                          text: entry.key,
                          fontSize: 9,
                          fontWeight: pw.FontWeight.bold,
                          color: _textPrimary,
                        ),
                      ],
                    ),
                    zText(
                      text: entry.value.toAmount(),
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: balanceColor,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ═════════════════════════════════════════════════════════════════
  // Accounts table — compact, single-line account cell
  // ═════════════════════════════════════════════════════════════════
  pw.Widget _buildAccountsTable(
      List<ArApAccount> accounts,
      String language,
      ) {
    final isEn = language == 'en';
    // Explicit left/right, because `start`/`end` don't flip inside pw.Row.
    final cellAlign = isEn ? pw.TextAlign.left : pw.TextAlign.right;
    final balanceAlign = isEn ? pw.TextAlign.right : pw.TextAlign.left;

    return pw.Container(
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _borderColor),
        borderRadius: pw.BorderRadius.circular(3),
      ),
      child: pw.Column(
        children: [
          // ── Header ────────────────────────────────────────────
          pw.Container(
            padding:
            const pw.EdgeInsets.symmetric(vertical: 6, horizontal: 8),
            decoration: const pw.BoxDecoration(
              color: _secondaryColor,
              borderRadius: pw.BorderRadius.only(
                topLeft: pw.Radius.circular(3),
                topRight: pw.Radius.circular(3),
              ),
            ),
            child: pw.Row(
              children: [
                _headerCell('accounts', language, _colAccount, cellAlign),
                _headerCell('accountNumber', language, _colAccNum, cellAlign),
                _headerCell('name', language, _colName, cellAlign),
                _headerCell('currency', language, _colCcy, cellAlign),
                _headerCell('balance', language, _colBalance, balanceAlign),
                _headerCell('status', language, _colStatus, balanceAlign),
              ],
            ),
          ),

          // ── Rows ──────────────────────────────────────────────
          for (var i = 0; i < accounts.length; i++)
            pw.Container(
              padding:
              const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              decoration: pw.BoxDecoration(
                color: i.isEven ? _headerBgColor : pw.PdfColors.white,
                border: i < accounts.length - 1
                    ? pw.Border(bottom: pw.BorderSide(color: _borderColor))
                    : null,
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  // Account name
                  pw.Expanded(
                    flex: _colAccount,
                    child: zText(
                      text: accounts[i].accName,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: _textPrimary,
                      textAlign: cellAlign,
                    ),
                  ),
                  // Account number
                  pw.Expanded(
                    flex: _colAccNum,
                    child: zText(
                      text: accounts[i].accNumber.toString(),
                      fontSize: 9,
                      color: _textPrimary,
                      textAlign: cellAlign,
                    ),
                  ),
                  // Owner name
                  pw.Expanded(
                    flex: _colName,
                    child: zText(
                      text: accounts[i].fullName,
                      fontSize: 9,
                      color: _textPrimary,
                      textAlign: cellAlign,
                    ),
                  ),
                  // Currency
                  pw.Expanded(
                    flex: _colCcy,
                    child: zText(
                      text: accounts[i].accCurrency,
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: _textSecondary,
                      textAlign: cellAlign,
                    ),
                  ),
                  // Balance
                  pw.Expanded(
                    flex: _colBalance,
                    child: zText(
                      text:
                      "${accounts[i].absBalance.toAmount()} ${accounts[i].accCurrency}",
                      fontSize: 9,
                      fontWeight: pw.FontWeight.bold,
                      color: accounts[i].accBalance < 0
                          ? pw.PdfColors.red700
                          : pw.PdfColors.green700,
                      textAlign: balanceAlign,
                    ),
                  ),
                  // Status
                  pw.Expanded(
                    flex: _colStatus,
                    child: _buildStatusText(
                      accounts[i].accStatus == 1,
                      language,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _headerCell(
      String key,
      String language,
      int flex,
      pw.TextAlign align,
      ) {
    return pw.Expanded(
      flex: flex,
      child: zText(
        text: tr(text: key, tr: language),
        fontSize: 9,
        fontWeight: pw.FontWeight.bold,
        color: _textPrimary,
        textAlign: align,
      ),
    );
  }
  pw.Widget _buildStatusText(bool isActive, String language) {
    final statusText = isActive
        ? tr(text: 'active', tr: language)
        : tr(text: 'blocked', tr: language);
    final color = isActive ? pw.PdfColors.green700 : pw.PdfColors.red700;

    return zText(
      text: statusText,
      fontSize: 8,
      fontWeight: pw.FontWeight.bold,
      color: color,
      textAlign: language == 'en' ? pw.TextAlign.right : pw.TextAlign.left,
    );
  }

  // ═════════════════════════════════════════════════════════════════
  // Save / print — routed by `type` instead of `isAR`
  // ═════════════════════════════════════════════════════════════════
  Future<void> createDocument({
    required ReportModel company,
    required ArApReportModel data,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
    required String type, // '' | 'ar' | 'ap'
  }) async {
    try {
      final document = await _buildByType(
        company: company,
        data: data,
        language: language,
        orientation: orientation,
        pageFormat: pageFormat,
        type: type,
      );

      await saveDocument(
        suggestedName:
        "${_fileLabelFor(type)}_Report_${DateTime.now().toIso8601String()}.pdf",
        pdf: document,
      );
    } catch (e) {
      throw e.toString();
    }
  }

  Future<void> printDocument({
    required ReportModel company,
    required ArApReportModel data,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
    required Printer selectedPrinter,
    required int copies,
    required String pages,
    required String type, // '' | 'ar' | 'ap'
  }) async {
    try {
      final document = await _buildByType(
        company: company,
        data: data,
        language: language,
        orientation: orientation,
        pageFormat: pageFormat,
        type: type,
      );

      for (int i = 0; i < copies; i++) {
        await Printing.directPrintPdf(
          printer: selectedPrinter,
          onLayout: (pw.PdfPageFormat format) async => document.save(),
        );
        if (i < copies - 1) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
    } catch (e) {
      throw e.toString();
    }
  }

  Future<pw.Document> _buildByType({
    required ReportModel company,
    required ArApReportModel data,
    required String language,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
    required String type,
  }) {
    switch (type) {
      case 'ar':
        return generateArReport(
          report: company,
          data: data,
          language: language,
          orientation: orientation,
          pageFormat: pageFormat,
        );
      case 'ap':
        return generateApReport(
          report: company,
          data: data,
          language: language,
          orientation: orientation,
          pageFormat: pageFormat,
        );
      default:
        return generateCombinedReport(
          report: company,
          data: data,
          language: language,
          orientation: orientation,
          pageFormat: pageFormat,
        );
    }
  }

  String _fileLabelFor(String type) => switch (type) {
    'ar' => 'Receivables',
    'ap' => 'Payables',
    _ => 'Receivables_Payables',
  };
}