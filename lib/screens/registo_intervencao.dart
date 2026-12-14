import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../models/intervencao.dart';
import '../theme.dart';
import '../util/formatos.dart';
import '../widgets/assinatura.dart';
import '../widgets/editor_linha.dart';
import 'relatorio_preview.dart';

class RegistoIntervencaoScreen extends StatefulWidget {
  const RegistoIntervencaoScreen({super.key, required this.intervencao});

  final Intervencao intervencao;

  @override
  State<RegistoIntervencaoScreen> createState() => _RegistoIntervencaoScreenState();
}

class _RegistoIntervencaoScreenState extends State<RegistoIntervencaoScreen> {
  Intervencao get i => widget.intervencao;

  late final _problema = TextEditingController(text: i.problema);
  late final _servico = TextEditingController(text: i.servico);

  @override
  void dispose() {
    _problema.dispose();
    _servico.dispose();
    super.dispose();
  }

  // ---------------- Ações ----------------

  void _mensagem(String texto, {IconData icone = Icons.check_circle_outline, SnackBarAction? acao}) {
    final m = ScaffoldMessenger.of(context);
    m.hideCurrentSnackBar();
    m.showSnackBar(
      SnackBar(
        width: 520,
        content: Row(
          children: [
            Icon(icone, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(child: Text(texto)),
          ],
        ),
        action: acao,
      ),
    );
  }

  Future<void> _adicionarLinha(TipoCusto tipo) async {
    final r = await abrirEditorLinha(
      context,
      linha: LinhaCusto(tipo: tipo, quantidade: tipo == TipoCusto.deslocacao ? 0 : 1),
      nova: true,
    );
    if (r != null && !r.apagar) {
      i.adicionarLinha(r.linha);
      _mensagem('Linha adicionada: ${r.linha.descricao}');
    }
  }

  Future<void> _editarLinha(LinhaCusto l) async {
    final r = await abrirEditorLinha(context, linha: l, nova: false);
    if (r == null) return;
    if (r.apagar) {
      _apagarLinha(l);
    } else {
      i.substituirLinha(r.linha);
    }
  }

  void _apagarLinha(LinhaCusto l) {
    final indice = i.linhas.indexWhere((x) => x.id == l.id);
    i.apagarLinha(l);
    _mensagem(
      'Linha apagada',
      icone: Icons.delete_outline,
      acao: SnackBarAction(label: 'Desfazer', onPressed: () => i.inserirLinha(indice, l)),
    );
  }

  void _guardarRascunho() {
    i.guardarRascunho();
    _mensagem(
      i.semRede
          ? 'Rascunho guardado às ${hora(i.rascunhoGuardadoEm!)} — no dispositivo, sem rede'
          : 'Rascunho guardado às ${hora(i.rascunhoGuardadoEm!)}',
    );
  }

  void _preVisualizar() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => RelatorioPreviewScreen(intervencao: i)));
  }

  Future<void> _escolherData(bool inicio) async {
    final atual = inicio ? i.dataInicio : i.dataFim;
    final d = await showDatePicker(
      context: context,
      initialDate: atual,
      firstDate: DateTime(2025),
      lastDate: DateTime(2028),
    );
    if (d == null) return;
    i.atualizar(() {
      if (inicio) {
        i.dataInicio = d;
        if (i.dataFim.isBefore(d)) i.dataFim = d;
      } else {
        i.dataFim = d;
        if (i.dataInicio.isAfter(d)) i.dataInicio = d;
      }
    });
  }

  Future<void> _editarContacto() async {
    final nome = TextEditingController(text: i.contactoNome);
    final tel = TextEditingController(text: i.contactoTelemovel);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text('Pessoa de contacto'),
        content: SizedBox(
          width: 420,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nome,
                decoration: const InputDecoration(labelText: 'Nome', prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: tel,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Telemóvel',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Guardar')),
        ],
      ),
    );
    if (ok == true) {
      i.atualizar(() {
        if (nome.text.trim().isNotEmpty) i.contactoNome = nome.text.trim();
        if (tel.text.trim().isNotEmpty) i.contactoTelemovel = tel.text.trim();
      });
    }
    nome.dispose();
    tel.dispose();
  }

  int _contadorAnexos = 1;

  void _adicionarAnexo(String base, String extensao) {
    _contadorAnexos++;
    final nome = '${base}_${_contadorAnexos.toString().padLeft(2, '0')}.$extensao';
    i.adicionarAnexo(nome);
    _mensagem('Anexo adicionado: $nome', icone: Icons.attach_file);
  }

  /// Abre o seletor de ficheiros do sistema (Chrome ou Windows).
  Future<void> _escolherFicheiros() async {
    try {
      final ficheiros = await FilePicker.pickFiles();
      if (ficheiros.isEmpty) return;
      for (final f in ficheiros) {
        i.adicionarAnexo(f.name);
      }
      _mensagem(
        ficheiros.length == 1
            ? 'Anexo adicionado: ${ficheiros.first.name}'
            : '${ficheiros.length} anexos adicionados',
        icone: Icons.attach_file,
      );
    } catch (_) {
      // Numa demonstração nunca deve aparecer um erro: recorre ao anexo simulado.
      _adicionarAnexo('Documento', 'pdf');
    }
  }

  Future<void> _concluir() async {
    final assinado = i.assinatura.isNotEmpty;
    await showDialog<void>(
      context: context,
      builder: (c) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        icon: Icon(
          assinado ? Icons.task_alt : Icons.draw_outlined,
          size: 48,
          color: assinado ? Cores.verde : Cores.laranja,
        ),
        title: Text(assinado ? 'Intervenção concluída' : 'Falta a assinatura do cliente'),
        content: SizedBox(
          width: 420,
          child: Text(
            assinado
                ? 'O processo ${i.numeroProcesso} foi concluído com ${i.linhas.length} '
                      'linhas de custo e ${i.anexos.length} anexo(s).\n\n'
                      'Valor a cobrar: ${euros(i.valorACobrar)}'
                      '${i.emGarantia ? ' (ao abrigo da garantia)' : ''}.\n\n'
                      '${i.semRede ? 'Sem rede: fica guardado no dispositivo e é enviado para o ERP assim que houver ligação.' : 'Enviado para o ERP.'}'
                : 'Peça ao cliente para assinar na área "Assinatura do cliente" antes de concluir. '
                      'Entretanto, o trabalho pode ser guardado como rascunho.',
            textAlign: TextAlign.center,
          ),
        ),
        actions: [FilledButton(onPressed: () => Navigator.pop(c), child: const Text('OK'))],
        actionsAlignment: MainAxisAlignment.center,
      ),
    );
  }

  // ---------------- Interface ----------------

  double get _largura => MediaQuery.sizeOf(context).width;

  /// Tablet na vertical ou janela pequena.
  bool get _estreito => _largura < 900;

  /// Telemóvel.
  bool get _telemovel => _largura < 600;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: i,
      builder: (context, _) => Scaffold(
        appBar: _barraSuperior(),
        body: LayoutBuilder(
          builder: (context, c) {
            final largo = c.maxWidth >= 1000;
            final esquerda = [
              _cartaoIntervencao(),
              const SizedBox(height: 20),
              _cartaoAnexos(),
              const SizedBox(height: 20),
              _cartaoAssinatura(),
            ];
            final direita = [_cartaoCustos()];
            return SingleChildScrollView(
              padding: _telemovel
                  ? const EdgeInsets.fromLTRB(12, 12, 12, 24)
                  : const EdgeInsets.fromLTRB(24, 20, 24, 32),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1400),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _cabecalhoProcesso(),
                      const SizedBox(height: 20),
                      if (largo)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(flex: 5, child: Column(children: esquerda)),
                            const SizedBox(width: 20),
                            Expanded(flex: 6, child: Column(children: direita)),
                          ],
                        )
                      else ...[
                        ...direita,
                        const SizedBox(height: 20),
                        ...esquerda,
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: _barraAcoes(),
      ),
    );
  }

  PreferredSizeWidget _barraSuperior() {
    return AppBar(
      backgroundColor: Colors.white,
      surfaceTintColor: Colors.transparent,
      shape: const Border(bottom: BorderSide(color: Cores.linha)),
      toolbarHeight: _telemovel ? 64 : 72,
      titleSpacing: _telemovel ? 12 : 24,
      title: Row(
        children: [
          Image.asset('assets/devlop_logo.png', height: _telemovel ? 22 : 30),
          Container(
            width: 1,
            height: 32,
            color: Cores.linha,
            margin: EdgeInsets.symmetric(horizontal: _telemovel ? 10 : 18),
          ),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Registo de intervenção',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: _telemovel ? 16 : 20),
                ),
                Text(
                  _telemovel ? i.numeroProcesso : 'Assistências Técnicas · ${i.numeroProcesso}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13, color: Cores.textoSecundario),
                ),
              ],
            ),
          ),
        ],
      ),
      actions: [
        if (i.rascunhoGuardadoEm != null)
          Padding(
            padding: EdgeInsets.only(right: _telemovel ? 8 : 16),
            child: Tooltip(
              message: 'Rascunho guardado às ${hora(i.rascunhoGuardadoEm!)}',
              child: Row(
                children: [
                  const Icon(Icons.cloud_done_outlined, size: 18, color: Cores.textoSecundario),
                  if (!_estreito) ...[
                    const SizedBox(width: 6),
                    Text(
                      'Rascunho guardado às ${hora(i.rascunhoGuardadoEm!)}',
                      style: const TextStyle(color: Cores.textoSecundario),
                    ),
                  ] else if (!_telemovel) ...[
                    const SizedBox(width: 6),
                    Text(hora(i.rascunhoGuardadoEm!), style: const TextStyle(color: Cores.textoSecundario)),
                  ],
                ],
              ),
            ),
          ),
        Padding(
          padding: EdgeInsets.only(right: _telemovel ? 12 : 24),
          child: Tooltip(
            message: 'Toque para simular ${i.semRede ? 'a ligação' : 'a perda de rede'}',
            child: InkWell(
              borderRadius: BorderRadius.circular(30),
              onTap: i.alternarRede,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                padding: EdgeInsets.symmetric(horizontal: _telemovel ? 10 : 14, vertical: 9),
                decoration: BoxDecoration(
                  color: i.semRede ? Cores.laranjaClaro : Cores.verdeClaro,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      i.semRede ? Icons.wifi_off : Icons.wifi,
                      size: 18,
                      color: i.semRede ? Cores.laranja : Cores.verde,
                    ),
                    if (!_telemovel) const SizedBox(width: 8),
                    if (!_telemovel)
                      Text(
                        i.semRede
                            ? (_estreito ? 'Sem rede' : 'Sem rede — guardado no dispositivo')
                            : (_estreito ? 'Online' : 'Online — sincronizado'),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color: i.semRede ? const Color(0xFFB04A00) : Cores.verde,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _cabecalhoProcesso() {
    final campos = <Widget>[
      _Campo('Cliente', i.cliente, Icons.apartment_outlined),
      _Campo('Local de instalação', i.localInstalacao, Icons.place_outlined),
      _Campo('Equipamento', i.equipamento, Icons.biotech_outlined),
      _Campo('N.º de série', i.numeroSerie, Icons.qr_code_2),
      _Campo(
        'Pessoa de contacto',
        '${i.contactoNome} · ${i.contactoTelemovel}',
        Icons.person_outline,
        aoEditar: _editarContacto,
      ),
    ];
    return Card(
      clipBehavior: Clip.antiAlias,
      child: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(left: BorderSide(color: Cores.laranja, width: 6)),
        ),
        child: Padding(
          padding: _telemovel
              ? const EdgeInsets.fromLTRB(20, 16, 16, 18)
              : const EdgeInsets.fromLTRB(28, 18, 22, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 6,
                children: [
                  const Text('Processo', style: TextStyle(color: Cores.textoSecundario)),
                  const SizedBox(width: 10),
                  Text(i.numeroProcesso, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
                  const SizedBox(width: 14),
                  _Etiqueta(i.estado, Cores.verde, Cores.verdeClaro, icone: Icons.circle, tamanhoIcone: 9),
                  if (i.emGarantia) ...[
                    const SizedBox(width: 8),
                    const _Etiqueta(
                      'Garantia',
                      Cores.azul,
                      Cores.azulClaro,
                      icone: Icons.verified_user_outlined,
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              LayoutBuilder(
                builder: (context, c) {
                  final colunas = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 480 ? 2 : 1);
                  final largura = (c.maxWidth - 28 * (colunas - 1)) / colunas;
                  return Wrap(
                    spacing: 28,
                    runSpacing: 14,
                    children: [for (final campo in campos) SizedBox(width: largura, child: campo)],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cartaoIntervencao() {
    return _Seccao(
      titulo: 'Dados da intervenção',
      icone: Icons.assignment_outlined,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _Subtitulo('Tipo de assistência'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final t in TipoAssistencia.values)
                ChoiceChip(
                  label: Text(t.nome),
                  avatar: t == TipoAssistencia.garantia
                      ? Icon(
                          Icons.verified_user_outlined,
                          size: 18,
                          color: i.tipo == t ? Colors.white : Cores.azul,
                        )
                      : null,
                  selected: i.tipo == t,
                  showCheckmark: false,
                  onSelected: (_) {
                    i.definirTipo(t);
                    if (t == TipoAssistencia.garantia) {
                      _mensagem(
                        'Ao abrigo da garantia: valor a cobrar passa a 0 €',
                        icone: Icons.verified_user_outlined,
                      );
                    }
                  },
                  selectedColor: t == TipoAssistencia.garantia ? Cores.azul : Cores.laranja,
                  labelStyle: TextStyle(
                    color: i.tipo == t ? Colors.white : Cores.texto,
                    fontWeight: FontWeight.w600,
                  ),
                  backgroundColor: Cores.fundo,
                  side: BorderSide.none,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _BotaoData('Início', i.dataInicio, () => _escolherData(true))),
              const SizedBox(width: 12),
              Expanded(child: _BotaoData('Fim', i.dataFim, () => _escolherData(false))),
            ],
          ),
          const SizedBox(height: 20),
          const _Subtitulo('Problema reportado'),
          TextField(
            controller: _problema,
            minLines: 2,
            maxLines: 5,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (v) => i.problema = v,
          ),
          const SizedBox(height: 16),
          const _Subtitulo('Serviço prestado'),
          TextField(
            controller: _servico,
            minLines: 3,
            maxLines: 8,
            textCapitalization: TextCapitalization.sentences,
            onChanged: (v) => i.servico = v,
          ),
        ],
      ),
    );
  }

  Widget _cartaoCustos() {
    return _Seccao(
      titulo: 'Custos',
      subtitulo: 'Registo livre — acrescente o que for preciso',
      icone: Icons.payments_outlined,
      acao: MenuAnchor(
        style: const MenuStyle(
          backgroundColor: WidgetStatePropertyAll(Colors.white),
          surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        ),
        menuChildren: [
          for (final t in TipoCusto.values)
            MenuItemButton(
              leadingIcon: Icon(t.icone, color: Cores.laranja),
              onPressed: () => _adicionarLinha(t),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                child: Text(t.nome, style: const TextStyle(fontSize: 15)),
              ),
            ),
        ],
        builder: (context, controlo, _) => FilledButton.icon(
          onPressed: () => controlo.isOpen ? controlo.close() : controlo.open(),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar linha'),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (i.emGarantia)
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(color: Cores.azulClaro, borderRadius: BorderRadius.circular(12)),
              child: const Row(
                children: [
                  Icon(Icons.verified_user_outlined, color: Cores.azul),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Ao abrigo da garantia — os custos reais ficam registados, mas o valor a cobrar é 0 €.',
                      style: TextStyle(color: Color(0xFF1C4FA8), fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          if (i.linhas.isEmpty)
            Container(
              padding: const EdgeInsets.symmetric(vertical: 40),
              alignment: Alignment.center,
              child: const Column(
                children: [
                  Icon(Icons.receipt_long_outlined, size: 40, color: Cores.textoSecundario),
                  SizedBox(height: 8),
                  Text(
                    'Sem custos registados. Use "Adicionar linha".',
                    style: TextStyle(color: Cores.textoSecundario),
                  ),
                ],
              ),
            ),
          for (final l in i.linhas) _linhaCusto(l),
          const SizedBox(height: 8),
          _totais(),
        ],
      ),
    );
  }

  Widget _linhaCusto(LinhaCusto l) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: l.mostrarCliente ? Colors.white : Cores.fundo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: Cores.linha),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => _editarLinha(l),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
            child: Row(
              children: [
                if (!_telemovel) ...[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: l.mostrarCliente ? Cores.laranjaClaro : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      l.tipo.icone,
                      color: l.mostrarCliente ? Cores.laranja : Cores.textoSecundario,
                    ),
                  ),
                  const SizedBox(width: 14),
                ],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l.descricao,
                        maxLines: _telemovel ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _telemovel ? l.detalhe : '${l.tipo.nome} · ${l.detalhe}',
                        maxLines: _telemovel ? 2 : 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Cores.textoSecundario, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(euros(l.total), style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                    if (i.emGarantia)
                      const Text(
                        'a cobrar: 0,00 €',
                        style: TextStyle(color: Cores.azul, fontSize: 12, fontWeight: FontWeight.w600),
                      )
                    else if (!l.mostrarCliente)
                      const Text('só interno', style: TextStyle(color: Cores.textoSecundario, fontSize: 12)),
                  ],
                ),
                const SizedBox(width: 10),
                Tooltip(
                  message: l.mostrarCliente ? 'Mostrar ao cliente: sim' : 'Mostrar ao cliente: não',
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(value: l.mostrarCliente, onChanged: (v) => i.alternarMostrar(l, v)),
                      const Text('Cliente', style: TextStyle(fontSize: 11, color: Cores.textoSecundario)),
                    ],
                  ),
                ),
                if (!_telemovel)
                  IconButton(
                    tooltip: 'Apagar linha',
                    onPressed: () => _apagarLinha(l),
                    icon: const Icon(Icons.delete_outline, color: Cores.textoSecundario),
                  )
                else
                  const SizedBox(width: 6),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _totais() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(14)),
      child: Column(
        children: [
          _LinhaTotal('Valor real total', euros(i.valorReal)),
          if (i.valorInterno > 0) ...[
            const SizedBox(height: 6),
            _LinhaTotal(
              'dos quais custos internos (não aparecem no relatório)',
              euros(i.valorInterno),
              secundario: true,
            ),
          ],
          const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider(height: 1)),
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 10,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    const Text('Valor a cobrar', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                    if (i.emGarantia)
                      const _Etiqueta(
                        'Ao abrigo da garantia',
                        Cores.azul,
                        Colors.white,
                        icone: Icons.verified_user_outlined,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Text(
                euros(i.valorACobrar),
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: i.emGarantia ? Cores.azul : Cores.laranja,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _cartaoAnexos() {
    return _Seccao(
      titulo: 'Anexos',
      subtitulo: 'Certificados, relatórios, fotografias',
      icone: Icons.attach_file,
      acao: MenuAnchor(
        style: const MenuStyle(
          backgroundColor: WidgetStatePropertyAll(Colors.white),
          surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
        ),
        menuChildren: [
          MenuItemButton(
            leadingIcon: const Icon(Icons.folder_open_outlined),
            onPressed: _escolherFicheiros,
            child: const Text('Escolher ficheiro…'),
          ),
          const Divider(height: 1),
          MenuItemButton(
            leadingIcon: const Icon(Icons.photo_camera_outlined),
            onPressed: () => _adicionarAnexo('Foto_equipamento', 'jpg'),
            child: const Text('Tirar fotografia'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.picture_as_pdf_outlined),
            onPressed: () => _adicionarAnexo('Relatorio_tecnico', 'pdf'),
            child: const Text('Relatório técnico (PDF)'),
          ),
          MenuItemButton(
            leadingIcon: const Icon(Icons.workspace_premium_outlined),
            onPressed: () => _adicionarAnexo('Certificado', 'pdf'),
            child: const Text('Certificado'),
          ),
        ],
        builder: (context, controlo, _) => OutlinedButton.icon(
          onPressed: () => controlo.isOpen ? controlo.close() : controlo.open(),
          icon: const Icon(Icons.add),
          label: const Text('Adicionar'),
        ),
      ),
      child: Column(
        children: [
          if (i.anexos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('Sem anexos.', style: TextStyle(color: Cores.textoSecundario)),
            ),
          for (final a in i.anexos)
            Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
              decoration: BoxDecoration(color: Cores.fundo, borderRadius: BorderRadius.circular(12)),
              child: Row(
                children: [
                  Icon(
                    a.endsWith('.pdf') ? Icons.picture_as_pdf_outlined : Icons.image_outlined,
                    color: Cores.laranja,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(a, style: const TextStyle(fontWeight: FontWeight.w500)),
                  ),
                  IconButton(
                    tooltip: 'Remover anexo',
                    onPressed: () => i.removerAnexo(a),
                    icon: const Icon(Icons.close, size: 20, color: Cores.textoSecundario),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _cartaoAssinatura() {
    return _Seccao(
      titulo: 'Assinatura do cliente',
      subtitulo: i.contactoNome,
      icone: Icons.draw_outlined,
      acao: TextButton.icon(
        onPressed: i.assinatura.isEmpty ? null : i.limparAssinatura,
        icon: const Icon(Icons.refresh),
        label: const Text('Limpar'),
      ),
      child: AreaAssinatura(
        tracos: i.assinatura,
        aoMudarTamanho: (s) => i.tamanhoAssinatura = s,
        aoAlterar: () => i.atualizar(() {}),
      ),
    );
  }

  Widget _barraAcoes() {
    final total = Text(
      euros(i.valorACobrar),
      style: TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 18,
        color: i.emGarantia ? Cores.azul : Cores.laranja,
      ),
    );
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Cores.linha)),
        boxShadow: [BoxShadow(color: Color(0x14000000), blurRadius: 12, offset: Offset(0, -2))],
      ),
      padding: EdgeInsets.symmetric(horizontal: _telemovel ? 12 : 24, vertical: _estreito ? 10 : 14),
      child: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, c) {
            // Ecrã largo: tudo numa linha.
            if (c.maxWidth >= 820) {
              return Row(
                children: [
                  const Text('A cobrar: ', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
                  total,
                  const Spacer(),
                  OutlinedButton.icon(
                    onPressed: _guardarRascunho,
                    icon: const Icon(Icons.save_outlined),
                    label: const Text('Guardar rascunho'),
                  ),
                  const SizedBox(width: 12),
                  OutlinedButton.icon(
                    onPressed: _preVisualizar,
                    icon: const Icon(Icons.visibility_outlined),
                    label: const Text('Pré-visualizar relatório'),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    onPressed: _concluir,
                    icon: const Icon(Icons.check),
                    label: const Text('Concluir'),
                  ),
                ],
              );
            }
            // Ecrã pequeno: total em cima, botões por baixo a ocupar a largura.
            final compacto = c.maxWidth < 520;
            const estiloCompacto = ButtonStyle(
              padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: 12, vertical: 16)),
            );
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Text('A cobrar', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                    if (i.emGarantia) ...[
                      const SizedBox(width: 8),
                      const Icon(Icons.verified_user_outlined, size: 18, color: Cores.azul),
                    ],
                    const Spacer(),
                    total,
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    if (compacto) ...[
                      IconButton.outlined(
                        tooltip: 'Guardar rascunho',
                        onPressed: _guardarRascunho,
                        icon: const Icon(Icons.save_outlined),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(52, 52),
                          side: const BorderSide(color: Cores.linha),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.outlined(
                        tooltip: 'Pré-visualizar relatório',
                        onPressed: _preVisualizar,
                        icon: const Icon(Icons.visibility_outlined),
                        style: IconButton.styleFrom(
                          minimumSize: const Size(52, 52),
                          side: const BorderSide(color: Cores.linha),
                        ),
                      ),
                    ] else ...[
                      Expanded(
                        child: OutlinedButton.icon(
                          style: estiloCompacto,
                          onPressed: _guardarRascunho,
                          icon: const Icon(Icons.save_outlined),
                          label: const Text('Rascunho'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: estiloCompacto,
                          onPressed: _preVisualizar,
                          icon: const Icon(Icons.visibility_outlined),
                          label: const Text('Relatório'),
                        ),
                      ),
                    ],
                    const SizedBox(width: 8),
                    Expanded(
                      child: FilledButton.icon(
                        style: estiloCompacto,
                        onPressed: _concluir,
                        icon: const Icon(Icons.check),
                        label: const Text('Concluir'),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ---------------- Pequenos componentes ----------------

class _Seccao extends StatelessWidget {
  const _Seccao({required this.titulo, required this.icone, required this.child, this.subtitulo, this.acao});

  final String titulo;
  final String? subtitulo;
  final IconData icone;
  final Widget? acao;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    // No telemóvel, o botão da secção passa para baixo do título.
    final telemovel = MediaQuery.sizeOf(context).width < 600;
    return Card(
      child: Padding(
        padding: EdgeInsets.all(telemovel ? 16 : 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(icone, color: Cores.laranja),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(titulo, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      if (subtitulo != null)
                        Text(subtitulo!, style: const TextStyle(color: Cores.textoSecundario, fontSize: 13)),
                    ],
                  ),
                ),
                if (!telemovel) ?acao,
              ],
            ),
            if (telemovel && acao != null) ...[
              const SizedBox(height: 12),
              Align(alignment: Alignment.centerLeft, child: acao),
            ],
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _Subtitulo extends StatelessWidget {
  const _Subtitulo(this.texto);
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

class _Campo extends StatelessWidget {
  const _Campo(this.rotulo, this.valor, this.icone, {this.aoEditar});

  final String rotulo;
  final String valor;
  final IconData icone;
  final VoidCallback? aoEditar;

  @override
  Widget build(BuildContext context) {
    final conteudo = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icone, size: 20, color: Cores.textoSecundario),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(rotulo, style: const TextStyle(fontSize: 12, color: Cores.textoSecundario)),
              const SizedBox(height: 2),
              Text(valor, style: const TextStyle(fontWeight: FontWeight.w600)),
            ],
          ),
        ),
        if (aoEditar != null)
          const Padding(
            padding: EdgeInsets.only(left: 4),
            child: Icon(Icons.edit_outlined, size: 18, color: Cores.laranja),
          ),
      ],
    );
    if (aoEditar == null) return conteudo;
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: aoEditar,
      child: Padding(padding: const EdgeInsets.all(2), child: conteudo),
    );
  }
}

class _Etiqueta extends StatelessWidget {
  const _Etiqueta(this.texto, this.cor, this.fundo, {this.icone, this.tamanhoIcone = 16});

  final String texto;
  final Color cor;
  final Color fundo;
  final IconData? icone;
  final double tamanhoIcone;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(color: fundo, borderRadius: BorderRadius.circular(20)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icone != null) ...[Icon(icone, size: tamanhoIcone, color: cor), const SizedBox(width: 6)],
        Text(
          texto,
          style: TextStyle(color: cor, fontWeight: FontWeight.w700, fontSize: 13),
        ),
      ],
    ),
  );
}

class _BotaoData extends StatelessWidget {
  const _BotaoData(this.rotulo, this.data, this.aoTocar);

  final String rotulo;
  final DateTime data;
  final VoidCallback aoTocar;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Cores.fundo,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: aoTocar,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              const Icon(Icons.event_outlined, color: Cores.laranja),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(rotulo, style: const TextStyle(fontSize: 12, color: Cores.textoSecundario)),
                  Text(formatarData(data), style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LinhaTotal extends StatelessWidget {
  const _LinhaTotal(this.rotulo, this.valor, {this.secundario = false});

  final String rotulo;
  final String valor;
  final bool secundario;

  @override
  Widget build(BuildContext context) {
    final estilo = TextStyle(
      color: secundario ? Cores.textoSecundario : Cores.texto,
      fontSize: secundario ? 13 : 15,
      fontWeight: secundario ? FontWeight.w400 : FontWeight.w600,
    );
    return Row(
      children: [
        Expanded(child: Text(rotulo, style: estilo)),
        Text(valor, style: estilo),
      ],
    );
  }
}
