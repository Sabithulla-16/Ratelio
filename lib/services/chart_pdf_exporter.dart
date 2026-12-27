import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import '../models/currency.dart';
import '../models/rate_observation.dart';
import '../utils/formatters.dart';
import 'pdf_saver.dart';

/// Exports historical exchange rate observations for the selected range as a PDF.
class ChartPdfExporter {
  ChartPdfExporter._();

  static Future<Uint8List> buildPdf({
    required Currency base,
    required Currency quote,
    required TimeRange range,
    required List<RateObservation> observations,
    required int decimalPlaces,
    Uint8List? logoBytes,
  }) async {
    final doc = pw.Document();
    final logoImage = logoBytes != null ? pw.MemoryImage(logoBytes) : null;
    final cyan = PdfColor.fromHex('#0891B2');
    final cyanBg = PdfColor.fromHex('#CFFAFE');
    final graphite = PdfColor.fromHex('#202B36');
    final muted = PdfColor.fromHex('#718096');
    final border = PdfColor.fromHex('#E2E8F0');
    final positive = PdfColor.fromHex('#16A34A');
    final negative = PdfColor.fromHex('#DC2626');

    final startRate = observations.first.rate;
    final latestRate = observations.last.rate;
    final highRate =
        observations.map((e) => e.rate).reduce((a, b) => a > b ? a : b);
    final lowRate =
        observations.map((e) => e.rate).reduce((a, b) => a < b ? a : b);
    final pctChange =
        startRate == 0 ? 0.0 : ((latestRate - startRate) / startRate) * 100.0;
    final exportedAt = DateTime.now();

    final fromDate = Formatters.date(observations.first.date);
    final toDate = Formatters.date(observations.last.date);

    // Note: built-in PDF Helvetica lacks currency symbols like ₹/€ safely,
    // so we display clean ISO codes in the PDF table for universal rendering.
    final rows = observations
        .reversed
        .map(
          (obs) => [
            Formatters.date(obs.date),
            obs.dateIso,
            '${Formatters.rate(obs.rate, decimalPlaces)} ${quote.code}',
          ],
        )
        .toList();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        header: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Row(
                  children: [
                    if (logoImage != null) ...[
                      pw.Image(logoImage, width: 32, height: 32),
                      pw.SizedBox(width: 10),
                    ],
                    pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'Ratelio',
                          style: pw.TextStyle(
                            fontSize: 20,
                            fontWeight: pw.FontWeight.bold,
                            color: cyan,
                          ),
                        ),
                        pw.SizedBox(height: 2),
                        pw.Text(
                          'Exchange Rate History Report',
                          style: pw.TextStyle(
                            fontSize: 12,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: pw.BoxDecoration(
                    color: cyanBg,
                    borderRadius: pw.BorderRadius.circular(12),
                  ),
                  child: pw.Text(
                    'Range: ${range.label}',
                    style: pw.TextStyle(
                      fontSize: 10,
                      fontWeight: pw.FontWeight.bold,
                      color: graphite,
                    ),
                  ),
                ),
              ],
            ),
            pw.SizedBox(height: 8),
            pw.Divider(color: border, thickness: 1),
            pw.SizedBox(height: 10),
          ],
        ),
        footer: (context) => pw.Column(
          children: [
            pw.Divider(color: border, thickness: 0.7),
            pw.SizedBox(height: 4),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(
                  'Ratelio reference exchange rates | Exported ${Formatters.date(exportedAt)} ${Formatters.time(exportedAt)}',
                  style: pw.TextStyle(fontSize: 8.5, color: muted),
                ),
                pw.Text(
                  'Page ${context.pageNumber} of ${context.pagesCount}',
                  style: pw.TextStyle(fontSize: 8.5, color: muted),
                ),
              ],
            ),
          ],
        ),
        build: (context) => [
          pw.Text(
            '${base.code} (${base.name}) -> ${quote.code} (${quote.name})',
            style: pw.TextStyle(
              fontSize: 15,
              fontWeight: pw.FontWeight.bold,
              color: graphite,
            ),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            'Period: $fromDate to $toDate  (${observations.length} observations)',
            style: pw.TextStyle(fontSize: 10, color: muted),
          ),
          pw.SizedBox(height: 14),

          // Summary Stats Row
          pw.Container(
            padding: const pw.EdgeInsets.all(12),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: border),
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                _statBox('START', Formatters.rate(startRate, decimalPlaces), graphite, muted),
                _statBox('LATEST', Formatters.rate(latestRate, decimalPlaces), graphite, muted),
                _statBox('HIGH', Formatters.rate(highRate, decimalPlaces), graphite, muted),
                _statBox('LOW', Formatters.rate(lowRate, decimalPlaces), graphite, muted),
                _statBox(
                  'CHANGE (${range.label})',
                  Formatters.percent(pctChange),
                  pctChange >= 0 ? positive : negative,
                  muted,
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 16),
          pw.Text(
            'Historical Observations (Newest First)',
            style: pw.TextStyle(
              fontSize: 11,
              fontWeight: pw.FontWeight.bold,
              color: graphite,
            ),
          ),
          pw.SizedBox(height: 8),

          pw.TableHelper.fromTextArray(
            headers: const ['Date', 'ISO Date', 'Exchange Rate (1 unit)'],
            data: rows,
            border: pw.TableBorder.all(color: border, width: 0.6),
            headerStyle: pw.TextStyle(
              fontSize: 9.5,
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
            ),
            headerDecoration: pw.BoxDecoration(color: cyan),
            cellStyle: pw.TextStyle(fontSize: 9, color: graphite),
            cellPadding: const pw.EdgeInsets.symmetric(
              horizontal: 8,
              vertical: 5,
            ),
            oddRowDecoration: const pw.BoxDecoration(
              color: PdfColor.fromInt(0xFFF4F6F8),
            ),
            columnWidths: {
              0: const pw.FlexColumnWidth(1.4),
              1: const pw.FlexColumnWidth(1.2),
              2: const pw.FlexColumnWidth(1.6),
            },
            cellAlignments: {
              0: pw.Alignment.centerLeft,
              1: pw.Alignment.centerLeft,
              2: pw.Alignment.centerRight,
            },
          ),
        ],
      ),
    );

    return doc.save();
  }

  static pw.Widget _statBox(
    String label,
    String value,
    PdfColor valueColor,
    PdfColor labelColor,
  ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          label,
          style: pw.TextStyle(
            fontSize: 7.5,
            fontWeight: pw.FontWeight.bold,
            color: labelColor,
          ),
        ),
        pw.SizedBox(height: 2),
        pw.Text(
          value,
          style: pw.TextStyle(
            fontSize: 11,
            fontWeight: pw.FontWeight.bold,
            color: valueColor,
          ),
        ),
      ],
    );
  }

  static Future<String> exportAndDownload({
    required Currency base,
    required Currency quote,
    required TimeRange range,
    required List<RateObservation> observations,
    required int decimalPlaces,
  }) async {
    Uint8List? logoBytes;
    try {
      final data = await rootBundle.load('assets/images/ratelio_logo.png');
      logoBytes = data.buffer.asUint8List();
    } catch (_) {
      logoBytes = null;
    }

    final bytes = await buildPdf(
      base: base,
      quote: quote,
      range: range,
      observations: observations,
      decimalPlaces: decimalPlaces,
      logoBytes: logoBytes,
    );
    final filename =
        'Ratelio_${base.code}_${quote.code}_${range.label}.pdf';
    return savePdfFile(bytes, filename);
  }
}
