import 'dart:typed_data';
import 'package:flutter/material.dart' show DateTimeRange;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../../features/sales/domain/models/sale.dart';
import '../../features/reports/domain/models/report_summary.dart';
import '../../core/utils/currency_formatter.dart';
import 'package:intl/intl.dart';
import '../../core/services/language_service.dart';

class PdfService {
  static Future<Uint8List> generateReceipt(
    Sale sale,
    String businessName,
    String currency, {
    AppLanguage language = AppLanguage.swahili,
  }) async {
    final pdf = pw.Document();
    final l10n = L10n(language);
    final dateStr = DateFormat('dd/MM/yyyy HH:mm').format(sale.createdAt);

    pdf.addPage(
      pw.Page(
        pageFormat: const PdfPageFormat(80 * PdfPageFormat.mm, double.infinity, marginAll: 5 * PdfPageFormat.mm),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(businessName, style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      sale.receivedAmount >= sale.payableAmount ? l10n.receipt : l10n.creditReceipt,
                      style: const pw.TextStyle(fontSize: 12),
                    ),
                    pw.Divider(),
                  ],
                ),
              ),
              pw.Text('${l10n.date}: $dateStr', style: const pw.TextStyle(fontSize: 9)),
              pw.SizedBox(height: 8),
              pw.TableHelper.fromTextArray(
                border: null,
                headerStyle: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold),
                cellStyle: const pw.TextStyle(fontSize: 9),
                headerDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(width: 0.5))),
                headers: [l10n.item, l10n.quantityShort, l10n.total],
                data: sale.items
                    .map((item) => [
                          item.productName,
                          item.quantity.toString(),
                          CurrencyFormatter.format(item.subtotal, currency: ''),
                        ])
                    .toList(),
                cellAlignment: pw.Alignment.centerRight,
                cellAlignments: {0: pw.Alignment.centerLeft},
              ),
              pw.Divider(),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(l10n.total, style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                  pw.Text(CurrencyFormatter.format(sale.totalAmount, currency: currency),
                      style: pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold)),
                ],
              ),
              pw.SizedBox(height: 4),
              pw.Text('${l10n.paymentMethod}: ${sale.paymentMethod.name.toUpperCase()}',
                  style: const pw.TextStyle(fontSize: 9)),
              pw.SizedBox(height: 10),
              pw.Center(
                child: pw.Text(l10n.thankYou, style: const pw.TextStyle(fontSize: 8)),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  static Future<Uint8List> generateReport(
    ReportSummary summary,
    String businessName,
    String currency,
    DateTimeRange period, {
    AppLanguage language = AppLanguage.swahili,
  }) async {
    final pdf = pw.Document();
    final l10n = L10n(language);
    final locale = language == AppLanguage.swahili ? 'sw' : 'en';

    final dateStr = DateFormat('dd MMM yyyy HH:mm', locale).format(DateTime.now());
    final periodStr =
        '${DateFormat('dd MMM', locale).format(period.start)} - ${DateFormat('dd MMM yyyy', locale).format(period.end)}';

    // Rangi za chapa (Digital/Modern palette)
    const primaryColor = PdfColor.fromInt(0xFF4FD8B0); // Teal
    const secondaryColor = PdfColor.fromInt(0xFFF0B255); // Amber
    const criticalColor = PdfColor.fromInt(0xFFEF7B6D); // Coral
    const darkBlue = PdfColor.fromInt(0xFF0B1F3A);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(32),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.centerRight,
          margin: const pw.EdgeInsets.only(top: 10),
          padding: const pw.EdgeInsets.only(top: 5),
          decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
          child: pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text('FalconBusiness Business System', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
              pw.Text('Ukurasa ${context.pageNumber} wa ${context.pagesCount}', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
            ],
          ),
        ),
        build: (pw.Context context) {
          return [
            // Header
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(businessName.toUpperCase(), style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold, color: darkBlue)),
                    pw.SizedBox(height: 4),
                    pw.Container(
                      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: const pw.BoxDecoration(
                        color: primaryColor,
                        borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
                      ),
                      child: pw.Text(l10n.financialReport, style: pw.TextStyle(fontSize: 10, color: PdfColors.white, fontWeight: pw.FontWeight.bold)),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.end,
                  children: [
                    pw.Text('${l10n.period}:', style: pw.TextStyle(fontSize: 10, color: PdfColors.grey700, fontWeight: pw.FontWeight.bold)),
                    pw.Text(periodStr, style: const pw.TextStyle(fontSize: 10)),
                    pw.SizedBox(height: 4),
                    pw.Text('${l10n.generatedAt}: $dateStr', style: pw.TextStyle(fontSize: 8, color: PdfColors.grey500)),
                  ],
                ),
              ],
            ),
            pw.SizedBox(height: 30),

            // Main Metrics
            pw.Row(
              children: [
                _buildMetricCard(l10n.totalSales, CurrencyFormatter.format(summary.totalSales, currency: currency), primaryColor),
                pw.SizedBox(width: 15),
                _buildMetricCard(l10n.expenses, CurrencyFormatter.format(summary.totalExpenses, currency: currency), criticalColor),
                pw.SizedBox(width: 15),
                _buildMetricCard(l10n.netProfit, CurrencyFormatter.format(summary.netProfit, currency: currency), darkBlue, isLarge: true),
              ],
            ),
            pw.SizedBox(height: 15),

            // Secondary Metrics (Debt)
            pw.Row(
              children: [
                _buildMetricCard(l10n.creditSales, CurrencyFormatter.format(summary.totalCreditSales, currency: currency), secondaryColor),
                pw.SizedBox(width: 15),
                _buildMetricCard(l10n.debtCollected, CurrencyFormatter.format(summary.totalDebtCollected, currency: currency), primaryColor),
                pw.SizedBox(width: 15),
                _buildMetricCard(l10n.costOfGoods, CurrencyFormatter.format(summary.totalCost, currency: currency), PdfColor(darkBlue.red, darkBlue.green, darkBlue.blue, 0.7)),
              ],
            ),
            pw.SizedBox(height: 40),

            // Daily Table
            pw.Text(l10n.dailyBreakdown, style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold, color: darkBlue)),
            pw.Divider(color: darkBlue, thickness: 1.5),
            pw.SizedBox(height: 10),
            pw.TableHelper.fromTextArray(
              headers: [
                l10n.translate('Tarehe', 'Date'),
                l10n.translate('Oda', 'Orders'),
                l10n.translate('Mauzo', 'Sales'),
                l10n.translate('Faida', 'Profit')
              ],
              data: summary.dailyData.map((d) => [
                DateFormat('dd MMM', locale).format(d.date),
                d.orders.toString(),
                CurrencyFormatter.format(d.sales, currency: currency),
                CurrencyFormatter.format(d.profit, currency: currency),
              ]).toList(),
              headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
              headerDecoration: const pw.BoxDecoration(color: darkBlue),
              cellAlignment: pw.Alignment.centerRight,
              cellAlignments: {0: pw.Alignment.centerLeft},
              rowDecoration: const pw.BoxDecoration(border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey200, width: 0.5))),
              oddRowDecoration: const pw.BoxDecoration(color: PdfColors.grey50),
            ),

            pw.SizedBox(height: 40),
            // Two columns for Expense & Category charts (Text representation)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(l10n.translate('Matumizi kwa Jamii', 'Expenses by Category'), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 10),
                      ...summary.expensesByCategory.entries.map((e) => pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(e.key, style: const pw.TextStyle(fontSize: 9)),
                            pw.Text(CurrencyFormatter.format(e.value, currency: currency), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
                pw.SizedBox(width: 40),
                pw.Expanded(
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(l10n.translate('Mauzo kwa Bidhaa', 'Sales by Product'), style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold)),
                      pw.SizedBox(height: 10),
                      ...summary.salesByCategory.entries.take(8).map((e) => pw.Padding(
                        padding: const pw.EdgeInsets.symmetric(vertical: 2),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                          children: [
                            pw.Text(e.key.length > 20 ? '${e.key.substring(0, 18)}..' : e.key, style: const pw.TextStyle(fontSize: 9)),
                            pw.Text(CurrencyFormatter.format(e.value, currency: currency), style: pw.TextStyle(fontSize: 9, fontWeight: pw.FontWeight.bold)),
                          ],
                        ),
                      )),
                    ],
                  ),
                ),
              ],
            ),
          ];
        },
      ),
    );

    return pdf.save();
  }

  static pw.Widget _buildMetricCard(String title, String value, PdfColor color, {bool isLarge = false}) {
    return pw.Expanded(
      child: pw.Container(
        padding: const pw.EdgeInsets.all(12),
        decoration: pw.BoxDecoration(
          color: isLarge ? color : PdfColors.white,
          borderRadius: const pw.BorderRadius.all(pw.Radius.circular(8)),
          border: isLarge ? null : pw.Border.all(color: PdfColors.grey200, width: 1),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              title.toUpperCase(),
              style: pw.TextStyle(
                fontSize: 8,
                fontWeight: pw.FontWeight.bold,
                color: isLarge ? PdfColors.white : PdfColors.grey600,
              ),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              value,
              style: pw.TextStyle(
                fontSize: isLarge ? 16 : 13,
                fontWeight: pw.FontWeight.bold,
                color: isLarge ? PdfColors.white : color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Future<void> sharePdf(Uint8List bytes, String filename) async {
    await Printing.sharePdf(bytes: bytes, filename: filename);
  }
}

