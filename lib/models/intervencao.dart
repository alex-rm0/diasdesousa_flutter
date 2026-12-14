import 'package:material_ui/material_ui.dart';

import '../config/precos.dart';
import '../util/formatos.dart';

enum TipoAssistencia { instalacao, reparacao, manutencao, garantia }

extension TipoAssistenciaNome on TipoAssistencia {
  String get nome => switch (this) {
    TipoAssistencia.instalacao => 'Instalação',
    TipoAssistencia.reparacao => 'Reparação',
    TipoAssistencia.manutencao => 'Manutenção preventiva',
    TipoAssistencia.garantia => 'Garantia',
  };
}

enum TipoCusto { maoDeObra, deslocacao, estadia, viagem, portes, material, outro }

extension TipoCustoInfo on TipoCusto {
  String get nome => switch (this) {
    TipoCusto.maoDeObra => 'Mão de obra',
    TipoCusto.deslocacao => 'Deslocação',
    TipoCusto.estadia => 'Estadia',
    TipoCusto.viagem => 'Viagem',
    TipoCusto.portes => 'Portes/Seguro',
    TipoCusto.material => 'Material',
    TipoCusto.outro => 'Outro',
  };

  IconData get icone => switch (this) {
    TipoCusto.maoDeObra => Icons.engineering_outlined,
    TipoCusto.deslocacao => Icons.directions_car_outlined,
    TipoCusto.estadia => Icons.hotel_outlined,
    TipoCusto.viagem => Icons.flight_outlined,
    TipoCusto.portes => Icons.local_shipping_outlined,
    TipoCusto.material => Icons.inventory_2_outlined,
    TipoCusto.outro => Icons.receipt_long_outlined,
  };

  /// Unidade da quantidade.
  String get unidade => switch (this) {
    TipoCusto.maoDeObra => 'h',
    TipoCusto.deslocacao => 'km',
    TipoCusto.estadia => 'noites',
    _ => 'un.',
  };

  /// O preço é calculado pela tabela (true) ou introduzido pelo técnico.
  bool get precoAutomatico => switch (this) {
    TipoCusto.maoDeObra || TipoCusto.deslocacao || TipoCusto.estadia => true,
    _ => false,
  };

  String get descricaoPadrao => switch (this) {
    TipoCusto.maoDeObra => 'Mão de obra técnica',
    TipoCusto.deslocacao => 'Deslocação ao local',
    TipoCusto.estadia => 'Estadia',
    TipoCusto.viagem => 'Viagem',
    TipoCusto.portes => 'Portes e seguro',
    TipoCusto.material => 'Material',
    TipoCusto.outro => 'Outro custo',
  };
}

class LinhaCusto {
  LinhaCusto({
    required this.tipo,
    String? descricao,
    this.quantidade = 1,
    this.precoManual = 0,
    this.grupo = GrupoEquipamento.b,
    this.mostrarCliente = true,
  }) : id = _proximoId++,
       descricao = descricao ?? tipo.descricaoPadrao;

  static int _proximoId = 1;

  final int id;
  TipoCusto tipo;
  String descricao;

  /// Horas (mão de obra), km (deslocação), noites (estadia) ou unidades.
  double quantidade;

  /// Preço unitário introduzido pelo técnico (só tipos sem preço automático).
  double precoManual;

  /// Grupo do equipamento (só mão de obra).
  GrupoEquipamento grupo;

  bool mostrarCliente;

  LinhaCusto copia() => LinhaCusto._copia(this);

  LinhaCusto._copia(LinhaCusto o)
    : id = o.id,
      tipo = o.tipo,
      descricao = o.descricao,
      quantidade = o.quantidade,
      precoManual = o.precoManual,
      grupo = o.grupo,
      mostrarCliente = o.mostrarCliente;

  /// Quantidade com unidade, para mostrar (ex.: "3 h", "120 km").
  String get quantidadeTexto {
    final u = tipo == TipoCusto.estadia && quantidade == 1 ? 'noite' : tipo.unidade;
    return '${numero(quantidade)} $u';
  }

  /// Preço unitário, para mostrar (ex.: "75,00 €/h", "Valor fixo").
  String get precoUnitarioTexto => switch (tipo) {
    TipoCusto.maoDeObra => '${euros(Precos.maoDeObra(grupo))}/h',
    TipoCusto.deslocacao =>
      quantidade < Precos.deslocacaoLimiteKm
          ? 'Valor fixo'
          : Precos.deslocacaoNoTeto(quantidade)
          ? 'Teto máximo'
          : '${euros(Precos.deslocacaoPorKm)}/km',
    TipoCusto.estadia => '${euros(Precos.estadiaPorNoite)}/noite',
    _ => euros(precoManual),
  };

  /// Linha de detalhe do ecrã (ex.: "3 h × 75,00 €/h · Grupo B").
  String get detalhe => switch (tipo) {
    TipoCusto.maoDeObra => '$quantidadeTexto × $precoUnitarioTexto · Grupo ${grupo.letra}',
    TipoCusto.deslocacao =>
      quantidade < Precos.deslocacaoLimiteKm
          ? '$quantidadeTexto · valor fixo (abaixo de ${numero(Precos.deslocacaoLimiteKm)} km)'
          : Precos.deslocacaoNoTeto(quantidade)
          ? '$quantidadeTexto · teto máximo de ${euros(Precos.deslocacaoTeto)}'
          : '$quantidadeTexto × $precoUnitarioTexto',
    _ => '$quantidadeTexto × $precoUnitarioTexto',
  };

  /// Valor total real da linha, segundo as regras de preço.
  double get total => switch (tipo) {
    TipoCusto.maoDeObra => quantidade * Precos.maoDeObra(grupo),
    TipoCusto.deslocacao => Precos.deslocacao(quantidade),
    TipoCusto.estadia => quantidade * Precos.estadiaPorNoite,
    _ => quantidade * precoManual,
  };
}

/// Estado do ecrã "Registo de intervenção" (tudo em memória).
class Intervencao extends ChangeNotifier {
  Intervencao();

  /// Dados de exemplo pedidos no briefing.
  factory Intervencao.exemplo() {
    final i = Intervencao();
    i.linhas.addAll([
      LinhaCusto(
        tipo: TipoCusto.maoDeObra,
        descricao: 'Diagnóstico e substituição da sonda',
        quantidade: 3,
        grupo: GrupoEquipamento.b,
      ),
      LinhaCusto(tipo: TipoCusto.deslocacao, descricao: 'Deslocação Lisboa — Coimbra', quantidade: 120),
    ]);
    return i;
  }

  // Cabeçalho do processo (só leitura, exceto o contacto).
  final String numeroProcesso = 'PAT/2026/0142';
  final String numeroRelatorio = 'REL/2026/0142-01';
  final String cliente = 'Universidade Exemplo — Laboratório de RMN';
  final String localInstalacao = 'Edifício de Química, Piso 0, Sala 0.14 — Rua do Exemplo, 3000-000 Coimbra';
  final String equipamento = 'Espectrómetro RMN 500 MHz';
  final String numeroSerie = 'SN-RMN500-21877';
  final String estado = 'Aberto';
  String contactoNome = 'Dra. Ana Ribeiro';
  String contactoTelemovel = '912 345 678';

  // Dados da intervenção.
  TipoAssistencia tipo = TipoAssistencia.reparacao;
  DateTime dataInicio = DateTime(2026, 12, 14);
  DateTime dataFim = DateTime(2026, 12, 14);
  String problema =
      'O espectrómetro deixou de sintonizar a sonda; sinal muito fraco nas '
      'aquisições de protão.';
  String servico =
      'Diagnóstico ao circuito de sintonia. Substituição do condensador de '
      'sintonia da sonda e calibração. Testes de aquisição com amostra padrão '
      'concluídos com sucesso.';

  final List<LinhaCusto> linhas = [];
  final List<String> anexos = ['Certificado_calibracao.pdf'];

  /// Traços da assinatura (coordenadas no tamanho [tamanhoAssinatura]).
  final List<List<Offset>> assinatura = [];
  Size tamanhoAssinatura = const Size(400, 160);

  bool semRede = true;
  DateTime? rascunhoGuardadoEm;

  bool get emGarantia => tipo == TipoAssistencia.garantia;

  // ---------------- Totais ----------------

  /// Soma de todas as linhas (valor real, inclui linhas internas).
  double get valorReal => linhas.fold(0, (s, l) => s + l.total);

  /// Soma das linhas que o cliente vê no relatório.
  double get valorVisivelCliente => linhas.where((l) => l.mostrarCliente).fold(0, (s, l) => s + l.total);

  /// Soma das linhas internas (não aparecem no relatório).
  double get valorInterno => valorReal - valorVisivelCliente;

  /// Valor que será cobrado ao cliente. Em garantia é sempre 0 €.
  double get valorACobrar => emGarantia ? 0 : valorVisivelCliente;

  /// Valor a cobrar de uma linha (0 € em garantia).
  double aCobrarDaLinha(LinhaCusto l) => emGarantia ? 0 : l.total;

  // ---------------- Alterações ----------------

  void atualizar(VoidCallback alteracao) {
    alteracao();
    notifyListeners();
  }

  void definirTipo(TipoAssistencia t) => atualizar(() => tipo = t);

  void adicionarLinha(LinhaCusto l) => atualizar(() => linhas.add(l));

  void substituirLinha(LinhaCusto l) => atualizar(() {
    final i = linhas.indexWhere((x) => x.id == l.id);
    if (i >= 0) linhas[i] = l;
  });

  void apagarLinha(LinhaCusto l) => atualizar(() => linhas.removeWhere((x) => x.id == l.id));

  void inserirLinha(int indice, LinhaCusto l) =>
      atualizar(() => linhas.insert(indice.clamp(0, linhas.length), l));

  void alternarMostrar(LinhaCusto l, bool v) => atualizar(() => l.mostrarCliente = v);

  void adicionarAnexo(String nome) => atualizar(() => anexos.add(nome));

  void removerAnexo(String nome) => atualizar(() => anexos.remove(nome));

  void alternarRede() => atualizar(() => semRede = !semRede);

  void guardarRascunho() => atualizar(() => rascunhoGuardadoEm = DateTime.now());

  void limparAssinatura() => atualizar(assinatura.clear);
}
