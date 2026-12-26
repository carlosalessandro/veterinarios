import '../../domain/entities/raca_animal.dart';
import 'coelhos_catalogo.dart';

/// Catalogo estatico de RACAS DE CACHORROS (imagens em assets/racas/).
/// Gatos entram numa proxima fase (fotos em assets/gatos-futuro/).
/// Para virar dado de banco/API no futuro, basta trocar a
/// implementacao do datasource — telas e ViewModel nao mudam.
const List<RacaAnimal> caesCatalogo = [
  // ------------------------------------------------------------ Cães
  RacaAnimal(
    id: 'labrador',
    nome: 'Labrador Retriever',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/labrador.jpg',
    porte: 'Grande',
    pesoMinKg: 25,
    pesoMaxKg: 36,
    alturaMedia: '55 a 62 cm',
    expectativaVida: '10 a 12 anos',
    origem: 'Canada',
    temperamento: 'Docil, amigavel e muito ativo',
    nivelEnergia: 'Alta',
    descricao:
        'Uma das racas mais populares do mundo: brincalhao, sociavel e '
        'sempre pronto para nadar, buscar a bolinha e acompanhar a '
        'familia em qualquer programa.',
    cuidados:
        'Exercicio diario intenso, escovacao semanal e controle de peso '
        '(tem tendencia a engordar). Estimulo mental ajuda a evitar '
        'comportamentos destrutivos.',
    canilNome: 'Canil Vale Verde',
    canilCidade: 'Campinas/SP',
  ),
  RacaAnimal(
    id: 'golden',
    nome: 'Golden Retriever',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/golden.jpg',
    porte: 'Grande',
    pesoMinKg: 25,
    pesoMaxKg: 34,
    alturaMedia: '51 a 61 cm',
    expectativaVida: '10 a 12 anos',
    origem: 'Reino Unido (Escocia)',
    temperamento: 'Docil, inteligente e muito paciente',
    nivelEnergia: 'Alta',
    descricao:
        'Conhecido pelo pelo dourado e pelo temperamento acolhedor, e '
        'um excelente cao de familia e de terapia/assistencia.',
    cuidados:
        'Escovacao 2 a 3 vezes por semana (pelagem longa), exercicio '
        'diario e atencao a ouvidos (umidade) e ao peso.',
    canilNome: 'Canil Rio Dourado',
    canilCidade: 'Curitiba/PR',
  ),
  RacaAnimal(
    id: 'bulldog-frances',
    nome: 'Bulldog Frances',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/bulldog-frances.jpg',
    porte: 'Pequeno',
    pesoMinKg: 8,
    pesoMaxKg: 14,
    alturaMedia: '24 a 35 cm',
    expectativaVida: '10 a 12 anos',
    origem: 'Franca',
    temperamento: 'Afetuoso, alerta e bem-humorado',
    nivelEnergia: 'Baixa',
    descricao:
        'Pequeno, musculoso e de orelhas em forma de morcego, e um '
        'companheiro divertido que se adapta bem a apartamentos.',
    cuidados:
        'Muito sensivel ao calor (raca braquicefalica): passeios em '
        'horarios frescos, limpar as dobrinhas da pele e controlar o peso.',
    canilNome: 'Canil Petite France',
    canilCidade: 'Sao Paulo/SP',
  ),
  RacaAnimal(
    id: 'beagle',
    nome: 'Beagle',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/beagle.jpg',
    porte: 'Medio',
    pesoMinKg: 9,
    pesoMaxKg: 11,
    alturaMedia: '33 a 41 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'Inglaterra',
    temperamento: 'Curioso, amigavel e farejador',
    nivelEnergia: 'Media a alta',
    descricao:
        'Cao de focinho incansavel, feito para seguir rastros. Amigavel '
        'com todos, adora companhia (e um lanche).',
    cuidados:
        'Passeios longos com farejamento, coleira firme (tende a fugir '
        'seguindo um cheiro) e controle de peso.',
    canilNome: 'Canil Serra do Faro',
    canilCidade: 'Belo Horizonte/MG',
  ),
  RacaAnimal(
    id: 'pastor-alemao',
    nome: 'Pastor Alemao',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/pastor-alemao.jpg',
    porte: 'Grande',
    pesoMinKg: 22,
    pesoMaxKg: 40,
    alturaMedia: '55 a 65 cm',
    expectativaVida: '9 a 13 anos',
    origem: 'Alemanha',
    temperamento: 'Inteligente, leal e corajoso',
    nivelEnergia: 'Alta',
    descricao:
        'Raca de trabalho completa: policial, guia, busca e resgate e '
        'guarda. Precisa de tarefa e de vinculo forte com o tutor.',
    cuidados:
        'Muito exercicio e treinamento continuo, escovacao frequente e '
        'acompanhamento veterinario das articulacoes (quadril).',
    canilNome: 'Canil von Adler',
    canilCidade: 'Porto Alegre/RS',
  ),
  RacaAnimal(
    id: 'shih-tzu',
    nome: 'Shih Tzu',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/shih-tzu.jpg',
    porte: 'Pequeno',
    pesoMinKg: 4,
    pesoMaxKg: 7.5,
    alturaMedia: '20 a 28 cm',
    expectativaVida: '10 a 18 anos',
    origem: 'China (Tibete)',
    temperamento: 'Afetuoso, brincalhao e calmo',
    nivelEnergia: 'Baixa a media',
    descricao:
        'Pequeno cao de companhia de pelo longo e macio, criado para '
        'viver dentro de casa, perto da familia.',
    cuidados:
        'Escovacao diaria da pelagem longa, limpeza dos olhos (tendencia '
        'a lacrimejar), banhos regulares e passeios leves.',
    canilNome: 'Canil Imperio Oriental',
    canilCidade: 'Rio de Janeiro/RJ',
  ),
  RacaAnimal(
    id: 'border-collie',
    nome: 'Border Collie',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/border-collie.jpg',
    porte: 'Medio',
    pesoMinKg: 14,
    pesoMaxKg: 20,
    alturaMedia: '46 a 56 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'Reino Unido (fronteira Escocia/Inglaterra)',
    temperamento: 'Muito inteligente, focado e ativo',
    nivelEnergia: 'Muito alta',
    descricao:
        'Considerado um dos caes mais inteligentes do mundo, pastoreia '
        'rebanhos guiando com o olhar. Precisa de trabalho todos os dias.',
    cuidados:
        'Exercicio fisico e mental intenso (agility, frisbee, comandos); '
        'sem ocupacao, fica ansioso e destroi objetos.',
    canilNome: 'Canil Fronteira Verde',
    canilCidade: 'Gramado/RS',
  ),
  RacaAnimal(
    id: 'srd',
    nome: 'SRD (Vira-lata)',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/srd.jpg',
    porte: 'Variavel',
    alturaMedia: 'Variavel',
    expectativaVida: '10 a 15 anos (em media)',
    origem: 'Sem raca definida',
    temperamento: 'Unico: varia conforme cada animal',
    nivelEnergia: 'Variavel',
    descricao:
        'O cao sem raca definida e uma mistura de varias racas. Cada SRD '
        'e unico no porte, na aparencia e na personalidade — e costuma '
        'ser muito saudavel.',
    cuidados:
        'Os mesmos cuidados basicos de qualquer cao: vacinas, controle '
        'de parasitas, alimentacao adequada, exercicio e muito carinho.',
    canilNome: 'Canil Adote um Amigo',
    canilCidade: 'Adocao responsavel',
  ),
  RacaAnimal(
    id: 'poodle',
    nome: 'Poodle',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/poodle.jpg',
    porte: 'Grande (padrao); ha variedades miniatura e toy',
    pesoMinKg: 20,
    pesoMaxKg: 32,
    alturaMedia: '38 a 60 cm (padrao)',
    expectativaVida: '12 a 15 anos',
    origem: 'Alemanha/Franca',
    temperamento: 'Inteligente, ativo e alerta',
    nivelEnergia: 'Alta',
    descricao:
        'Famoso pelo pelo encaracolado e pela tosa elaborada, e uma das '
        'racas mais inteligentes que existe. Nasceu como cao de agua.',
    cuidados:
        'Tosa e escovacao regulares (nao solta pelo, mas embaraça facil), '
        'exercicio diario e treino de obediencia.',
    canilNome: 'Canil Realeza Poodle',
    canilCidade: 'Sao Jose dos Campos/SP',
  ),
  RacaAnimal(
    id: 'husky-siberiano',
    nome: 'Husky Siberiano',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/husky-siberiano.jpg',
    porte: 'Medio a grande',
    pesoMinKg: 16,
    pesoMaxKg: 27,
    alturaMedia: '51 a 60 cm',
    expectativaVida: '12 a 14 anos',
    origem: 'Siberia (Russia)',
    temperamento: 'Amigavel, ativo e teimoso',
    nivelEnergia: 'Muito alta',
    descricao:
        'Cao de trenó de olhos marcantes e pelagem densa, feito para '
        'correr por horas em climas frios.',
    cuidados:
        'Muito exercicio, quintal seguro (adora escapar), escovacao na '
        'troca de pelo e ambientes frescos no verao.',
    canilNome: 'Canil Aurora Boreal',
    canilCidade: 'Campos do Jordao/SP',
  ),
  RacaAnimal(
    id: 'chihuahua',
    nome: 'Chihuahua',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/chihuahua.jpg',
    porte: 'Miniatura',
    pesoMinKg: 1.5,
    pesoMaxKg: 3,
    alturaMedia: '15 a 23 cm',
    expectativaVida: '10 a 18 anos',
    origem: 'Mexico',
    temperamento: 'Alerta, apegado e corajoso',
    nivelEnergia: 'Media',
    descricao:
        'A menor raca reconhecida do mundo, de orelhas grandes e '
        'personalidade bem maior que o tamanho.',
    cuidados:
        'Protecao do frio, cuidado com quedas (ossos frageis), higiene '
        'dental e socializacao desde filhote.',
    canilNome: 'Canil Mini Pequenino',
    canilCidade: 'Goiania/GO',
  ),
  RacaAnimal(
    id: 'pinscher',
    nome: 'Pinscher Miniatura',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/pinscher.jpg',
    porte: 'Pequeno',
    pesoMinKg: 4,
    pesoMaxKg: 6,
    alturaMedia: '25 a 33 cm',
    expectativaVida: '12 a 16 anos',
    origem: 'Alemanha',
    temperamento: 'Alerta, corajoso e ativo',
    nivelEnergia: 'Alta',
    descricao: 'O "rei dos minis": pequeno no corpo, gigante na atitude. ',
    cuidados:
        'Socializacao precoce (pode ser territorial), exercicio diario, '
        'cuidado com dentes e com o frio.',
    canilNome: 'Canil Rei Mini',
    canilCidade: 'Sorocaba/SP',
  ),
  RacaAnimal(
    id: 'dachshund',
    nome: 'Dachshund (Basset Alemão)',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/dachshund.jpg',
    porte: 'Pequeno a medio',
    pesoMinKg: 4,
    pesoMaxKg: 12,
    alturaMedia: '20 a 27 cm',
    expectativaVida: '12 a 16 anos',
    origem: 'Alemanha',
    temperamento: 'Corajoso, curioso e teimoso',
    nivelEnergia: 'Media',
    descricao:
        'Corpo longo e patinhas curtas, cheio de energia. Nascido para '
        'cacar texugos em tocas — coragem nao lhe falta.',
    cuidados:
        'Evitar escadas e saltos (coluna), manter o peso sob controle e '
        'passeios com farejamento.',
    canilNome: 'Canil Salsicha Feliz',
    canilCidade: 'Joinville/SC',
  ),
  RacaAnimal(
    id: 'cocker-spaniel',
    nome: 'Cocker Spaniel Ingles',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/cocker-spaniel.jpg',
    porte: 'Medio',
    pesoMinKg: 12,
    pesoMaxKg: 15,
    alturaMedia: '38 a 41 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'Reino Unido',
    temperamento: 'Amigavel, alegre e ativo',
    nivelEnergia: 'Alta',
    descricao:
        'Spaniel de orelhas longas e cauda sempre abanando, criado para '
        'levantar aves em matas e campos.',
    cuidados:
        'Exercicio diario, limpeza e secagem das orelhas grandes '
        '(otites) e escovacao da pelagem sedosa.',
    canilNome: 'Canil Campo Alegre',
    canilCidade: 'Holambra/SP',
  ),
  RacaAnimal(
    id: 'boxer',
    nome: 'Boxer',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/boxer.jpg',
    porte: 'Grande',
    pesoMinKg: 25,
    pesoMaxKg: 37,
    alturaMedia: '57 a 63 cm',
    expectativaVida: '10 a 12 anos',
    origem: 'Alemanha',
    temperamento: 'Brincalhao, leal e corajoso',
    nivelEnergia: 'Alta',
    descricao:
        'Musculoso, de focinho curto e expressao sempre atenta. Um '
        'palhaco leal que adora brincar com criancas.',
    cuidados:
        'Exercicio diario moderado (cuidado com o calor), coracao '
        'acompanhado pelo veterinario e controle de peso.',
    canilNome: 'Canil Campeao Boxer',
    canilCidade: 'Blumenau/SC',
  ),
  RacaAnimal(
    id: 'rottweiler',
    nome: 'Rottweiler',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/rottweiler.jpg',
    porte: 'Grande',
    pesoMinKg: 35,
    pesoMaxKg: 60,
    alturaMedia: '56 a 69 cm',
    expectativaVida: '9 a 10 anos',
    origem: 'Alemanha',
    temperamento: 'Confiante, leal e protetor',
    nivelEnergia: 'Media a alta',
    descricao:
        'Cao de guarda e trabalho de grande porte, conhecido pela '
        'lealdade absoluta a familia quando bem educado.',
    cuidados:
        'Socializacao e treinamento desde filhote, exercicio diario, '
        'controle de peso e saude das articulacoes.',
    canilNome: 'Canil Rotta do Vale',
    canilCidade: 'Franca/SP',
  ),
  RacaAnimal(
    id: 'dobermann',
    nome: 'Dobermann',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/dobermann.jpg',
    porte: 'Grande',
    pesoMinKg: 32,
    pesoMaxKg: 45,
    alturaMedia: '63 a 72 cm',
    expectativaVida: '10 a 13 anos',
    origem: 'Alemanha',
    temperamento: 'Inteligente, alerta e leal',
    nivelEnergia: 'Alta',
    descricao:
        'Elegante e atletica, criada para guarda pessoal. Aprende '
        'comandos com extrema rapidez.',
    cuidados:
        'Treinamento consistente, muito exercicio, socializacao e '
        'acompanhamento cardiaco preventivo.',
    canilNome: 'Canil Von Dobermann',
    canilCidade: 'Indaiatuba/SP',
  ),
  RacaAnimal(
    id: 'dalmata',
    nome: 'Dalmata',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/dalmata.jpg',
    porte: 'Grande',
    pesoMinKg: 23,
    pesoMaxKg: 32,
    alturaMedia: '56 a 61 cm',
    expectativaVida: '10 a 13 anos',
    origem: 'Croacia',
    temperamento: 'Ativo, amigavel e energetico',
    nivelEnergia: 'Muito alta',
    descricao:
        'Inconfundivel pelas manchas pretas, acompanhava carruagens e '
        'protegia cavalos. Hoje e atleta e companheiro.',
    cuidados:
        'Exercicio intenso diario, protecao solar na pele clara e '
        'dieta adequada (tendencia a calculos urinarios).',
    canilNome: 'Canil Pinta Negra',
    canilCidade: 'Florianopolis/SC',
  ),
  RacaAnimal(
    id: 'sao-bernardo',
    nome: 'Sao Bernardo',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/sao-bernardo.jpg',
    porte: 'Gigante',
    pesoMinKg: 54,
    pesoMaxKg: 82,
    alturaMedia: '65 a 90 cm',
    expectativaVida: '8 a 10 anos',
    origem: 'Alpes (Suica/Italia)',
    temperamento: 'Gentil, calmo e paciente',
    nivelEnergia: 'Baixa a media',
    descricao:
        'O famoso cao de resgate dos Alpes, de tamanho impressionante '
        'e coracao enorme com as criancas.',
    cuidados:
        'Espaco e ambientes frescos, vacinacao e vermifugacao em dia, '
        'controle das articulacoes e da alimentacao.',
    canilNome: 'Canil Hospicio Alpino',
    canilCidade: 'Gramado/RS',
  ),
  RacaAnimal(
    id: 'dogue-alemao',
    nome: 'Dogue Alemao',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/dogue-alemao.jpg',
    porte: 'Gigante',
    pesoMinKg: 45,
    pesoMaxKg: 68,
    alturaMedia: '71 a 86 cm',
    expectativaVida: '7 a 10 anos',
    origem: 'Alemanha',
    temperamento: 'Gentil, calmo e muito apegado',
    nivelEnergia: 'Baixa a media',
    descricao:
        'Um dos maiores caes do mundo — um "Apolo gentil" que, apesar '
        'do tamanho, quer viver grudado na familia.',
    cuidados:
        'Alimentacao fracionada (risco de torcao gastrica), piso que nao '
        'escorregue, exercicio leve e coracao acompanhado.',
    canilNome: 'Canil Gigante Gentil',
    canilCidade: 'Curitiba/PR',
  ),
  RacaAnimal(
    id: 'buldogue-ingles',
    nome: 'Buldogue Ingles',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/buldogue-ingles.jpg',
    porte: 'Medio',
    pesoMinKg: 18,
    pesoMaxKg: 25,
    alturaMedia: '31 a 40 cm',
    expectativaVida: '8 a 10 anos',
    origem: 'Inglaterra',
    temperamento: 'Docil, calmo e corajoso',
    nivelEnergia: 'Baixa',
    descricao:
        'Corpo compacto, focinho curto e dobrinhas charmosas. Um '
        'companheiro tranquilo e bem-humorado.',
    cuidados:
        'Longe do calor (respiracao sensivel), limpeza das dobras, '
        'passeios curtos e controle rigoroso do peso.',
    canilNome: 'Canil London Bull',
    canilCidade: 'Sao Paulo/SP',
  ),
  RacaAnimal(
    id: 'pug',
    nome: 'Pug',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/pug.jpg',
    porte: 'Pequeno',
    pesoMinKg: 6,
    pesoMaxKg: 8,
    alturaMedia: '25 a 33 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'China',
    temperamento: 'Afetuoso, brincalhao e teimoso',
    nivelEnergia: 'Baixa',
    descricao:
        'Rosto achatado, olhos expressivos e um ronco cativante. Adora '
        'um colo e um lanchinho.',
    cuidados:
        'Evitar calor e esforco excesivo, limpar as dobras do rosto, '
        'cuidar dos olhos e manter o peso ideal.',
    canilNome: 'Canil Fuccino Pug',
    canilCidade: 'Belo Horizonte/MG',
  ),
  RacaAnimal(
    id: 'lhasa-apso',
    nome: 'Lhasa Apso',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/lhasa-apso.jpg',
    porte: 'Pequeno',
    pesoMinKg: 5,
    pesoMaxKg: 7,
    alturaMedia: '23 a 28 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'Tibete (China)',
    temperamento: 'Alerta, independente e leal',
    nivelEnergia: 'Media',
    descricao:
        'Antigo cao de guarda de mosteiros tibetanos, de pelagem longa '
        'e personalidade forte para o tamanho.',
    cuidados:
        'Escovacao frequente da pelagem longa, limpeza dos olhos e '
        'socializacao (pode desconfiar de estranhos).',
    canilNome: 'Canil Tibete Apso',
    canilCidade: 'Petropolis/RJ',
  ),
  RacaAnimal(
    id: 'yorkshire',
    nome: 'Yorkshire Terrier',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/yorkshire.jpg',
    porte: 'Miniatura',
    pesoMinKg: 2,
    pesoMaxKg: 3,
    alturaMedia: '18 a 23 cm',
    expectativaVida: '13 a 16 anos',
    origem: 'Inglaterra',
    temperamento: 'Corajoso, ativo e muito apegado',
    nivelEnergia: 'Media',
    descricao:
        'Pequenininho e destemido, com pelagem longa e sedosa que '
        'lembra um vestido. Um terrier de colo.',
    cuidados:
        'Escovacao e banhos regulares, cuidado dental, protecao contra '
        'quedas (ossos frageis) e exercicio diario.',
    canilNome: 'Canil Yorkshire Real',
    canilCidade: 'Sao Paulo/SP',
  ),
  RacaAnimal(
    id: 'maltes',
    nome: 'Maltes',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/maltes.jpg',
    porte: 'Pequeno',
    pesoMinKg: 2,
    pesoMaxKg: 3,
    alturaMedia: '20 a 25 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'Regiao do Mediterraneo (Malta)',
    temperamento: 'Afetuoso, gentil e brincalhao',
    nivelEnergia: 'Media',
    descricao:
        'Pelo branco e sedoso e olhar doce: um dos caes de companhia '
        'mais antigos e adorados do mundo.',
    cuidados:
        'Escovacao diaria do pelo branco, prevencao de manchas de '
        'lagrima, higiene dental e companhia constante.',
    canilNome: 'Canil Branco Neve',
    canilCidade: 'Natal/RN',
  ),
  RacaAnimal(
    id: 'lulu-da-pomerania',
    nome: 'Lulu da Pomerania (Spitz Alemao Anao)',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/lulu-da-pomerania.jpg',
    porte: 'Pequeno',
    pesoMinKg: 2,
    pesoMaxKg: 3.5,
    alturaMedia: '20 a 22 cm',
    expectativaVida: '12 a 16 anos',
    origem: 'Alemanha (Pomerania)',
    temperamento: 'Inteligente, alerta e vocal',
    nivelEnergia: 'Media',
    descricao:
        'Uma nuvem de pelo com orelhinhas pontudas e cauda enrolada. '
        'Pequeno, espoleta e muito expressivo.',
    cuidados:
        'Escovacao da pelagem dupla 2 a 3 vezes por semana, treino '
        'contra latidos excessivos e protecao contra quedas.',
    canilNome: 'Canil Nuvem de Pelo',
    canilCidade: 'Balneario Camboriu/SC',
  ),
  RacaAnimal(
    id: 'fila-brasileiro',
    nome: 'Fila Brasileiro',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/fila-brasileiro.jpg',
    porte: 'Gigante',
    pesoMinKg: 41,
    pesoMaxKg: 55,
    alturaMedia: '62 a 75 cm',
    expectativaVida: '9 a 12 anos',
    origem: 'Brasil',
    temperamento: 'Leal, protetor e muito calmo',
    nivelEnergia: 'Media',
    descricao:
        'Raca brasileira de grande porte e coragem legendaria, criada '
        'para guarda de propriedades e gado.',
    cuidados:
        'Socializacao intensiva desde filhote, treinamento firme, '
        'espaco amplo, exercicio e controle das articulacoes.',
    canilNome: 'Canil Fila Nacional',
    canilCidade: 'Uberlandia/MG',
  ),
  RacaAnimal(
    id: 'terra-nova',
    nome: 'Terra Nova',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/terra-nova.jpg',
    porte: 'Gigante',
    pesoMinKg: 54,
    pesoMaxKg: 68,
    alturaMedia: '63 a 74 cm',
    expectativaVida: '9 a 10 anos',
    origem: 'Canada (Terra Nova)',
    temperamento: 'Gentil, doce e paciente',
    nivelEnergia: 'Media',
    descricao:
        'Cao d\'agua de resgate, famoso por salvar pessoas de '
        'afogamentos. Um gigante de coracao bom.',
    cuidados:
        'Escovacao frequente da pelagem densa, oportunidade de nadar, '
        'ambiente fresco e saude das articulacoes.',
    canilNome: 'Canil Ilha Gelada',
    canilCidade: 'Foz do Iguau/PR',
  ),
  RacaAnimal(
    id: 'akita',
    nome: 'Akita',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/akita.jpg',
    porte: 'Grande',
    pesoMinKg: 32,
    pesoMaxKg: 45,
    alturaMedia: '61 a 71 cm',
    expectativaVida: '10 a 13 anos',
    origem: 'Japao',
    temperamento: 'Leal, digno e reservado',
    nivelEnergia: 'Media',
    descricao:
        'Raca japonesa de lealdade lendaria (como o famoso Hachiko), '
        'independente e protetora com sua familia.',
    cuidados:
        'Socializacao precoce e consistente, treinamento positivo, '
        'escovacao na troca de pelo e exercicio diario.',
    canilNome: 'Canil Akita Imperial',
    canilCidade: 'Londrina/PR',
  ),
  RacaAnimal(
    id: 'shiba',
    nome: 'Shiba Inu',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/shiba.jpg',
    porte: 'Pequeno a medio',
    pesoMinKg: 8,
    pesoMaxKg: 14,
    alturaMedia: '35 a 43 cm',
    expectativaVida: '12 a 15 anos',
    origem: 'Japao',
    temperamento: 'Independente, alerta e leal',
    nivelEnergia: 'Media',
    descricao:
        'Pequeno samurai de rabo enrolado: limpo como um gato, '
        'independente e cheio de personalidade.',
    cuidados:
        'Treino com paciencia (pode ser teimoso), escovacao na troca '
        'de pelo e passeios diarios variados.',
    canilNome: 'Canil Samurai Shiba',
    canilCidade: 'Sao Jose dos Pinhais/PR',
  ),
  RacaAnimal(
    id: 'whippet',
    nome: 'Whippet',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/whippet.jpg',
    porte: 'Medio',
    pesoMinKg: 9,
    pesoMaxKg: 14,
    alturaMedia: '44 a 51 cm',
    expectativaVida: '12 a 14 anos',
    origem: 'Inglaterra',
    temperamento: 'Gentil, calmo e muito veloz',
    nivelEnergia: 'Media (explosoes de velocidade)',
    descricao:
        'O "cao tudo ou nada": dorme o dia inteiro no sofa e, quando '
        'corre, e um dos mais rapidos do mundo.',
    cuidados:
        'Correr em local seguro e cercado, roupinha no frio (pouca '
        'gordura corporal) e cuidado com a pele fina.',
    canilNome: 'Canil Vento Veloz',
    canilCidade: 'Itu/SP',
  ),
  RacaAnimal(
    id: 'jack-russell',
    nome: 'Jack Russell Terrier',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/jack-russell.jpg',
    porte: 'Pequeno',
    pesoMinKg: 5,
    pesoMaxKg: 7,
    alturaMedia: '25 a 30 cm',
    expectativaVida: '13 a 16 anos',
    origem: 'Inglaterra',
    temperamento: 'Ativo, inteligente e teimoso',
    nivelEnergia: 'Muito alta',
    descricao:
        'Pequeno terrier de trabalho, destemido e incansavel, criado '
        'para cacar raposas em tocas.',
    cuidados:
        'Muito exercicio e brincadeiras interativas todos os dias, '
        'treinamento firme e espacos para escavar.',
    canilNome: 'Canil Jack Ativo',
    canilCidade: 'Porto Alegre/RS',
  ),
  RacaAnimal(
    id: 'westie',
    nome: 'West Highland White Terrier',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/westie.jpg',
    porte: 'Pequeno',
    pesoMinKg: 6,
    pesoMaxKg: 10,
    alturaMedia: '25 a 30 cm',
    expectativaVida: '11 a 14 anos',
    origem: 'Escocia (Reino Unido)',
    temperamento: 'Amigavel, confiante e alegre',
    nivelEnergia: 'Media',
    descricao:
        'O terrier branco das Terras Altas escosesas: pequeno, robusto '
        'e sempre de bom humor.',
    cuidados:
        'Escovacao semanal do pelo duro, exercicio diario e atencao a '
        'pele (tendencia a alergias).',
    canilNome: 'Canil Terras Altas',
    canilCidade: 'Canela/RS',
  ),
  RacaAnimal(
    id: 'basset-hound',
    nome: 'Basset Hound',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/basset-hound.jpg',
    porte: 'Medio',
    pesoMinKg: 20,
    pesoMaxKg: 29,
    alturaMedia: '28 a 38 cm',
    expectativaVida: '12 a 13 anos',
    origem: 'Franca',
    temperamento: 'Docil, teimoso e farejador',
    nivelEnergia: 'Baixa a media',
    descricao:
        'Orelhas longuissimas, olhar melancolico e faro poderoso. '
        'Calmo em casa, determinado na rua.',
    cuidados:
        'Limpeza frequente das orelhas grandes, controle de peso '
        '(coluna e articulacoes) e passeios de farejamento.',
    canilNome: 'Canil Orelha Longa',
    canilCidade: 'Vitoria/ES',
  ),
  RacaAnimal(
    id: 'chow-chow',
    nome: 'Chow Chow',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/chow-chow.jpg',
    porte: 'Medio',
    pesoMinKg: 20,
    pesoMaxKg: 32,
    alturaMedia: '46 a 56 cm',
    expectativaVida: '9 a 15 anos',
    origem: 'China',
    temperamento: 'Independente, digno e leal',
    nivelEnergia: 'Baixa',
    descricao:
        'Lingua azulada, juba de leao e postura altiva: um cao antigo '
        'da China, reservado com estranhos.',
    cuidados:
        'Socializacao desde filhote, escovacao da pelagem densa, '
        'protecao do calor e exercicio moderado.',
    canilNome: 'Canil Leao Oriental',
    canilCidade: 'Recife/PE',
  ),
  RacaAnimal(
    id: 'cavalier',
    nome: 'Cavalier King Charles Spaniel',
    especie: EspecieAnimal.cachorro,
    imagem: 'assets/racas/cavalier.jpg',
    porte: 'Pequeno',
    pesoMinKg: 5,
    pesoMaxKg: 8,
    alturaMedia: '30 a 33 cm',
    expectativaVida: '9 a 14 anos',
    origem: 'Reino Unido',
    temperamento: 'Gentil, afetuoso e brincalhao',
    nivelEnergia: 'Media',
    descricao:
        'Spaniel de colo de olhar doce, sempre querendo estar junto. '
        'Um dos caes mais amaveis que existem.',
    cuidados:
        'Companhia constante, escovacao regular, exercicio moderado e '
        'exames cardiacos preventivos (valvula mitral).',
    canilNome: 'Canil Cavalier Real',
    canilCidade: 'Brasilia/DF',
  ),
];

/// Catalogo completo: caes + coelhos (gatos em fase futura).
const List<RacaAnimal> racasCatalogo = [...caesCatalogo, ...coelhosCatalogo];
