import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:prototipo_dias_de_sousa/config/precos.dart';
import 'package:prototipo_dias_de_sousa/models/intervencao.dart';

void main() {
  setUpAll(() async {
    Intl.defaultLocale = 'pt_PT';
    await initializeDateFormatting('pt_PT');
  });

  group('Deslocação', () {
    test('abaixo de 50 km é valor fixo de 90 €', () {
      expect(Precos.deslocacao(30), 90);
      expect(Precos.deslocacao(49.9), 90);
    });

    test('a partir de 50 km é 1,75 €/km', () {
      expect(Precos.deslocacao(120), 210);
    });

    test('tem teto máximo de 350 €', () {
      expect(Precos.deslocacao(200), 350);
      expect(Precos.deslocacao(300), 350);
      expect(Precos.deslocacaoNoTeto(300), isTrue);
      expect(Precos.deslocacaoNoTeto(120), isFalse);
    });

    test('várias deslocações são calculadas à parte', () {
      final i = Intervencao()
        ..adicionarLinha(LinhaCusto(tipo: TipoCusto.deslocacao, quantidade: 30))
        ..adicionarLinha(LinhaCusto(tipo: TipoCusto.deslocacao, quantidade: 300));
      expect(i.valorReal, 90 + 350);
    });
  });

  group('Mão de obra e estadia', () {
    test('preço por grupo de equipamento', () {
      expect(LinhaCusto(tipo: TipoCusto.maoDeObra, quantidade: 3, grupo: GrupoEquipamento.b).total, 225);
      expect(LinhaCusto(tipo: TipoCusto.maoDeObra, quantidade: 1.5, grupo: GrupoEquipamento.d).total, 165);
    });

    test('estadia a 125 € por noite', () {
      expect(LinhaCusto(tipo: TipoCusto.estadia, quantidade: 2).total, 250);
    });
  });

  group('Totais e garantia', () {
    test('dados de exemplo: 3 h grupo B + 120 km = 435 €', () {
      final i = Intervencao.exemplo();
      expect(i.valorReal, 435);
      expect(i.valorACobrar, 435);
    });

    test('em garantia o valor a cobrar é 0 € mas o valor real mantém-se', () {
      final i = Intervencao.exemplo()..definirTipo(TipoAssistencia.garantia);
      expect(i.valorACobrar, 0);
      expect(i.valorReal, 435);
      for (final l in i.linhas) {
        expect(l.total, greaterThan(0));
        expect(i.aCobrarDaLinha(l), 0);
      }
    });

    test('linhas escondidas contam para o valor real mas não para o a cobrar', () {
      final i = Intervencao.exemplo();
      final material = LinhaCusto(
        tipo: TipoCusto.material,
        quantidade: 2,
        precoManual: 15,
        mostrarCliente: false,
      );
      i.adicionarLinha(material);
      expect(i.valorReal, 465);
      expect(i.valorInterno, 30);
      expect(i.valorACobrar, 435);
    });
  });
}
