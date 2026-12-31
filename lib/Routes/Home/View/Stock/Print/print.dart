
import 'package:flutter/cupertino.dart';
import 'package:pdf/pdf.dart' as pw;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shipping/Features/Widgets/extensions.dart';

import '../../../../../Features/Date/shamsi_converter.dart';
import '../../../../../Features/PrintSettings/num_to_word.dart';
import '../../../../../Features/PrintSettings/print_services.dart';
import '../../../../../Features/PrintSettings/report_model.dart';
import '../../Stakeholder/model/stk_model.dart';

class _InvoiceColors {
  static const pw.PdfColor primary = pw.PdfColor.fromInt(0xFF005994);
  static const pw.PdfColor primaryDark = pw.PdfColor.fromInt(0xFF001E3A);
  static const pw.PdfColor primaryLight = pw.PdfColor.fromInt(0xFFE3F2FF);
  static const pw.PdfColor stripeLight = pw.PdfColor.fromInt(0xFFF7F8FC);
  static const pw.PdfColor border = pw.PdfColor.fromInt(0xFFC3C7D0);
  static const pw.PdfColor divider = pw.PdfColor.fromInt(0xFFC3C7D0);
  static const pw.PdfColor accentText = pw.PdfColor.fromInt(0xFF003258);
  static const pw.PdfColor negative = pw.PdfColor.fromInt(0xFFC62828);
  static const pw.PdfColor warning = pw.PdfColor.fromInt(0xFFEF6C00);
}

abstract class InvoiceItem {
  String get productName;
  double get quantity;
  String get unit;
  int get batch;
  double get unitPrice;
  double get total;
  String get storageName;
  double? get localAmount;
  String? get localCurrency;
  double? get exchangeRate;
}

class SaleInvoiceItemForPrint implements InvoiceItem {
  @override
  final String productName;
  @override
  final double quantity;
  @override
  final String unit;
  @override
  final int batch;
  @override
  final double unitPrice;
  @override
  final double total;
  @override
  final String storageName;
  final double? purchasePrice;
  final double? profit;
  @override
  final double? localAmount;
  @override
  final String? localCurrency;
  @override
  final double? exchangeRate;

  SaleInvoiceItemForPrint({
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.batch,
    required this.unitPrice,
    required this.total,
    required this.storageName,
    this.purchasePrice,
    this.profit,
    this.localAmount,
    this.localCurrency,
    this.exchangeRate,
  });
}

class PurchaseInvoiceItemForPrint implements InvoiceItem {
  @override
  final String productName;
  @override
  final double quantity;
  @override
  final String unit;
  @override
  final int batch;
  @override
  final double unitPrice;
  @override
  final double total;
  @override
  final String storageName;
  @override
  final double? localAmount;
  @override
  final String? localCurrency;
  @override
  final double? exchangeRate;

  PurchaseInvoiceItemForPrint({
    required this.productName,
    required this.quantity,
    required this.unit,
    required this.batch,
    required this.unitPrice,
    required this.total,
    required this.storageName,
    this.localAmount,
    this.localCurrency,
    this.exchangeRate,
  });
}

class InvoicePrintService extends PrintServices {
  bool _isRollFormat(pw.PdfPageFormat format) {
    // Printer drivers can report the nominal 80 mm width with small rounding
    // differences. Keep the check narrow enough not to classify A4/custom
    // sheets as receipt paper.
    return (format.width - pw.PdfPageFormat.roll80.width).abs() <= 2.0;
  }

  /// Resolves the driver's real paper entry for direct printing (printing
  /// 5.16.0+). The generated PDF can still use its content-derived height;
  /// [paper] selects the driver's supported media and preserves its settings.
  Future<PrinterPaper?> _resolvePrinterPaper({
    required Printer printer,
    required pw.PdfPageFormat sourceFormat,
    PrinterPaper? preferredPaper,
  }) async {
    if (preferredPaper != null) return preferredPaper;

    try {
      final info = await Printing.info();
      if (!info.canListPaperSizes) return null;

      final papers = await Printing.listPaperSizes(printer);
      if (papers.isEmpty) return null;

      final isRoll = _isRollFormat(sourceFormat);
      final widthTolerance = isRoll ? 5.0 : 2.0;
      final candidates = papers.where((paper) {
        final sameWidth =
            (paper.width - sourceFormat.width).abs() <= widthTolerance;
        if (!sameWidth) return false;

        // For sheet paper, match both dimensions. For roll paper, the
        // generated PDF height is intentionally different from the driver's
        // base roll entry, so match the roll width and rank by height below.
        if (!isRoll) {
          return (paper.height - sourceFormat.height).abs() <= 2.0;
        }
        return true;
      }).toList();

      if (candidates.isEmpty) return null;

      final rollName = RegExp(
        r'(roll|receipt|thermal|80\s*mm)',
        caseSensitive: false,
      );

      candidates.sort((a, b) {
        if (isRoll) {
          final aRoll = rollName.hasMatch(a.name) ? 0 : 1;
          final bRoll = rollName.hasMatch(b.name) ? 0 : 1;
          if (aRoll != bRoll) return aRoll.compareTo(bRoll);
        }

        final widthDifference = (a.width - sourceFormat.width)
            .abs()
            .compareTo((b.width - sourceFormat.width).abs());
        if (widthDifference != 0) return widthDifference;

        final heightDifference = (a.height - sourceFormat.height)
            .abs()
            .compareTo((b.height - sourceFormat.height).abs());
        if (heightDifference != 0) return heightDifference;

        return a.name.compareTo(b.name);
      });

      return candidates.first;
    } catch (_) {
      // Keep the existing print path working on platforms/drivers where
      // paper enumeration is unavailable or temporarily fails.
      return null;
    }
  }

  // ============================================================
  // ROLL PAPER HEIGHT CALCULATION
  // ============================================================
  // PDF pages must have a finite height. This estimates the required
  // height from the actual invoice data and adds a safety allowance for
  // font metrics and line wrapping. The receipt remains ONE page.
  int _rollLineCount(String? value, int charsPerLine) {
    if (value == null || value.isEmpty) return 0;
    final capacity = charsPerLine < 1 ? 1 : charsPerLine;
    var count = 0;
    for (final line in value.replaceAll('\r', '').split('\n')) {
      final length = line.runes.length;
      count += length == 0 ? 1 : (length / capacity).ceil();
    }
    return count;
  }

  int _maxInt(int a, int b) => a > b ? a : b;

  int _charsForWidth(double width, {double averageGlyphWidth = 4.8}) {
    return (width / averageGlyphWidth).floor().clamp(1, 200).toInt();
  }

  pw.PdfPageFormat _buildRoll80PageFormat({
    required pw.PdfPageFormat sourceFormat,
    required String invoiceNumber,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required List<InvoiceItem> items,
    required double cashPayment,
    required StkAccountModel? account,
    required String language,
    required ReportModel company,
    required bool isSale,
    String? currency,
    String? remark,
    double? totalLocalAmount,
    String? localCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) {
    if (!_isRollFormat(sourceFormat)) return sourceFormat;

    // Measurements are in PDF points. 80 mm is approximately 226.77 pt.
    const marginLeft = 6.0;
    const marginRight = 6.0;
    const marginTop = 8.0;
    const marginBottom = 8.0;
    final availableWidth = sourceFormat.width - marginLeft - marginRight;

    final needsConversion = localCurrency != null &&
        currency != null &&
        currency != localCurrency &&
        exchangeRate != null;
    final rate = exchangeRate ?? 1.0;
    final effectiveSubtotal = subtotal ??
        items.fold<double>(
          0.0,
              (sum, item) => sum + (item.quantity * item.batch * item.unitPrice),
        );
    final itemDiscount = totalItemDiscount ?? 0.0;
    final generalDisc = generalDiscount ?? 0.0;
    final charges = extraCharges ?? 0.0;
    final finalGrandTotal = effectiveSubtotal - itemDiscount - generalDisc + charges;

    // Receipt body has a fixed-width item table. Use conservative character
    // capacities because Persian/Pashto glyphs may be wider than Latin glyphs.
    final itemColumnWidth = availableWidth * 0.53;
    final moneyColumnWidth = availableWidth * 0.18;
    final productChars = _charsForWidth(
      itemColumnWidth,
      averageGlyphWidth: language == 'en' ? 4.0 : 5.0,
    ).clamp(12, 48).toInt();
    final moneyChars = _charsForWidth(
      moneyColumnWidth,
      averageGlyphWidth: 4.0,
    ).clamp(5, 22).toInt();
    final summaryChars = _charsForWidth(
      availableWidth * 0.56,
      averageGlyphWidth: language == 'en' ? 4.2 : 5.0,
    ).clamp(12, 48).toInt();
    final companyChars = _charsForWidth(
      availableWidth,
      averageGlyphWidth: language == 'en' ? 5.6 : 6.4,
    ).clamp(12, 42).toInt();
    final remarkChars = _charsForWidth(
      availableWidth,
      averageGlyphWidth: language == 'en' ? 4.0 : 4.8,
    ).clamp(16, 56).toInt();

    // 1. Company heading: logo, name, phone, and address.
    final hasLogo = company.comLogo != null && company.comLogo!.isNotEmpty;
    final companyNameLines = _maxInt(1, _rollLineCount(company.comName, companyChars));
    final phoneLines = _rollLineCount(company.compPhone, summaryChars);
    final addressLines = _rollLineCount(company.comAddress, summaryChars);
    final companyHeight =
        (hasLogo ? 63.0 : 0.0) +
            companyNameLines * 15.0 +
            phoneLines * 10.0 +
            addressLines * 10.0 +
            13.0;

    // 2. Customer/supplier, invoice number and two date representations.
    final partyLines = _maxInt(
      1,
      _rollLineCount(
        '${isSale ? 'customer' : 'supplier'}: $customerSupplierName',
        summaryChars,
      ),
    );
    final dateText = invoiceDate == null
        ? ''
        : '${invoiceDate.toFormattedDate()} ${invoiceDate.shamsiDateFormatted}';
    final invoiceLines = _maxInt(
      1,
      _rollLineCount('$invoiceNumber $dateText', summaryChars),
    );
    final customerHeight = partyLines * 11.0 + invoiceLines * 11.0 + 12.0;

    // 3. Table header and each item row. The product name is the principal
    // wrapping source; monetary cells are included in the maximum line count.
    double itemsHeight = 0.0;
    for (final item in items) {
      final multiplier = needsConversion ? rate : 1.0;
      final productLines = _maxInt(
        1,
        _rollLineCount(item.productName, productChars),
      );
      final priceLines = _rollLineCount(
        (item.unitPrice * multiplier).toAmount(decimal: 2),
        moneyChars,
      );
      final totalLines = _rollLineCount(
        (item.total * multiplier).toAmount(decimal: 2),
        moneyChars,
      );
      final qtyLines = _rollLineCount(item.quantity.toStringAsFixed(0), 5);
      final lines = _maxInt(
        productLines,
        _maxInt(priceLines, _maxInt(totalLines, qtyLines)),
      );
      itemsHeight += lines * 10.5 + 4.0;
    }
    final tableHeaderHeight = 18.0;

    // 4. Payment summary. This follows the same conditional rows as the
    // thermal receipt layout below.
    var summaryRows = 2; // Total quantity + grand total.
    final showSubtotal = effectiveSubtotal != finalGrandTotal ||
        itemDiscount > 0 || generalDisc > 0 || charges > 0;
    if (showSubtotal) summaryRows++;
    if (itemDiscount > 0) summaryRows++;
    if (generalDisc > 0) summaryRows++;
    if (charges > 0) summaryRows++;
    if (cashPayment > 0) summaryRows++;
    if (account != null) summaryRows += 2; // Previous + new balance.
    final summaryHeight = summaryRows * 12.0 + 24.0;

    // 5. Amount in words.
    final amountForWords = needsConversion
        ? (totalLocalAmount ?? finalGrandTotal * rate)
        : finalGrandTotal;
    final parsedAmount = int.tryParse(
      double.tryParse(amountForWords.toString())?.toStringAsFixed(0) ?? '0',
    ) ??
        0;
    final lang = NumberToWords.getLanguageFromLocale(Locale(language));
    final amountInWords = NumberToWords.convert(parsedAmount, lang);
    final wordsCurrency = needsConversion ? (localCurrency) : (currency ?? '');
    final wordsLines = _rollLineCount(
      '$amountInWords $wordsCurrency',
      summaryChars,
    );
    final wordsHeight = amountInWords.isNotEmpty ? wordsLines * 10.0 + 5.0 : 0.0;

    // 6. Optional remark and footer.
    final remarkHeight = remark != null && remark.trim().isNotEmpty
        ? 15.0 + _rollLineCount(remark, remarkChars) * 10.0
        : 0.0;

    final contentHeight =
        companyHeight +
            customerHeight +
            tableHeaderHeight +
            itemsHeight +
            12.0 + // Space before summary.
            summaryHeight +
            wordsHeight +
            remarkHeight +
            24.0; // Final spacing and thank-you text.

    // A 25% allowance protects against actual font metrics, RTL shaping,
    // unexpected line wrapping, and PDF widget padding differences.
    final pageHeight = (contentHeight * 1.25 + marginTop + marginBottom + 10.0)
        .ceilToDouble();

    return pw.PdfPageFormat(
      sourceFormat.width,
      pageHeight,
      marginLeft: marginLeft,
      marginRight: marginRight,
      marginTop: marginTop,
      marginBottom: marginBottom,
    );
  }

  /// ============================================================
  /// WATERMARK
  /// ============================================================
  pw.Widget _buildWatermark({
    required ReportModel company,
    required pw.PdfPageFormat pageFormat,
    double opacity = 0.15,
    double widthFactor = 0.9,
    double heightFactor = 0.9,
    double angle = 0,
    pw.BoxFit fit = pw.BoxFit.contain,
    double topOffset = 0,
    double leftOffset = 0,
  }) {
    final logo = company.comLogo;
    if (logo == null || logo.isEmpty) return pw.SizedBox.shrink();

    final targetWidth = pageFormat.availableWidth * widthFactor;
    final targetHeight = pageFormat.availableHeight * heightFactor;
    pw.Widget image = pw.Image(pw.MemoryImage(logo), fit: fit);
    if (angle != 0) {
      image = pw.Transform.rotate(angle: angle, child: image);
    }

    return pw.Center(
      child: pw.Transform.translate(
        offset: pw.PdfPoint(leftOffset, topOffset),
        child: pw.Opacity(
          opacity: opacity,
          child: pw.SizedBox(
            width: targetWidth,
            height: targetHeight,
            child: image,
          ),
        ),
      ),
    );
  }

  /// ============================================================
  /// SALE INVOICE TERMS & CONDITIONS MESSAGE
  /// ============================================================
  pw.Widget _saleTermsMessage({required String language, ReportModel? company}) {
    final custom = company?.customTermsAndConditions?.trim();
    final hasCustom = custom != null && custom.isNotEmpty;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 2),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                zText(
                  text: tr(text: 'termsAndConditionTitle', tr: language),
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: _InvoiceColors.primaryDark,
                ),
                if (hasCustom)
                  zText(text: custom, fontSize: 8)
                else ...[
                  zText(text: tr(text: 'termsAndCondition1', tr: language), fontSize: 8),
                  pw.SizedBox(height: 2),
                  zText(text: tr(text: 'termsAndCondition2', tr: language), fontSize: 8),
                  pw.SizedBox(height: 2),
                  zText(text: tr(text: 'termsAndCondition3', tr: language), fontSize: 8),
                ],
              ],
            ),
          ),
          pw.SizedBox(width: 6),
          pw.Container(width: 2, color: _InvoiceColors.primary),
        ],
      ),
    );
  }

  Future<pw.Document> _generateRoll80Invoice({
    required String invoiceType,
    required String invoiceNumber,
    required String? reference,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required List<InvoiceItem> items,
    required double grandTotal,
    required double cashPayment,
    required double creditAmount,
    required StkAccountModel? account,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required pw.PdfPageFormat pageFormat,
    required bool isSale,
    String? currency,
    String? remark,
    double? totalLocalAmount,
    String? localCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) async {
    final document = pw.Document();
    final hasCompanyLogo = company.comLogo != null && company.comLogo!.isNotEmpty;
    final pw.ImageProvider? logoImage = hasCompanyLogo
        ? pw.MemoryImage(company.comLogo!)
        : null;

    final needsConversion = localCurrency != null &&
        currency != null &&
        currency != localCurrency &&
        exchangeRate != null;
    final safeLocalCurrency = localCurrency ?? '';
    final safeExchangeRate = exchangeRate ?? 1.0;
    final safeBaseCurrency = currency ?? '';
    final effectiveSubtotal = subtotal ??
        items.fold<double>(
          0.0,
              (sum, item) => sum + ((item.quantity * item.batch) * item.unitPrice),
        );
    final itemDiscount = totalItemDiscount ?? 0.0;
    final generalDisc = generalDiscount ?? 0.0;
    final totalDiscount = itemDiscount + generalDisc;
    final charges = extraCharges ?? 0.0;
    final finalGrandTotal = effectiveSubtotal - totalDiscount + charges;
    final localSubtotal = needsConversion ? effectiveSubtotal * safeExchangeRate : effectiveSubtotal;
    final localCharges = needsConversion ? charges * safeExchangeRate : charges;
    final localFinalGrandTotal = needsConversion
        ? (totalLocalAmount ?? finalGrandTotal * safeExchangeRate)
        : finalGrandTotal;
    final localCashPayment = needsConversion ? cashPayment * safeExchangeRate : cashPayment;
    final localCreditAmount = needsConversion ? creditAmount * safeExchangeRate : creditAmount;
    final displayCurrency = needsConversion ? safeLocalCurrency : safeBaseCurrency;
    final totalQty = items.fold<double>(0.0, (sum, item) => sum + item.quantity);

    final String accCcy;
    if (needsConversion && safeLocalCurrency.isNotEmpty) {
      accCcy = safeLocalCurrency;
    } else if (account?.accCurrency != null && account!.accCurrency!.isNotEmpty) {
      accCcy = account.accCurrency!;
    } else {
      accCcy = safeBaseCurrency;
    }

    final accountBalance = account != null
        ? double.tryParse(account.accBalance.toAmount()) ?? 0.0
        : 0.0;
    final lang = NumberToWords.getLanguageFromLocale(Locale(language));
    final amountForWords = needsConversion
        ? (totalLocalAmount ?? finalGrandTotal * safeExchangeRate)
        : finalGrandTotal;
    final parsedAmount = int.tryParse(
      double.tryParse(amountForWords.toString())?.toStringAsFixed(0) ?? '0',
    ) ??
        0;
    final amountInWords = NumberToWords.convert(parsedAmount, lang);

    String ccy({required String type, required String locale}) {
      if (type == 'USD') return tr(text: 'usd', tr: locale);
      if (type == 'AFN') return tr(text: 'afn', tr: locale);
      if (type == 'YEN') return tr(text: 'yen', tr: locale);
      return type;
    }

    document.addPage(
      pw.Page(
        pageFormat: pageFormat,
        textDirection: documentLanguage(language: language),
        build: (context) {
          return pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: double.infinity,
                padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 3),
                decoration: pw.BoxDecoration(
                  border: pw.Border(
                    bottom: pw.BorderSide(color: _InvoiceColors.primary, width: 1.2),
                  ),
                ),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    if (logoImage != null) pw.Image(logoImage, width: 50, height: 50),
                    zText(
                      text: company.comName ?? '',
                      fontSize: 13,
                      fontWeight: pw.FontWeight.bold,
                      textAlign: pw.TextAlign.center,
                      color: _InvoiceColors.primaryDark,
                    ),
                    if ((company.compPhone ?? '').isNotEmpty)
                      zText(
                        text: company.compPhone ?? '',
                        fontSize: 8,
                        textAlign: pw.TextAlign.center,
                        color: _InvoiceColors.accentText,
                      ),
                    if ((company.comAddress ?? '').isNotEmpty)
                      zText(
                        text: company.comAddress ?? '',
                        fontSize: 7,
                        textAlign: pw.TextAlign.center,
                        color: _InvoiceColors.accentText,
                      ),
                  ],
                ),
              ),
              pw.Container(
                margin: const pw.EdgeInsets.symmetric(horizontal: 5),
                padding: const pw.EdgeInsets.symmetric(vertical: 1, horizontal: 1),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.SizedBox(height: 3),
                    _rollSummaryRow(
                      label: tr(text: isSale ? 'customer' : 'supplier', tr: language),
                      value: customerSupplierName,
                      language: language,
                    ),
                    pw.Row(
                      children: [
                        pw.Expanded(
                          flex: 2,
                          child: _rollSummaryRow(
                            label: tr(text: 'invoiceNumber', tr: language),
                            value: invoiceNumber,
                            language: language,
                          ),
                        ),
                        pw.Expanded(
                          flex: 5,
                          child: _rollSummaryRow(
                            label: '',
                            value: '${invoiceDate?.toFormattedDate() ?? ''} | ${invoiceDate?.shamsiDateFormatted ?? ''}',
                            language: language,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              pw.Container(
                padding: const pw.EdgeInsets.symmetric(vertical: 2, horizontal: 1),
                margin: const pw.EdgeInsets.symmetric(horizontal: 2),
                decoration: pw.BoxDecoration(
                  color: _InvoiceColors.primaryLight,
                  border: pw.Border(
                    top: pw.BorderSide(color: _InvoiceColors.primary, width: 0.8),
                    bottom: pw.BorderSide(color: _InvoiceColors.primary, width: 0.8),
                  ),
                ),
                child: pw.Row(
                  children: [
                    pw.SizedBox(
                      width: 14,
                      child: zText(
                        text: '#',
                        fontSize: 6,
                        fontWeight: pw.FontWeight.bold,
                        textAlign: pw.TextAlign.center,
                        color: _InvoiceColors.primaryDark,
                      ),
                    ),
                    pw.Expanded(
                      flex: 6,
                      child: zText(
                        text: tr(text: 'items', tr: language),
                        fontSize: 7,
                        fontWeight: pw.FontWeight.bold,
                        color: _InvoiceColors.primaryDark,
                      ),
                    ),
                    pw.Expanded(
                      flex: 1,
                      child: zText(
                        text: tr(text: 'quantity', tr: language),
                        fontSize: 7,
                        fontWeight: pw.FontWeight.bold,
                        textAlign: pw.TextAlign.center,
                        color: _InvoiceColors.primaryDark,
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: zText(
                        text: tr(text: 'unitPrice', tr: language),
                        fontSize: 7,
                        fontWeight: pw.FontWeight.bold,
                        textAlign: pw.TextAlign.end,
                        color: _InvoiceColors.primaryDark,
                      ),
                    ),
                    pw.Expanded(
                      flex: 2,
                      child: zText(
                        text: tr(text: 'total', tr: language),
                        fontSize: 7,
                        fontWeight: pw.FontWeight.bold,
                        textAlign: pw.TextAlign.end,
                        color: _InvoiceColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
              ...List.generate(items.length, (index) {
                final item = items[index];
                final itemUnitPrice = needsConversion
                    ? item.unitPrice * safeExchangeRate
                    : item.unitPrice;
                final itemTotal = needsConversion
                    ? item.total * safeExchangeRate
                    : item.total;
                return pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 1, horizontal: 1),
                  margin: const pw.EdgeInsets.symmetric(horizontal: 2),
                  decoration: index.isOdd
                      ? const pw.BoxDecoration(color: _InvoiceColors.stripeLight)
                      : null,
                  child: pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      pw.SizedBox(
                        width: 12,
                        child: zText(
                          text: '${index + 1}',
                          fontSize: 6,
                          textAlign: pw.TextAlign.center,
                          color: _InvoiceColors.accentText,
                        ),
                      ),
                      pw.SizedBox(width: 2),
                      pw.Expanded(
                        flex: 6,
                        child: zText(text: item.productName, fontSize: 7.5),
                      ),
                      pw.Expanded(
                        flex: 1,
                        child: zText(
                          text: item.quantity.toStringAsFixed(0),
                          fontSize: 7,
                          textAlign: pw.TextAlign.center,
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: zText(
                          text: itemUnitPrice.toAmount(decimal: 2),
                          fontSize: 7,
                          textAlign: language == 'en' ? pw.TextAlign.end : pw.TextAlign.start,
                        ),
                      ),
                      pw.Expanded(
                        flex: 2,
                        child: zText(
                          text: itemTotal.toAmount(decimal: 2),
                          fontSize: 7,
                          textAlign: language == 'en' ? pw.TextAlign.end : pw.TextAlign.start,
                          fontWeight: pw.FontWeight.bold,
                          color: _InvoiceColors.primaryDark,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              pw.SizedBox(height: 6),
              pw.Container(
                padding: const pw.EdgeInsets.all(4),
                margin: const pw.EdgeInsets.symmetric(horizontal: 6),
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(color: _InvoiceColors.primary, width: 0.6),
                ),
                child: pw.Column(
                  children: [
                    _rollSummaryRow(
                      label: tr(text: 'totalQty', tr: language),
                      value: totalQty.toStringAsFixed(0),
                      language: language,
                    ),
                    if (effectiveSubtotal != finalGrandTotal || itemDiscount > 0 || generalDisc > 0 || charges > 0)
                      _rollSummaryRow(
                        label: tr(text: 'subtotal', tr: language),
                        value: '${(needsConversion ? localSubtotal : effectiveSubtotal).toAmount(decimal: 2)} ${ccy(type: displayCurrency, locale: language)}',
                        language: language,
                      ),
                    if (itemDiscount > 0)
                      _rollSummaryRow(
                        label: tr(text: 'itemDiscounts', tr: language),
                        value: '- ${(needsConversion ? itemDiscount * safeExchangeRate : itemDiscount).toAmount(decimal: 2)} ${ccy(type: displayCurrency, locale: language)}',
                        language: language,
                        color: _InvoiceColors.negative,
                      ),
                    if (generalDisc > 0)
                      _rollSummaryRow(
                        label: tr(text: 'generalDiscount', tr: language),
                        value: '- ${(needsConversion ? generalDisc * safeExchangeRate : generalDisc).toAmount(decimal: 2)} ${ccy(type: displayCurrency, locale: language)}',
                        language: language,
                        color: _InvoiceColors.negative,
                      ),
                    if (charges > 0)
                      _rollSummaryRow(
                        label: tr(text: 'extraCharges', tr: language),
                        value: '+ ${(needsConversion ? localCharges : charges).toAmount(decimal: 2)} ${ccy(type: displayCurrency, locale: language)}',
                        language: language,
                        color: _InvoiceColors.warning,
                      ),
                    horizontalDivider(),
                    pw.SizedBox(height: 1),
                    _rollSummaryRow(
                      label: tr(text: 'grandTotal', tr: language),
                      value: '${localFinalGrandTotal.toAmount(decimal: 2)} ${ccy(type: displayCurrency, locale: language)}',
                      language: language,
                      isBold: true,
                      fontSize: 10,
                      color: _InvoiceColors.primaryDark,
                    ),
                    if (cashPayment > 0)
                      _rollSummaryRow(
                        label: tr(text: 'cashReceipt', tr: language),
                        value: '${localCashPayment.toAmount(decimal: 2)} ${ccy(type: displayCurrency, locale: language)}',
                        language: language,
                      ),
                    if (account != null) ...[
                      _rollSummaryRow(
                        label: tr(text: 'previousBalance', tr: language),
                        value: '${accountBalance.toAmount(decimal: 2)} ${ccy(type: accCcy, locale: language)}',
                        language: language,
                      ),
                      pw.SizedBox(height: 1),
                      horizontalDivider(),
                      pw.SizedBox(height: 1),
                      _rollSummaryRow(
                        label: tr(text: 'newBalance', tr: language),
                        value: '${(isSale ? localCreditAmount + accountBalance : accountBalance - localCreditAmount).toAmount(decimal: 2)} ${ccy(type: accCcy, locale: language)}',
                        language: language,
                        isBold: true,
                        color: _InvoiceColors.primaryDark,
                      ),
                    ],
                  ],
                ),
              ),
              pw.SizedBox(height: 3),
              if (amountInWords.isNotEmpty) ...[
                pw.Padding(
                  padding: const pw.EdgeInsets.symmetric(horizontal: 6),
                  child: zText(
                    text: '$amountInWords ${ccy(type: accCcy, locale: language)}',
                    fontSize: 7,
                    color: pw.PdfColors.grey800,
                  ),
                ),
                pw.SizedBox(height: 3),
              ],
              if ((remark ?? '').isNotEmpty) ...[
                zText(
                  text: tr(text: 'note', tr: language),
                  fontSize: 8,
                  fontWeight: pw.FontWeight.bold,
                  color: _InvoiceColors.primaryDark,
                ),
                pw.SizedBox(height: 2),
                zText(text: remark ?? '', fontSize: 7),
                pw.SizedBox(height: 2),
              ],
              pw.Center(
                child: zText(
                  text: tr(text: 'thankYou', tr: language),
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: _InvoiceColors.primary,
                ),
              ),
            ],
          );
        },
      ),
    );
    return document;
  }

  /// ================= ROLL SUMMARY ROW =================
  pw.Widget _rollSummaryRow({
    required String label,
    required String value,
    required String language,
    bool isBold = false,
    double fontSize = 8,
    pw.PdfColor? color,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 0),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Expanded(
            child: zText(
              text: label,
              fontSize: fontSize,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              textAlign: pw.TextAlign.start,
            ),
          ),
          pw.SizedBox(width: 5),
          zText(
            text: value,
            fontSize: fontSize,
            fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
            textAlign: pw.TextAlign.end,
            color: color,
          ),
        ],
      ),
    );
  }

  // ==================== CREATE INVOICE ====================
  Future<void> createInvoiceDocument({
    required String invoiceType,
    required String invoiceNumber,
    required String? reference,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required List<InvoiceItem> items,
    required double grandTotal,
    required double cashPayment,
    required double creditAmount,
    required StkAccountModel? account,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required pw.PdfPageFormat pageFormat,
    required bool isSale,
    String? remark,
    String? currency,
    double? totalLocalAmount,
    String? localCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) async {
    try {
      final document = await generateInvoiceDocument(
        invoiceType: invoiceType,
        invoiceNumber: invoiceNumber,
        reference: reference,
        remark: remark,
        invoiceDate: invoiceDate,
        customerSupplierName: customerSupplierName,
        items: items,
        grandTotal: grandTotal,
        cashPayment: cashPayment,
        creditAmount: creditAmount,
        account: account,
        language: language,
        orientation: orientation,
        company: company,
        pageFormat: pageFormat,
        currency: currency,
        isSale: isSale,
        totalLocalAmount: totalLocalAmount,
        localCurrency: localCurrency,
        exchangeRate: exchangeRate,
        subtotal: subtotal,
        totalItemDiscount: totalItemDiscount,
        generalDiscount: generalDiscount,
        extraCharges: extraCharges,
      );
      await saveDocument(
        suggestedName: '${invoiceType}_$invoiceNumber.pdf',
        pdf: document,
      );
    } catch (e) {
      throw e.toString();
    }
  }


  // ==================== PRINT INVOICE ====================
  Future<void> printInvoiceDocument({
    required String invoiceType,
    required String invoiceNumber,
    required String? reference,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required List<InvoiceItem> items,
    required double grandTotal,
    required double cashPayment,
    required double creditAmount,
    required StkAccountModel? account,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required Printer selectedPrinter,
    required pw.PdfPageFormat pageFormat,
    required int copies,
    required bool isSale,
    PrinterPaper? printerPaper,
    String? remark,
    String? currency,
    double? totalLocalAmount,
    String? localCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) async {
    try {
      final outputPageFormat = _buildRoll80PageFormat(
        sourceFormat: pageFormat,
        invoiceNumber: invoiceNumber,
        invoiceDate: invoiceDate,
        customerSupplierName: customerSupplierName,
        items: items,
        cashPayment: cashPayment,
        account: account,
        language: language,
        company: company,
        isSale: isSale,
        currency: currency,
        remark: remark,
        totalLocalAmount: totalLocalAmount,
        localCurrency: localCurrency,
        exchangeRate: exchangeRate,
        subtotal: subtotal,
        totalItemDiscount: totalItemDiscount,
        generalDiscount: generalDiscount,
        extraCharges: extraCharges,
      );
      // Resolve the actual driver paper before printing. The source format
      // (not the expanded receipt format) identifies the paper selected by
      // the print settings, while outputPageFormat retains the calculated
      // one-page receipt height.
      final resolvedPrinterPaper = await _resolvePrinterPaper(
        printer: selectedPrinter,
        sourceFormat: pageFormat,
        preferredPaper: printerPaper,
      );

      final document = await generateInvoiceDocument(
        invoiceType: invoiceType,
        invoiceNumber: invoiceNumber,
        reference: reference,
        invoiceDate: invoiceDate,
        customerSupplierName: customerSupplierName,
        items: items,
        grandTotal: grandTotal,
        cashPayment: cashPayment,
        creditAmount: creditAmount,
        account: account,
        language: language,
        remark: remark,
        orientation: orientation,
        company: company,
        pageFormat: outputPageFormat,
        currency: currency,
        isSale: isSale,
        totalLocalAmount: totalLocalAmount,
        localCurrency: localCurrency,
        exchangeRate: exchangeRate,
        subtotal: subtotal,
        totalItemDiscount: totalItemDiscount,
        generalDiscount: generalDiscount,
        extraCharges: extraCharges,
      );

      final pdfBytes = await document.save();

      for (var i = 0; i < copies; i++) {
        await Printing.directPrintPdf(
          printer: selectedPrinter,
          paper: resolvedPrinterPaper,
          format: pageFormat,
          dynamicLayout: true,
          onLayout: (_) async => pdfBytes,
        );
        if (i < copies - 1) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }
    } catch (e) {
      throw e.toString();
    }
  }

  // ==================== PREVIEW INVOICE ====================
  Future<pw.Document> printInvoicePreview({
    required String invoiceType,
    required String invoiceNumber,
    required String? reference,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required List<InvoiceItem> items,
    required double grandTotal,
    required double cashPayment,
    required double creditAmount,
    required StkAccountModel? account,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required pw.PdfPageFormat pageFormat,
    required bool isSale,
    String? remark,
    String? currency,
    double? totalLocalAmount,
    String? localCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) async {
    return generateInvoiceDocument(
      invoiceType: invoiceType,
      invoiceNumber: invoiceNumber,
      reference: reference,
      invoiceDate: invoiceDate,
      customerSupplierName: customerSupplierName,
      items: items,
      grandTotal: grandTotal,
      cashPayment: cashPayment,
      creditAmount: creditAmount,
      account: account,
      language: language,
      orientation: orientation,
      company: company,
      pageFormat: pageFormat,
      currency: currency,
      isSale: isSale,
      remark: remark,
      totalLocalAmount: totalLocalAmount,
      localCurrency: localCurrency,
      exchangeRate: exchangeRate,
      subtotal: subtotal,
      totalItemDiscount: totalItemDiscount,
      generalDiscount: generalDiscount,
      extraCharges: extraCharges,
    );
  }

  bool _shouldShowLocalAmount({
    String? baseCurrency,
    String? localCurrency,
    double? exchangeRate,
  }) {
    return localCurrency != null &&
        baseCurrency != null &&
        baseCurrency != localCurrency &&
        exchangeRate != null;
  }

  // ==================== GENERATE INVOICE ====================
  Future<pw.Document> generateInvoiceDocument({
    required String invoiceType,
    required String invoiceNumber,
    required String? reference,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required List<InvoiceItem> items,
    required double grandTotal,
    required double cashPayment,
    required double creditAmount,
    required StkAccountModel? account,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required pw.PdfPageFormat pageFormat,
    required bool isSale,
    String? currency,
    String? remark,
    double? totalLocalAmount,
    String? localCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) async {
    final document = pw.Document();

    if (_isRollFormat(pageFormat)) {
      final rollPageFormat = _buildRoll80PageFormat(
        sourceFormat: pageFormat,
        invoiceNumber: invoiceNumber,
        invoiceDate: invoiceDate,
        customerSupplierName: customerSupplierName,
        items: items,
        cashPayment: cashPayment,
        account: account,
        language: language,
        company: company,
        isSale: isSale,
        currency: currency,
        remark: remark,
        totalLocalAmount: totalLocalAmount,
        localCurrency: localCurrency,
        exchangeRate: exchangeRate,
        subtotal: subtotal,
        totalItemDiscount: totalItemDiscount,
        generalDiscount: generalDiscount,
        extraCharges: extraCharges,
      );
      return _generateRoll80Invoice(
        invoiceType: invoiceType,
        invoiceNumber: invoiceNumber,
        reference: reference,
        invoiceDate: invoiceDate,
        customerSupplierName: customerSupplierName,
        items: items,
        grandTotal: grandTotal,
        cashPayment: cashPayment,
        creditAmount: creditAmount,
        account: account,
        language: language,
        orientation: orientation,
        company: company,
        pageFormat: rollPageFormat,
        isSale: isSale,
        currency: currency,
        remark: remark,
        totalLocalAmount: totalLocalAmount,
        localCurrency: localCurrency,
        exchangeRate: exchangeRate,
        subtotal: subtotal,
        totalItemDiscount: totalItemDiscount,
        generalDiscount: generalDiscount,
        extraCharges: extraCharges,
      );
    }

    final firstPageHeader = await _firstPageHeader(
      language: language,
      com: company,
      customerSupplierName: customerSupplierName,
      isSale: isSale,
      invoiceType: invoiceType,
      invoiceNumber: invoiceNumber,
      invoiceDate: invoiceDate,
      reference: reference,
      account: account,
    );

    final pageTheme = pw.PageTheme(
      pageFormat: pageFormat,
      orientation: orientation,
      margin: const pw.EdgeInsets.symmetric(horizontal: 25, vertical: 15),
      textDirection: documentLanguage(language: language),
      buildBackground: (pw.Context context) => pw.FullPage(
        ignoreMargins: true,
        child: pw.Center(
          child: company.visible?.invoiceWatermark == true
              ? _buildWatermark(
            company: company,
            pageFormat: pageFormat,
            opacity: 0.15,
            widthFactor: 0.9,
            heightFactor: 0.9,
            angle: -0.35,
            fit: pw.BoxFit.contain,
            topOffset: 60,
          )
              : pw.SizedBox.shrink(),
        ),
      ),
    );

    document.addPage(
      pw.MultiPage(
        pageTheme: pageTheme,
        maxPages: 1000,
        build: (pw.Context context) => [
          firstPageHeader,
          _itemsTableHeader(
            language: language,
            report: company,
            showLocalAmount: _shouldShowLocalAmount(
              baseCurrency: currency,
              localCurrency: localCurrency,
              exchangeRate: exchangeRate,
            ),
          ),
          pw.SizedBox(height: 5),
          ..._buildItemsTableContent(
            items: items,
            language: language,
            baseCurrency: currency,
            localCurrency: localCurrency,
            exchangeRate: exchangeRate,
            report: company,
          ),
          pw.SizedBox(height: 10),
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              if (isSale && company.visible?.termsAndConditions == true) ...[
                pw.SizedBox(width: 15),
                pw.Expanded(
                  flex: 1,
                  child: _saleTermsMessage(language: language, company: company),
                ),
              ],
              pw.Expanded(
                flex: 1,
                child: _paymentSummary(
                  language: language,
                  grandTotal: grandTotal,
                  cashPayment: cashPayment,
                  creditAmount: creditAmount,
                  account: account,
                  isSale: isSale,
                  items: items,
                  remark: remark,
                  totalLocalAmount: totalLocalAmount,
                  localCurrency: localCurrency,
                  baseCurrency: currency,
                  exchangeRate: exchangeRate,
                  subtotal: subtotal,
                  totalItemDiscount: totalItemDiscount,
                  generalDiscount: generalDiscount,
                  extraCharges: extraCharges,
                ),
              ),
            ],
          ),
          if (remark != null && remark.isNotEmpty) ...[
            pw.SizedBox(height: 12),
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                zText(
                  text: tr(text: 'note', tr: language),
                  fontSize: 8,
                  color: _InvoiceColors.accentText,
                ),
                pw.SizedBox(width: 5),
                pw.Expanded(child: zText(text: remark, fontSize: 8)),
              ],
            ),
          ],
        ],
        header: (pw.Context context) => _pageHeader(
          language: language,
          report: company,
          context: context,
          baseCurrency: currency,
          localCurrency: localCurrency,
          exchangeRate: exchangeRate,
        ),
      ),
    );
    return document;
  }

  Future<pw.Widget> _firstPageHeader({
    required String language,
    required ReportModel com,
    required String customerSupplierName,
    required bool isSale,
    required String invoiceType,
    required String invoiceNumber,
    required DateTime? invoiceDate,
    required String? reference,
    required StkAccountModel? account,
  }) async {
    final companyHeader = await header(report: com);
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        companyHeader,
        pw.SizedBox(height: 4),
        _invoiceHeaderWidget(
          language: language,
          com: com,
          customerSupplierName: customerSupplierName,
          isSale: isSale,
          invoiceType: invoiceType,
          invoiceNumber: invoiceNumber,
          invoiceDate: invoiceDate,
          reference: reference,
          account: account,
        ),
      ],
    );
  }

  pw.Widget _pageHeader({
    required pw.Context context,
    required String language,
    required ReportModel report,
    String? baseCurrency,
    String? localCurrency,
    double? exchangeRate,
  }) {
    if (context.pageNumber > 1) {
      return pw.Column(
        children: [
          pw.SizedBox(height: 5),
          _itemsTableHeader(
            language: language,
            report: report,
            showLocalAmount: localCurrency != null &&
                baseCurrency != null &&
                baseCurrency != localCurrency &&
                exchangeRate != null,
          ),
        ],
      );
    }
    return pw.SizedBox();
  }

  /// ============================================================
  /// ITEMS TABLE HEADER
  /// ============================================================
  pw.Widget _itemsTableHeader({
    required String language,
    required ReportModel report,
    required bool showLocalAmount,
  }) {
    const numberWidth = 30.0;
    const descriptionWidth = 230.0;
    const qtyWidth = 28.0;
    const unitWidth = 24.0;
    const totalQtyWidth = 70.0;
    const priceWidth = 50.0;
    const totalWidth = 60.0;
    const batchWidth = 45.0;
    const headerFontSize = 9.0;

    final isRtl = language == 'fa' || language == 'ar';
    final isWholeSale = report.visible?.isWholeSale ?? false;
    late final Map<int, pw.TableColumnWidth> columnWidths;
    late final List<({String text, pw.Alignment align})> headers;

    if (isRtl) {
      if (isWholeSale) {
        columnWidths = {
          0: const pw.FixedColumnWidth(totalWidth),
          1: const pw.FixedColumnWidth(priceWidth),
          2: const pw.FixedColumnWidth(totalQtyWidth),
          3: const pw.FixedColumnWidth(unitWidth),
          4: const pw.FixedColumnWidth(batchWidth),
          5: const pw.FixedColumnWidth(qtyWidth),
          6: const pw.FixedColumnWidth(descriptionWidth),
          7: const pw.FixedColumnWidth(numberWidth),
        };
        headers = [
          (text: tr(text: 'total', tr: language), align: pw.Alignment.centerLeft),
          (text: tr(text: 'unitPrice', tr: language), align: pw.Alignment.centerLeft),
          (text: tr(text: 'totalQty', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'unit', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'packing', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'quantity', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'description', tr: language), align: pw.Alignment.centerRight),
          (text: tr(text: 'number', tr: language), align: pw.Alignment.center),
        ];
      } else {
        columnWidths = {
          0: const pw.FixedColumnWidth(totalWidth),
          1: const pw.FixedColumnWidth(priceWidth),
          2: const pw.FixedColumnWidth(unitWidth),
          3: const pw.FixedColumnWidth(qtyWidth),
          4: const pw.FixedColumnWidth(descriptionWidth),
          5: const pw.FixedColumnWidth(numberWidth),
        };
        headers = [
          (text: tr(text: 'total', tr: language), align: pw.Alignment.centerLeft),
          (text: tr(text: 'unitPrice', tr: language), align: pw.Alignment.centerLeft),
          (text: tr(text: 'unit', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'quantity', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'description', tr: language), align: pw.Alignment.centerRight),
          (text: tr(text: 'number', tr: language), align: pw.Alignment.center),
        ];
      }
    } else {
      if (isWholeSale) {
        columnWidths = {
          0: const pw.FixedColumnWidth(numberWidth),
          1: const pw.FixedColumnWidth(descriptionWidth),
          2: const pw.FixedColumnWidth(qtyWidth),
          3: const pw.FixedColumnWidth(batchWidth),
          4: const pw.FixedColumnWidth(unitWidth),
          5: const pw.FixedColumnWidth(totalQtyWidth),
          6: const pw.FixedColumnWidth(priceWidth),
          7: const pw.FixedColumnWidth(totalWidth),
        };
        headers = [
          (text: tr(text: 'number', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'description', tr: language), align: pw.Alignment.centerLeft),
          (text: tr(text: 'quantity', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'packing', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'unit', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'totalQty', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'unitPrice', tr: language), align: pw.Alignment.centerRight),
          (text: tr(text: 'total', tr: language), align: pw.Alignment.centerRight),
        ];
      } else {
        columnWidths = {
          0: const pw.FixedColumnWidth(numberWidth),
          1: const pw.FixedColumnWidth(descriptionWidth),
          2: const pw.FixedColumnWidth(qtyWidth),
          3: const pw.FixedColumnWidth(unitWidth),
          4: const pw.FixedColumnWidth(priceWidth),
          5: const pw.FixedColumnWidth(totalWidth),
        };
        headers = [
          (text: tr(text: 'number', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'description', tr: language), align: pw.Alignment.centerLeft),
          (text: tr(text: 'quantity', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'unit', tr: language), align: pw.Alignment.center),
          (text: tr(text: 'unitPrice', tr: language), align: pw.Alignment.centerRight),
          (text: tr(text: 'total', tr: language), align: pw.Alignment.centerRight),
        ];
      }
    }

    return pw.Table(
      border: pw.TableBorder(
        bottom: pw.BorderSide(color: _InvoiceColors.primary, width: 1.2),
        horizontalInside: pw.BorderSide(color: _InvoiceColors.divider, width: 0.5),
      ),
      columnWidths: columnWidths,
      children: [
        pw.TableRow(
          verticalAlignment: pw.TableCellVerticalAlignment.middle,
          decoration: const pw.BoxDecoration(color: _InvoiceColors.primaryLight),
          children: headers.map((h) {
            return pw.Container(
              alignment: h.align,
              padding: const pw.EdgeInsets.all(4),
              child: zText(
                text: h.text,
                fontSize: headerFontSize,
                fontWeight: pw.FontWeight.bold,
                color: _InvoiceColors.primaryDark,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  List<pw.Widget> _buildItemsTableContent({
    required List<InvoiceItem> items,
    required String language,
    String? baseCurrency,
    String? localCurrency,
    double? exchangeRate,
    required ReportModel report,
  }) {
    const numberWidth = 30.0;
    const descriptionWidth = 230.0;
    const qtyWidth = 28.0;
    const unitWidth = 24.0;
    const totalQtyWidth = 70.0;
    const priceWidth = 50.0;
    const totalWidth = 60.0;
    const batchWidth = 45.0;

    final isRtl = language == 'fa' || language == 'ar';
    final safeLocalCurrency = localCurrency ?? '';
    final safeExchangeRate = exchangeRate ?? 1.0;
    final isWholeSale = report.visible?.isWholeSale ?? false;
    final showLocalAmount = localCurrency != null &&
        baseCurrency != null &&
        baseCurrency != localCurrency &&
        exchangeRate != null;

    late final Map<int, pw.TableColumnWidth> columnWidths;
    if (isRtl) {
      if (isWholeSale) {
        columnWidths = {
          0: const pw.FixedColumnWidth(totalWidth),
          1: const pw.FixedColumnWidth(priceWidth),
          2: const pw.FixedColumnWidth(totalQtyWidth),
          3: const pw.FixedColumnWidth(unitWidth),
          4: const pw.FixedColumnWidth(batchWidth),
          5: const pw.FixedColumnWidth(qtyWidth),
          6: const pw.FixedColumnWidth(descriptionWidth),
          7: const pw.FixedColumnWidth(numberWidth),
        };
      } else {
        columnWidths = {
          0: const pw.FixedColumnWidth(totalWidth),
          1: const pw.FixedColumnWidth(priceWidth),
          2: const pw.FixedColumnWidth(unitWidth),
          3: const pw.FixedColumnWidth(qtyWidth),
          4: const pw.FixedColumnWidth(descriptionWidth),
          5: const pw.FixedColumnWidth(numberWidth),
        };
      }
    } else if (isWholeSale) {
      columnWidths = {
        0: const pw.FixedColumnWidth(numberWidth),
        1: const pw.FixedColumnWidth(descriptionWidth),
        2: const pw.FixedColumnWidth(qtyWidth),
        3: const pw.FixedColumnWidth(batchWidth),
        4: const pw.FixedColumnWidth(unitWidth),
        5: const pw.FixedColumnWidth(totalQtyWidth),
        6: const pw.FixedColumnWidth(priceWidth),
        7: const pw.FixedColumnWidth(totalWidth),
      };
    } else {
      columnWidths = {
        0: const pw.FixedColumnWidth(numberWidth),
        1: const pw.FixedColumnWidth(descriptionWidth),
        2: const pw.FixedColumnWidth(qtyWidth),
        3: const pw.FixedColumnWidth(unitWidth),
        4: const pw.FixedColumnWidth(priceWidth),
        5: const pw.FixedColumnWidth(totalWidth),
      };
    }

    return [
      pw.Table(
        border: pw.TableBorder(
          bottom: pw.BorderSide(color: _InvoiceColors.primary, width: 1.2),
          horizontalInside: pw.BorderSide(color: _InvoiceColors.divider, width: 0.5),
        ),
        columnWidths: columnWidths,
        children: [
          for (var i = 0; i < items.length; i++)
            pw.TableRow(
              decoration: pw.BoxDecoration(
                border: pw.Border(
                  bottom: pw.BorderSide(color: _InvoiceColors.divider, width: 1),
                ),
              ),
              verticalAlignment: pw.TableCellVerticalAlignment.middle,
              children: isRtl
                  ? _buildRtlRow(items[i], i, showLocalAmount, safeLocalCurrency, safeExchangeRate, report)
                  : _buildLtrRow(items[i], i, showLocalAmount, safeLocalCurrency, safeExchangeRate, report),
            ),
          pw.TableRow(
            children: List.generate(columnWidths.length, (index) => pw.Container(height: 0)),
          ),
        ],
      ),
    ];
  }

  List<pw.Widget> _buildAddressPhoneItems(ReportModel com) {
    final items = <pw.Widget>[];
    if (com.partyPhone?.isNotEmpty == true) {
      items.add(verticalDivider(height: 10, width: 1));
      items.add(zText(text: com.partyPhone ?? '', fontSize: 10));
    }
    if (com.partyAddress?.isNotEmpty == true) {
      items.add(verticalDivider(height: 10, width: 1));
      items.add(zText(text: com.partyAddress ?? '', fontSize: 10));
    }
    if (com.partyCity?.isNotEmpty == true) {
      items.add(verticalDivider(height: 10, width: 1));
      items.add(zText(text: com.partyCity ?? '', fontSize: 10));
    }
    if (com.partyProvince?.isNotEmpty == true) {
      items.add(verticalDivider(height: 10, width: 1));
      items.add(zText(text: com.partyProvince ?? '', fontSize: 10));
    }
    return items;
  }

  bool _hasAnyAddressPhoneInfo(ReportModel com) {
    return com.partyPhone?.isNotEmpty == true ||
        com.partyAddress?.isNotEmpty == true ||
        com.partyCity?.isNotEmpty == true ||
        com.partyProvince?.isNotEmpty == true;
  }

  pw.Widget _invoiceHeaderWidget({
    required String language,
    required String invoiceType,
    required String invoiceNumber,
    required DateTime? invoiceDate,
    required String customerSupplierName,
    required bool isSale,
    required ReportModel com,
    required String? reference,
    required StkAccountModel? account,
  }) {
    final invoiceTitle = invoiceType.toLowerCase().contains('sale')
        ? tr(text: 'SEL', tr: language)
        : tr(text: 'PUR', tr: language);
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 0, horizontal: 3),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            children: [
              pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.center,
                children: [
                  pw.Row(
                    children: [
                      if (language == 'en') ...[
                        zText(
                          text: invoiceTitle,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: _InvoiceColors.primaryDark,
                        ),
                        pw.SizedBox(width: 2),
                        zText(
                          text: tr(text: 'invoiceNumber', tr: language),
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: _InvoiceColors.primaryDark,
                        ),
                      ],
                      if (language == 'fa' || language == 'ar') ...[
                        zText(
                          text: tr(text: 'invoiceNumber', tr: language),
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: _InvoiceColors.primaryDark,
                        ),
                        pw.SizedBox(width: 3),
                        zText(
                          text: invoiceTitle,
                          fontSize: 10,
                          fontWeight: pw.FontWeight.bold,
                          color: _InvoiceColors.primaryDark,
                        ),
                      ],
                      verticalDivider(height: 10, width: 1),
                      zText(text: invoiceNumber, fontSize: 10),
                    ],
                  ),
                ],
              ),
              pw.Spacer(),
              pw.Row(
                children: [
                  zText(
                    text: tr(text: 'invoiceDate', tr: language),
                    fontSize: 10,
                    color: _InvoiceColors.primaryDark,
                    fontWeight: pw.FontWeight.bold,
                  ),
                  verticalDivider(height: 10, width: 1),
                  pw.Row(
                    crossAxisAlignment: pw.CrossAxisAlignment.center,
                    children: [
                      zText(
                        text: invoiceDate?.shamsiDateFormatted ?? DateTime.now().shamsiDateFormatted,
                        fontSize: 10,
                        fontWeight: pw.FontWeight.bold,
                        color: _InvoiceColors.primaryDark,
                      ),
                      verticalDivider(height: 10, width: 1),
                      zText(
                        text: invoiceDate?.toFormattedDate() ?? DateTime.now().toFormattedDate(),
                        fontSize: 9,
                        fontWeight: pw.FontWeight.bold,
                        color: _InvoiceColors.accentText,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          pw.SizedBox(height: 4),
          pw.Row(
            children: [
              pw.Expanded(
                child: _customerSupplierInfo(
                  language: language,
                  customerSupplierName: customerSupplierName,
                  isSale: isSale,
                  account: account,
                ),
              ),
              if (_hasAnyAddressPhoneInfo(com))
                pw.Row(
                  children: [
                    zText(
                      text: tr(text: 'addressAndPhone', tr: language),
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: _InvoiceColors.primaryDark,
                    ),
                    ..._buildAddressPhoneItems(com),
                  ],
                ),
            ],
          ),
          pw.SizedBox(height: 4),
        ],
      ),
    );
  }

  pw.Widget _customerSupplierInfo({
    required String language,
    required String customerSupplierName,
    required bool isSale,
    required StkAccountModel? account,
  }) {
    final title = isSale
        ? tr(text: 'customer', tr: language)
        : tr(text: 'supplier', tr: language);
    var accountInfo = '';
    if (account != null && account.accNumber != null && account.accName?.isNotEmpty == true) {
      accountInfo = '${account.accName}';
    }
    return pw.Container(
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          zText(
            text: '$title :',
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: _InvoiceColors.primaryDark,
          ),
          pw.SizedBox(width: 4),
          zText(text: customerSupplierName, fontSize: 10),
          if (accountInfo.isNotEmpty) ...[
            verticalDivider(height: 8, width: 1),
            zText(text: accountInfo, fontSize: 10),
          ],
        ],
      ),
    );
  }

  /// ============================================================
  /// LTR ROW
  /// ============================================================
  List<pw.Widget> _buildLtrRow(
      InvoiceItem item,
      int index,
      bool showLocalAmount,
      String localCurrency,
      double exchangeRate,
      ReportModel report,
      ) {
    final isWholeSale = report.visible?.isWholeSale ?? false;
    final totalQty = (item.quantity * item.batch).toStringAsFixed(0);
    final localUnitPrice = (item.unitPrice * exchangeRate).toAmount(decimal: 2);
    final totalLocalAmount = (item.quantity * item.batch * item.unitPrice * exchangeRate).toAmount(decimal: 2);
    final widgets = <pw.Widget>[];

    widgets.add(pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.all(3),
      child: zText(text: (index + 1).toString(), fontSize: 10, color: _InvoiceColors.accentText),
    ));
    widgets.add(pw.Container(
      alignment: pw.Alignment.centerLeft,
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      child: zText(text: item.productName, fontSize: 12),
    ));
    widgets.add(pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.all(3),
      child: zText(text: item.quantity.toStringAsFixed(0), fontSize: 10),
    ));
    if (isWholeSale) {
      widgets.add(pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.all(3),
        child: zText(text: item.batch.toString(), fontSize: 10),
      ));
    }
    widgets.add(pw.Container(
      alignment: pw.Alignment.center,
      padding: const pw.EdgeInsets.all(3),
      child: zText(text: item.unit.isEmpty ? '-' : item.unit, fontSize: 10),
    ));
    if (isWholeSale) {
      widgets.add(pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.all(3),
        child: zText(
          text: totalQty,
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: _InvoiceColors.primaryDark,
        ),
      ));
    }
    if (showLocalAmount) {
      widgets.add(pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.all(3),
        child: zText(text: localUnitPrice, fontSize: 10),
      ));
      widgets.add(pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.all(3),
        child: zText(
          text: totalLocalAmount,
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: _InvoiceColors.primaryDark,
        ),
      ));
    } else {
      widgets.add(pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.all(3),
        child: zText(text: item.unitPrice.toAmount(decimal: 2), fontSize: 10),
      ));
      widgets.add(pw.Container(
        alignment: pw.Alignment.centerRight,
        padding: const pw.EdgeInsets.all(3),
        child: zText(
          text: item.total.toAmount(),
          fontSize: 10,
          fontWeight: pw.FontWeight.bold,
          color: _InvoiceColors.primaryDark,
        ),
      ));
    }
    return widgets;
  }

  /// ============================================================
  /// RTL ROW
  /// ============================================================
  List<pw.Widget> _buildRtlRow(
      InvoiceItem item,
      int index,
      bool showLocalAmount,
      String localCurrency,
      double exchangeRate,
      ReportModel report,
      ) {
    final isWholeSale = report.visible?.isWholeSale ?? false;
    final totalQty = (item.quantity * item.batch).toStringAsFixed(0);
    final localUnitPrice = (item.unitPrice * exchangeRate).toAmount(decimal: 2);
    final totalLocalAmount = (item.quantity * item.batch * item.unitPrice * exchangeRate).toAmount(decimal: 2);
    final widgets = <pw.Widget>[];

    pw.Widget numericCell(String text, {bool bold = false, pw.PdfColor? color}) {
      return pw.Container(
        alignment: pw.Alignment.center,
        padding: const pw.EdgeInsets.all(3),
        child: zText(
          text: text,
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      );
    }

    pw.Widget moneyCell(String text, {bool bold = false, pw.PdfColor? color}) {
      return pw.Container(
        alignment: pw.Alignment.centerLeft,
        padding: const pw.EdgeInsets.all(3),
        child: zText(
          text: text,
          fontSize: 10,
          fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: color,
        ),
      );
    }

    if (showLocalAmount) {
      widgets.add(moneyCell(totalLocalAmount, bold: true, color: _InvoiceColors.primaryDark));
    } else {
      widgets.add(moneyCell(item.total.toAmount(), bold: true, color: _InvoiceColors.primaryDark));
    }
    widgets.add(moneyCell(showLocalAmount ? localUnitPrice : item.unitPrice.toAmount(decimal: 2)));
    if (isWholeSale) {
      widgets.add(numericCell(totalQty, bold: true, color: _InvoiceColors.primaryDark));
    }
    widgets.add(numericCell(item.unit.isEmpty ? '-' : item.unit));
    if (isWholeSale) widgets.add(numericCell(item.batch.toString()));
    widgets.add(numericCell(item.quantity.toStringAsFixed(0)));
    widgets.add(pw.Container(
      alignment: pw.Alignment.centerRight,
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 3),
      child: zText(text: item.productName, fontSize: 12),
    ));
    widgets.add(numericCell((index + 1).toString(), color: _InvoiceColors.accentText));
    return widgets;
  }

  pw.Widget _paymentSummary({
    required String language,
    required double grandTotal,
    required double cashPayment,
    required double creditAmount,
    required StkAccountModel? account,
    required bool isSale,
    required List<InvoiceItem> items,
    String? remark,
    double? totalLocalAmount,
    String? localCurrency,
    String? baseCurrency,
    double? exchangeRate,
    double? subtotal,
    double? totalItemDiscount,
    double? generalDiscount,
    double? extraCharges,
  }) {
    final totalQty = items.fold<double>(0, (sum, item) => sum + item.quantity);
    final lang = NumberToWords.getLanguageFromLocale(Locale(language));
    final safeBaseCurrency = baseCurrency ?? '';
    final safeLocalCurrency = localCurrency ?? '';
    final safeExchangeRate = exchangeRate ?? 1.0;
    final needsConversion = localCurrency != null &&
        baseCurrency != null &&
        baseCurrency != localCurrency &&
        exchangeRate != null &&
        exchangeRate != 1.0;
    final effectiveSubtotal = subtotal ??
        items.fold<double>(0.0, (sum, item) => sum + ((item.quantity * item.batch) * item.unitPrice));
    final effectiveLocalSubtotal = effectiveSubtotal * safeExchangeRate;
    final totalDiscount = (totalItemDiscount ?? 0.0) + (generalDiscount ?? 0.0);
    final totalLocalDiscount = totalDiscount * safeExchangeRate;
    final effectiveExtraCharges = extraCharges ?? 0.0;
    final effectiveLocaleExtraCharges = effectiveExtraCharges * safeExchangeRate;
    final finalGrandTotal = effectiveSubtotal - totalDiscount + effectiveExtraCharges;
    final grandTotalLocal = finalGrandTotal * safeExchangeRate;
    final effectiveCashPayment = (needsConversion && cashPayment > 0)
        ? cashPayment * safeExchangeRate
        : cashPayment;
    final effectiveCreditAmount = (needsConversion && creditAmount > 0)
        ? creditAmount * safeExchangeRate
        : creditAmount;
    final amountForWords = needsConversion
        ? (totalLocalAmount ?? finalGrandTotal * safeExchangeRate)
        : finalGrandTotal;
    final parsedAmount = int.tryParse(
      double.tryParse(amountForWords.toString())?.toStringAsFixed(0) ?? '0',
    ) ??
        0;
    final amountInWords = NumberToWords.convert(parsedAmount, lang);
    final String accCcy;
    if (needsConversion && safeLocalCurrency.isNotEmpty) {
      accCcy = safeLocalCurrency;
    } else if (account?.accCurrency != null && account!.accCurrency!.isNotEmpty) {
      accCcy = account.accCurrency!;
    } else {
      accCcy = safeBaseCurrency;
    }
    final accountBalance = account != null
        ? double.tryParse(account.accBalance.toAmount()) ?? 0.0
        : 0.0;

    return pw.Container(
      width: 300,
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (finalGrandTotal != effectiveSubtotal)
            _buildCompactRow(
              language: language,
              label: tr(text: 'subtotal', tr: language),
              value: needsConversion ? effectiveLocalSubtotal : effectiveSubtotal,
              currency: needsConversion ? safeLocalCurrency : safeBaseCurrency,
              fontSize: 11,
            ),
          if (totalDiscount > 0)
            _buildCompactRow(
              language: language,
              label: tr(text: 'totalDiscount', tr: language),
              value: needsConversion ? -totalLocalDiscount : -totalDiscount,
              currency: needsConversion ? safeLocalCurrency : safeBaseCurrency,
              color: _InvoiceColors.negative,
              fontSize: 11,
            ),
          if (effectiveExtraCharges > 0)
            _buildCompactRow(
              language: language,
              label: tr(text: 'extraCharges', tr: language),
              value: needsConversion ? effectiveLocaleExtraCharges : effectiveExtraCharges,
              currency: needsConversion ? safeLocalCurrency : safeBaseCurrency,
              color: _InvoiceColors.warning,
              fontSize: 11,
            ),
          _buildGrandTotalCompact(
            label: tr(text: 'grandTotal', tr: language),
            value: needsConversion ? grandTotalLocal : finalGrandTotal,
            currency: needsConversion ? safeLocalCurrency : safeBaseCurrency,
            language: language,
            color: _InvoiceColors.primaryDark,
          ),
          pw.SizedBox(height: 3),
          if (cashPayment > 0)
            _buildCompactRow(
              language: language,
              label: tr(text: 'cashReceipt', tr: language),
              value: effectiveCashPayment,
              currency: needsConversion ? safeLocalCurrency : safeBaseCurrency,
              fontSize: 11,
            ),
          pw.SizedBox(height: 3),
          _buildCompactRow(
            language: language,
            label: tr(text: 'totalQty', tr: language),
            value: totalQty,
            decimalRange: 0,
            currency: '',
            fontSize: 11,
          ),
          if (account != null && creditAmount > 0) ...[
            _buildCompactRow(
              language: language,
              label: tr(text: 'previousBalance', tr: language),
              value: accountBalance,
              fontSize: 11,
              currency: accCcy,
            ),
            if (needsConversion)
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 5),
                child: pw.Row(
                  mainAxisAlignment: pw.MainAxisAlignment.start,
                  children: [
                    zText(
                      text: tr(text: 'exchangeRate', tr: language),
                      fontSize: 10,
                      color: _InvoiceColors.accentText,
                      textAlign: pw.TextAlign.start,
                    ),
                    pw.Spacer(),
                    zText(
                      text: '1 ${_getLocalizedCurrency(safeBaseCurrency, language)} = ${safeExchangeRate.toStringAsFixed(4)} ${_getLocalizedCurrency(safeLocalCurrency, language)}',
                      fontSize: 10,
                      color: _InvoiceColors.accentText,
                      textAlign: pw.TextAlign.end,
                    ),
                  ],
                ),
              ),
            _buildGrandTotalRow(
              label: tr(text: 'newBalance', tr: language),
              value: isSale
                  ? effectiveCreditAmount - accountBalance
                  : accountBalance - effectiveCreditAmount,
              currency: accCcy,
              language: language,
            ),
          ],
          pw.SizedBox(height: 3),
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.start,
            children: [
              zText(
                text: tr(text: 'amountInWords', tr: language),
                fontSize: 8,
                color: _InvoiceColors.accentText,
                textAlign: pw.TextAlign.start,
              ),
              verticalDivider(height: 10, width: 1),
              pw.Expanded(
                child: zText(
                  text: '$amountInWords ${accCcy == 'USD' ? tr(text: 'usd', tr: language) : accCcy == 'AFN' ? tr(text: 'afn', tr: language) : accCcy == 'CNY' ? tr(text: 'cny', tr: language) : accCcy}',
                  fontSize: 8,
                  textAlign: pw.TextAlign.start,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  pw.Widget _buildGrandTotalCompact({
    required String label,
    required double value,
    required String currency,
    required String language,
    int decimalRange = 2,
    pw.PdfColor color = _InvoiceColors.primaryDark,
  }) {
    final displayValue = value.toAmount(decimal: decimalRange);
    final localizedCurrency = _getLocalizedCurrency(currency, language);
    final displayCurrency = currency.isEmpty ? '' : ' $localizedCurrency';
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 3),
      padding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 6),
      decoration: pw.BoxDecoration(
        color: _InvoiceColors.primaryLight,
        borderRadius: pw.BorderRadius.circular(2),
        border: pw.Border.all(color: _InvoiceColors.border, width: 0.6),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: zText(
              text: label,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: _InvoiceColors.primaryDark,
              textAlign: pw.TextAlign.start,
            ),
          ),
          zText(
            text: '$displayValue$displayCurrency',
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            textAlign: pw.TextAlign.end,
            color: color,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildGrandTotalRow({
    required String label,
    required double value,
    required String currency,
    required String language,
    int decimalRange = 2,
  }) {
    final displayValue = value.toAmount(decimal: decimalRange);
    final localizedCurrency = _getLocalizedCurrency(currency, language);
    final displayCurrency = currency.isEmpty ? '' : ' $localizedCurrency';
    final isNegative = value < 0;
    final bgColor = isNegative
        ? const pw.PdfColor.fromInt(0xFFFFEBEE)
        : _InvoiceColors.primaryLight;
    final textColor = isNegative ? _InvoiceColors.negative : _InvoiceColors.primaryDark;
    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 3),
      padding: const pw.EdgeInsets.symmetric(vertical: 3, horizontal: 6),
      decoration: pw.BoxDecoration(
        color: bgColor,
        borderRadius: pw.BorderRadius.circular(2),
        border: pw.Border.all(color: _InvoiceColors.border, width: 0.6),
      ),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: zText(
              text: label,
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
              color: _InvoiceColors.primaryDark,
              textAlign: pw.TextAlign.start,
            ),
          ),
          zText(
            text: '$displayValue$displayCurrency',
            fontSize: 12,
            fontWeight: pw.FontWeight.bold,
            textAlign: pw.TextAlign.end,
            color: textColor,
          ),
        ],
      ),
    );
  }

  pw.Widget _buildCompactRow({
    required String label,
    required double value,
    int? decimalRange,
    required String currency,
    required String language,
    bool isBold = false,
    pw.PdfColor? color,
    double fontSize = 9,
  }) {
    final displayValue = value.toAmount(decimal: decimalRange ?? 2);
    final localizedCurrency = _getLocalizedCurrency(currency, language);
    final displayCurrency = currency.isEmpty ? '' : ' $localizedCurrency';
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: language == 'en' ? 1 : 0, horizontal: 5),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: zText(
              text: label,
              fontSize: fontSize,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: _InvoiceColors.primaryDark,
              textAlign: pw.TextAlign.start,
            ),
          ),
          pw.SizedBox(width: 10),
          pw.Container(
            alignment: pw.Alignment.centerRight,
            child: zText(
              text: '$displayValue$displayCurrency',
              fontSize: fontSize,
              fontWeight: isBold ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getLocalizedCurrency(String currencyCode, String language) {
    if (language == 'en') return currencyCode;
    switch (currencyCode.toUpperCase()) {
      case 'USD':
        return 'دالر';
      case 'AFN':
        return 'افغانی';
      case 'EUR':
      case 'EURO':
        return 'یورو';
      default:
        return currencyCode;
    }
  }
}
