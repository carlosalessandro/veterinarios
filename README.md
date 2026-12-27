# Veterinario - Aplicativo de Gestao para Clinica Veterinaria

Aplicativo Flutter para clinicas veterinarias e canis. Gerencia clientes, funcionarios, agendamentos e comprovantes, e oferece ferramentas especializadas: catalogo de racas, previsao de cruzamento (Multiraca), identificacao de animais por IA offline e conversor de imagem em Base64.

---

## Sumario

1. [Capturas de Tela](#capturas-de-tela)
2. [Visao Geral](#visao-geral)
3. [Funcionalidades](#funcionalidades)
4. [Arquitetura](#arquitetura)
5. [Modelos de Dados](#modelos-de-dados)
6. [Banco de Dados](#banco-de-dados)
7. [Servicos e Logica de Negocio](#servicos-e-logica-de-negocio)
8. [Dependencias](#dependencias)
9. [Configuracao e Execucao](#configuracao-e-execucao)
10. [Variaveis de Ambiente](#variaveis-de-ambiente)

---

## Capturas de Tela
### Tela de Login

<img src="docs/screenshots/01_login.png" alt="Tela de Login" width="300"/>

Tela inicial do aplicativo. O funcionario autentica com usuario e senha cadastrados. Acesso padrao de primeiro uso: `admin` / `admin123`. O icone de olho alterna a visibilidade da senha.

---

### Catalogo de Racas

<img src="docs/screenshots/02_catalogo.png" alt="Catalogo de Racas" width="300"/>

Grade de racas em duas colunas com foto, nome, especie, porte, faixa de peso e canil parceiro. Filtros por especie: Todas / Cachorros / Coelhos. Campo de busca por nome. Tocar num card abre a ficha completa com descricao, temperamento, cuidados e origem.

---

### Multiraca - Previsao de Cruzamento

<img src="docs/screenshots/03_multiraca.png" alt="Multiraca - Previsao de Cruzamento" width="300"/>

Arraste uma raca para **Pai** e outra para **Mae** (ou toque e escolha o papel). O motor probabilistico gera: nome sugerido, porte, peso adulto (P10-P90), pelagem, cores, barras comparativas de personalidade (pai x mae x filhote), grafico de pizza de distribuicao de porte e riscos de saude combinados.

---

### Gerar Comprovante

<img src="docs/screenshots/04_comprovante_form.png" alt="Formulario de Comprovante" width="300"/>

Formulario de emissao de recibo. Campos: cliente, visita vinculada (opcional), servico realizado, nome do pet, funcionario/atendente, valor pago (R$), forma de pagamento (Pix, Dinheiro, Cartao de Credito, Cartao de Debito, Boleto), data/hora e observacoes. Gera PDF exportavel.

> **Como adicionar as capturas:** salve as imagens em `docs/screenshots/` com os nomes: `01_login.png`, `02_catalogo.png`, `03_multiraca.png`, `04_comprovante_form.png`

---

## Visao Geral

| Item | Detalhe |
|---|---|
| Plataforma | Android, iOS, Web, Windows |
| Framework | Flutter 3.x - Dart 3.9 |
| Versao | 1.0.0 |
| Banco (dev) | SQLite - arquivo local `veterinario.db` |
| Banco (prod) | PostgreSQL - via connection string |
| Padrao arquitetural | Clean Architecture + MVVM |
| Gerencia de estado | Provider (ChangeNotifier) |
| Acesso inicial | usuario `admin` / senha `admin123` |

### Usuarios de demonstracao

| Usuario | Senha | Cargo |
|---|---|---|
| `admin` | `admin123` | Administrador |
| `maria` | `123456` | Veterinario |

---

## Funcionalidades

### 1. Login / Autenticacao

- Autenticacao por nome de usuario e senha.
- Sessao mantida via `SessaoViewModel` (Provider global).
- Logout disponivel no menu lateral.
- Usuario padrao: `admin / admin123`.

### 2. Dashboard (Inicio)

Painel com indicadores em tempo real:

- Totais de clientes, funcionarios e visitas do dia.
- **Grafico de barras - Vendas**: valor total de comprovantes por periodo.
- **Grafico de barras - Consultas**: quantidade de visitas por periodo.
- **Grafico de pizza/donut**: distribuicao de servicos (Consulta, Banho e Tosa, Retorno, Outros).
- Contadores de Banho e Tosa e Retornos no periodo.
- Lista das proximas visitas agendadas com status colorido.
- Seletor de periodo: **Semana** (ultimos 7 dias) | **Mes** (semanas do mes) | **Ano** (meses do ano).

### 3. Clientes

CRUD completo dos donos de pets:

- Campos: Nome, Telefone, E-mail, CPF, Endereco.
- Lista com busca e confirmacao antes de excluir.
- Formulario com validacao de campos obrigatorios.

### 4. Funcionarios

CRUD completo dos colaboradores da clinica:

- Campos: Nome, Cargo, Telefone, E-mail, Usuario de login, Senha, Ativo/Inativo.
- Cargos: Administrador, Veterinario, Atendente, Auxiliar, Banho e Tosa.
- Apenas funcionarios ativos conseguem fazer login.

### 5. Agendamentos

Agenda completa de visitas:

- Campos: Cliente, Funcionario responsavel, Nome do pet, Servico, Data/hora, Status, Observacoes.
- Servicos: Consulta, Vacina, Banho e Tosa, Cirurgia, Exame, Retorno.
- Status: Agendado, Confirmado, Concluido, Cancelado.
- Troca de status diretamente na lista via menu popup.
- Visitas canceladas sao excluidas dos graficos do Dashboard.

### 6. Comprovantes / Recibos

Emissao e controle de recibos de pagamento:

- Pode ser gerado a partir de um agendamento ou manualmente.
- Formas de pagamento: Pix, Dinheiro, Cartao de Credito, Cartao de Debito, Boleto.
- Visualizacao do recibo em formato cupom fiscal.
- **Exportacao para PDF** com os pacotes `pdf` + `printing`.

### 7. Identificacao de Animal por IA

Identifica especie, raca e estima peso a partir de uma foto:

- Captura pela camera do dispositivo ou da galeria.
- Analise por **Ollama** rodando localmente - completamente **offline**, sem dados enviados a nuvem.
- Modelo padrao: `llama3.2-vision` (compativel com `llava`, `qwen2.5vl`).
- Resultado: especie, raca, faixa de peso (kg), porte, cor predominante, caracteristicas e confianca (0-100%).
- Configuracao do servidor e modelo disponivel dentro da propria tela.

### 8. Conversao de Imagem em Base64

Utilitario para converter fotos em texto Base64:

- Captura pela camera ou galeria.
- Exibe metadados: nome do arquivo, tipo MIME, tamanho original e tamanho Base64.
- Formato de saida: **Base64 puro** ou **Data URI** (`data:image/jpeg;base64,...`).
- Previa truncada na tela; botao **Copiar** copia o texto completo.

### 9. Catalogo de Racas

Catalogo estatico de racas com fotos reais:

- **Cachorros**: 40+ racas (Labrador, Golden, Bulldog, Beagle, Pastor Alemao, Poodle, Husky, Dalmata, Rottweiler, etc.).
- **Coelhos**: 20+ racas (Anao Holandes, Angora, Beliers, Rex, etc.).
- Gatos: previstos para fase futura.
- Filtro por especie e busca por nome.
- Detalhe: descricao, temperamento, nivel de energia, cuidados, origem, expectativa de vida, altura, canil parceiro.

### 10. Multiraca - Previsao de Cruzamento

Motor probabilistico de cruzamento entre duas racas:

- Interface de **arrastar e soltar** (drag-and-drop) para definir Pai e Mae.
- Cruzamentos apenas entre a mesma especie.
- Resultado completo:
 - **Nome sugerido**: 14 combinacoes designer conhecidas (Labradoodle, Goldendoodle, Puggle, Pomsky, Morkie, etc.); caso contrario `Pai x Mae`.
 - **Resumo provavel**: porte mais provavel (%), peso adulto P10-P90, altura, expectativa de vida, energia, pelagem.
 - **Personalidade**: barras Pai x Mae x Filhote para 6 tracos (Energia, Sociabilidade, Treinamento, Independencia, Instinto de Guarda, Vocalizacao).
 - **Distribuicao de porte**: grafico de pizza (Miniatura ate Gigante).
 - **Cores provaveis**: chips com percentual de cada cor.
 - **Riscos de saude**: Alto (nos dois pais) ou Moderado (em apenas um).
 - **Avisos automaticos**: braquicefalicos, diferenca grande de porte, ambos gigantes, energia muito alta, SRD.

### 11. Configuracoes

- Escolha entre **SQLite** (local) e **PostgreSQL** (servidor) **sem recompilar**.
- Campo de connection string com mascara de senha.
- Botao **Testar conexao** para validar antes de salvar.
- Salvar e reiniciar o app para aplicar imediatamente.
- Configuracao do servidor **Ollama** (URL e modelo de visao).

---

## Arquitetura

O projeto segue **Clean Architecture** em tres camadas com separacao estrita de responsabilidades:

```
lib/
|-- core/ Configuracoes e utilitarios transversais
| |-- config/
| | |-- app_environment.dart Variaveis de ambiente (SQLite/Postgres/Ollama)
| | +-- database_config.dart Tipo de banco em uso na sessao
| |-- database/
| | +-- app_database.dart Interface abstrata do banco (query/insert/execute)
| |-- di/
| | +-- app_dependencies.dart Composition root - grafo de dependencias
| |-- theme/
| | +-- app_theme.dart Tema Material 3 (verde veterinario #2E7D5B)
| +-- utils/
| +-- formatters.dart Formatacao de datas, moeda etc.
|
|-- data/ Implementacoes concretas
| |-- catalogo/ Dados estaticos de racas (Dart puro, sem banco)
| | |-- racas_catalogo.dart 40+ racas de cachorros
| | |-- coelhos_catalogo.dart 20+ racas de coelhos
| | |-- perfis_racas.dart Perfis comportamentais (scores 0-100)
| | +-- perfis_coelhos.dart
| |-- datasources/ SQL por entidade (interface + impl)
| |-- repositories/ Implementacoes dos repositorios
| +-- services/
| |-- cruzamento_service.dart Motor probabilistico de cruzamento
| |-- estatisticas_service.dart Calculos dos graficos do dashboard
| |-- ollama_vision_service.dart Integracao HTTP com Ollama local
| +-- recibo_pdf_service.dart Geracao de PDF do comprovante
|
|-- domain/ Regras de negocio puras
| |-- entities/
| | |-- agendamento.dart
| | |-- cliente.dart
| | |-- comprovante.dart
| | |-- funcionario.dart
| | |-- identificacao_animal.dart
| | |-- perfil_raca.dart
| | |-- previsao_cruzamento.dart
| | +-- raca_animal.dart
| +-- repositories/ Interfaces (contratos) dos repositorios
|
+-- presentation/ UI: telas, ViewModels e widgets
 |-- viewmodels/
 | |-- sessao_viewmodel.dart Global (Provider raiz)
 | |-- agendamento_viewmodel.dart
 | |-- catalogo_viewmodel.dart
 | |-- comprovante_viewmodel.dart
 | |-- configuracao_viewmodel.dart
 | |-- conversao_viewmodel.dart
 | |-- dashboard_viewmodel.dart
 | |-- funcionario_viewmodel.dart
 | |-- identificacao_viewmodel.dart
 | +-- multiraca_viewmodel.dart
 +-- views/
 |-- agendamentos/ Lista + formulario de visitas
 |-- catalogo/ Grade de racas + detalhe
 |-- clientes/ Lista + formulario de clientes
 |-- comprovantes/ Lista + formulario + cupom + PDF
 |-- config/ Banco e IA
 |-- conversao/ Imagem para Base64
 |-- dashboard/ Indicadores e graficos
 |-- funcionarios/ Lista + formulario
 |-- home/ Casca pos-login (AppBar + drawer + IndexedStack)
 |-- identificacao/ Foto para IA para resultado
 |-- login/ Autenticacao
 |-- multiraca/ Drag-and-drop + previsao probabilistica
 +-- widgets/ Componentes reutilizaveis
```

### Fluxo de Inicializacao

```
main() -> _launch()
 |-- AppEnvironment.fromEnvironment() le --dart-define
 |-- DatabaseConfigStore.load() configuracao salva no dispositivo
 |-- AppDependencies.create() monta o grafo de DI
 |-- database.initialize() abre SQLite ou conecta ao PostgreSQL
 +-- runApp(VeterinarioApp)
 +-- LoginPage
 +-- (autenticado) -> HomePage
 +-- IndexedStack com 10 secoes
```

### Padrao MVVM por tela

| Camada | Arquivo | Responsabilidade |
|---|---|---|
| View | `*_page.dart` | Renderizacao e captura de eventos |
| ViewModel | `*_viewmodel.dart` | Estado da tela, chama repositorio, notifyListeners() |
| Repository | interface em `domain/` | Contrato de acesso a dados |
| Datasource | impl em `data/` | SQL direto sobre AppDatabase |

Trocar de banco (SQLite <-> PostgreSQL) e assunto de um unico arquivo: `core/di/app_dependencies.dart`.

---

## Modelos de Dados

### Cliente

| Campo | Tipo | Descricao |
|---|---|---|
| `id` | `int?` | Chave primaria (auto-increment) |
| `nome` | `String` | Nome completo do dono do pet |
| `telefone` | `String` | Telefone de contato |
| `email` | `String` | E-mail |
| `cpf` | `String` | CPF (opcional) |
| `endereco` | `String` | Endereco (opcional) |

### Funcionario

| Campo | Tipo | Descricao |
|---|---|---|
| `id` | `int?` | Chave primaria |
| `nome` | `String` | Nome completo |
| `cargo` | `String` | Administrador / Veterinario / Atendente / Auxiliar / Banho e Tosa |
| `telefone` | `String` | Telefone |
| `email` | `String` | E-mail |
| `usuario` | `String` | Nome de usuario do login |
| `senha` | `String` | Senha (criptografar em producao) |
| `ativo` | `bool` | Se pode fazer login |

### Agendamento

| Campo | Tipo | Descricao |
|---|---|---|
| `id` | `int?` | Chave primaria |
| `clienteId` | `int` | FK -> Cliente |
| `funcionarioId` | `int` | FK -> Funcionario |
| `pet` | `String` | Nome do animal |
| `servico` | `String` | Consulta / Vacina / Banho e Tosa / Cirurgia / Exame / Retorno |
| `dataHora` | `DateTime` | Data e hora da visita (ISO 8601) |
| `status` | `AgendamentoStatus` | agendado / confirmado / concluido / cancelado |
| `observacoes` | `String` | Observacoes livres |

### Comprovante

| Campo | Tipo | Descricao |
|---|---|---|
| `id` | `int?` | Chave primaria |
| `clienteId` | `int` | FK -> Cliente |
| `funcionarioId` | `int?` | FK -> Funcionario (opcional) |
| `agendamentoId` | `int?` | FK -> Agendamento de origem (opcional) |
| `pet` | `String` | Nome do animal |
| `servico` | `String` | Servico prestado |
| `valor` | `double` | Valor cobrado (R$) |
| `formaPagamento` | `FormaPagamento` | pix / dinheiro / cartaoCredito / cartaoDebito / boleto |
| `dataPagamento` | `DateTime` | Data e hora do pagamento |
| `observacoes` | `String` | Observacoes livres |

### RacaAnimal (catalogo estatico)

| Campo | Tipo | Descricao |
|---|---|---|
| `id` | `String` | Slug identificador (ex: `labrador`) |
| `nome` | `String` | Nome da raca |
| `especie` | `EspecieAnimal` | cachorro / gato / coelho |
| `imagem` | `String` | Caminho do asset (`assets/racas/labrador.jpg`) |
| `porte` | `String` | Miniatura / Pequeno / Medio / Grande / Gigante |
| `pesoMinKg` | `double?` | Peso minimo adulto |
| `pesoMaxKg` | `double?` | Peso maximo adulto |
| `alturaMedia` | `String` | Altura media descritiva |
| `expectativaVida` | `String` | Ex: `10 a 12 anos` |
| `origem` | `String` | Pais/regiao de origem |
| `temperamento` | `String` | Palavras-chave do temperamento |
| `nivelEnergia` | `String` | Baixa / Media / Alta / Muito alta |
| `descricao` | `String` | Texto descritivo |
| `cuidados` | `String` | Orientacoes de cuidado |
| `canilNome` | `String` | Canil parceiro |
| `canilCidade` | `String` | Cidade do canil |

### PerfilRaca (scores comportamentais, 0-100)

| Campo | Tipo | Descricao |
|---|---|---|
| `sociabilidade` | `int?` | 0 = reservado, 100 = ama todos |
| `facilidadeTreino` | `int?` | 0 = teimoso, 100 = aprende rapido |
| `independencia` | `int?` | 0 = grudado, 100 = totalmente autonomo |
| `instintoGuarda` | `int?` | 0 = nenhum, 100 = guardiao nato |
| `vocalizacao` | `int?` | 0 = silencioso, 100 = late o tempo todo |
| `pelagem` | `String` | Curta / Media / Longa / Dupla |
| `cores` | `List<String>` | Cores predominantes da raca |
| `riscosSaude` | `List<String>` | Condicoes de saude predispostas |
| `hipoalergenico` | `bool` | Se a raca e hipoalergenica |

---

## Banco de Dados

### SQLite (desenvolvimento / padrao)

Arquivo `veterinario.db` criado automaticamente no dispositivo na primeira execucao. Usa `sqflite` no Android/iOS e `sqflite_common_ffi` no Windows/desktop. Tabelas criadas com `CREATE TABLE IF NOT EXISTS`.

Tabelas: `clientes`, `funcionarios`, `agendamentos`, `comprovantes`.

No navegador (Edge/Chrome) o app usa banco **em memoria** automaticamente. Os dados sao de demonstracao e se perdem ao recarregar a pagina.

### PostgreSQL (producao)

Configurado via `--dart-define` ou pela tela **Configuracoes** do app (sem recompilar). A connection string fica salva no dispositivo com `shared_preferences`.

```
postgresql://usuario:senha@host:5432/banco?sslmode=require
```

> **Atencao:** conectar o app diretamente ao PostgreSQL expoe a credencial no dispositivo. Em producao, o desenho correto e um backend (API) entre o app e o banco.

### Compatibilidade SQLite <-> PostgreSQL

Datas salvas em **ISO 8601 texto** - funciona igual nos dois bancos. Booleanos como `INTEGER` 0/1. Parametros `?` (SQLite) traduzidos para `, ...` (PostgreSQL).

---

## Servicos e Logica de Negocio

### CruzamentoService

Motor probabilistico puro (sem banco, sem UI) em `data/services/cruzamento_service.dart`.

| Resultado | Como e calculado |
|---|---|
| Nome sugerido | 14 combinacoes designer conhecidas; caso contrario `Pai x Mae` |
| Porte provavel | Distribuicao ordinal suavizada a partir das faixas dos pais |
| Peso (P10-P90) | Media das faixas + sigma estimado pela diferenca entre os pais |
| Personalidade | Media dos scores 0-100; faixa proporcional a divergencia entre os pais |
| Pelagem | Probabilidade de Curta/Media/Longa pelo tipo catalogado em cada pai |
| Cores | 50% de peso para cada pai, dividido entre suas cores catalogadas |
| Saude | Risco em ambos os pais: Alto. Em apenas um: Moderado |
| Avisos | Braquicefalicos, diferenca grande de porte, ambos gigantes, energia muito alta, SRD |

### OllamaVisionService

Integracao com servidor Ollama local em `data/services/ollama_vision_service.dart`.

- Envia a foto como Base64 via HTTP POST para `/api/generate`.
- Prompt instrui o modelo a retornar JSON com: especie, raca, peso_min_kg, peso_max_kg, porte, cor_predominante, caracteristicas, confianca.
- Timeout de **180 segundos** (modelos de visao sao lentos na primeira inferencia).
- Extrai automaticamente o JSON de dentro de texto/markdown.

| Ambiente | URL |
|---|---|
| PC / Web | `http://localhost:11434` |
| Emulador Android | `http://10.0.2.2:11434` |
| Celular fisico | `http://IP-DO-PC:11434` (mesma rede Wi-Fi) |

### EstatisticasService

Calculos puros para os graficos do Dashboard em `data/services/estatisticas_service.dart`.

| Periodo | Granularidade | Descricao |
|---|---|---|
| Semanal | 1 barra/dia | Ultimos 7 dias |
| Mensal | 1 barra/semana | Semanas do mes atual |
| Anual | 1 barra/mes | Janeiro ate o mes atual |

Visitas canceladas sao excluidas de todas as contagens.

---

## Dependencias

| Pacote | Versao | Uso |
|---|---|---|
| `provider` | ^6.1.5 | Gerencia de estado (MVVM) |
| `sqflite` | ^2.4.2 | Banco SQLite (Android/iOS) |
| `sqflite_common_ffi` | ^2.3.4 | Banco SQLite (Windows/desktop) |
| `path` | ^1.9.1 | Caminhos de arquivo |
| `postgres` | ^3.8.0 | Banco PostgreSQL (producao) |
| `intl` | ^0.20.2 | Formatacao de datas e moeda |
| `pdf` | ^3.11.3 | Geracao de PDF dos comprovantes |
| `printing` | ^5.14.2 | Impressao e exportacao de PDF |
| `image` | >=4.5.4 <4.6.0 | Manipulacao de imagens (compativel com pdf 3.11) |
| `image_picker` | ^1.1.2 | Camera e galeria (Identificacao e Conversao) |
| `http` | ^1.2.2 | Chamadas ao servidor Ollama |
| `fl_chart` | ^0.70.2 | Graficos de barras, pizza e donut |
| `shared_preferences` | ^2.3.2 | Persistencia da configuracao do banco e Ollama |

---

## Configuracao e Execucao

### Pre-requisitos

- Flutter SDK >= 3.x com Dart >= 3.9
- Android Studio ou VS Code com extensao Flutter
- Para identificacao por IA: [Ollama](https://ollama.com) instalado na mesma rede

### Executar em desenvolvimento (SQLite local)

```powershell
flutter pub get
flutter run
```

O banco `veterinario.db` e criado automaticamente. Login: `admin / admin123`.

### Executar com PostgreSQL

```powershell
flutter run `
 --dart-define=USE_POSTGRES=true `
 --dart-define=PGHOST=meu-servidor.com `
 --dart-define=PGDATABASE=veterinario `
 --dart-define=PGUSER=vet_app `
 --dart-define=PGPASSWORD=segredo
```

Ou configure diretamente na tela **Configuracoes** do app (sem recompilar).

### Configurar Ollama (Identificacao por IA)

```bash
# Instalar: https://ollama.com
ollama pull llama3.2-vision
ollama serve
```

Modelos alternativos: `llava`, `qwen2.5vl`.

### Testes

```powershell
flutter analyze # analise estatica sem erros
flutter test # entidades, ViewModels, widget de login e integracao SQLite
```

---

## Variaveis de Ambiente

Todas definidas via `--dart-define` na compilacao:

| Variavel | Padrao | Descricao |
|---|---|---|
| `USE_POSTGRES` | `false` | `true` para usar PostgreSQL |
| `PGHOST` | `localhost` | Host do PostgreSQL |
| `PGPORT` | `5432` | Porta |
| `PGDATABASE` | `veterinario` | Nome do banco |
| `PGUSER` | `postgres` | Usuario |
| `PGPASSWORD` | (vazio) | Senha |
| `PGCONNECTION_STRING` | (vazio) | Connection string completa (prioridade sobre os campos acima) |
| `OLLAMA_URL` | `http://localhost:11434` | URL do servidor Ollama |
| `OLLAMA_MODEL` | `llama3.2-vision` | Modelo de visao instalado |

A configuracao salva na tela **Configuracoes** tem prioridade sobre os `--dart-define`, permitindo trocar banco e IA sem recompilar.

---

## Menu de Navegacao

| Indice | Secao | Descricao |
|---|---|---|
| 0 | Inicio | Dashboard com indicadores e graficos |
| 1 | Clientes | Cadastro dos donos de pets |
| 2 | Funcionarios | Cadastro da equipe da clinica |
| 3 | Agendamentos | Agenda de visitas dos pets |
| 4 | Comprovantes | Recibos e exportacao PDF |
| 5 | Identificacao | Foto -> IA -> especie/raca/peso |
| 6 | Conversao | Imagem -> Base64 / Data URI |
| 7 | Catalogo | Racas de cachorros e coelhos |
| 8 | Multiraca | Previsao probabilistica de cruzamento |
| 9 | Configuracoes | Banco de dados e servidor Ollama |

O `IndexedStack` mantem todas as telas vivas em memoria durante a sessao, evitando recarregamentos ao navegar entre secoes.

---

## Estrutura de Assets

```
assets/
|-- racas/ Fotos JPG das racas (cachorros e coelhos - 60+ arquivos)
| |-- labrador.jpg
| |-- golden.jpg
| |-- bulldog-frances.jpg
| |-- beagle.jpg
| |-- pastor-alemao.jpg
| +-- ... (60+ racas)
+-- gatos-futuro/ Reservado para fase futura (gatos)
```

> Fotos do catalogo: Wikimedia Commons e Openverse/Flickr sob licencas CC BY / CC BY-SA / CC BY-NC. Baixadas para `assets/racas/` para funcionarem offline.

---

## Tema Visual

Material 3 com paleta verde veterinaria:

| Token | Cor | Uso |
|---|---|---|
| Primary | `#2E7D5B` | AppBar, botoes preenchidos, icones ativos |
| Secondary | `#EF8F4C` | Destaques secundarios |

Cards com `borderRadius: 14px`, inputs com `borderRadius: 12px`, botoes com altura minima de 50px.

---

## Evolucoes Futuras Sugeridas

- Senha com hash (bcrypt) e autenticacao via backend/API em vez de SQL direto.
- Persistir a sessao (manter login ao fechar o app).
- Cadastro de pets vinculado ao cliente com historico/prontuario.
- Notificacoes e lembretes de visita.
- Catalogo de gatos (`assets/gatos-futuro/` ja reservado).
- Relatorios gerenciais exportaveis.
