import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart' as pw;
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:shipping/Features/Date/shamsi_converter.dart';
import 'package:shipping/Features/Widgets/extensions.dart';
import '../../../../../../../../Features/PrintSettings/print_services.dart';
import '../../../../../../../../Features/PrintSettings/report_model.dart';
import '../../../../../../../Features/PrintSettings/PaperSize/paper_size.dart';
import '../model/shp_goods_model.dart';

class GoodsReceiptPrintSettings extends PrintServices {
  static final primaryColor = pw.PdfColor.fromHex('#1E407C');
  static final accentColor  = pw.PdfColor.fromHex('#00A8E8');

  // ═══════════════════════════════════════════════════════════════
  // PREVIEW
  // ═══════════════════════════════════════════════════════════════
  Future<pw.Document> printPreview({
    required String language,
    required ReportModel company,
    required pw.PageOrientation orientation,
    required GoodsModel info,
    required pw.PdfPageFormat pageFormat,
  }) {
    return _generate(
      report: company,
      info: info,
      language: language,
      orientation: orientation,
      pageFormat: pageFormat,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // PRINT
  // ═══════════════════════════════════════════════════════════════
  Future<void> printDocument({
    required GoodsModel info,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required Printer selectedPrinter,
    required pw.PdfPageFormat pageFormat,
    required int copies,
    required String pages,
  }) async {
    final cleanFormat = PdfFormatHelper.getPrinterFriendlyFormat(pageFormat);

    final document = await _generate(
      report: company,
      info: info,
      language: language,
      orientation: orientation,
      pageFormat: cleanFormat,
    );

    final bytes = await document.save();
    await Printing.sharePdf(
      bytes: bytes,
      filename: 'goods_receipt_${info.receivingNo}.pdf',
    );
  }

  Future<void> createDocument({
    required GoodsModel info,
    required String language,
    required pw.PageOrientation orientation,
    required ReportModel company,
    required pw.PdfPageFormat pageFormat,
  }) async {
    final document = await _generate(
      report: company,
      info: info,
      language: language,
      orientation: orientation,
      pageFormat: pageFormat,
    );

    await saveDocument(
      suggestedName: 'GoodsReceipt_${info.receivingNo}.pdf',
      pdf: document,
    );
  }

  // ═══════════════════════════════════════════════════════════════
  // Core builder
  // ═══════════════════════════════════════════════════════════════
  Future<pw.Document> _generate({
    required String language,
    required ReportModel report,
    required GoodsModel info,
    required pw.PageOrientation orientation,
    required pw.PdfPageFormat pageFormat,
  }) async {
    final document = pw.Document();
    final prebuiltHeader = await header(report: report);

    final ByteData imageData =
    await rootBundle.load('assets/images/zaitoonLogo.png');
    final Uint8List imageBytes = imageData.buffer.asUint8List();
    final pw.MemoryImage logoImage = pw.MemoryImage(imageBytes);

    document.addPage(
      pw.MultiPage(
        maxPages: 1000,
        margin: const pw.EdgeInsets.symmetric(horizontal: 25, vertical: 10),
        pageFormat: pageFormat,
        textDirection: documentLanguage(language: language),
        orientation: orientation,
        build: (context) => [
          _receiptHeader(language: language, info: info),
          _customerAndStorageBox(language: language, info: info),
          _itemsTable(language: language, info: info),
          pw.SizedBox(height: 8),
          _totalsBox(language: language, info: info),
          pw.SizedBox(height: 8),
          _signatureRow(language: language),
        ],
        header: (context) => prebuiltHeader,
        footer: (context) => footer(
          report: report,
          context: context,
          language: language,
          logoImage: logoImage,
        ),
      ),
    );
    return document;
  }

  // ── Title ────────────────────────────────────────────────────
  pw.Widget _receiptHeader({
    required String language,
    required GoodsModel info,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: pw.Row(
        children: [
          pw.Expanded(
            child: zText(
              text: tr(text: 'goodsReceipt', tr: language),
              fontSize: 16,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          zText(
            text: '${tr(text: 'receiptNo', tr: language)}: ${info.receivingNo}',
            fontSize: 9,
          ),
          pw.SizedBox(width: 8),
          zText(
            text: '${tr(text: 'date', tr: language)}: ${info.entryDate.toFormattedDate()} | ${info.entryDate?.shamsiDateString}',
            fontSize: 9,
          ),
        ],
      ),
    );
  }

  // ── Customer + Storage ───────────────────────────────────────
  pw.Widget _customerAndStorageBox({
    required String language,
    required GoodsModel info,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 2),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [

          // ── Row 1: Customer name | Customer code | Date ────────────────
          pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Expanded(
                flex: 3,
                child: _kv(
                  label: tr(text: 'customer', tr: language),
                  value: info.fullName,
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 2,
                child: _kv(
                  label: tr(text: 'customerCode', tr: language),
                  value: info.customerCode,
                ),
              ),
              pw.SizedBox(width: 12),
              _kv(
                label: tr(text: 'storage', tr: language),
                value: info.stgName,
              ),
            ],
          ),


          // ── Row 2: Storage | Remarks ───────────────────────────────────
          if(info.remarks!=null)...[
            pw.SizedBox(height: 2),
            _kv(
              label: tr(text: 'remark', tr: language),
              value: (info.remarks ?? '').isNotEmpty ? info.remarks! : '',
            ),
          ],

        ],
      ),
    );
  }

  // ── Items table ──────────────────────────────────────────────
  pw.Widget _itemsTable({
    required String language,
    required GoodsModel info,
  }) {
    const idxW = 22.0;
    const unitW = 42.0;
    const qtyW = 40.0;
    const qppW = 40.0;
    const dimW = 32.0;
    const tCbmW = 54.0;
    const wtW = 56.0;
    const tWtW = 54.0;

    final isRtl = language != "en";

    pw.Widget h(String t, double w) => pw.SizedBox(
      width: w,
      child: zText(
        text: t,
        fontSize: 7.5,
        color: pw.PdfColors.white,
        fontWeight: pw.FontWeight.bold,
        textAlign: pw.TextAlign.right,
      ),
    );

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(vertical: 5, horizontal: 4),
          decoration: pw.BoxDecoration(
            gradient: pw.LinearGradient(
              colors: [primaryColor, accentColor],
            ),
          ),
          child: pw.Row(
            children: [
              pw.SizedBox(
                width: idxW,
                child: zText(
                  text: '#',
                  fontSize: 7.5,
                  color: pw.PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  textAlign: pw.TextAlign.center,
                ),
              ),
              pw.Expanded(
                child: zText(
                  text: tr(text: 'itemDescription', tr: language),
                  fontSize: 7.5,
                  color: pw.PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  textAlign: isRtl ? pw.TextAlign.right : pw.TextAlign.left,
                ),
              ),
              h(tr(text: 'unit', tr: language), unitW),
              h(tr(text: 'qty', tr: language), qtyW),
              h(tr(text: 'qtyPcs', tr: language), qppW),
              h(tr(text: 'length', tr: language), dimW),
              h(tr(text: 'width', tr: language), dimW),
              h(tr(text: 'height', tr: language), dimW),
              h(tr(text: 'totalCbm', tr: language), tCbmW),
              h(tr(text: 'weight', tr: language), wtW),
              h(tr(text: 'totalWeight', tr: language), tWtW),
            ],
          ),
        ),
        for (int i = 0; i < info.items.length; i++)
          _itemRow(
            language: language,
            i: i,
            item: info.items[i],
            widths: {
              'idx': idxW,
              'unit': unitW,
              'qty': qtyW,
              'qpp': qppW,
              'dim': dimW,
              'tcbm': tCbmW,
              'wt': wtW,
              'twt': tWtW,
            },
          ),
      ],
    );
  }

  pw.Widget _itemRow({
    required String language,
    required int i,
    required GoodsItemModel item,
    required Map<String, double> widths,
  }) {
    final isRtl = language != "en";
    final align = isRtl ? pw.TextAlign.right : pw.TextAlign.left;

    pw.Widget cell(String t, double w) => pw.SizedBox(
      width: w,
      child: zText(text: t, fontSize: 7.5, textAlign: pw.TextAlign.right),
    );

    final totalWeight =
    (item.itemWeight * item.itemQty).toStringAsFixed(2);

    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      decoration: pw.BoxDecoration(
        color: i.isOdd ? pw.PdfColors.grey200 : null,
      ),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: widths['idx']!,
            child: zText(
              text: '${i + 1}',
              fontSize: 7.5,
              textAlign: pw.TextAlign.center,
            ),
          ),
          pw.Expanded(
            child: zText(
              text: item.itemName,
              fontSize: 7.5,
              textAlign: align,
            ),
          ),
          cell(item.itemUnit, widths['unit']!),
          cell('${item.itemQty}', widths['qty']!),
          cell('${item.itemQtyPerPiece}', widths['qpp']!),
          cell(_fmtD(item.itemLength), widths['dim']!),
          cell(_fmtD(item.itemWidth), widths['dim']!),
          cell(_fmtD(item.itemHeight), widths['dim']!),
          cell(item.totalCBM.toAmount(decimal: 3), widths['tcbm']!),
          cell(item.itemWeight.toAmount(decimal: 2), widths['wt']!),
          cell(totalWeight, widths['twt']!),
        ],
      ),
    );
  }

  // ── Totals ───────────────────────────────────────────────────
  pw.Widget _totalsBox({
    required String language,
    required GoodsModel info,
  }) {
    final totalCbm = info.items.fold<double>(
      0.0,
          (s, it) => s + (double.tryParse(it.totalCBM) ?? 0),
    );
    final totalWeight = info.items.fold<double>(
      0.0,
          (s, it) => s + (it.itemWeight * it.itemQty),
    );
    final totalQty = info.items.fold<int>(0, (s, it) => s + it.itemQty);

    return pw.Container(
      margin: const pw.EdgeInsets.only(top: 4),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.end,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              buildSummary(
                distance: 150,
                label: tr(text: 'receiptSummary', tr: language),
                value: "",
                fontSize: 11,
                isEmphasized: true,
              ),
              pw.SizedBox(height: 2),
              pw.Container(
                height: 0.7,
                width: 230,
                decoration: pw.BoxDecoration(
                  gradient: pw.LinearGradient(
                    colors: [primaryColor, accentColor],
                  ),
                ),
              ),
              pw.SizedBox(height: 4),
              buildSummary(
                distance: 100,
                label: tr(text: 'totalQty', tr: language),
                value: '$totalQty',
              ),
              pw.SizedBox(height: 1),
              buildSummary(
                distance: 100,
                label: tr(text: 'totalCbm', tr: language),
                value: '${totalCbm.toStringAsFixed(3)} CBM',
              ),
              pw.SizedBox(height: 1),
              buildSummary(
                distance: 100,
                label: tr(text: 'totalWeight', tr: language),
                value: '${totalWeight.toStringAsFixed(2)} kg',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Signatures ───────────────────────────────────────────────
  pw.Widget _signatureRow({required String language}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        _sigBlock(tr(text: 'customerSignature', tr: language)),
        _sigBlock(tr(text: 'authorizedSignature', tr: language)),
      ],
    );
  }

  pw.Widget _sigBlock(String label) => pw.Column(
    children: [
      pw.SizedBox(height: 30),
      pw.Container(
        height: 0.6,
        width: 120,
        decoration: pw.BoxDecoration(
          gradient: pw.LinearGradient(
            colors: [primaryColor, accentColor],
          ),
        ),
      ),
      pw.SizedBox(height: 4),
      zText(text: label, fontSize: 8),
    ],
  );

  pw.Widget _kv({required String label, required String value}) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 1.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 40,
            child: zText(
              text: '$label:',
              fontSize: 8,
              color: pw.PdfColors.grey700,
            ),
          ),
          zText(text: value, fontSize: 8),
        ],
      ),
    );
  }

  static String _fmtD(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toStringAsFixed(2);
}