import 'package:material_ui/material_ui.dart';

import '../config/precos.dart';
import '../models/intervencao.dart';
import '../theme.dart';
import '../util/formatos.dart';

/// Resultado do editor: a linha guardada, ou o pedido para a apagar.
class ResultadoEditor {
  const ResultadoEditor.guardar(this.linha) : apagar = false;
  const ResultadoEditor.apagar(this.linha) : apagar = true;
  final LinhaCusto linha;
  final bool apagar;
}

Future<ResultadoEditor?> abrirEditorLinha(
  BuildContext context, {
  required LinhaCusto linha,
  required bool nova,
}) {
  return showDialog<ResultadoEditor>(
    context: context,
    builder: (_) => _EditorLinha(original: linha, nova: nova),
  );
}

class _EditorLinha extends StatefulWidget {
  const _EditorLinha({required this.original, required this.nova});
  final LinhaCusto original;
  final bool nova;

  @override
  State<_EditorLinha> createState() => _EditorLinhaState();
}

class _EditorLinhaState extends State<_EditorLinha> {
  late final LinhaCusto l = widget.original.copia();
  late final _descricao = TextEditingController(text: l.descricao);
  late final _quantidade = TextEditingController(text: l.quantidade == 0 ? '' : numero(l.quantidade));
  late final _preco = TextEditingController(
    text: l.precoManual == 0 ? '' : l.precoManual.toStringAsFixed(2).replaceAll('.', ','),
  );

  @override
  void dispose() {
    _descricao.dispose();
    _quantidade.dispose();
    _preco.dispose();
    super.dispose();
  }

  void _guardar() {
    l.descricao = _descricao.text.trim().isEmpty ? l.tipo.descricaoPadrao : _descricao.text.trim();
    Navigator.of(context).pop(ResultadoEditor.guardar(l));
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Dialog(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 520),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  _IconeTipo(l.tipo),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.nova ? 'Nova linha' : 'Editar linha',
                          style: t.labelLarge?.copyWith(color: Cores.textoSecundario),
                        ),
                        Text(l.tipo.nome, style: t.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _Rotulo('Descrição'),
              TextField(
                controller: _descricao,
                autofocus: widget.nova && l.tipo != TipoCusto.deslocacao,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(hintText: l.tipo.descricaoPadrao),
              ),
              const SizedBox(height: 20),
              ..._camposDoTipo(),
              const SizedBox(height: 20),
              _cartaoTotal(t),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: l.mostrarCliente,
                onChanged: (v) => setState(() => l.mostrarCliente = v),
                title: const Text('Mostrar ao cliente'),
                subtitle: Text(
                  l.mostrarCliente ? 'Aparece no relatório' : 'Só interno — não aparece no relatório',
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (!widget.nova)
                    TextButton.icon(
                      onPressed: () => Navigator.of(context).pop(ResultadoEditor.apagar(widget.original)),
                      icon: const Icon(Icons.delete_outline),
                      label: const Text('Apagar'),
                      style: TextButton.styleFrom(foregroundColor: Cores.textoSecundario),
                    ),
                  const Spacer(),
                  TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Cancelar')),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: l.quantidade > 0 ? _guardar : null,
                    child: Text(widget.nova ? 'Adicionar' : 'Guardar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _camposDoTipo() {
    switch (l.tipo) {
      case TipoCusto.maoDeObra:
        return [
          _Rotulo('Grupo do equipamento'),
          SegmentedButton<GrupoEquipamento>(
            showSelectedIcon: false,
            segments: [
              for (final g in GrupoEquipamento.values)
                ButtonSegment(
                  value: g,
                  label: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        Text(g.letra, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                        Text('${euros(Precos.maoDeObra(g))}/h', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
            ],
            selected: {l.grupo},
            onSelectionChanged: (s) => setState(() => l.grupo = s.first),
          ),
          const SizedBox(height: 20),
          _Rotulo('Horas'),
          _Contador(
            valor: l.quantidade,
            passo: Precos.passoHoras,
            minimo: Precos.passoHoras,
            sufixo: 'h',
            aoMudar: (v) => setState(() => l.quantidade = v),
          ),
        ];
      case TipoCusto.deslocacao:
        return [
          _Rotulo('Quilómetros (ida e volta)'),
          TextField(
            controller: _quantidade,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            autofocus: widget.nova,
            decoration: const InputDecoration(suffixText: 'km', hintText: 'ex.: 120'),
            onChanged: (s) => setState(() => l.quantidade = lerNumero(s) ?? 0),
          ),
          const SizedBox(height: 10),
          _Nota(
            'Abaixo de ${numero(Precos.deslocacaoLimiteKm)} km: valor fixo de '
            '${euros(Precos.deslocacaoValorFixo)}. A partir daí: '
            '${euros(Precos.deslocacaoPorKm)}/km, com teto de '
            '${euros(Precos.deslocacaoTeto)} por deslocação.',
          ),
        ];
      case TipoCusto.estadia:
        return [
          _Rotulo('Noites · ${euros(Precos.estadiaPorNoite)} por noite'),
          _Contador(
            valor: l.quantidade,
            passo: 1,
            minimo: 1,
            sufixo: l.quantidade == 1 ? 'noite' : 'noites',
            aoMudar: (v) => setState(() => l.quantidade = v),
          ),
        ];
      default:
        return [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Rotulo('Quantidade'),
                    TextField(
                      controller: _quantidade,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (s) => setState(() => l.quantidade = lerNumero(s) ?? 0),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _Rotulo('Preço unitário'),
                    TextField(
                      controller: _preco,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(suffixText: '€', hintText: '0,00'),
                      onChanged: (s) => setState(() => l.precoManual = lerNumero(s) ?? 0),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ];
    }
  }

  Widget _cartaoTotal(TextTheme t) {
    final teto = l.tipo == TipoCusto.deslocacao && Precos.deslocacaoNoTeto(l.quantidade);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
      decoration: BoxDecoration(color: Cores.laranjaClaro, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          const Icon(Icons.calculate_outlined, color: Cores.laranja),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              l.tipo.precoAutomatico ? 'Calculado automaticamente' : 'Total da linha',
              style: t.bodyMedium,
            ),
          ),
          if (teto)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: Chip(
                label: const Text('Teto aplicado'),
                visualDensity: VisualDensity.compact,
                backgroundColor: Colors.white,
                side: BorderSide.none,
              ),
            ),
          Text(euros(l.total), style: t.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _IconeTipo extends StatelessWidget {
  const _IconeTipo(this.tipo);
  final TipoCusto tipo;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(color: Cores.laranjaClaro, borderRadius: BorderRadius.circular(14)),
    child: Icon(tipo.icone, color: Cores.laranja),
  );
}

class _Rotulo extends StatelessWidget {
  const _Rotulo(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Text(
      texto,
      style: const TextStyle(fontWeight: FontWeight.w600, color: Cores.textoSecundario),
    ),
  );
}

class _Nota extends StatelessWidget {
  const _Nota(this.texto);
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Icon(Icons.info_outline, size: 18, color: Cores.textoSecundario),
      const SizedBox(width: 8),
      Expanded(
        child: Text(texto, style: const TextStyle(color: Cores.textoSecundario, fontSize: 13)),
      ),
    ],
  );
}

class _Contador extends StatelessWidget {
  const _Contador({
    required this.valor,
    required this.passo,
    required this.minimo,
    required this.sufixo,
    required this.aoMudar,
  });

  final double valor;
  final double passo;
  final double minimo;
  final String sufixo;
  final ValueChanged<double> aoMudar;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(12)),
      padding: const EdgeInsets.all(6),
      child: Row(
        children: [
          IconButton.filledTonal(
            onPressed: valor - passo >= minimo ? () => aoMudar(valor - passo) : null,
            icon: const Icon(Icons.remove),
          ),
          Expanded(
            child: Text(
              '${numero(valor)} $sufixo',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          IconButton.filledTonal(onPressed: () => aoMudar(valor + passo), icon: const Icon(Icons.add)),
        ],
      ),
    );
  }
}
