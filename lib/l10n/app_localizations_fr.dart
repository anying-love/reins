// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appSettings => 'Paramètres';

  @override
  String get appOk => 'OK';

  @override
  String get appCancel => 'Annuler';

  @override
  String get appSave => 'Enregistrer';

  @override
  String get appDelete => 'Supprimer';

  @override
  String get appClose => 'Fermer';

  @override
  String get appRetry => 'Réessayer';

  @override
  String get appSelect => 'Sélectionner';

  @override
  String get drawerChats => 'Conversations';

  @override
  String get chatPromptLabel => 'Invite';

  @override
  String get chatCopy => 'Copier';

  @override
  String get chatCopied => 'Copié dans le presse-papiers';

  @override
  String get codeWrapLines => 'Retour à la ligne';

  @override
  String get codeScrollLines => 'Défilement horizontal';

  @override
  String get chatSelectText => 'Sélectionner le texte';

  @override
  String get chatRegenerate => 'Régénérer';

  @override
  String get chatEdit => 'Modifier';

  @override
  String get chatEditMessage => 'Modifier le message';

  @override
  String get chatDeleteMessageTitle => 'Supprimer le message ?';

  @override
  String get chatActionUndoable => 'Cette action est irréversible.';

  @override
  String get chatThought => 'Réflexion';

  @override
  String get chatPhotoPermissionTitle => 'Accès aux photos refusé';

  @override
  String get chatPhotoPermissionBody =>
      'Veuillez autoriser l\'accès aux photos dans les paramètres.';

  @override
  String get modelSelectTitle => 'Sélectionner un modèle';

  @override
  String get modelChangeTitle => 'Changer de modèle';

  @override
  String get modelNoneFound => 'Aucun modèle trouvé.';

  @override
  String get modelFetchError =>
      'Une erreur s\'est produite lors de la récupération des modèles.\nVérifiez votre adresse d\'API et réessayez.';

  @override
  String get modelSearchHint => 'Rechercher des modèles';

  @override
  String get modelRefresh => 'Actualiser';

  @override
  String get modelAddManually => 'Ajouter';

  @override
  String get modelDiscoveryUnsupported =>
      'Cette API ne prend pas en charge la découverte automatique des modèles. Veuillez saisir le nom du modèle manuellement.';

  @override
  String get apiTitle => 'API';

  @override
  String get apiAddressLabel => 'Adresse de l\'API';

  @override
  String get apiAddressHint => 'https://api.example.com/v1';

  @override
  String get apiKeyLabel => 'Clé API';

  @override
  String get apiKeyHint =>
      'Envoyée comme jeton Bearer. Laissez-la vide si le point de terminaison ne nécessite pas d\'authentification.';

  @override
  String get apiKeyShow => 'Afficher la clé';

  @override
  String get apiKeyHide => 'Masquer la clé';

  @override
  String get apiKeyClear => 'Effacer la clé';

  @override
  String get apiAddressRequired => 'Veuillez saisir une adresse d\'API.';

  @override
  String get apiAddressInvalid =>
      'Adresse d\'API invalide. Format : https://<hôte>[/v1]';

  @override
  String get apiAddressHttpsRequired =>
      'L\'adresse de l\'API doit utiliser HTTPS. Le http:// en clair n\'est pas autorisé.';

  @override
  String get apiTestConnection => 'Tester la connexion';

  @override
  String get apiTestSuccess => 'Connexion réussie.';

  @override
  String get apiModelManualEntry => 'Saisir le nom du modèle manuellement';

  @override
  String get apiModelManualHint => 'ex. gpt-4o-mini';

  @override
  String get themesTitle => 'Thèmes';

  @override
  String get themesCurrent => 'Voici votre thème actuel';

  @override
  String get themeRed => 'Rouge';

  @override
  String get themeBlue => 'Bleu';

  @override
  String get themePurple => 'Violet';

  @override
  String get themeOrange => 'Orange';

  @override
  String get themeGreen => 'Vert';

  @override
  String get themeGrey => 'Gris';

  @override
  String get themeCustom => 'Personnalisé';

  @override
  String get languageTitle => 'Langue';

  @override
  String get languageSystemDefault => 'Paramètres du système';

  @override
  String get languageEnglish => 'Anglais';

  @override
  String get languageChinese => 'Chinois simplifié';

  @override
  String get languageFrench => 'Français';

  @override
  String get languagePortuguese => 'Portugais';

  @override
  String get languageIndonesian => 'Indonésien';

  @override
  String get languageTurkish => 'Turc';

  @override
  String get errorNetworkLost =>
      'Connexion réseau perdue. Vérifiez l\'adresse de l\'API ou votre connexion Internet.';

  @override
  String get errorTimeout =>
      'La requête a expiré. Vérifiez l\'adresse de l\'API ou réessayez.';

  @override
  String get errorNetworkUnreachable =>
      'Impossible de joindre l\'API. Vérifiez l\'adresse et votre connexion Internet.';

  @override
  String get errorTls =>
      'Échec de la négociation TLS. Vérifiez l\'adresse de l\'API et son certificat.';

  @override
  String get errorInvalidResponse =>
      'L\'API a renvoyé une réponse qui n\'a pas pu être analysée.';

  @override
  String get errorGeneric => 'Une erreur est survenue.';

  @override
  String get httpError400 =>
      'Requête incorrecte. Vérifiez l\'adresse de l\'API et les paramètres de la requête.';

  @override
  String get httpError401 => 'Non autorisé. Veuillez vérifier votre clé API.';

  @override
  String get httpError403 =>
      'Accès interdit. La clé API ne dispose pas des permissions nécessaires.';

  @override
  String get httpError404 =>
      'Introuvable. Vérifiez l\'adresse de l\'API et le point de terminaison.';

  @override
  String get httpError408 => 'Délai de la requête dépassé. Veuillez réessayer.';

  @override
  String get httpError429 =>
      'Trop de requêtes. Veuillez patienter et réessayer.';

  @override
  String get httpError500 =>
      'Erreur interne du serveur. L\'API a rencontré un problème.';

  @override
  String get httpError502 =>
      'Bad gateway. Il y a peut-être un problème avec l\'API ou le proxy.';

  @override
  String get httpError503 =>
      'Service indisponible. L\'API est temporairement hors service.';

  @override
  String get httpError504 =>
      'Délai de la passerelle dépassé. L\'API a mis trop de temps à répondre.';

  @override
  String get httpErrorOther => 'L\'API a renvoyé une erreur.';

  @override
  String get preset01Title => 'Lancer une réflexion créative';

  @override
  String get preset01Subtitle =>
      'pour stimuler la créativité et résoudre des défis';

  @override
  String get preset01Prompt =>
      'Peux-tu me proposer 10 idées innovantes pour une startup axée sur les énergies renouvelables et la technologie ?';

  @override
  String get preset02Title => 'Organiser un voyage';

  @override
  String get preset02Subtitle =>
      'avec un itinéraire détaillé et des recommandations';

  @override
  String get preset02Prompt =>
      'Je souhaite organiser un voyage de 5 jours à Paris, en France, avec les incontournables, les restaurants et des conseils de transport.';

  @override
  String get preset03Title => 'Apprendre une nouvelle compétence';

  @override
  String get preset03Subtitle => 'avec un plan structuré étape par étape';

  @override
  String get preset03Prompt =>
      'Aide-moi à créer un plan d\'apprentissage de 3 mois pour maîtriser la peinture numérique en partant de zéro.';

  @override
  String get preset04Title => 'Écrire une histoire';

  @override
  String get preset04Subtitle => 'qui captive le lecteur par des détails vifs';

  @override
  String get preset04Prompt =>
      'Crée une courte nouvelle de science-fiction sur un monde où l\'IA régit tous les aspects de la vie quotidienne.';

  @override
  String get preset05Title => 'Construire un programme de sport';

  @override
  String get preset05Subtitle => 'pour atteindre tes objectifs de forme';

  @override
  String get preset05Prompt =>
      'Je veux un programme de musculation et d\'endurance de 4 semaines. Include les exercices, les répétitions et les jours de repos.';

  @override
  String get preset06Title => 'Cuisiner un plat spécial';

  @override
  String get preset06Subtitle =>
      'avec une recette simple et des étapes claires';

  @override
  String get preset06Prompt =>
      'Donne-moi une recette détaillée de lasagnes maison, avec tous les ingrédients et les étapes de cuisson.';

  @override
  String get preset07Title => 'Expliquer un concept';

  @override
  String get preset07Subtitle => 'de façon facile à comprendre';

  @override
  String get preset07Prompt =>
      'Explique le concept de la technologie blockchain comme si tu enseignais à un enfant de 10 ans.';

  @override
  String get preset08Title => 'Résoudre un problème';

  @override
  String get preset08Subtitle => 'avec des conseils pratiques et applicables';

  @override
  String get preset08Prompt =>
      'Je souffre de procrastination. Peux-tu me donner des stratégies pour la vaincre et améliorer ma productivité ?';

  @override
  String get preset09Title => 'Préparer un entretien';

  @override
  String get preset09Subtitle => 'avec les questions courantes et des conseils';

  @override
  String get preset09Prompt =>
      'Aide-moi à préparer un entretien d\'ingénierie logicielle, avec les défis de programmation et les questions comportementales possibles.';

  @override
  String get preset10Title => 'Améliorer un texte';

  @override
  String get preset10Subtitle => 'avec des conseils pour le peaufiner';

  @override
  String get preset10Prompt =>
      'J\'ai un brouillon d\'e-mail à envoyer à mon professeur. Peux-tu en améliorer le ton et la clarté ?';

  @override
  String get preset11Title => 'Découvrir un sujet';

  @override
  String get preset11Subtitle => 'avec des informations claires et concises';

  @override
  String get preset11Prompt =>
      'Apprends-moi les bases de l\'intelligence artificielle et ses applications au quotidien.';

  @override
  String get preset12Title => 'Générer un tableau';

  @override
  String get preset12Subtitle => 'pour organiser les informations';

  @override
  String get preset12Prompt =>
      'Crée un tableau comparatif de trois smartphones : iPhone 15, Samsung Galaxy S23 et Google Pixel 8. Ajoute des colonnes pour les caractéristiques, le prix et l\'autonomie.';

  @override
  String get preset13Title => 'Créer un plan de repas';

  @override
  String get preset13Subtitle => 'adapté à des besoins alimentaires précis';

  @override
  String get preset13Prompt =>
      'J\'ai besoin d\'un plan de repas végétalien de 5 jours avec petit-déjeuner, déjeuner et dîner. Il faut que ce soit nutritif et facile à préparer.';

  @override
  String get preset14Title => 'Trouver l\'inspiration';

  @override
  String get preset14Subtitle => 'pour débloquer votre créativité';

  @override
  String get preset14Prompt =>
      'Donne-moi 5 idées originales pour un article de blog sur l\'habitat durable et les habitudes écologistes.';

  @override
  String get preset15Title => 'Analyser des données';

  @override
  String get preset15Subtitle => 'pour en extraire des tendances';

  @override
  String get preset15Prompt =>
      'À partir de ces données de ventes mensuelles, aide-moi à repérer les tendances et à proposer des améliorations.';

  @override
  String get preset16Title => 'Écrire un poème';

  @override
  String get preset16Subtitle => 'qui saisit l\'émotion et la profondeur';

  @override
  String get preset16Prompt =>
      'Écris un poème romantique sur le fait de trouver l\'amour dans un endroit inattendu.';

  @override
  String get preset17Title => 'Générer une liste';

  @override
  String get preset17Subtitle => 'd\'éléments liés à un sujet';

  @override
  String get preset17Prompt =>
      'Donne-moi une liste de 10 livres à lire pour améliorer ses compétences en prise de parole.';

  @override
  String get preset18Title => 'Préparer un discours';

  @override
  String get preset18Subtitle => 'pour une occasion particulière';

  @override
  String get preset18Prompt =>
      'Aide-moi à écrire un discours heartfelt pour le mariage de mon meilleur ami. Inclut des souvenirs et des vœux.';

  @override
  String get preset19Title => 'Établir un budget';

  @override
  String get preset19Subtitle => 'pour gérer efficacement ses dépenses';

  @override
  String get preset19Prompt =>
      'Je gagne 3 000 dollars par mois. Aide-moi à créer un budget mensuel pour l\'épargne, le loyer, les courses et les loisirs.';

  @override
  String get preset20Title => 'Apprendre une langue';

  @override
  String get preset20Subtitle => 'avec des phrases de base et des conseils';

  @override
  String get preset20Prompt =>
      'Apprends-moi 10 phrases essentielles en espagnol pour voyager en Espagne.';

  @override
  String get preset21Title => 'Organiser un événement';

  @override
  String get preset21Subtitle => 'avec tous les détails nécessaires';

  @override
  String get preset21Prompt =>
      'Je veux organiser une fête d\'anniversaire surprise pour mon compagnon. Peux-tu m\'aider avec un plan incluant le thème, les lieux et les activités ?';

  @override
  String get preset22Title => 'Rédiger une lettre de motivation';

  @override
  String get preset22Subtitle => 'qui met en valeur vos forces';

  @override
  String get preset22Prompt =>
      'Aide-moi à écrire une lettre de motivation pour un poste d\'ingénieur logiciel. Mets en avant mes compétences en programmation et mon expérience de projet.';

  @override
  String get preset23Title => 'Créer une liste';

  @override
  String get preset23Subtitle => 'd\'activités amusantes à essayer';

  @override
  String get preset23Prompt =>
      'Propose 10 activités amusantes pour un week-end entre amis en ville.';

  @override
  String get preset24Title => 'Résumer un livre';

  @override
  String get preset24Subtitle => 'en points clés et en enseignements';

  @override
  String get preset24Prompt =>
      'Fais un résumé du livre « Atomic Habits » de James Clear, en te concentrant sur ses principes fondamentaux.';

  @override
  String get preset25Title => 'Planter un jardin';

  @override
  String get preset25Subtitle => 'avec un plan et des idées de plantes';

  @override
  String get preset25Prompt =>
      'J\'ai un petit jardin. Peux-tu me proposer un agencement avec des plantes adaptées aux débutants ?';

  @override
  String get preset26Title => 'Rédiger un avis';

  @override
  String get preset26Subtitle => 'pour donner un retour clair et honnête';

  @override
  String get preset26Prompt =>
      'Aide-moi à écrire un avis sur le dernier film Marvel. Inclue les points forts et les axes d\'amélioration.';

  @override
  String get preset27Title => 'Résoudre une énigme';

  @override
  String get preset27Subtitle => 'pour tester vos capacités de raisonnement';

  @override
  String get preset27Prompt =>
      'Peux-tu m\'aider à résoudre cette grille de Sudoku ? Voici la grille actuelle : [fournis la grille].';

  @override
  String get preset28Title => 'Obtenir des conseils de voyage';

  @override
  String get preset28Subtitle => 'pour une destination';

  @override
  String get preset28Prompt =>
      'Je visite Rome, en Italie, le mois prochain. Peux-tu me donner des conseils de voyage, dont les coutumes locales et les transports ?';

  @override
  String get preset29Title => 'Découvrir des lieux secrets';

  @override
  String get preset29Subtitle => 'pour explorer des destinations singulières';

  @override
  String get preset29Prompt =>
      'Propose 5 endroits secrets de Tokyo que les touristes ratent souvent, et explique pourquoi ils valent le détour.';

  @override
  String get preset30Title => 'Planifier un programme d\'étude';

  @override
  String get preset30Subtitle => 'pour préparer efficacement un examen';

  @override
  String get preset30Prompt =>
      'Aide-moi à créer un plan d\'étude de 2 semaines pour mon examen de biologie à venir, couvrant les thèmes clés et prévoyant des pauses.';

  @override
  String get preset31Title => 'Comprendre un processus';

  @override
  String get preset31Subtitle => 'avec un guidage étape par étape';

  @override
  String get preset31Prompt =>
      'Explique le processus de la photosynthèse chez les plantes, étape par étape, de façon simple et concise.';

  @override
  String get preset32Title => 'Améliorer sa productivité';

  @override
  String get preset32Subtitle => 'avec des stratégies actionnables';

  @override
  String get preset32Prompt =>
      'Quelles techniques efficaces de gestion du temps permettent d\'équilibrer travail, études et vie personnelle ?';

  @override
  String get preset33Title => 'Obtenir des conseils relationnels';

  @override
  String get preset33Subtitle =>
      'pour naviguer efficacement dans les difficultés';

  @override
  String get preset33Prompt =>
      'J\'ai eu un malentendu avec mon ami. Comment puis-je l\'aborder pour résoudre le problème et rétablir la confiance ?';

  @override
  String get preset34Title => 'Explorer des pistes de carrière';

  @override
  String get preset34Subtitle =>
      'en lien avec vos compétences et centres d\'intérêt';

  @override
  String get preset34Prompt =>
      'Je suis doué en design graphique et j\'adore raconter des histoires. Quelles carrière pourriez-vous correspondre ?';

  @override
  String get preset35Title => 'Générer une liste de bagage';

  @override
  String get preset35Subtitle => 'adaptée à votre destination';

  @override
  String get preset35Prompt =>
      'Je pars dix jours en Islande en hiver. Que faut-il mettre dans mes bagages pour être confortable et paré ?';

  @override
  String get preset36Title => 'Trouver des idées cadeaux';

  @override
  String get preset36Subtitle => 'pour toutes les occasions';

  @override
  String get preset36Prompt =>
      'Je cherche un cadeau d\'anniversaire pour mon neveu de 10 ans, passionné de sciences et de casse-têtes. Peux-tu me donner des idées ?';

  @override
  String get preset37Title => 'Créer un guide de méditation';

  @override
  String get preset37Subtitle => 'pour la détente et la pleine conscience';

  @override
  String get preset37Prompt =>
      'Fournis un script de méditation guidée de 10 minutes pour réduire le stress et améliorer la concentration.';

  @override
  String get preset38Title => 'Apprendre un fait amusant';

  @override
  String get preset38Subtitle => 'pour surprendre et captiver';

  @override
  String get preset38Prompt =>
      'Raconte-moi un fait amusant et surprenant sur l\'exploration de l\'espace.';

  @override
  String get preset39Title => 'Organiser une soirée quiz';

  @override
  String get preset39Subtitle => 'avec des questions attrayantes';

  @override
  String get preset39Prompt =>
      'Crée 10 questions de culture générale sur l\'histoire mondiale pour une soirée jeux.';

  @override
  String get preset40Title => 'Planifier un voyage économique';

  @override
  String get preset40Subtitle => 'sans rien sacrifier aux expériences';

  @override
  String get preset40Prompt =>
      'Comment planifier un voyage de 3 jours à New York avec un budget de 500 dollars ? Inclus les activités et les options de restauration.';

  @override
  String get preset41Title => 'Écrire un mot de remerciement';

  @override
  String get preset41Subtitle => 'pour exprimer une gratitude sincère';

  @override
  String get preset41Prompt =>
      'Aide-moi à rédiger un e-mail de remerciement à mon mentor pour ses conseils durant mon stage.';

  @override
  String get preset42Title => 'Débattre un mythe';

  @override
  String get preset42Subtitle => 'avec des informations exactes';

  @override
  String get preset42Prompt =>
      'Est-il vrai que craquer ses doigts provoque de l\'arthrite ? Donne des informations fondées sur des preuves.';

  @override
  String get preset43Title => 'Planifier un projet créatif';

  @override
  String get preset43Subtitle => 'de l\'idée à la réalisation';

  @override
  String get preset43Prompt =>
      'Je veux lancer une série photographique capturant la vie quotidienne dans ma ville. Peux-tu m\'aider à planifier ce projet ?';

  @override
  String get preset44Title => 'Découvrir des monuments célèbres';

  @override
  String get preset44Subtitle => 'et leur importance historique';

  @override
  String get preset44Prompt =>
      'Raconte-moi l\'histoire de la construction de la tour Eiffel et pourquoi elle est emblématique.';

  @override
  String get preset45Title => 'Trouver de la motivation sportive';

  @override
  String get preset45Subtitle => 'pour atteindre vos objectifs de forme';

  @override
  String get preset45Prompt =>
      'J\'ai du mal à être régulier dans mes entraînements. Peux-tu me donner des conseils motivants et une routine simple pour repartir ?';

  @override
  String get preset46Title => 'Rédiger une fiche de poste';

  @override
  String get preset46Subtitle => 'pour le nouveau poste de votre équipe';

  @override
  String get preset46Prompt =>
      'Rédige une fiche de poste pour un poste de développeur web junior, en insistant sur les compétences requises et les responsabilités.';

  @override
  String get preset47Title => 'Générer une bucket list';

  @override
  String get preset47Subtitle => 'pour des expériences inoubliables';

  @override
  String get preset47Prompt =>
      'Aide-moi à créer une liste de 20 activités uniques à essayer avant mes 40 ans.';

  @override
  String get preset48Title => 'Concevoir un menu';

  @override
  String get preset48Subtitle => 'pour un dîner qui arrive';

  @override
  String get preset48Prompt =>
      'Peux-tu proposer un menu en trois services pour un dîner, avec entrée, plat et dessert ?';

  @override
  String get preset49Title => 'Écrire une lettre persuasive';

  @override
  String get preset49Subtitle => 'pour faire passer votre message';

  @override
  String get preset49Prompt =>
      'Aide-moi à écrire une lettre à mon conseil municipal en faveur d\'une amélioration des transports en commun dans mon quartier.';

  @override
  String get preset50Title => 'Explorer mythes et légendes';

  @override
  String get preset50Subtitle => 'du monde entier';

  @override
  String get preset50Prompt =>
      'Partage un mythe ou une légende célèbre du folklore japonais et sa significance culturelle.';

  @override
  String get preset51Title => 'Organiser une soirée à thème';

  @override
  String get preset51Subtitle => 'avec des idées créatives et des détails';

  @override
  String get preset51Prompt =>
      'Je veux organiser une soirée à thème « les Années folles ». Peux-tu suggérer décorations, costumes et activités ?';

  @override
  String get preset52Title => 'Rédiger un pitch commercial';

  @override
  String get preset52Subtitle => 'pour attirer les investisseurs';

  @override
  String get preset52Prompt =>
      'Crée un pitch pour une nouvelle application qui aide à suivre et réduire son empreinte carbone.';

  @override
  String get preset53Title => 'Organiser un événement caritatif';

  @override
  String get preset53Subtitle => 'pour lever des fonds pour une cause';

  @override
  String get preset53Prompt =>
      'Je veux organiser une course caritative locale pour financer des refuges pour animaux. Peux-tu fournir un plan détaillé ?';

  @override
  String get preset54Title => 'Enseigner une compétence de vie';

  @override
  String get preset54Subtitle => 'de manière facile à suivre';

  @override
  String get preset54Prompt =>
      'Explique comment faire un nœud de cravate, étape par étape, comme si tu enseignais à un débutant.';

  @override
  String get preset55Title => 'Écrire une histoire du soir';

  @override
  String get preset55Subtitle => 'pour ravir et apaiser les enfants';

  @override
  String get preset55Prompt =>
      'Écris une courte histoire du soir sur un arbre magique qui exauce les vœux des animaux de la forêt.';

  @override
  String get preset56Title => 'Planifier un date surprise';

  @override
  String get preset56Subtitle => 'avec des idées romantiques';

  @override
  String get preset56Prompt =>
      'Propose une idée de date créative et économique pour mon partenaire ce week-end.';

  @override
  String get chatThinkingIndicator => 'Réflexion';

  @override
  String get chatTitleGenerating => 'Génération du titre...';

  @override
  String get errorChatNotFound => 'Conversation introuvable.';
}
