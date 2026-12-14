# Protótipo Flutter — App de Assistências Técnicas (Dias de Sousa)

Este ficheiro é o briefing do protótipo. Lê-o todo antes de começar.

## Objetivo

Protótipo **clicável** de um ecrã da futura app de assistências técnicas da Dias de Sousa, para a Devlop apresentar ao cliente numa reunião. Serve para mostrar **como a app pode ficar** e que os problemas de que o cliente se queixa têm solução numa app nova em Flutter.

- **Público:** Diretor Técnico e técnicos da Dias de Sousa (não programadores). Vão ver o protótipo projetado numa reunião ou num tablet.
- **Sucesso:** o cliente olha e reconhece as suas queixas resolvidas: registo de custos livre, garantia bem tratada, rascunhos, anexos, relatório arrumado. Deve parecer uma app real, moderna e simples.
- **Não-objetivos:** sem ligação ao ERP PRIMAVERA, sem backend, sem login real, sem base de dados. Tudo com **dados fictícios em memória**.
- **Anti-objetivos:** não pode parecer um formulário cheio de caixas (é a queixa atual do cliente). Não pode haver erros ou ecrãs vermelhos durante a demonstração.

## Stack e alvos

- Flutter estável, Dart, Material 3. Interface em **português de Portugal**.
- Alvos: **web (Chrome)** e **Windows**. Android é opcional (APK no fim, se houver tempo).
- Estado simples: `ChangeNotifier`/`setState`. Não usar bibliotecas de gestão de estado.
- Pacotes permitidos (só se precisares): `signature` (assinatura), `file_picker` (anexos), `pdf` + `printing` (pré-visualização do relatório), `intl` (datas e moeda). Nada mais sem perguntar.
- Desenhado para **tablet na horizontal (1280×800)**; deve continuar usável numa janela de PC maior.

## Identidade visual

- Cor principal (laranja Devlop): `#EF6A0D`. Texto principal: `#1A1A1A`. Fundo: branco e cinzentos claros. Usa o laranja com moderação (botões principais, destaques, cabeçalho).
- Logótipo da Devlop: `assets/devlop_logo.png` — na barra superior, pequeno, ou num rodapé "Desenvolvido por Devlop".
- Logótipo do cliente: `assets/diasdesousa_logo.png` — no cabeçalho do relatório (pré-visualização).
- Visual limpo: cartões, espaçamento generoso, tipografia legível, ícones Material.

## O ecrã: "Registo de intervenção"

Um único ecrã principal, mais a pré-visualização do relatório. Secções:

1. **Cabeçalho do processo** (só leitura): n.º do processo `PAT/2026/0142`, cliente `Universidade Exemplo — Laboratório de RMN`, local de instalação, equipamento `Espectrómetro RMN 500 MHz`, n.º de série, pessoa de contacto (nome e telemóvel, editável), estado **Aberto**.
2. **Dados da intervenção:** tipo de assistência (Instalação, Reparação, Manutenção preventiva, **Garantia**), datas de início e fim, descrição do problema reportado e do serviço prestado.
3. **Custos — registo livre** (o mais importante): botão **"+ Adicionar linha"** com escolha do tipo: Mão de obra, Deslocação, Estadia, Viagem, Portes/Seguro, Material, Outro. Cada linha tem descrição, quantidade, preço unitário, total e um interruptor **"Mostrar ao cliente"**. As linhas podem ser editadas e apagadas.
4. **Totais:** valor real total e **valor a cobrar**.
5. **Anexos:** lista de ficheiros (certificados, relatórios) com botão para adicionar. Começa com 1 anexo fictício (`Certificado_calibracao.pdf`).
6. **Assinatura do cliente:** área para assinar com o dedo ou o rato, com botão para limpar.
7. **Ações:** **Guardar rascunho**, **Pré-visualizar relatório** e **Concluir** (no protótipo, só mostra uma mensagem de confirmação).

Elementos de demonstração:

- Indicador no topo **"Sem rede — guardado no dispositivo"**, que se pode ligar e desligar com um toque (só simulado), para mostrar o trabalho sem internet.
- Ao guardar o rascunho, aparece "Rascunho guardado às HH:MM".

## Regras de preço (calculadas automaticamente)

Os valores são **fictícios** e devem estar num só ficheiro de configuração (`lib/config/precos.dart`), para se perceber que no produto final virão do ERP.

- **Mão de obra:** grupo do equipamento A, B, C ou D (escolha na linha): A 60 €/h, B 75 €/h, C 90 €/h, D 110 €/h. A quantidade é em horas (passos de 0,5).
- **Deslocação:** o técnico indica os km. Abaixo de 50 km: valor fixo de 90 €. A partir de 50 km: 1,75 €/km, **com teto máximo de 350 €**. Pode haver várias deslocações no mesmo processo, cada uma calculada à parte.
- **Estadia:** 125 € por noite.
- **Viagem, Portes/Seguro, Material e Outro:** valor introduzido pelo técnico.
- **Garantia:** quando o tipo de assistência é Garantia, o **valor a cobrar é 0 €**, mas todas as linhas continuam visíveis com o seu valor real (no ecrã e no relatório), com a indicação "Ao abrigo da garantia".
- Linhas com "Mostrar ao cliente" desligado não aparecem no relatório, mas contam para o valor real interno.

## Pré-visualização do relatório

Ecrã ou PDF com o relatório como o cliente o recebe: logótipo da Dias de Sousa, n.º de relatório, dados do cliente, local de instalação e equipamento, problema reportado, serviço prestado, tabela de custos (descrição, quantidade, preço unitário, total, a cobrar), totais, lista de anexos e assinatura. Arrumado, com linhas a separar as secções.

## Dados de exemplo ao abrir

Duas linhas já preenchidas, para o ecrã não começar vazio: 3 h de mão de obra (grupo B) e uma deslocação de 120 km (que dá 210 €). Tipo de assistência: Reparação.

## Como trabalhar

1. Corre `flutter doctor`. Se o Flutter não estiver instalado ou faltar o suporte para Windows/Chrome, **pára e explica ao utilizador o que falta e como instalar**, antes de continuar.
2. Cria o projeto nesta pasta (`flutter create`, nome `prototipo_dias_de_sousa`, plataformas web e windows, e android se estiver disponível) e regista os dois logótipos em `pubspec.yaml`.
3. Constrói por partes: primeiro o ecrã com o cabeçalho e os custos, depois as regras de preço, depois os anexos, a assinatura e o rascunho, e por fim a pré-visualização do relatório.
4. Depois de cada parte: `flutter analyze` sem erros e `flutter run -d chrome` para confirmar que abre. Escreve testes unitários só para as regras de preço (deslocação com teto, garantia a 0 €).
5. No fim, deixa um `README.md` curto, em português, a explicar como correr o protótipo no Chrome e no Windows.

## Verificação final

- [ ] Abre no Chrome e no Windows sem erros.
- [ ] Adicionar, editar e apagar linhas de custo funciona; os totais atualizam na hora.
- [ ] Deslocação de 30 km = 90 €; de 120 km = 210 €; de 300 km = 350 € (teto).
- [ ] Mudar para Garantia põe o valor a cobrar a 0 € e mantém os valores reais visíveis.
- [ ] Guardar rascunho mostra a hora; o indicador "Sem rede" liga e desliga.
- [ ] A pré-visualização mostra o relatório completo com a assinatura e os anexos.
- [ ] Cores e logótipos da Devlop aplicados; textos em português de Portugal.
