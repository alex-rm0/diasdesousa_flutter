import 'package:material_ui/material_ui.dart';

import '../models/intervencao.dart';
import '../theme.dart';
import '../util/formatos.dart';
import '../widgets/assinatura.dart';

/// Pré-visualização do relatório, tal como o cliente o recebe.
class RelatorioPreviewScreen extends StatelessWidget {
  const RelatorioPreviewScreen({super.key, required this.intervencao});

  final Intervencao intervencao;

  @override
  Widget build(BuildContext context) {
    final i = intervencao;
    final linhas = i.linhas.where((l) => l.mostrarCliente).toList();
    final totalVisivel = i.valorVisivelCliente;

    return Scaffold(
      backgroundColor: const Color(0xFFE9EAEE),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: const Border(bottom: BorderSide(color: Cores.linha)),
        toolbarHeight: 64,
        title: const Text('Pré-visualização do relatório', style: TextStyle(fontWeight: FontWeight.w700)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Text(
              'Relatório ${i.numeroRelatorio}',
              style: const TextStyle(color: Cores.textoSecundario),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 860),
            padding: const EdgeInsets.fromLTRB(48, 40, 48, 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(4),
              boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 18, offset: Offset(0, 6))],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Cabeçalho
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.asset('assets/diasdesousa_logo.png', height: 62),
                    const Spacer(),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const Text(
                          'RELATÓRIO DE ASSISTÊNCIA TÉCNICA',
                          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15, letterSpacing: 0.4),
                        ),
                        const SizedBox(height: 6),
                        _Meta('N.º do relatório', i.numeroRelatorio),
                        _Meta('Processo', i.numeroProcesso),
                        _Meta('Data', formatarData(i.dataFim)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Container(height: 3, color: Cores.laranja),
                const SizedBox(height: 22),

                // Cliente e equipamento
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Bloco('Cliente', [
                        _Par('Cliente', i.cliente),
                        _Par('Local de instalação', i.localInstalacao),
                        _Par('Contacto', '${i.contactoNome} · ${i.contactoTelemovel}'),
                      ]),
                    ),
                    const SizedBox(width: 32),
                    Expanded(
                      child: _Bloco('Equipamento', [
                        _Par('Equipamento', i.equipamento),
                        _Par('N.º de série', i.numeroSerie),
                        _Par('Tipo de assistência', i.tipo.nome),
                        _Par(
                          'Período',
                          i.dataInicio == i.dataFim
                              ? formatarData(i.dataInicio)
                              : '${formatarData(i.dataInicio)} a ${formatarData(i.dataFim)}',
                        ),
                      ]),
                    ),
                  ],
                ),
                if (i.emGarantia) ...[
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(color: Cores.azulClaro, borderRadius: BorderRadius.circular(6)),
                    child: const Row(
                      children: [
                        Icon(Icons.verified_user_outlined, color: Cores.azul, size: 20),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Ao abrigo da garantia — os valores indicados são informativos; nada a cobrar.',
                            style: TextStyle(color: Color(0xFF1C4FA8), fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const _Separador(),

                _Bloco('Problema reportado', [Text(i.problema, style: const TextStyle(height: 1.45))]),
                const _Separador(),
                _Bloco('Serviço prestado', [Text(i.servico, style: const TextStyle(height: 1.45))]),
                const _Separador(),

                // Custos
                _Bloco('Custos', [
                  if (linhas.isEmpty)
                    const Text('Sem custos a apresentar.', style: TextStyle(color: Cores.textoSecundario))
                  else
                    Table(
                      columnWidths: const {
                        0: FlexColumnWidth(4),
                        1: FlexColumnWidth(1.3),
                        2: FlexColumnWidth(1.7),
                        3: FlexColumnWidth(1.5),
                        4: FlexColumnWidth(1.5),
                      },
                      defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                      children: [
                        TableRow(
                          decoration: const BoxDecoration(color: Cores.fundo),
                          children: [
                            _celula('Descrição', cabecalho: true),
                            _celula('Qtd.', cabecalho: true, direita: true),
                            _celula('Preço unit.', cabecalho: true, direita: true),
                            _celula('Total', cabecalho: true, direita: true),
                            _celula('A cobrar', cabecalho: true, direita: true),
                          ],
                        ),
                        for (final l in linhas)
                          TableRow(
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: Cores.linha)),
                            ),
                            children: [
                              _celula(l.descricao, sub: l.tipo.nome),
                              _celula(l.quantidadeTexto, direita: true),
                              _celula(l.precoUnitarioTexto, direita: true),
                              _celula(euros(l.total), direita: true),
                              _celula(euros(i.aCobrarDaLinha(l)), direita: true, negrito: true),
                            ],
                          ),
                      ],
                    ),
                  const SizedBox(height: 14),
                  Align(
                    alignment: Alignment.centerRight,
                    child: SizedBox(
                      width: 320,
                      child: Column(
                        children: [
                          _Total('Total dos serviços', euros(totalVisivel)),
                          if (i.emGarantia) _Total('Garantia', '− ${euros(totalVisivel)}'),
                          const Divider(height: 18),
                          _Total('Total a cobrar', euros(i.valorACobrar), destaque: true),
                          const SizedBox(height: 2),
                          const Align(
                            alignment: Alignment.centerRight,
                            child: Text(
                              'Valores fictícios · IVA não incluído',
                              style: TextStyle(fontSize: 11, color: Cores.textoSecundario),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ]),
                const _Separador(),

                // Anexos
                _Bloco('Anexos', [
                  if (i.anexos.isEmpty)
                    const Text('Sem anexos.', style: TextStyle(color: Cores.textoSecundario)),
                  for (final a in i.anexos)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(
                            a.endsWith('.pdf') ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
                            size: 18,
                            color: Cores.textoSecundario,
                          ),
                          const SizedBox(width: 8),
                          Text(a),
                        ],
                      ),
                    ),
                ]),
                const _Separador(),

                // Assinatura
                _Bloco('Assinatura do cliente', [
                  Container(
                    width: 360,
                    height: 140,
                    decoration: BoxDecoration(
                      border: Border.all(color: Cores.linha),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: i.assinatura.isEmpty
                        ? const Center(
                            child: Text('Por assinar', style: TextStyle(color: Cores.textoSecundario)),
                          )
                        : Padding(
                            padding: const EdgeInsets.all(6),
                            child: FittedBox(
                              child: SizedBox(
                                width: i.tamanhoAssinatura.width,
                                height: i.tamanhoAssinatura.height,
                                child: CustomPaint(painter: PintorAssinatura(i.assinatura)),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${i.contactoNome} · ${formatarData(i.dataFim)}',
                    style: const TextStyle(color: Cores.textoSecundario),
                  ),
                ]),
                const SizedBox(height: 32),
                const Divider(height: 1),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      'Dias de Sousa · Assistência Técnica',
                      style: TextStyle(fontSize: 12, color: Cores.textoSecundario),
                    ),
                    const Spacer(),
                    const Text(
                      'Desenvolvido por ',
                      style: TextStyle(fontSize: 12, color: Cores.textoSecundario),
                    ),
                    Image.asset('assets/devlop_logo.png', height: 16),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Widget _celula(
    String texto, {
    bool cabecalho = false,
    bool direita = false,
    bool negrito = false,
    String? sub,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Column(
        crossAxisAlignment: direita ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          Text(
            texto,
            textAlign: direita ? TextAlign.right : TextAlign.left,
            style: TextStyle(
              fontSize: cabecalho ? 12 : 13.5,
              fontWeight: cabecalho || negrito ? FontWeight.w700 : FontWeight.w400,
              color: cabecalho ? Cores.textoSecundario : Cores.texto,
            ),
          ),
          if (sub != null) Text(sub, style: const TextStyle(fontSize: 11.5, color: Cores.textoSecundario)),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      children: [
        TextSpan(
          text: '$rotulo: ',
          style: const TextStyle(color: Cores.textoSecundario),
        ),
        TextSpan(
          text: valor,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    ),
    style: const TextStyle(fontSize: 13),
  );
}

class _Bloco extends StatelessWidget {
  const _Bloco(this.titulo, this.filhos);
  final String titulo;
  final List<Widget> filhos;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        titulo.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: Cores.laranja,
          letterSpacing: 0.8,
        ),
      ),
      const SizedBox(height: 10),
      ...filhos,
    ],
  );
}

class _Par extends StatelessWidget {
  const _Par(this.rotulo, this.valor);
  final String rotulo;
  final String valor;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(rotulo, style: const TextStyle(fontSize: 11.5, color: Cores.textoSecundario)),
        Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
      ],
    ),
  );
}

class _Total extends StatelessWidget {
  const _Total(this.rotulo, this.valor, {this.destaque = false});
  final String rotulo;
  final String valor;
  final bool destaque;

  @override
  Widget build(BuildContext context) {
    final s = TextStyle(
      fontSize: destaque ? 17 : 14,
      fontWeight: destaque ? FontWeight.w800 : FontWeight.w500,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Expanded(child: Text(rotulo, style: s)),
          Text(valor, style: s),
        ],
      ),
    );
  }
}

class _Separador extends StatelessWidget {
  const _Separador();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 20),
    child: Divider(height: 1, color: Cores.linha),
  );
}
