import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:nador_mobile/domain/entities/order_entity.dart';
import 'package:intl/intl.dart';

class PdfInvoiceService {
  static Future<void> generateAndPrintInvoice(OrderEntity order) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                   pw.Text('NADOR WESTWOOD', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold, color: PdfColors.brown800)),
                   pw.Text('DEVIS #${order.orderNumber}', style: const pw.TextStyle(fontSize: 18)),
                ],
              ),
              pw.SizedBox(height: 20),
              pw.Text('Date : ${DateFormat('dd/MM/yyyy HH:mm').format(order.createdAt)}'),
              if (order.shippingAddress != null) ...[
                 pw.SizedBox(height: 10),
                 pw.Text('Client : ${order.shippingAddress!.fullName}'),
                 pw.Text('Adresse : ${order.shippingAddress!.fullAddress}'),
                 pw.Text('Tel : ${order.shippingAddress!.phone}'),
              ],
              pw.SizedBox(height: 30),
              pw.TableHelper.fromTextArray(
                headers: ['Produit', 'Quantite', 'Prix unitaire', 'Prix total'],
                data: order.items.map((item) => [
                  item.product.name,
                  item.quantity.toString(),
                  '${item.priceAtPurchase.toStringAsFixed(2)} MAD',
                  '${item.totalPrice.toStringAsFixed(2)} MAD',
                ]).toList(),
                headerStyle: pw.TextStyle(fontWeight: pw.FontWeight.bold, color: PdfColors.white),
                headerDecoration: const pw.BoxDecoration(color: PdfColors.brown600),
                cellAlignment: pw.Alignment.center,
              ),
              pw.SizedBox(height: 20),
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Text('Total Devis: ${order.totalAmount.toStringAsFixed(2)} MAD', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
              ),
              pw.Spacer(),
              pw.Center(child: pw.Text('Merci pour votre confiance - Nador Westwood', style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey))),
            ],
          );
        },
      ),
    );

    // Call printing to preview and save the PDF
    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
      name: 'Nador_Devis_${order.orderNumber}.pdf',
    );
  }
}
