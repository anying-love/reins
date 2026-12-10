// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appSettings => 'Configurações';

  @override
  String get appOk => 'OK';

  @override
  String get appCancel => 'Cancelar';

  @override
  String get appSave => 'Salvar';

  @override
  String get appDelete => 'Excluir';

  @override
  String get appClose => 'Fechar';

  @override
  String get appRetry => 'Tentar novamente';

  @override
  String get appSelect => 'Selecionar';

  @override
  String get drawerChats => 'Conversas';

  @override
  String get chatPromptLabel => 'Prompt';

  @override
  String get chatCopy => 'Copiar';

  @override
  String get chatCopied => 'Copiado para a área de transferência';

  @override
  String get codeWrapLines => 'Quebrar linhas';

  @override
  String get codeScrollLines => 'Rolar horizontalmente';

  @override
  String get chatSelectText => 'Selecionar texto';

  @override
  String get chatRegenerate => 'Regenerar';

  @override
  String get chatEdit => 'Editar';

  @override
  String get chatEditMessage => 'Editar mensagem';

  @override
  String get chatDeleteMessageTitle => 'Excluir mensagem?';

  @override
  String get chatActionUndoable => 'Esta ação não pode ser desfeita.';

  @override
  String get chatThought => 'Raciocínio';

  @override
  String get chatPhotoPermissionTitle => 'Permissão de fotos negada';

  @override
  String get chatPhotoPermissionBody =>
      'Permita o acesso às fotos nas configurações do sistema.';

  @override
  String get modelSelectTitle => 'Selecionar um modelo';

  @override
  String get modelChangeTitle => 'Trocar de modelo';

  @override
  String get modelNoneFound => 'Nenhum modelo encontrado.';

  @override
  String get modelFetchError =>
      'Ocorreu um erro ao buscar os modelos.\nVerifique seu endereço de API e tente novamente.';

  @override
  String get modelSearchHint => 'Pesquisar modelos';

  @override
  String get modelRefresh => 'Atualizar modelos';

  @override
  String get modelAddManually => 'Manual';

  @override
  String get modelDiscoveryUnsupported =>
      'Esta API não oferece suporte à descoberta automática de modelos. Informe o nome do modelo manualmente.';

  @override
  String get apiTitle => 'API';

  @override
  String get apiAddressLabel => 'Endereço da API';

  @override
  String get apiAddressHint => 'https://api.example.com/v1';

  @override
  String get apiKeyLabel => 'Chave da API';

  @override
  String get apiKeyHint =>
      'Enviada como token Bearer. Deixe em branco se o endpoint não exigir autenticação.';

  @override
  String get apiKeyShow => 'Mostrar chave';

  @override
  String get apiKeyHide => 'Ocultar chave';

  @override
  String get apiKeyClear => 'Limpar chave';

  @override
  String get apiAddressRequired => 'Informe um endereço de API.';

  @override
  String get apiAddressInvalid =>
      'Endereço de API inválido. Use: https://<host>[/v1]';

  @override
  String get apiAddressHttpsRequired =>
      'O endereço da API deve usar HTTPS. http:// em texto simples não é permitido.';

  @override
  String get apiTestConnection => 'Testar conexão';

  @override
  String get apiTestSuccess => 'Conexão bem-sucedida.';

  @override
  String get apiModelManualEntry => 'Informe o nome do modelo manualmente';

  @override
  String get apiModelManualHint => 'ex.: gpt-4o-mini';

  @override
  String get themesTitle => 'Temas';

  @override
  String get themesCurrent => 'Este é o seu tema atual';

  @override
  String get themeRed => 'Vermelho';

  @override
  String get themeBlue => 'Azul';

  @override
  String get themePurple => 'Roxo';

  @override
  String get themeOrange => 'Laranja';

  @override
  String get themeGreen => 'Verde';

  @override
  String get themeGrey => 'Cinza';

  @override
  String get themeCustom => 'Personalizado';

  @override
  String get languageTitle => 'Idioma';

  @override
  String get languageSystemDefault => 'Padrão do sistema';

  @override
  String get languageEnglish => 'Inglês';

  @override
  String get languageChinese => 'Chinês simplificado';

  @override
  String get languageFrench => 'Francês';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageIndonesian => 'Indonésio';

  @override
  String get languageTurkish => 'Turco';

  @override
  String get errorNetworkLost =>
      'Conexão de rede perdida. Verifique o endereço da API ou a conexão com a internet.';

  @override
  String get errorTimeout =>
      'A requisição expirou. Verifique o endereço da API ou tente novamente.';

  @override
  String get errorNetworkUnreachable =>
      'Não foi possível acessar a API. Verifique o endereço e sua conexão com a internet.';

  @override
  String get errorTls =>
      'Falha no handshake TLS. Verifique o endereço da API e o certificado.';

  @override
  String get errorInvalidResponse =>
      'A API retornou uma resposta que não pôde ser analisada.';

  @override
  String get errorGeneric => 'Algo deu errado.';

  @override
  String get httpError400 =>
      'Requisição inválida. Verifique o endereço da API e os parâmetros da requisição.';

  @override
  String get httpError401 => 'Não autorizado. Verifique sua chave de API.';

  @override
  String get httpError403 =>
      'Acesso proibido. A chave de API não tem permissão para esta requisição.';

  @override
  String get httpError404 =>
      'Não encontrado. Verifique o endereço da API e o endpoint.';

  @override
  String get httpError408 => 'Tempo esgotado. Tente novamente.';

  @override
  String get httpError429 => 'Muitas requisições. Aguarde e tente novamente.';

  @override
  String get httpError500 =>
      'Erro interno do servidor. A API encontrou um problema.';

  @override
  String get httpError502 =>
      'Bad gateway. Pode haver um problema com a API ou o proxy.';

  @override
  String get httpError503 =>
      'Serviço indisponível. A API está temporariamente fora do ar.';

  @override
  String get httpError504 =>
      'Tempo esgotado no gateway. A API demorou demais para responder.';

  @override
  String get httpErrorOther => 'A API retornou um erro.';

  @override
  String get preset01Title => 'Brainstorm de ideias';

  @override
  String get preset01Subtitle =>
      'para despertar a criatividade e resolver desafios';

  @override
  String get preset01Prompt =>
      'Pode me ajudar aidealizar 10 ideias inovadoras para uma startup focada em energia renovável e tecnologia?';

  @override
  String get preset02Title => 'Planejar uma viagem';

  @override
  String get preset02Subtitle => 'com itinerário detalhado e sugestões';

  @override
  String get preset02Prompt =>
      'Quero planejar uma viagem de 5 dias a Paris, França, incluindo pontos obrigatórios, restaurantes e dicas de transporte.';

  @override
  String get preset03Title => 'Aprender uma nova habilidade';

  @override
  String get preset03Subtitle => 'com um plano estruturado passo a passo';

  @override
  String get preset03Prompt =>
      'Ajude-me a criar um plano de estudos de 3 meses para dominar a pintura digital como iniciante.';

  @override
  String get preset04Title => 'Escrever uma história';

  @override
  String get preset04Subtitle => 'que cativa o leitor com detalhes vibrantes';

  @override
  String get preset04Prompt =>
      'Crie um curto conto de ficção científica sobre um mundo em que a IA governa todos os aspectos da vida cotidiana.';

  @override
  String get preset05Title => 'Montar um plano de treinos';

  @override
  String get preset05Subtitle => 'para atingir metas de condicionamento';

  @override
  String get preset05Prompt =>
      'Quero um plano de treinos de 4 semanas para ganhar massa e melhorar resistência. Inclua exercícios, repetições e dias de descanso.';

  @override
  String get preset06Title => 'Cozinhar um prato especial';

  @override
  String get preset06Subtitle => 'com receita simples e passos claros';

  @override
  String get preset06Prompt =>
      'Dê-me uma receita detalhada de lasanha caseira, com todos os ingredientes e o modo de preparo.';

  @override
  String get preset07Title => 'Explicar um conceito';

  @override
  String get preset07Subtitle => 'de forma fácil de entender';

  @override
  String get preset07Prompt =>
      'Explique o conceito de tecnologia blockchain como se estivesse ensinando uma criança de 10 anos.';

  @override
  String get preset08Title => 'Resolver um problema';

  @override
  String get preset08Subtitle => 'com conselhos práticos e aplicáveis';

  @override
  String get preset08Prompt =>
      'Estou com dificuldade de adiar tarefas. Pode me dar estratégias para vencer isso e aumentar minha produtividade?';

  @override
  String get preset09Title => 'Preparar uma entrevista';

  @override
  String get preset09Subtitle => 'com perguntas comuns e dicas';

  @override
  String get preset09Prompt =>
      'Ajude-me a preparar uma entrevista de engenharia de software, incluindo desafios de programação e perguntas comportamentais.';

  @override
  String get preset10Title => 'Melhorar a escrita';

  @override
  String get preset10Subtitle => 'com dicas para apurar e enriquecer o texto';

  @override
  String get preset10Prompt =>
      'Tenho um rascunho de e-mail para meu professor. Pode me ajudar a melhorar o tom e a clareza?';

  @override
  String get preset11Title => 'Aprender sobre um tema';

  @override
  String get preset11Subtitle => 'com informações claras e concisas';

  @override
  String get preset11Prompt =>
      'Ensine-me o básico sobre inteligência artificial e suas aplicações no dia a dia.';

  @override
  String get preset12Title => 'Gerar uma tabela';

  @override
  String get preset12Subtitle => 'para organizar as informações';

  @override
  String get preset12Prompt =>
      'Crie uma tabela comparativa de três smartphones: iPhone 15, Samsung Galaxy S23 e Google Pixel 8. Inclua colunas de recursos, preço e bateria.';

  @override
  String get preset13Title => 'Criar um plano de refeições';

  @override
  String get preset13Subtitle =>
      'adequado a necessidades alimentares específicas';

  @override
  String get preset13Prompt =>
      'Preciso de um plano de refeições vegano de 5 dias, com café da manhã, almoço e jantar. Torne-o nutritivo e fácil de preparar.';

  @override
  String get preset14Title => 'Encontrar inspiração';

  @override
  String get preset14Subtitle => 'para vencer o bloqueio criativo';

  @override
  String get preset14Prompt =>
      'Dê-me 5 ideias originais para um post de blog sobre vida sustentável e hábitos ecologicamente corretos.';

  @override
  String get preset15Title => 'Analisar dados';

  @override
  String get preset15Subtitle => 'para extrair insights e tendências';

  @override
  String get preset15Prompt =>
      'Com base nos dados de vendas mensais abaixo, ajude-me a identificar tendências e sugira melhorias.';

  @override
  String get preset16Title => 'Escrever um poema';

  @override
  String get preset16Subtitle => 'que capture emoção e profundidade';

  @override
  String get preset16Prompt =>
      'Escreva um poema romântico sobre encontrar o amor em um lugar inesperado.';

  @override
  String get preset17Title => 'Gerar uma lista';

  @override
  String get preset17Subtitle => 'de itens relacionados a um tema';

  @override
  String get preset17Prompt =>
      'Dê-me uma lista de 10 livros para ler a fim de melhorar a oratória.';

  @override
  String get preset18Title => 'Escrever um discurso';

  @override
  String get preset18Subtitle => 'para uma ocasião especial';

  @override
  String get preset18Prompt =>
      'Ajude-me a escrever um discurso carinhoso para o casamento do meu melhor amigo. Inclua lembranças e votos.';

  @override
  String get preset19Title => 'Montar um orçamento';

  @override
  String get preset19Subtitle => 'para controlar as despesas';

  @override
  String get preset19Prompt =>
      'Ganho 3.000 dólares por mês. Ajude-me a criar um orçamento mensal para poupança, aluguel, mercado e lazer.';

  @override
  String get preset20Title => 'Aprender um idioma';

  @override
  String get preset20Subtitle => 'com frases básicas e dicas';

  @override
  String get preset20Prompt =>
      'Ensine-me 10 frases essenciais em espanhol para viajar pela Espanha.';

  @override
  String get preset21Title => 'Planejar um evento';

  @override
  String get preset21Subtitle => 'com todos os detalhes necessários';

  @override
  String get preset21Prompt =>
      'Quero organizar uma festa de aniversário surpresa para o meu parceiro. Pode me ajudar com um plano que inclua tema, locais e atividades?';

  @override
  String get preset22Title => 'Escrever uma carta de apresentação';

  @override
  String get preset22Subtitle => 'que destaque seus pontos fortes';

  @override
  String get preset22Prompt =>
      'Ajude-me a escrever uma carta de apresentação para uma vaga de engenharia de software. Destaque minhas habilidades de programação e experiência em projetos.';

  @override
  String get preset23Title => 'Criar uma lista';

  @override
  String get preset23Subtitle => 'de atividades divertidas para experimentar';

  @override
  String get preset23Prompt =>
      'Sugira 10 atividades divertidas para o fim de semana com um grupo de amigos na cidade.';

  @override
  String get preset24Title => 'Resumir um livro';

  @override
  String get preset24Subtitle => 'em pontos principais e aprendizados';

  @override
  String get preset24Prompt =>
      'Faça um resumo do livro \'Hábitos Atômicos\', de James Clear, com foco em seus princípios centrais.';

  @override
  String get preset25Title => 'Planejar um jardim';

  @override
  String get preset25Subtitle => 'com layout e ideias de plantas';

  @override
  String get preset25Prompt =>
      'Tenho um quintal pequeno. Pode sugerir um layout de jardim com plantas adequadas para iniciantes?';

  @override
  String get preset26Title => 'Escrever uma resenha';

  @override
  String get preset26Subtitle => 'para dar um feedback claro e honesto';

  @override
  String get preset26Prompt =>
      'Ajude-me a escrever uma resenha do mais recente filme da Marvel. Inclua pontos fortes e o que pode melhorar.';

  @override
  String get preset27Title => 'Resolver um quebra-cabeça';

  @override
  String get preset27Subtitle => 'para testar sua capacidade de raciocínio';

  @override
  String get preset27Prompt =>
      'Pode me ajudar a resolver este sudoku? Este é o tabuleiro atual: [forneça o tabuleiro].';

  @override
  String get preset28Title => 'Obter dicas de viagem';

  @override
  String get preset28Subtitle => 'para um destino';

  @override
  String get preset28Prompt =>
      'Vou visitar Roma, Itália, no mês que vem. Pode sugerir dicas de viagem, incluindo costumes locais e transporte?';

  @override
  String get preset29Title => 'Descobrir joias escondidas';

  @override
  String get preset29Subtitle => 'para explorar destinos únicos';

  @override
  String get preset29Prompt =>
      'Sugira 5 lugares escondidos em Tóquio que os turistas costumam perder, e por que valem a visita.';

  @override
  String get preset30Title => 'Planejar um cronograma de estudos';

  @override
  String get preset30Subtitle => 'para se preparar bem para as provas';

  @override
  String get preset30Prompt =>
      'Ajude-me a criar um plano de estudos de 2 semanas para a minha prova de biologia, cobrindo os tópicos principais e com pausas.';

  @override
  String get preset31Title => 'Entender um processo';

  @override
  String get preset31Subtitle => 'com orientação passo a passo';

  @override
  String get preset31Prompt =>
      'Explique o processo de fotossíntese nas plantas, passo a passo, de forma simples e concisa.';

  @override
  String get preset32Title => 'Aumentar a produtividade';

  @override
  String get preset32Subtitle => 'com estratégias aplicáveis';

  @override
  String get preset32Prompt =>
      'Quais são algumas técnicas eficazes de gestão de tempo para equilibrar trabalho, estudo e vida pessoal?';

  @override
  String get preset33Title => 'Obter orientação sobre relacionamentos';

  @override
  String get preset33Subtitle => 'para lidar com desafios de forma eficaz';

  @override
  String get preset33Prompt =>
      'Tive um mal-entendido com meu amigo. Como posso abordá-lo para resolver a questão e reconstruir a confiança?';

  @override
  String get preset34Title => 'Explorar opções de carreira';

  @override
  String get preset34Subtitle => 'alinhadas às suas habilidades e interesses';

  @override
  String get preset34Prompt =>
      'Sou habilidoso em design gráfico e adoro contar histórias. Quais caminhos de carreira podem fazer sentido para mim?';

  @override
  String get preset35Title => 'Gerar uma lista de bagagem';

  @override
  String get preset35Subtitle => 'adaptada ao destino da viagem';

  @override
  String get preset35Prompt =>
      'Vou viajar 10 dias para a Islândia no inverno. O que devo levar para me manter confortável e preparado?';

  @override
  String get preset36Title => 'Obter ideias de presente';

  @override
  String get preset36Subtitle => 'para qualquer ocasião';

  @override
  String get preset36Prompt =>
      'Procuro um presente de aniversário para meu sobrinho de 10 anos, que ama ciências e quebra-cabeças. Tem ideias?';

  @override
  String get preset37Title => 'Criar um guia de meditação';

  @override
  String get preset37Subtitle => 'para relaxamento e atenção plena';

  @override
  String get preset37Prompt =>
      'Forneça um roteiro de meditação guiada de 10 minutos para ajudar a reduzir o estresse e aumentar o foco.';

  @override
  String get preset38Title => 'Aprender um fato divertido';

  @override
  String get preset38Subtitle => 'para surpreender e envolver os outros';

  @override
  String get preset38Prompt =>
      'Conte-me um fato divertido e surpreendente sobre a exploração espacial.';

  @override
  String get preset39Title => 'Organizar uma noite de quiz';

  @override
  String get preset39Subtitle => 'com perguntas envolventes';

  @override
  String get preset39Prompt =>
      'Crie um conjunto de 10 perguntas de história mundial para uma noite de jogos.';

  @override
  String get preset40Title => 'Planejar uma viagem econômica';

  @override
  String get preset40Subtitle => 'sem abrir mão das experiências';

  @override
  String get preset40Prompt =>
      'Como planejar uma viagem de 3 dias para Nova York com orçamento de 500 dólares? Inclua atividades e opções de alimentação.';

  @override
  String get preset41Title => 'Escrever um cartão de agradecimento';

  @override
  String get preset41Subtitle => 'para expressar gratidão com sinceridade';

  @override
  String get preset41Prompt =>
      'Ajude-me a redigir um e-mail de agradecimento ao meu mentor pela orientação durante o estágio.';

  @override
  String get preset42Title => 'Desfazer um mito';

  @override
  String get preset42Subtitle => 'com informações precisas';

  @override
  String get preset42Prompt =>
      'É verdade que estalar os dedos causa artrite? Forneça informações baseadas em evidências.';

  @override
  String get preset43Title => 'Planejar um projeto criativo';

  @override
  String get preset43Subtitle => 'da ideia à execução';

  @override
  String get preset43Prompt =>
      'Quero começar uma série de fotografias capturando o dia a dia da minha cidade. Pode me ajudar a planejar esse projeto?';

  @override
  String get preset44Title => 'Conhecer pontos famosos';

  @override
  String get preset44Subtitle => 'e sua importância histórica';

  @override
  String get preset44Prompt =>
      'Conte a história por trás da construção da Torre Eiffel e por que ela se tornou um ícone.';

  @override
  String get preset45Title => 'Ganhar motivação para treinar';

  @override
  String get preset45Subtitle => 'para atingir suas metas de condicionamento';

  @override
  String get preset45Prompt =>
      'Tenho dificuldade de manter a regularidade nos treinos. Pode me dar dicas motivacionais e uma rotina simples para voltar ao ritmo?';

  @override
  String get preset46Title => 'Escrever uma descrição de vaga';

  @override
  String get preset46Subtitle => 'para o novo cargo da sua equipe';

  @override
  String get preset46Prompt =>
      'Redija uma descrição de vaga para um cargo de desenvolvedor web júnior, destacando as habilidades exigidas e as responsabilidades.';

  @override
  String get preset47Title => 'Gerar uma lista de sonhos';

  @override
  String get preset47Subtitle => 'para experiências inesquecíveis';

  @override
  String get preset47Prompt =>
      'Ajude-me a criar uma lista com 20 atividades únicas para fazer antes dos 40 anos.';

  @override
  String get preset48Title => 'Criar um menu';

  @override
  String get preset48Subtitle => 'para um jantar que está chegando';

  @override
  String get preset48Prompt =>
      'Pode sugerir um menu de três tempos para um jantar, com entrada, prato principal e sobremesa?';

  @override
  String get preset49Title => 'Escrever uma carta persuasiva';

  @override
  String get preset49Subtitle => 'para transmitir sua mensagem com eficácia';

  @override
  String get preset49Prompt =>
      'Ajude-me a escrever uma carta à câmara municipal defendendo melhorias no transporte público da minha região.';

  @override
  String get preset50Title => 'Explorar mitos e lendas';

  @override
  String get preset50Subtitle => 'de todo o mundo';

  @override
  String get preset50Prompt =>
      'Compartilhe um mito ou lenda famosa do folclore japonês e seu significado cultural.';

  @override
  String get preset51Title => 'Organizar uma festa temática';

  @override
  String get preset51Subtitle => 'com ideias criativas e detalhes';

  @override
  String get preset51Prompt =>
      'Quero organizar uma festa temática anos 1920. Pode sugerir decoração, fantasias e atividades?';

  @override
  String get preset52Title => 'Escrever um pitch comercial';

  @override
  String get preset52Subtitle => 'para atrair investidores';

  @override
  String get preset52Prompt =>
      'Crie um pitch para um novo aplicativo que ajuda as pessoas a acompanhar e reduzir sua pegada de carbono.';

  @override
  String get preset53Title => 'Planejar um evento beneficente';

  @override
  String get preset53Subtitle => 'para levantar fundos para uma causa';

  @override
  String get preset53Prompt =>
      'Quero organizar uma corrida beneficente local para angariar fundos para abrigos de animais. Pode fornecer um plano detalhado?';

  @override
  String get preset54Title => 'Ensinar uma habilidade da vida';

  @override
  String get preset54Subtitle => 'de forma fácil de acompanhar';

  @override
  String get preset54Prompt =>
      'Explique como dar um nó de gravata, passo a passo, como se estivesse ensinando um iniciante.';

  @override
  String get preset55Title => 'Criar uma história de dormir';

  @override
  String get preset55Subtitle => 'para encantar e acalmar as crianças';

  @override
  String get preset55Prompt =>
      'Escreva uma curta história de dormir sobre uma árvore mágica que realiza os desejos dos animais da floresta.';

  @override
  String get preset56Title => 'Planejar um encontro surpresa';

  @override
  String get preset56Subtitle => 'com ideias românticas';

  @override
  String get preset56Prompt =>
      'Sugira uma ideia de encontro criativa e econômica para o meu parceiro neste fim de semana.';

  @override
  String get chatThinkingIndicator => 'Pensando';

  @override
  String get chatTitleGenerating => 'Gerando o título...';

  @override
  String get errorChatNotFound => 'Conversa não encontrada.';
}
