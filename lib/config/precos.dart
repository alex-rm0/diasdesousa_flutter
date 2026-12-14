// Tabela de preços do protótipo.
//
// TODOS os valores aqui são FICTÍCIOS. No produto final virão do ERP
// PRIMAVERA; estão juntos neste ficheiro para que seja fácil trocá-los.

/// Grupos de equipamento usados no preço da mão de obra.
enum GrupoEquipamento { a, b, c, d }

extension GrupoEquipamentoNome on GrupoEquipamento {
  String get letra => name.toUpperCase();
}

class Precos {
  Precos._();

  /// Preço por hora de mão de obra, por grupo de equipamento.
  static const Map<GrupoEquipamento, double> maoDeObraPorHora = {
    GrupoEquipamento.a: 60,
    GrupoEquipamento.b: 75,
    GrupoEquipamento.c: 90,
    GrupoEquipamento.d: 110,
  };

  /// Passo da quantidade de horas de mão de obra.
  static const double passoHoras = 0.5;

  /// Deslocação: abaixo deste limite aplica-se o valor fixo.
  static const double deslocacaoLimiteKm = 50;

  /// Deslocação: valor fixo para distâncias abaixo do limite.
  static const double deslocacaoValorFixo = 90;

  /// Deslocação: preço por km a partir do limite.
  static const double deslocacaoPorKm = 1.75;

  /// Deslocação: teto máximo por deslocação.
  static const double deslocacaoTeto = 350;

  /// Estadia: preço por noite.
  static const double estadiaPorNoite = 125;

  /// Preço por hora de mão de obra para um grupo.
  static double maoDeObra(GrupoEquipamento grupo) => maoDeObraPorHora[grupo]!;

  /// Valor de UMA deslocação, calculado a partir dos km indicados.
  static double deslocacao(double km) {
    if (km <= 0) return 0;
    if (km < deslocacaoLimiteKm) return deslocacaoValorFixo;
    final valor = km * deslocacaoPorKm;
    return valor > deslocacaoTeto ? deslocacaoTeto : valor;
  }

  /// Indica se a deslocação atingiu o teto máximo.
  static bool deslocacaoNoTeto(double km) =>
      km >= deslocacaoLimiteKm && km * deslocacaoPorKm >= deslocacaoTeto;
}
