import 'package:flutter/material.dart';

import '../../../core/utils/formatters.dart';
import '../../../domain/entities/comprovante.dart';
import '../../services/recibo_pdf_service.dart';

/// Recibo do cliente em layout de cupom (papel termico, fonte mono),
/// com exportacao somente em PDF.
class ComprovanteDetailPage extends StatefulWidget {
  const ComprovanteDetailPage({
    super.key,
    required this.comprovante,
    required this.clienteNome,
    this.clienteCpf = '',
    this.clienteTelefone = '',
    this.funcionarioNome = '-',
  });

  final Comprovante comprovante;
  final String clienteNome;
  final String clienteCpf;
  final String clienteTelefone;
  final String funcionarioNome;

  @override
  State<ComprovanteDetailPage> createState() => _ComprovanteDetailPageState();
}

class _ComprovanteDetailPageState extends State<ComprovanteDetailPage> {
  final _pdfService = ReciboPdfService();
  bool _exporting = false;

  Future<void> _exportPdf() async {
    setState(() => _exporting = true);
    try {
      final bytes = await _pdfService.gerarPdf(
        comprovante: widget.comprovante,
        clienteNome: widget.clienteNome,
        funcionarioNome: widget.funcionarioNome,
        clienteCpf: widget.clienteCpf,
      );
      final numero = (widget.comprovante.id ?? 0).toString().padLeft(6, '0');
      await _pdfService.exportarPdf(bytes, 'recibo-$numero.pdf');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Nao foi possivel exportar o PDF')),
        );
      }
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Comprovante')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _ReciboCupom(
              comprovante: widget.comprovante,
              clienteNome: widget.clienteNome,
              clienteCpf: widget.clienteCpf,
              clienteTelefone: widget.clienteTelefone,
              funcionarioNome: widget.funcionarioNome,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _exporting ? null : _exportPdf,
              icon: _exporting
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.picture_as_pdf_outlined),
              label: Text(_exporting ? 'Exportando...' : 'Exportar PDF'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Papel do recibo: centralizado, fundo branco/sombra, tudo em fonte
/// monospacada com linhas tracejadas e codigo de barras decorativo.
class _ReciboCupom extends StatelessWidget {
  const _ReciboCupom({
    required this.comprovante,
    required this.clienteNome,
    required this.clienteCpf,
    required this.clienteTelefone,
    required this.funcionarioNome,
  });

  final Comprovante comprovante;
  final String clienteNome;
  final String clienteCpf;
  final String clienteTelefone;
  final String funcionarioNome;

  static const _mono = TextStyle(fontFamily: 'monospace', fontSize: 13);
  static const _monoBold = TextStyle(
    fontFamily: 'monospace',
    fontSize: 13,
    fontWeight: FontWeight.bold,
  );
  static const _dashed = '--------------------------------------------';

  Widget _linha(String rotulo, String valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(rotulo, style: _monoBold),
          const SizedBox(width: 12),
          Expanded(
            child: Text(valor, style: _mono, textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _centro(String texto, TextStyle style) =>
      Text(texto, style: style, textAlign: TextAlign.center);

  Widget _separador() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 8),
    child: Text(
      _dashed,
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.fade,
      style: TextStyle(fontFamily: 'monospace', fontSize: 12),
    ),
  );

  Widget _codigoBarras(String numero) {
    const widths = [3, 1, 2, 1, 1, 3, 1, 2, 2, 1, 3, 1, 1, 2, 1, 3, 2, 1, 1, 2];
    return Column(
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final w in widths) ...[
              Container(
                width: w.toDouble() * 2,
                height: 38,
                color: Colors.black,
              ),
              const SizedBox(width: 3),
            ],
          ],
        ),
        const SizedBox(height: 4),
        Text('RECIBO$numero', style: _mono),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = comprovante;
    final numero = (c.id ?? 0).toString().padLeft(6, '0');

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 380),
        child: Material(
          color: Colors.white,
          elevation: 4,
          borderRadius: BorderRadius.circular(4),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _centro(
                  'CLINICA VETERINARIA',
                  _monoBold.copyWith(fontSize: 18),
                ),
                const SizedBox(height: 4),
                _centro('COMPROVANTE DE PAGAMENTO', _mono),
                _centro(
                  'DOCUMENTO SEM VALOR FISCAL',
                  _mono.copyWith(fontSize: 11),
                ),
                _separador(),
                _linha('Recibo no.', '000$numero'),
                _linha('Data pagto.', Formatters.dateTime(c.dataPagamento)),
                _separador(),
                _linha('Cliente', clienteNome),
                if (clienteCpf.trim().isNotEmpty) _linha('CPF', clienteCpf),
                if (clienteTelefone.trim().isNotEmpty)
                  _linha('Telefone', clienteTelefone),
                _linha('Servico', c.servico),
                if (c.pet.isNotEmpty) _linha('Pet', c.pet),
                _linha('Atendente', funcionarioNome),
                if (c.observacoes.isNotEmpty) _linha('Obs.', c.observacoes),
                _separador(),
                _linha('Forma pagto.', c.formaPagamento.label),
                const SizedBox(height: 8),
                _centro('VALOR TOTAL', _monoBold),
                _centro(
                  Formatters.money(c.valor),
                  _monoBold.copyWith(fontSize: 24),
                ),
                _centro('*** PAGO ***', _monoBold.copyWith(fontSize: 15)),
                _separador(),
                _codigoBarras(numero),
                const SizedBox(height: 12),
                _centro('Obrigado pela preferencia!', _mono),
                _centro('Volte sempre!', _mono),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
