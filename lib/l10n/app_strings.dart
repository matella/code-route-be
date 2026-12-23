import '../data/models/question.dart';

class AppStrings {
  const AppStrings._(this.locale);

  static const AppStrings _fr = AppStrings._(AppLocale.fr);
  static const AppStrings _nl = AppStrings._(AppLocale.nl);

  static AppStrings of(AppLocale locale) => locale == AppLocale.nl ? _nl : _fr;

  static const String supportUrl = 'https://buymeacoffee.com/matella';
  static const String activeRulesetVersion = Question.defaultRulesetVersion;

  static const List<LocalizedText> bilingualRankTitles = <LocalizedText>[
    LocalizedText(fr: 'Piéton Curieux', nl: 'Nieuwsgierige Voetganger'),
    LocalizedText(fr: 'Apprenti Conducteur', nl: 'Leerling-Bestuurder'),
    LocalizedText(fr: 'Pilote Urbain', nl: 'Stadsbestuurder'),
    LocalizedText(fr: 'As de la Priorité', nl: 'Voorrangskampioen'),
    LocalizedText(
      fr: 'Maître des Trois Régions',
      nl: 'Meester van de Drie Gewesten',
    ),
    LocalizedText(fr: 'Permis en Poche', nl: 'Rijbewijs op Zak'),
  ];

  final AppLocale locale;

  bool get _isNl => locale == AppLocale.nl;

  // --- App & Navigation ---

  String get appName => 'CodeRoute BE';

  String get appTagline => _isNl
      ? 'Theoretisch rijbewijs B • België'
      : 'Permis théorique B • Belgique';

  String get sidebarTagline =>
      _isNl ? 'Rijbewijs B • België' : 'Permis B • Belgique';

  String get flashcardsTopicsChip => _isNl ? '8 thema’s' : '8 thèmes';

  String get navHome => _isNl ? 'Home' : 'Accueil';

  String get navFlashcards => 'Flashcards';

  String get navExam => 'Examen';

  String get navProgress => _isNl ? 'Voortgang' : 'Progrès';

  String get languageToggleTooltip =>
      _isNl ? 'Taal wijzigen (FR / NL)' : 'Changer de langue (FR / NL)';

  String get soundEnabledTooltip =>
      _isNl ? 'Geluid en trillingen aan' : 'Son et vibrations activés';

  String get soundDisabledTooltip =>
      _isNl ? 'Geluid en trillingen uit' : 'Son et vibrations désactivés';

  // --- Topics, Regions & Ranks ---

  String topicTitle(TopicId topic) {
    return switch (topic) {
      TopicId.speedRegions =>
        _isNl ? 'Snelheid & Gewesten' : 'Vitesses & Régions',
      TopicId.roadSigns => _isNl ? 'Verkeersborden' : 'Signalisation routière',
      TopicId.signalsAgents =>
        _isNl
            ? 'Lichten, Tekens & Bevoegde personen'
            : 'Signaux, Feux & Agents',
      TopicId.priority =>
        _isNl ? 'Voorrang & Kruispunten' : 'Priorité & Carrefours',
      TopicId.parking =>
        _isNl ? 'Stilstaan & Parkeren' : 'Arrêt & Stationnement',
      TopicId.maneuversMotorway =>
        _isNl
            ? 'Plaats op de weg, Inhalen & Autosnelwegen'
            : 'Position, Dépassement & Autoroutes',
      TopicId.safetyInfractions =>
        _isNl
            ? 'Veiligheid, Weggebruikers & Zware overtredingen'
            : 'Sécurité, Usagers & Fautes graves',
      TopicId.vehicleDocs =>
        _isNl
            ? 'Voertuig, Documenten & Ecodriving'
            : 'Véhicule, Documents & Éco-conduite',
    };
  }

  String topicDescription(TopicId topic) {
    return switch (topic) {
      TopicId.speedRegions =>
        _isNl
            ? 'Brussel (30/70), Vlaanderen (50/70), Wallonië (50/90) en speciale zones.'
            : 'Bruxelles (30/70), Flandre (50/70), Wallonie (50/90) et zones spéciales.',
      TopicId.roadSigns =>
        _isNl
            ? 'Borden A t.e.m. F en onderborden (gevaar, voorrang, verbod, parkeren).'
            : 'Signaux A à F et panneaux additionnels (danger, priorité, interdiction).',
      TopicId.signalsAgents =>
        _isNl
            ? 'Hiërarchie van verkeersregels, bevelen van agenten, verkeerslichten en wegmarkeringen.'
            : 'Hiérarchie des règles, injonctions des agents, feux lumineux et marques routières.',
      TopicId.priority =>
        _isNl
            ? 'Voorrang van rechts, rotondes, trams, zwakke weggebruikers en uitritten.'
            : 'Priorité de droite, ronds-points, trams, usagers faibles et sorties privées.',
      TopicId.parking =>
        _isNl
            ? 'Verschil stilstaan en parkeren, afstanden (5 m/15 m/20 m), gele streep en parkeerschijf.'
            : 'Arrêt vs stationnement, distances (5 m/15 m/20 m), ligne jaune et disque bleu.',
      TopicId.maneuversMotorway =>
        _isNl
            ? 'Inhaalverboden, ritsen, reddingsstrook, tunnels en regels op de autosnelweg.'
            : 'Interdictions de dépasser, tirette, couloir de secours, tunnels et autoroutes.',
      TopicId.safetyInfractions =>
        _isNl
            ? 'Alcohol (0,5‰), gsm achter het stuur, gordel, remafstand en 3e/4e graad overtredingen.'
            : 'Alcool (0,5‰), GSM au volant, ceinture, distances d’arrêt et infractions 3e/4e degré.',
      TopicId.vehicleDocs =>
        _isNl
            ? 'Boorddocumenten, verplichte uitrusting, bandenprofiel (1,6 mm), lading en LEZ.'
            : 'Documents de bord, équipements obligatoires, pneus (1,6 mm), chargement et LEZ.',
    };
  }

  String regionLabel(RegionCode region) {
    return switch (region) {
      RegionCode.all => _isNl ? 'België' : 'Belgique',
      RegionCode.brussels => _isNl ? 'Brussel' : 'Bruxelles',
      RegionCode.wallonia => _isNl ? 'Wallonië' : 'Wallonie',
      RegionCode.flanders => _isNl ? 'Vlaanderen' : 'Flandre',
    };
  }

  List<String> get rankTitles => bilingualRankTitles
      .map((title) => title.of(locale))
      .toList(growable: false);

  String rankTitle(int index) {
    final safeIndex = index.clamp(0, bilingualRankTitles.length - 1);
    return bilingualRankTitles[safeIndex].of(locale);
  }

  String rankTitleForLevel(int level) => rankTitle(level - 1);

  // --- Rank & Stats Summary ---

  String xpAmount(int xp) => '$xp XP';

  String levelBadge(int level) => 'Niv. $level';

  String xpToNextRank(int remainingXp) => _isNl
      ? '$remainingXp XP tot volgende rang'
      : '$remainingXp XP avant le prochain rang';

  String get maxRankReached =>
      _isNl ? 'Maximale rang bereikt!' : 'Rang maximum atteint !';

  String streakDays(int days) {
    if (_isNl) {
      return days == 1 ? 'Reeks: 1 dag' : 'Reeks: $days dagen';
    }
    return days == 1 ? 'Série : 1 jour' : 'Série : $days jours';
  }

  String bestStreakDays(int days) {
    if (_isNl) {
      return days == 1 ? 'Record: 1 dag' : 'Record: $days dagen';
    }
    return days == 1 ? 'Record : 1 jour' : 'Record : $days jours';
  }

  String masteryPercent(int percent) =>
      _isNl ? 'Beheersing: $percent%' : 'Maîtrise : $percent%';

  String masteredRatio(int mastered, int total) =>
      _isNl ? '$mastered / $total beheerst' : '$mastered / $total maîtrisées';

  // --- Home Hub ---

  String get homeFlashcardsTitle =>
      _isNl ? 'Flashcards Minigame' : 'Flashcards Mini-Jeu';

  String get homeFlashcardsSubtitle => _isNl
      ? 'Sprints met 4 keuzes • Combo’s, XP & directe uitleg'
      : 'Sprints à 4 choix • Combos, XP & explications immédiates';

  String get playQuickMixButton =>
      _isNl ? 'Snelle Mix (10)' : 'Sprint Mix (10)';

  String get pickTopicButton => _isNl ? 'Kies een thema' : 'Choisir un thème';

  String get homeExamTitle =>
      _isNl ? 'Proefexamen (50 vragen)' : 'Examen Blanc (50 questions)';

  String get homeExamSubtitle => _isNl
      ? '15 s/vraag • 41/50 nodig • Zware fout -5'
      : '15 s/question • 41/50 requis • Faute grave -5';

  String get startExamButton => _isNl ? 'Start examen' : 'Lancer l’examen';

  String lastExamSummary(int score, bool passed) {
    final badge = passed ? examPassedBadge : examFailedBadge;
    return _isNl
        ? 'Laatste: $score/50 ($badge)'
        : 'Dernier : $score/50 ($badge)';
  }

  String get noExamYet =>
      _isNl ? 'Nog geen proefexamen afgelegd' : 'Aucun examen blanc terminé';

  String reviewMissedBannerTitle(int count) => _isNl
      ? 'Fouten herhalen ($count te oefenen)'
      : 'Réviser mes erreurs ($count à revoir)';

  String get reviewMissedBannerSubtitle => _isNl
      ? '2 juiste antwoorden op rij om een kaart te beheersen'
      : '2 bonnes réponses d’affilée pour valider une carte';

  // --- Flashcards Hub, Gameplay & Summary ---

  String get flashcardsHubTitle =>
      _isNl ? 'Flashcards Training' : 'Entraînement Flashcards';

  String get quickMixDeckTitle =>
      _isNl ? 'Snelle Mix (10 kaarten)' : 'Mix Rapide (10 cartes)';

  String get quickMixDeckSubtitle => _isNl
      ? 'Gevarieerde vragen over de 3 gewesten en je werkpunten'
      : 'Questions variées sur les 3 régions et vos points faibles';

  String missedDeckTitle(int count) =>
      _isNl ? 'Fouten oefenen ($count)' : 'Révision des erreurs ($count)';

  String get missedDeckEmpty => _isNl
      ? 'Geen openstaande fouten — goed bezig!'
      : 'Aucune erreur en attente — bravo !';

  String get topicsSectionTitle => _isNl
      ? 'Officiële thema’s (Categorie B)'
      : 'Thèmes officiels (Catégorie B)';

  String get sprint10Button => 'Sprint 10';

  String get fullDeckModeLabel => _isNl ? 'Volledig' : 'Complet';

  String fullDeckButton(int count) =>
      _isNl ? 'Alles ($count)' : 'Tout ($count)';

  String cardCounter(int current, int total) => '$current / $total';

  String comboMultiplierBadge(double multiplier) {
    final formatted = multiplier == multiplier.roundToDouble()
        ? multiplier.toInt().toString()
        : multiplier.toStringAsFixed(1);
    return 'x$formatted';
  }

  String get correctAnswerHeading =>
      _isNl ? 'Juist antwoord!' : 'Bonne réponse !';

  String get wrongAnswerHeading => _isNl ? 'Fout antwoord' : 'Mauvaise réponse';

  String get addedToMissedNote => _isNl
      ? 'Toegevoegd aan te oefenen fouten'
      : 'Ajoutée aux erreurs à revoir';

  String get closeFlashcardsTooltip =>
      _isNl ? 'Reeks sluiten' : 'Quitter la série';

  String get majorInfractionBadge => _isNl
      ? 'Zware overtreding (-5 op examen)'
      : 'Faute grave (-5 à l’examen)';

  String ruleReferenceLabel(String ref) => _isNl ? 'Ref.: $ref' : 'Réf. : $ref';

  String get nextQuestionButton => _isNl ? 'Volgende' : 'Suivant';

  String get viewRoundSummaryButton =>
      _isNl ? 'Bekijk resultaat' : 'Voir le bilan';

  String get roundSummaryTitle =>
      _isNl ? 'Resultaat van de reeks' : 'Bilan de la série';

  String get accuracyLabel => _isNl ? 'Nauwkeurigheid' : 'Précision';

  String get xpEarnedLabel => _isNl ? 'Verdiende XP' : 'XP gagnés';

  String roundCompletionBonusLabel(int bonusXp) =>
      _isNl ? 'Reeksbonus: +$bonusXp XP' : 'Bonus de série : +$bonusXp XP';

  String get perfectRoundBadge =>
      _isNl ? 'Foutloze reeks! Perfecte bonus' : 'Sans faute ! Bonus parfait';

  String get maxComboLabel => _isNl ? 'Beste combo' : 'Meilleur combo';

  String rankUpCelebration(String newRankTitle) => _isNl
      ? 'Nieuwe rang vrijgespeeld: $newRankTitle!'
      : 'Nouveau rang débloqué : $newRankTitle !';

  String drillMissedCardsButton(int count) =>
      _isNl ? 'Oefen mijn fouten ($count)' : 'Travailler mes erreurs ($count)';

  String get playAgainButton => _isNl ? 'Opnieuw spelen' : 'Rejouer';

  String get backToDecksButton =>
      _isNl ? 'Terug naar thema’s' : 'Retour aux thèmes';

  // --- 50-Question Exam Intro, HUD & Results ---

  String get examIntroTitle => _isNl
      ? 'Theoretisch Proefexamen — Rijbewijs B'
      : 'Examen Théorique Blanc — Permis B';

  String get examIntroSubtitle => _isNl
      ? 'Officiële Belgische voorwaarden (Brussel, Wallonië, Vlaanderen)'
      : 'Conditions officielles belges (Bruxelles, Wallonie, Flandre)';

  String get examRule50Questions => _isNl
      ? '50 unieke vragen over alle 8 thema’s en de 3 gewesten.'
      : '50 questions uniques couvrant les 8 thèmes et les 3 régions.';

  String get examRule15Seconds => _isNl
      ? 'Maximaal 15 seconden per vraag.'
      : '15 secondes maximum par question.';

  String get examRulePenalties => _isNl
      ? 'Start op 50/50: gewone fout of tijd op = -1 pt, zware overtreding = -5 ptn.'
      : 'Départ à 50/50 : erreur standard ou temps écoulé = -1 pt, faute grave = -5 pts.';

  String get examRulePassMark => _isNl
      ? 'Geslaagd vanaf 41/50 (2 zware overtredingen = gezakt met 40/50).'
      : 'Réussite à partir de 41/50 (2 fautes graves = échec à 40/50).';

  String get examRuleNoMidExamReveal => _isNl
      ? 'Geen verbetering of aanduiding van zware overtredingen tijdens het examen.'
      : 'Aucune correction ni indication de faute grave pendant l’épreuve.';

  String examQuestionCounter(int current, int total) =>
      _isNl ? 'Vraag $current / $total' : 'Question $current / $total';

  String secondsRemaining(int seconds) => '${seconds}s';

  String get timeExpiredNotice => _isNl ? 'Tijd op' : 'Temps écoulé';

  String get exitExamDialogTitle =>
      _isNl ? 'Huidig examen verlaten?' : 'Quitter l’examen en cours ?';

  String get exitExamDialogMessage => _isNl
      ? 'Je voortgang in dit proefexamen van 50 vragen gaat verloren.'
      : 'Votre progression sur cet examen blanc de 50 questions sera perdue.';

  String get keepPlayingButton => _isNl ? 'Verdergaan' : 'Continuer';

  String get confirmExitExamButton =>
      _isNl ? 'Examen verlaten' : 'Quitter l’examen';

  String get examPassedHero => _isNl ? 'GESLAAGD' : 'RÉUSSI';

  String get examFailedHero => _isNl ? 'GEZAKT' : 'ÉCHOUÉ';

  String get examPassedBadge => _isNl ? 'Geslaagd' : 'Réussi';

  String get examFailedBadge => _isNl ? 'Gezakt' : 'Échoué';

  String get examPassThresholdLabel =>
      _isNl ? 'Officiële slaaggrens: 41 / 50' : 'Seuil officiel : 41 / 50';

  String get correctCountLabel => _isNl ? 'Juist' : 'Correctes';

  String get standardMistakesLabel => _isNl ? 'Fouten (-1)' : 'Erreurs (-1)';

  String get majorInfractionsLabel =>
      _isNl ? 'Zware overtredingen (-5)' : 'Fautes graves (-5)';

  String get timeoutsCountLabel => _isNl ? 'Tijd op' : 'Temps écoulé';

  String get breakdownByTopicTitle =>
      _isNl ? 'Resultaat per thema' : 'Résultats par thème';

  String get breakdownByRegionTitle =>
      _isNl ? 'Resultaat per gewest' : 'Résultats par région';

  String get examReviewTitle =>
      _isNl ? 'Gedetailleerde verbetering' : 'Correction détaillée';

  String get filterMistakes => _isNl ? 'Fouten' : 'Erreurs';

  String get filterMajorInfractions =>
      _isNl ? 'Zware overtredingen' : 'Fautes graves';

  String get filterAllQuestions => _isNl ? 'Alle' : 'Toutes';

  String get yourAnswerLabel => _isNl ? 'Jouw antwoord' : 'Votre réponse';

  String get unansweredTimeoutLabel =>
      _isNl ? 'Geen antwoord (tijd op)' : 'Aucune réponse (temps écoulé)';

  String get correctAnswerLabel => _isNl ? 'Juist antwoord' : 'Bonne réponse';

  String get practiceMistakesInFlashcardsButton => _isNl
      ? 'Oefen mijn fouten in Flashcards'
      : 'Réviser mes erreurs en Flashcards';

  String get newExamButton => _isNl ? 'Nieuw examen' : 'Nouvel examen';

  String get backButton => _isNl ? 'Terug' : 'Retour';

  String get examRulesCardTitle => _isNl
      ? 'Officiële examenregels (Categorie B)'
      : 'Règles officielles (Catégorie B)';

  String get reviewMajorPenaltyChip =>
      _isNl ? 'Zware overtreding -5' : 'Faute grave -5';

  String get reviewMajorInfoChip => _isNl ? 'Zware overtreding' : 'Faute grave';

  String get reviewStandardPenaltyChip => '-1';

  String get reviewCorrectChip => _isNl ? 'Juist' : 'Correct';

  String get noMatchingReviewItems =>
      _isNl ? 'Geen vragen in dit filter.' : 'Aucune question dans ce filtre.';

  // --- Progress, History, Reset & About/Support ---

  String get progressScreenTitle =>
      _isNl ? 'Voortgang & Geschiedenis' : 'Progression & Historique';

  String get overallStatsTitle =>
      _isNl ? 'Algemene statistieken' : 'Statistiques globales';

  String get rankLadderTitle =>
      _isNl ? 'Rangenladder (6 niveaus)' : 'Échelle des rangs (6 niveaux)';

  String get currentRankBadge => _isNl ? 'Huidige rang' : 'Rang actuel';

  String get topicMasteryTitle =>
      _isNl ? 'Beheersing per thema' : 'Maîtrise par thème';

  String get examHistoryTitle =>
      _isNl ? 'Geschiedenis van proefexamens' : 'Historique des examens blancs';

  String get examHistoryEmpty => _isNl
      ? 'Leg je eerste proefexamen van 50 vragen af om je scores hier te volgen.'
      : 'Passez votre premier examen blanc de 50 questions pour suivre vos scores ici.';

  String examHistoryRowSubtitle(int majorCount, int standardCount) => _isNl
      ? 'Zware overtredingen: $majorCount • Fouten: $standardCount'
      : 'Fautes graves : $majorCount • Erreurs : $standardCount';

  String get resetProgressButton =>
      _isNl ? 'Voortgang wissen' : 'Réinitialiser la progression';

  String get resetConfirmFirstTitle =>
      _isNl ? 'Je statistieken wissen?' : 'Réinitialiser vos statistiques ?';

  String get resetConfirmFirstMessage => _isNl
      ? 'Dit wist je XP, je reeks, je beheerste kaarten en je examengeschiedenis.'
      : 'Cela effacera vos XP, votre série, vos cartes maîtrisées et votre historique d’examens.';

  String get resetConfirmFirstAction => _isNl ? 'Doorgaan' : 'Continuer';

  String get resetConfirmSecondTitle =>
      _isNl ? 'Definitieve bevestiging' : 'Confirmation définitive';

  String get resetConfirmSecondMessage => _isNl
      ? 'Deze actie is onomkeerbaar. Wil je echt helemaal opnieuw beginnen?'
      : 'Cette action est irréversible. Voulez-vous vraiment repartir à zéro ?';

  String get resetConfirmSecondAction =>
      _isNl ? 'Alles wissen' : 'Tout effacer';

  String get cancelAction => _isNl ? 'Annuleren' : 'Annuler';

  String get aboutSectionTitle =>
      _isNl ? 'Over & Wettelijke basis' : 'À propos & Base légale';

  String rulesetBadgeLabel(String version) =>
      _isNl ? 'Actieve wegcode: $version' : 'Code de la route actif : $version';

  String get legalBaselineNote => _isNl
      ? 'Gebaseerd op de Belgische Wegcode (KB 1 dec. 1975 geconsolideerd 2023–2026) en de actieve gewestelijke regels in Brussel, Wallonië en Vlaanderen.'
      : 'Basé sur le Code de la route belge (AR 1 déc. 1975 consolidé 2023–2026) et les règles régionales actives à Bruxelles, en Wallonie et en Flandre.';

  String get supportCardTitle =>
      _isNl ? 'Steun het project' : 'Soutenir le projet';

  String get supportCardMessage => _isNl
      ? 'CodeRoute BE is 100% gratis, offline en reclamevrij. Helpt deze app je slagen voor je rijbewijs B, dan kan je de ontwikkelaar trakteren op een koffie!'
      : 'CodeRoute BE est 100 % gratuit, hors-ligne et sans publicité. Si l’application vous aide à décrocher votre permis B, vous pouvez offrir un café au développeur !';

  String get buyMeACoffeeButton => _isNl ? 'Koop een koffie' : 'Offrir un café';

  String get visualFallbackLabel =>
      _isNl ? 'Verkeersillustratie' : 'Illustration routière';

  // --- Theme & Appearance ---

  String get appearanceSectionTitle => _isNl ? 'Weergave' : 'Apparence';

  String get themeSystem => _isNl ? 'Systeem' : 'Système';

  String get themeLight => _isNl ? 'Licht' : 'Clair';

  String get themeDark => _isNl ? 'Donker' : 'Sombre';

  String get toggleThemeTooltip =>
      _isNl ? 'Thema wisselen' : 'Changer le thème';

  // --- UX Heuristics: Feedback, Guards, Accessibility & Desktop Hints ---

  String missedCardProgressNote(int consecutive, int target) => _isNl
      ? 'Herhaalkaart: $consecutive/$target juist'
      : 'Carte à revoir : $consecutive/$target réussies';

  String get missedCardGraduatedNote => _isNl
      ? 'Kaart onder de knie! Uit fouten verwijderd'
      : 'Carte maîtrisée ! Retirée des erreurs';

  String get exitFlashcardsDialogTitle =>
      _isNl ? 'Sessie verlaten?' : 'Quitter la série ?';

  String get exitFlashcardsDialogMessage => _isNl
      ? 'Je verdiende XP blijft bewaard, maar de rondebonus wordt niet toegekend.'
      : 'Votre XP déjà gagnée est sauvegardée, mais le bonus de fin de série ne sera pas attribué.';

  String get confirmExitFlashcardsButton => _isNl ? 'Verlaten' : 'Quitter';

  String get keyboardShortcutsHint => _isNl
      ? 'Sneltoetsen: 1–4 of A–D om te antwoorden • Enter om verder te gaan'
      : 'Raccourcis : 1–4 ou A–D pour répondre • Entrée pour continuer';

  String get examKeyboardHint => _isNl
      ? 'Sneltoetsen: 1–4 of A–D om te antwoorden'
      : 'Raccourcis : 1–4 ou A–D pour répondre';

  String get progressResetSnackBar =>
      _isNl ? 'Voortgang gereset.' : 'Progression réinitialisée.';

  String weakestTopicCallout(String topicName, int correct, int total) => _isNl
      ? 'Focus voor herhaling: $topicName ($correct/$total)'
      : 'Priorité de révision : $topicName ($correct/$total)';

  String get choiceSemanticSelected => _isNl ? 'geselecteerd' : 'sélectionné';

  String get choiceSemanticCorrect => _isNl ? 'juist' : 'correct';

  String get choiceSemanticWrong => _isNl ? 'fout' : 'incorrect';
}
