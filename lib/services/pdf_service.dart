// FILE: lib/services/pdf_service.dart

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/item_model.dart';

class PdfService {
  // Print semua barang
  static Future<void> printAllItems(List<Item> items) async {
    final pdf = pw.Document();

    // Hitung total quantity
    int totalQuantity = items.fold(0, (sum, item) => sum + item.quantity);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (context) => [
          // Header
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Inventory Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'All Items',
                  style: pw.TextStyle(fontSize: 16, color: PdfColors.grey700),
                ),
                pw.Divider(thickness: 2),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Summary
          pw.Container(
            padding: pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue50,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Total Items', style: pw.TextStyle(fontSize: 12)),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${items.length}',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Total Quantity', style: pw.TextStyle(fontSize: 12)),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '$totalQuantity',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            columnWidths: {
              0: pw.FlexColumnWidth(1),
              1: pw.FlexColumnWidth(3),
              2: pw.FlexColumnWidth(2),
              3: pw.FlexColumnWidth(2),
              4: pw.FlexColumnWidth(1.5),
            },
            children: [
              // Header Row
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.blue700),
                children: [
                  _buildTableCell('No', isHeader: true),
                  _buildTableCell('Item Name', isHeader: true),
                  _buildTableCell('Category', isHeader: true),
                  _buildTableCell('Location', isHeader: true),
                  _buildTableCell('Qty', isHeader: true),
                ],
              ),
              // Data Rows
              ...items.asMap().entries.map((entry) {
                int index = entry.key;
                Item item = entry.value;
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: index % 2 == 0 ? PdfColors.white : PdfColors.grey100,
                  ),
                  children: [
                    _buildTableCell('${index + 1}'),
                    _buildTableCell(item.name),
                    _buildTableCell(item.category),
                    _buildTableCell(item.location),
                    _buildTableCell('${item.quantity}'),
                  ],
                );
              }).toList(),
            ],
          ),

          pw.SizedBox(height: 20),

          // Footer
          pw.Text(
            'Generated on ${DateTime.now().toString().substring(0, 16)}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    // Print/Share PDF
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // Print berdasarkan kategori
  static Future<void> printByCategory(String category, List<Item> items) async {
    final pdf = pw.Document();

    // Filter items by category
    final filteredItems = items.where((item) => item.category == category).toList();
    int totalQuantity = filteredItems.fold(0, (sum, item) => sum + item.quantity);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: pw.EdgeInsets.all(32),
        build: (context) => [
          // Header
          pw.Header(
            level: 0,
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'Inventory Report',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                  ),
                ),
                pw.SizedBox(height: 8),
                pw.Text(
                  'Category: $category',
                  style: pw.TextStyle(fontSize: 16, color: PdfColors.grey700),
                ),
                pw.Divider(thickness: 2),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Summary
          pw.Container(
            padding: pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue50,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Total Items', style: pw.TextStyle(fontSize: 12)),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${filteredItems.length}',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue700,
                      ),
                    ),
                  ],
                ),
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Total Quantity', style: pw.TextStyle(fontSize: 12)),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '$totalQuantity',
                      style: pw.TextStyle(
                        fontSize: 24,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 20),

          // Table
          pw.Table(
            border: pw.TableBorder.all(color: PdfColors.grey400),
            columnWidths: {
              0: pw.FlexColumnWidth(1),
              1: pw.FlexColumnWidth(3),
              2: pw.FlexColumnWidth(2),
              3: pw.FlexColumnWidth(1.5),
            },
            children: [
              // Header Row
              pw.TableRow(
                decoration: pw.BoxDecoration(color: PdfColors.blue700),
                children: [
                  _buildTableCell('No', isHeader: true),
                  _buildTableCell('Item Name', isHeader: true),
                  _buildTableCell('Location', isHeader: true),
                  _buildTableCell('Qty', isHeader: true),
                ],
              ),
              // Data Rows
              ...filteredItems.asMap().entries.map((entry) {
                int index = entry.key;
                Item item = entry.value;
                return pw.TableRow(
                  decoration: pw.BoxDecoration(
                    color: index % 2 == 0 ? PdfColors.white : PdfColors.grey100,
                  ),
                  children: [
                    _buildTableCell('${index + 1}'),
                    _buildTableCell(item.name),
                    _buildTableCell(item.location),
                    _buildTableCell('${item.quantity}'),
                  ],
                );
              }).toList(),
            ],
          ),

          pw.SizedBox(height: 20),

          // Footer
          pw.Text(
            'Generated on ${DateTime.now().toString().substring(0, 16)}',
            style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
          ),
        ],
      ),
    );

    // Print/Share PDF
    await Printing.layoutPdf(
      onLayout: (format) async => pdf.save(),
    );
  }

  // Helper function untuk table cell
  static pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Padding(
      padding: pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 12 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
          color: isHeader ? PdfColors.white : PdfColors.black,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }
}