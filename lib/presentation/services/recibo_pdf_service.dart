import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import '../../core/utils/formatters.dart';
import '../../domain/entities/comprovante.dart';

/// Gera e exporta o recibo em PDF (layout de cupom/compromovante,
/// fonte monospacada, pagina termica de 80 mm).
/// A exportacao e somente em PDF, via folha de compartilhamento/save
/// do sistema (no navegador, baixa o arquivo).
class ReciboPdfService {
  Future<Uint8List> gerarPdf({
    required Comprovante comprovante,
    required String clienteNome,
    required String funcionarioNome,
    String clienteCpf = '',
  }) async {
    final normal = pw.Font.courier();
    final bold = pw.Font.courierBold();
    final numero = (comprovante.id ?? 0).toString().padLeft(6, '0');

    pw.Widget dashed() => pw.Container(
      margin: const pw.EdgeInsets.symmetric(vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(
            width: 0.7,
            style: pw.BorderStyle.dashed,
            color: PdfColors.grey600,
          ),
        ),
      ),
    );

    pw.Widget linha(String rotulo, String valor) => pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 2),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(rotulo, style: pw.TextStyle(font: bold, fontSize: 9.5)),
          pw.SizedBox(width: 12),
          pw.Flexible(
            child: pw.Text(
              valor,
              textAlign: pw.TextAlign.right,
              style: pw.TextStyle(font: normal, fontSize: 9.5),
            ),
          ),
        ],
      ),
    );

    pw.Widget centro(String texto, pw.Font font, double size) => pw.Center(
      child: pw.Text(
        texto,
        textAlign: pw.TextAlign.center,
        style: pw.TextStyle(font: font, fontSize: size),
      ),
    );

    final doc = pw.Document(title: 'Recibo $numero');
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(
          80 * PdfPageFormat.mm,
          190 * PdfPageFormat.mm,
        ),
        margin: const pw.EdgeInsets.all(18),
        build: (context) => pw.Column(
          children: [
            centro('CLINICA VETERINARIA', bold, 14),
            pw.SizedBox(height: 2),
            centro('COMPROVANTE DE PAGAMENTO', normal, 9.5),
            centro('DOCUMENTO SEM VALOR FISCAL', normal, 8),
            dashed(),
            linha('Recibo no.', '000$numero'),
            linha(
              'Data pagto.',
              Formatters.dateTime(comprovante.dataPagamento),
            ),
            dashed(),
            linha('Cliente', clienteNome),
            if (clienteCpf.trim().isNotEmpty) linha('CPF', clienteCpf),
            linha('Servico', comprovante.servico),
            if (comprovante.pet.isNotEmpty) linha('Pet', comprovante.pet),
            linha('Atendente', funcionarioNome),
            if (comprovante.observacoes.isNotEmpty)
              linha('Obs.', comprovante.observacoes),
            dashed(),
            linha('Forma pagto.', comprovante.formaPagamento.label),
            pw.SizedBox(height: 6),
            centro('VALOR TOTAL', bold, 9.5),
            centro(Formatters.money(comprovante.valor), bold, 20),
            centro('*** PAGO ***', bold, 11),
            dashed(),
            pw.BarcodeWidget(
              barcode: pw.Barcode.code128(),
              data: 'RECIBO$numero',
              width: 170,
              height: 38,
            ),
            pw.SizedBox(height: 4),
            centro('RECIBO$numero', normal, 9),
            pw.SizedBox(height: 10),
            centro('Obrigado pela preferencia!', normal, 9.5),
            centro('Volte sempre!', normal, 9.5),
          ],
        ),
      ),
    );
    return doc.save();
  }

  /// Exporta/compartilha o PDF gerado. Retorna false se cancelado.
  Future<bool> exportarPdf(Uint8List bytes, String filename) =>
      Printing.sharePdf(bytes: bytes, filename: filename);
}
