import '../../domain/entities/raca_animal.dart';

/// Catalogo estatico de RACAS DE COELHOS domesticos
/// (imagens em assets/racas/). Gatos entram numa proxima fase.
const List<RacaAnimal> coelhosCatalogo = [
  RacaAnimal(
    id: 'holandes',
    nome: 'Holandes (Dutch)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/holandes.jpg',
    porte: 'Medio',
    pesoMinKg: 1.8,
    pesoMaxKg: 2.5,
    alturaMedia: 'Comprimento 30 a 38 cm - orelhas 8 a 10 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Holanda',
    temperamento: 'Docil, curioso e amigavel',
    nivelEnergia: 'Media',
    descricao:
        'Marcacao inconfundivel: corpo branco com faixa colorida e '
        '"sela" nas costas. Uma das racas mais antigas e populares.',
    cuidados:
        'Feno a vontade (base da dieta), dentes crescem sem parar e '
        'precisam de desgaste, espaco para correr e saltar.',
    canilNome: 'Cunicultura Tulipa',
    canilCidade: 'Holambra/SP',
  ),
  RacaAnimal(
    id: 'rex',
    nome: 'Rex',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/rex.jpg',
    porte: 'Medio',
    pesoMinKg: 3,
    pesoMaxKg: 4.5,
    alturaMedia: 'Comprimento 40 a 48 cm - orelhas 9 a 11 cm (retas)',
    expectativaVida: '9 a 12 anos',
    origem: 'Franca',
    temperamento: 'Gentil, calmo e sociavel',
    nivelEnergia: 'Media',
    descricao:
        'Famoso pelo pelo de veludo, curto e denso como pelucia, '
        'resultado da mutacao rex surgida na Franca.',
    cuidados:
        'Pelagem curta quase nao precisa escovacao; dieta rica em feno, '
        'espaco amplo e atencao ao sobrepeso.',
    canilNome: 'Cunicultura Veludo',
    canilCidade: 'Sao Paulo/SP',
  ),
  RacaAnimal(
    id: 'mini-rex',
    nome: 'Mini Rex',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/mini-rex.jpg',
    porte: 'Pequeno',
    pesoMinKg: 1.4,
    pesoMaxKg: 2,
    alturaMedia: 'Comprimento 28 a 35 cm - orelhas 8 a 10 cm (retas)',
    expectativaVida: '10 a 12 anos',
    origem: 'Estados Unidos (Texas)',
    temperamento: 'Docil, brincalhao e curioso',
    nivelEnergia: 'Media',
    descricao:
        'Versao pequena do Rex, criada em 1984 no Texas: mesmo pelo de '
        'veludo num coelho compacto de cerca de 1,5 kg.',
    cuidados:
        'Feno ilimitado, exercicio diario fora da gaiola supervisionado '
        'e escovacao ocasional do pelo curto.',
    canilNome: 'Cunicultura Mini Veludo',
    canilCidade: 'Campinas/SP',
  ),
  RacaAnimal(
    id: 'cabeca-de-leao',
    nome: 'Cabeca de Leao (Lionhead)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/cabeca-de-leao.jpg',
    porte: 'Pequeno',
    pesoMinKg: 1.4,
    pesoMaxKg: 1.8,
    alturaMedia: 'Comprimento 25 a 30 cm - orelhas 8 a 10 cm, com juba',
    expectativaVida: '7 a 10 anos',
    origem: 'Belgica/Franca',
    temperamento: 'Gentil, curioso e ativo',
    nivelEnergia: 'Media',
    descricao:
        'A juba de pelo longo ao redor da cabeca da nome a raca, surgida '
        'de uma mutacao na Belgica nos anos 1980.',
    cuidados:
        'Escovar a juba semanalmente para nao embolar, dieta de feno e '
        'espaco seguro para explorar.',
    canilNome: 'Cunicultura Juba Real',
    canilCidade: 'Curitiba/PR',
  ),
  RacaAnimal(
    id: 'angora-ingles',
    nome: 'Angora Ingles',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/angora-ingles.jpg',
    porte: 'Pequeno a medio',
    pesoMinKg: 2.3,
    pesoMaxKg: 3.6,
    alturaMedia: 'Comprimento 30 a 40 cm - orelhas 8 cm, lã longa nas pontas',
    expectativaVida: '7 a 12 anos',
    origem: 'Inglaterra (origem turca)',
    temperamento: 'Docil e calmo',
    nivelEnergia: 'Baixa',
    descricao:
        'Todo coberto de lã fina e longa, inclusive a face. Criado para '
        'produzir lã de angora usada em tecidos finos.',
    cuidados:
        'Escovacao diaria (a lã embola facil), retiradas regulares do '
        'excesso de lã e dieta rica em feno para o intestino.',
    canilNome: 'Cunicultura La Fina',
    canilCidade: 'Campos do Jordao/SP',
  ),
  RacaAnimal(
    id: 'angora-gigante',
    nome: 'Angora Gigante',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/angora-gigante.jpg',
    porte: 'Grande',
    pesoMinKg: 4.5,
    pesoMaxKg: 6,
    alturaMedia: 'Comprimento 45 a 55 cm - orelhas 10 a 12 cm',
    expectativaVida: '7 a 10 anos',
    origem: 'Estados Unidos',
    temperamento: 'Gentil e calmo',
    nivelEnergia: 'Baixa',
    descricao:
        'A maior das racas angora, com lã longa e densa que pode passar '
        'de 30 cm. Desenvolvida nos EUA nos anos 1970.',
    cuidados:
        'Manejo diario da lã (escovar/colher), espaco grande, feno de '
        'qualidade e protecao contra nos e umidade.',
    canilNome: 'Cunicultura La Gigante',
    canilCidade: 'Gramado/RS',
  ),
  RacaAnimal(
    id: 'angora-satin',
    nome: 'Angora Satin',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/angora-satin.jpg',
    porte: 'Medio',
    pesoMinKg: 2.7,
    pesoMaxKg: 4.3,
    alturaMedia: 'Comprimento 35 a 45 cm - orelhas 9 a 11 cm',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos',
    temperamento: 'Docil e ativo',
    nivelEnergia: 'Media',
    descricao:
        'Lã longa com brilho de cetim, herdado do cruzamento com a raca '
        'Satin. Visual luxuoso e pelo sedoso.',
    cuidados:
        'Escovacao frequente da lã brilhante, dieta de feno e ambiente '
        'limpo para a pelagem nao sujar.',
    canilNome: 'Cunicultura Cetim',
    canilCidade: 'Petropolis/RJ',
  ),
  RacaAnimal(
    id: 'fuzzy-lop-americano',
    nome: 'Fuzzy Lop Americano',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/fuzzy-lop-americano.jpg',
    porte: 'Pequeno',
    pesoMinKg: 1.4,
    pesoMaxKg: 1.8,
    alturaMedia: 'Comprimento 25 a 30 cm - orelhas caidas de 12 a 15 cm',
    expectativaVida: '7 a 10 anos',
    origem: 'Estados Unidos',
    temperamento: 'Gentil e brincalhao',
    nivelEnergia: 'Media',
    descricao:
        'Um Holland Lop "fofo": orelhas caidas e lã curta-media estilo '
        'angora, em tamanho pequeno de ate cerca de 1,8 kg.',
    cuidados:
        'Escovacao semanal da lã e limpeza das orelhas caidas, feno a '
        'vontade e exercicio diario.',
    canilNome: 'Cunicultura Fuzzy Lop',
    canilCidade: 'Joinville/SC',
  ),
  RacaAnimal(
    id: 'belier-holandes',
    nome: 'Belier Holandes (Holland Lop)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/belier-holandes.jpg',
    porte: 'Pequeno',
    pesoMinKg: 1.1,
    pesoMaxKg: 2,
    alturaMedia: 'Comprimento 25 a 32 cm - orelhas caidas de 13 a 17 cm',
    expectativaVida: '8 a 12 anos',
    origem: 'Holanda',
    temperamento: 'Docil e muito afetuoso',
    nivelEnergia: 'Baixa a media',
    descricao:
        'Uma das racas lop mais queridas: corpo compacto, orelhas '
        'longas caidas e temperamento de companheiro.',
    cuidados:
        'Limpeza leve das orelhas caidas, feno ilimitado, controle de '
        'peso e espaco para saltitar.',
    canilNome: 'Cunicultura Belier Mini',
    canilCidade: 'Blumenau/SC',
  ),
  RacaAnimal(
    id: 'belier-ingles',
    nome: 'Belier Ingles (English Lop)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/belier-ingles.jpg',
    porte: 'Grande',
    pesoMinKg: 4.5,
    pesoMaxKg: 5.5,
    alturaMedia: 'Comprimento 50 a 60 cm - orelhas de ate 68 cm',
    expectativaVida: '5 a 8 anos',
    origem: 'Inglaterra',
    temperamento: 'Gentil e muito calmo',
    nivelEnergia: 'Baixa',
    descricao:
        'Uma das racas mais antigas, famosa pelas orelhas enormemente '
        'longas que podem ultrapassar 60 cm.',
    cuidados:
        'Orelhas nao podem ser pisadas: ambiente limpo e elevado, '
        'espaco amplo e manuseio sempre com apoio total.',
    canilNome: 'Cunicultura Orelha Longa',
    canilCidade: 'Porto Alegre/RS',
  ),
  RacaAnimal(
    id: 'belier-frances',
    nome: 'Belier Frances (French Lop)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/belier-frances.jpg',
    porte: 'Grande',
    pesoMinKg: 5,
    pesoMaxKg: 6,
    alturaMedia: 'Comprimento 45 a 55 cm - orelhas caidas de 22 a 28 cm',
    expectativaVida: '5 a 8 anos',
    origem: 'Franca',
    temperamento: 'Docil e gentil',
    nivelEnergia: 'Baixa',
    descricao:
        'Lop grande e robusto criado na Franca a partir do English Lop '
        'e de raças francesas. Um gigante de orelhas caidas.',
    cuidados:
        'Espaco grande, limpeza das orelhas, dieta controlada (raça '
        'propensa a obesidade) e feno a vontade.',
    canilNome: 'Cunicultura Belier Francês',
    canilCidade: 'Sao Paulo/SP',
  ),
  RacaAnimal(
    id: 'mini-belie',
    nome: 'Mini Belier (Mini Lop)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/mini-belie.jpg',
    porte: 'Pequeno',
    pesoMinKg: 2.2,
    pesoMaxKg: 3,
    alturaMedia: 'Comprimento 32 a 38 cm - orelhas caidas de 16 a 20 cm',
    expectativaVida: '9 a 12 anos',
    origem: 'Reino Unido/Alemanha',
    temperamento: 'Docil e ativo',
    nivelEnergia: 'Media',
    descricao:
        'Lop pequeno e compacto, maior que o Holland Lop. Equilibrio '
        'entre tamanho manejavel e orelhas generosas.',
    cuidados:
        'Escovacao ocasional, limpeza das orelhas, exercicio diario e '
        'dieta rica em feno.',
    canilNome: 'Cunicultura Mini Belier',
    canilCidade: 'Sorocaba/SP',
  ),
  RacaAnimal(
    id: 'belier-alemao',
    nome: 'Belier Alemao (German Lop)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/belier-alemao.jpg',
    porte: 'Medio',
    pesoMinKg: 3,
    pesoMaxKg: 4,
    alturaMedia: 'Comprimento 38 a 45 cm - orelhas caidas de 17 a 22 cm',
    expectativaVida: '7 a 10 anos',
    origem: 'Alemanha',
    temperamento: 'Calmo e amigavel',
    nivelEnergia: 'Media',
    descricao:
        'Lop alemão robusto e carnudo, reconhecido pelo British Rabbit '
        'Council. Corpo rechonchudo e orelhas bem caidas.',
    cuidados:
        'Ambiente limpo para as orelhas, controle de peso, feno '
        'ilimitado e exercicio regular.',
    canilNome: 'Cunicultura Widder',
    canilCidade: 'Pomerode/SC',
  ),
  RacaAnimal(
    id: 'anao-holandes',
    nome: 'Anao Holandes (Netherland Dwarf)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/anao-holandes.jpg',
    porte: 'Miniatura',
    pesoMinKg: 0.8,
    pesoMaxKg: 1.2,
    alturaMedia: 'Comprimento 18 a 25 cm - orelhas curtas de 5 a 7 cm',
    expectativaVida: '10 a 12 anos',
    origem: 'Holanda',
    temperamento: 'Ativo, curioso e territorial',
    nivelEnergia: 'Alta',
    descricao:
        'Uma das menores racas do mundo, de cabeca redonda e orelhas '
        'curtinhas. Pequeno no tamanho, grande na personalidade.',
    cuidados:
        'Socializacao desde filhote, espaco para correr, dieta '
        'balanceada (nao suporta excesso de concentrado) e dentes vigiados.',
    canilNome: 'Cunicultura Anao Real',
    canilCidade: 'Goiania/GO',
  ),
  RacaAnimal(
    id: 'polones',
    nome: 'Polones (Polish)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/polones.jpg',
    porte: 'Miniatura',
    pesoMinKg: 1,
    pesoMaxKg: 1.6,
    alturaMedia: 'Comprimento 22 a 28 cm - orelhas 7 a 9 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Inglaterra',
    temperamento: 'Docil e calmo',
    nivelEnergia: 'Media',
    descricao:
        'Apesar do nome, e ingles: coelho miniatura elegante, muito '
        'usado em exposicoes. O branco de olhos vermelhos e o classico.',
    cuidados:
        'Feno a vontade, exercicio diario, cuidados com o frio '
        '(tamanho pequeno) e higiene dental.',
    canilNome: 'Cunicultura Polones Branco',
    canilCidade: 'Natal/RN',
  ),
  RacaAnimal(
    id: 'californiana',
    nome: 'Californiana',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/californiana.jpg',
    porte: 'Medio a grande',
    pesoMinKg: 3.6,
    pesoMaxKg: 5.5,
    alturaMedia: 'Comprimento 42 a 55 cm - orelhas 10 a 13 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos (California)',
    temperamento: 'Gentil e docil',
    nivelEnergia: 'Media',
    descricao:
        'Branco com pontos escuros (orelhas, focinho, patas e cauda). '
        'Criado comercialmente, e otimo animal de estimacao.',
    cuidados:
        'Dieta de feno e vegetais, espaco para exercicio e controle de '
        'peso; pelagem curta pede pouca escovacao.',
    canilNome: 'Cunicultura California',
    canilCidade: 'Franca/SP',
  ),
  RacaAnimal(
    id: 'champagne-dargent',
    nome: "Champagne d'Argent",
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/champagne-dargent.jpg',
    porte: 'Medio',
    pesoMinKg: 3.2,
    pesoMaxKg: 4.5,
    alturaMedia: 'Comprimento 40 a 48 cm - orelhas 10 a 12 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Franca (regiao de Champagne)',
    temperamento: 'Gentil e calmo',
    nivelEnergia: 'Media',
    descricao:
        'Pelagem prateada azulada herdada das racas argenté francesas, '
        'uma das mais antigas da Franca.',
    cuidados:
        'Feno a vontade, espaco para exercicio e escovacao ocasional '
        'para manter o brilho prateado.',
    canilNome: 'Cunicultura Prata Francesa',
    canilCidade: 'Brasilia/DF',
  ),
  RacaAnimal(
    id: 'gigante-xadrez',
    nome: 'Gigante Xadrez (Checkered Giant)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/gigante-xadrez.jpg',
    porte: 'Gigante',
    pesoMinKg: 5.5,
    pesoMaxKg: 7.5,
    alturaMedia: 'Comprimento 55 a 65 cm - orelhas 13 a 16 cm (retas)',
    expectativaVida: '5 a 8 anos',
    origem: 'Alemanha/Franca',
    temperamento: 'Gentil, ativo e confiante',
    nivelEnergia: 'Media',
    descricao:
        'Gigante marcado como um tabuleiro: branco com manchas pretas '
        'padronizadas, borboleta no nariz e faixa nas costas.',
    cuidados:
        'Espaco bem amplo, exercicio diario, alimentacao controlada '
        '(cresce rapido) e piso que nao escorregue.',
    canilNome: 'Cunicultura Xadrez Gigante',
    canilCidade: 'Uberlandia/MG',
  ),
  RacaAnimal(
    id: 'canela',
    nome: 'Canela (Cinnamon)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/canela.jpg',
    porte: 'Medio',
    pesoMinKg: 4,
    pesoMaxKg: 5.5,
    alturaMedia: 'Comprimento 42 a 50 cm - orelhas 10 a 12 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos',
    temperamento: 'Docil e resistente',
    nivelEnergia: 'Media',
    descricao:
        'Nome da cor da pelagem castanho-avermelhada com sombreado '
        'cinza. Criado "por acidente" nos EUA em 1962.',
    cuidados:
        'Feno ilimitado, exercicio regular e escovacao ocasional; '
        'pelagem curta e de baixa manutencao.',
    canilNome: 'Cunicultura Canela',
    canilCidade: 'Ribeirao Preto/SP',
  ),
  RacaAnimal(
    id: 'creme-dargent',
    nome: "Creme d'Argent",
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/creme-dargent.jpg',
    porte: 'Medio',
    pesoMinKg: 3.5,
    pesoMaxKg: 4.5,
    alturaMedia: 'Comprimento 40 a 48 cm - orelhas 10 a 12 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Franca/Estados Unidos',
    temperamento: 'Gentil e calmo',
    nivelEnergia: 'Media',
    descricao:
        'Variedade creme prateada das racas argenté, com brilho '
        'metálico caracteristico sobre fundo creme.',
    cuidados:
        'Dieta de feno, espaco para brincar e escovacao leve para '
        'manter o brilho da pelagem.',
    canilNome: 'Cunicultura Creme Argenté',
    canilCidade: 'Sao Jose dos Campos/SP',
  ),
  RacaAnimal(
    id: 'hotot-anao',
    nome: 'Hotot Anao (Dwarf Hotot)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/hotot-anao.jpg',
    porte: 'Pequeno',
    pesoMinKg: 1.1,
    pesoMaxKg: 1.8,
    alturaMedia: 'Comprimento 25 a 32 cm - orelhas 8 a 10 cm (retas)',
    expectativaVida: '10 a 12 anos',
    origem: 'Franca',
    temperamento: 'Gentil e vivo',
    nivelEnergia: 'Media',
    descricao:
        'Branco com contorno preto ao redor dos olhos, como delineador. '
        'Miniatura francesa de aparencia marcante.',
    cuidados:
        'Feno a vontade, exercicio diario supervisionado e atencao '
        'aos olhos (contorno escuro facilita ver secrecao).',
    canilNome: 'Cunicultura Hotot',
    canilCidade: 'Fortaleza/CE',
  ),
  RacaAnimal(
    id: 'florida-white',
    nome: 'Florida White',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/florida-white.jpg',
    porte: 'Pequeno a medio',
    pesoMinKg: 1.5,
    pesoMaxKg: 2.7,
    alturaMedia: 'Comprimento 28 a 36 cm - orelhas 9 a 11 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos (Florida)',
    temperamento: 'Docil e curioso',
    nivelEnergia: 'Media',
    descricao:
        'Coelho branco compacto criado na Florida a partir do New '
        'Zealand White com anao holandês. Olhos geralmente azuis.',
    cuidados:
        'Dieta de feno, espaco para explorar e manutencao simples da '
        'pelagem curta branca.',
    canilNome: 'Cunicultura Florida White',
    canilCidade: 'Salvador/BA',
  ),
  RacaAnimal(
    id: 'gigante-flamengo',
    nome: 'Gigante Flamengo (Flemish Giant)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/gigante-flamengo.jpg',
    porte: 'Gigante',
    pesoMinKg: 6,
    pesoMaxKg: 8,
    alturaMedia: 'Comprimento 60 a 80 cm - orelhas 15 a 18 cm (retas)',
    expectativaVida: '5 a 8 anos',
    origem: 'Belgica (Flandres)',
    temperamento: 'Gentil, calmo e paciente',
    nivelEnergia: 'Baixa',
    descricao:
        'Uma das maiores racas de coelho do mundo, o "gentle giant" '
        'belga. Doce com a familia apesar do tamanho.',
    cuidados:
        'Espaco bem grande, piso antiderrapante, alimentacao controlada '
        'para crescimento saudavel das articulacoes.',
    canilNome: 'Cunicultura Flandres',
    canilCidade: 'Caxias do Sul/RS',
  ),
  RacaAnimal(
    id: 'havana',
    nome: 'Havana',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/havana.jpg',
    porte: 'Pequeno a medio',
    pesoMinKg: 2,
    pesoMaxKg: 3,
    alturaMedia: 'Comprimento 30 a 38 cm - orelhas 9 a 11 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Holanda (Utrecht)',
    temperamento: 'Docil e curioso',
    nivelEnergia: 'Media',
    descricao:
        'Pelagem densa e brilhante, classicamente chocolate. Nome vem '
        'da cor dos charutos cubanos de Havana.',
    cuidados:
        'Feno a vontade, exercicio diario e escovacao ocasional; '
        'manuseio com apoio total do corpo.',
    canilNome: 'Cunicultura Havana',
    canilCidade: 'Recife/PE',
  ),
  RacaAnimal(
    id: 'himalaio',
    nome: 'Himalaio (Himalayan)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/himalaio.jpg',
    porte: 'Medio',
    pesoMinKg: 2.5,
    pesoMaxKg: 4.5,
    alturaMedia: 'Comprimento 35 a 48 cm - orelhas 10 a 12 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Asia (padrao ingles)',
    temperamento: 'Gentil e muito calmo',
    nivelEnergia: 'Baixa',
    descricao:
        'Cor "siamese": corpo branco com pontos escuros em orelhas, '
        'focinho, patas e cauda, e corpo alongado unico.',
    cuidados:
        'Manuseio delicado (corpo longo), feno ilimitado e exercicio '
        'leve; pontos escuros sao sensiveis a luz.',
    canilNome: 'Cunicultura Himalaio',
    canilCidade: 'Manaus/AM',
  ),
  RacaAnimal(
    id: 'jersey-wooly',
    nome: 'Jersey Wooly',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/jersey-wooly.jpg',
    porte: 'Pequeno',
    pesoMinKg: 1,
    pesoMaxKg: 1.5,
    alturaMedia: 'Comprimento 22 a 28 cm - orelhas 7 a 9 cm (retas)',
    expectativaVida: '7 a 10 anos',
    origem: 'Estados Unidos (New Jersey)',
    temperamento: 'Gentil e curioso',
    nivelEnergia: 'Media',
    descricao:
        'Miniatura de lã curta estilo angora, abaixo de 1,5 kg. Um dos '
        'menores coelhos de lã do mundo.',
    cuidados:
        'Escovacao semanal da lã, feno a vontade e protecao do frio '
        '(tamanho pequeno e sensivel).',
    canilNome: 'Cunicultura Wooly Mini',
    canilCidade: 'Belem/PA',
  ),
  RacaAnimal(
    id: 'lilas',
    nome: 'Lilas (Lilac)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/lilas.jpg',
    porte: 'Medio',
    pesoMinKg: 3,
    pesoMaxKg: 3.8,
    alturaMedia: 'Comprimento 38 a 45 cm - orelhas 10 a 12 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Reino Unido',
    temperamento: 'Docil e resistente',
    nivelEnergia: 'Media',
    descricao:
        'Cor azul-pomba uniforme com toque rosado, os olhos combinam. '
        'Raca rara, listada como breed to watch.',
    cuidados:
        'Dieta de feno, exercicio regular e escovacao ocasional da '
        'pelagem media sedosa.',
    canilNome: 'Cunicultura Lilas Rara',
    canilCidade: 'Vitoria/ES',
  ),
  RacaAnimal(
    id: 'nova-zelandia',
    nome: 'Nova Zelandia (New Zealand)',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/nova-zelandia.jpg',
    porte: 'Grande',
    pesoMinKg: 4,
    pesoMaxKg: 5.5,
    alturaMedia: 'Comprimento 45 a 55 cm - orelhas 11 a 14 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos',
    temperamento: 'Gentil e ativo',
    nivelEnergia: 'Media',
    descricao:
        'Uma das racas mais conhecidas do mundo (branca, vermelha ou '
        'preta), apesar do nome nao vir da Nova Zelandia.',
    cuidados:
        'Espaco amplo, feno ilimitado, controle de peso e exercicio '
        'diario supervisionado.',
    canilNome: 'Cunicultura Zealand',
    canilCidade: 'Franca/SP',
  ),
  RacaAnimal(
    id: 'palomino',
    nome: 'Palomino',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/palomino.jpg',
    porte: 'Grande',
    pesoMinKg: 3.6,
    pesoMaxKg: 5,
    alturaMedia: 'Comprimento 42 a 52 cm - orelhas 11 a 13 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos (Washington)',
    temperamento: 'Gentil e docil',
    nivelEnergia: 'Media',
    descricao:
        'Pelagem dourada com brilho prateado e olhos castanhos, como '
        'um cavalo palomino em miniatura.',
    cuidados:
        'Feno a vontade, exercicio e escovacao leve; pelagem media '
        'densa pede manejo simples.',
    canilNome: 'Cunicultura Palomino',
    canilCidade: 'Maringa/PR',
  ),
  RacaAnimal(
    id: 'satin',
    nome: 'Satin',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/satin.jpg',
    porte: 'Medio',
    pesoMinKg: 3,
    pesoMaxKg: 4.5,
    alturaMedia: 'Comprimento 38 a 48 cm - orelhas 10 a 12 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos',
    temperamento: 'Gentil e ativo',
    nivelEnergia: 'Media',
    descricao:
        'O pelo tem brilho de cetim por causa da haste transparente, '
        'efeito da mutacao satin descoberta em 1967.',
    cuidados:
        'Escovacao ocasional preserva o brilho, dieta de feno e '
        'exercicio diario; pele fina pede cuidado.',
    canilNome: 'Cunicultura Satin',
    canilCidade: 'Itu/SP',
  ),
  RacaAnimal(
    id: 'silver-marten',
    nome: 'Silver Marten',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/silver-marten.jpg',
    porte: 'Pequeno a medio',
    pesoMinKg: 2.5,
    pesoMaxKg: 4,
    alturaMedia: 'Comprimento 32 a 42 cm - orelhas 9 a 11 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Estados Unidos',
    temperamento: 'Gentil e ativo',
    nivelEnergia: 'Media',
    descricao:
        'Pontas prateadas sobre fundo escuro ou colorido, como geada '
        'sobre a pelagem. Brilho e contraste marcantes.',
    cuidados:
        'Feno ilimitado, exercicio diario e escovacao leve para manter '
        'o desenho prateado.',
    canilNome: 'Cunicultura Silver Marten',
    canilCidade: 'Aracaju/SE',
  ),
  RacaAnimal(
    id: 'tan',
    nome: 'Tan',
    especie: EspecieAnimal.coelho,
    imagem: 'assets/racas/tan.jpg',
    porte: 'Pequeno',
    pesoMinKg: 2,
    pesoMaxKg: 3,
    alturaMedia: 'Comprimento 30 a 38 cm - orelhas 9 a 11 cm (retas)',
    expectativaVida: '8 a 12 anos',
    origem: 'Inglaterra',
    temperamento: 'Ativo e gentil',
    nivelEnergia: 'Media a alta',
    descricao:
        'Costas pretas ou marrons com barriga e marcas laranja-fogo '
        'bem definidas. Uma das racas mais elegantes que existem.',
    cuidados:
        'Muito exercicio e espaco (raca ativa), feno a vontade e '
        'manuseio com apoio total do corpo.',
    canilNome: 'Cunicultura Tan Fogo',
    canilCidade: 'Joao Pessoa/PB',
  ),
];
