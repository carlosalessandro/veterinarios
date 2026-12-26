# Veterinario

App Flutter de clinica veterinaria em **MVVM**, com login, menu lateral,
cadastro de clientes, cadastro de funcionarios, agendamento de visitas e
comprovantes/recibos, identificacao de animal por foto com IA local
(Ollama, offline), conversao de imagem em Base64 (camera/galeria) e
catalogo de racas de cachorros (36) e de coelhos (32) do canil, com
fotos e caracteristicas (gatos numa proxima fase).

## Como rodar

### Desenvolvimento (SQLite local — padrao)

```powershell
flutter pub get
flutter run
```

O banco SQLite e criado no dispositivo na primeira execucao, ja com
usuarios de demonstracao (use um deles para entrar):

> **Edge/Chrome (web):** `flutter run -d edge` tambem funciona, mas o
> navegador nao tem acesso a arquivo local nem a socket TCP. Nesse caso
> o app usa automaticamente um banco em memoria
> (`InMemoryAppDatabase`, via import condicional em
> `lib/core/di/app_database_factory*.dart`) — os dados sao de
> demonstracao e se perdem ao recarregar a pagina. SQLite (arquivo) e
> PostgreSQL direto so funcionam em Android/desktop.

Login por **usuario** (sem e-mail; o e-mail do cadastro segue aceito como
alternativa). Instalações existentes sao migradas automaticamente
(coluna `usuario` a partir do prefixo do e-mail; admin vira
`admin`/`admin123`).

| Usuario | Senha      | Cargo         |
| ------- | ---------- | ------------- |
| `admin` | `admin123` | Administrador |
| `maria` | `123456`   | Veterinario   |

### Producao (PostgreSQL)

As tabelas sao criadas automaticamente (`CREATE TABLE IF NOT EXISTS`) e os
mesmos usuarios de demonstracao sao inseridos se o banco estiver vazio.

```powershell
flutter run `
  --dart-define=USE_POSTGRES=true `
  --dart-define=PGHOST=meu-servidor.com `
  --dart-define=PGPORT=5432 `
  --dart-define=PGDATABASE=veterinario `
  --dart-define=PGUSER=vet_app `
  --dart-define=PGPASSWORD=segredo
```

> **Atencao:** conectar o app direto ao PostgreSQL expoe a credencial no
> dispositivo. Em producao real, o desenho correto e um backend (API) entre
> app e banco. A arquitetura ja permite isso: basta criar um novo
> `AppDatabase` (ex.: `ApiAppDatabase`) e troca-lo em
> `lib/core/di/app_dependencies.dart` — telas, ViewModels e repositorios
> nao mudam.

## Arquitetura (uma responsabilidade por classe/arquivo)

```
lib/
  main.dart                     bootstrap: ambiente -> dependencias -> runApp
  app.dart                      tema, Provider da sessao, tela inicial
  core/
    config/app_environment.dart dev x prod lido das --dart-define
    database/app_database.dart  contrato unico de banco (query/insert/execute)
    di/app_dependencies.dart    composition root: escolhe SQLite ou PostgreSQL
                                e monta datasources -> repositorios
    di/app_database_factory*.dart import condicional por plataforma
                                (IO = SQLite/PostgreSQL, web = em memoria)
    theme/app_theme.dart        tema Material 3
    utils/                      validators.dart, formatters.dart
  data/
    database/
      sqlite_app_database.dart    dev: arquivo local (sqflite / FFI no desktop)
      postgres_app_database.dart  prod: PostgreSQL (traduz ? -> $1.. e RETURNING id)
      in_memory_app_database.dart web/dev: tabelas em memoria (Edge/Chrome)
    datasources/                SQL de cada tabela (interface + impl sobre AppDatabase)
    repositories/               regras de negocio + delegacao ao datasource
  domain/
    entities/                   Cliente, Funcionario, Agendamento (puros, toMap/fromMap)
    repositories/               interfaces que a apresentacao conhece
  presentation/
    viewmodels/                 ChangeNotifier por tela (Sessao, Dashboard,
                                Cliente, Funcionario, Agendamento)
    views/
      login/                    tela de login
      home/                     casca pos-login (AppBar + menu lateral)
      dashboard/                indicadores + graficos (fl_chart): vendas e
                                consultas em barras por semana/mes/ano,
                                banho e tosa/retornos e donut de servicos
      clientes/                 lista/busca + formulario
      funcionarios/             lista/busca + formulario
      agendamentos/             lista/status + formulario (data e hora)
      comprovantes/             lista de recibos + geracao + recibo estilo
                                cupom fiscal com exportacao somente em PDF
      identificacao/            foto da camera/galeria -> IA local ->
                                especie, raca e peso estimado (kg)
      conversao/                imagem da camera/galeria -> Base64/Data URI
                                com copia para a area de transferencia
      catalogo/                 grade de racas de cachorros com foto e
                                detalhe: caracteristicas, cuidados e canil
      coelhos/                  catalogo de racas de coelhos (mesma grade,
                                filtrada pela especie coelho)
      multiraca/                cruzamento por arrastar-e-soltar (pai x mae)
                                com previsao da raca cruzada, separado
                                por especie (cachorros / coelhos)
    services/
      recibo_pdf_service.dart   gera o PDF do recibo (pacotes pdf/printing)
  data/services/
    ollama_vision_service.dart  cliente HTTP do Ollama (modelo de visao)
    device_image_service.dart   captura camera/galeria (compartilhado)
    image_base64_converter.dart imagem -> Base64/Data URI + tipo MIME
    estatisticas_service.dart   series dos graficos (vendas/consultas por
                                periodo, totais por servico, distribuicao)
    cruzamento_service.dart     previsao probabilistica de cruzamento:
                                personalidade (pai/mae/filhote), porte/
                                pelagem/cores, peso provavel e riscos
      widgets/                  drawer, campos, chips, dialogos reutilizaveis
```

**Fluxo de dados:** View -> ViewModel -> repositorio (interface) ->
datasource -> `AppDatabase` (SQLite **ou** PostgreSQL). Trocar de banco e
assunto de um unico arquivo em `core/di/`.

## Identificacao com IA offline (Ollama)

A tela **Identificacao** fotografa o animal (camera/galeria) e envia a
foto para um modelo de visao rodando **na sua maquina** — nada sai para
a nuvem. Para usar:

1. Instale o [Ollama](https://ollama.com) e baixe um modelo de visao:
   `ollama pull llama3.2-vision` (alternativas: `llava`, `qwen2.5vl`).
2. Rode o app normalmente. Na tela, a secao *Configuracao do Ollama*
   traz o endereco conforme o dispositivo:
   - PC/navegador: `http://localhost:11434`
   - Emulador Android: `http://10.0.2.2:11434`
   - Celular fisico: `http://IP-DO-PC:11434` (mesma rede Wi-Fi)
3. Ou fixe na compilacao: `--dart-define=OLLAMA_URL=http://10.0.2.2:11434
   --dart-define=OLLAMA_MODEL=llama3.2-vision`.

O resultado mostra especie, raca, porte, cor, caracteristicas, confianca
e a **faixa de peso estimada em kg**. Atencao: peso a partir de uma unica
foto e apenas uma estimativa (raca/porte/condicao corporal) — pode
variar bastante; a tela exibe esse aviso e a confirmacao deve ser feita
pesando o animal.

> Fotos do catalogo: Wikimedia Commons e Openverse/Flickr sob licencas
> CC BY / CC BY-SA / CC BY-NC (creditos nas paginas de origem), baixadas
> para `assets/racas/` para funcionarem offline.

## Testes

```powershell
flutter analyze   # sem problemas
flutter test      # entidades/validadores, ViewModel, widget de login
                  # e integracao real do SQLite (seed + CRUD)
```

## Evolucoes futuras sugeridas

- Senha com hash (bcrypt) e login via API/backend em vez de SQL direto;
- Persistir a sessao (manter login ao fechar o app);
- Cadastro de pets vinculado ao cliente e historico/prontuario;
- Notificacoes/lembretes de visita e relatorios.
