# Protótipo — App de Assistências Técnicas (Dias de Sousa)

Protótipo clicável do ecrã **Registo de intervenção**, feito pela Devlop em Flutter.
Todos os dados são fictícios e ficam só em memória (sem ERP, sem servidor, sem login).

## Requisitos

- Flutter estável (testado com 3.50) — `flutter doctor` deve mostrar Chrome e/ou Windows com ✓.
- Para Windows: Visual Studio com o workload **"Desktop development with C++"**.

## Correr no Chrome

```powershell
flutter pub get
flutter run -d chrome
```

## Correr no Windows

```powershell
flutter run -d windows
```

Para gerar um executável: `flutter build windows` (fica em `build\windows\x64\runner\Release`).

## Onde mexer

- Preços (fictícios, no produto final virão do ERP): `lib/config/precos.dart`
- Ecrã principal: `lib/screens/registo_intervencao.dart`
- Relatório: `lib/screens/relatorio_preview.dart`
- Testes das regras de preço: `flutter test`
