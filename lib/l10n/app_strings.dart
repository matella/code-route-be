import '../data/models/question.dart';
import '../data/sign_catalog.dart';

class AppStrings {
  const AppStrings._(this.locale);

  static const AppStrings _fr = AppStrings._(AppLocale.fr);
  static const AppStrings _nl = AppStrings._(AppLocale.nl);
  static const AppStrings _de = AppStrings._(AppLocale.de);

  static AppStrings of(AppLocale locale) => switch (locale) {
    AppLocale.nl => _nl,
    AppLocale.de => _de,
    AppLocale.fr => _fr,
  };

  static const String supportUrl = 'https://buymeacoffee.com/matella';
  static const String privacyPolicyUrl =
      'https://matella.github.io/code-route-be/privacy/';
  static const String officialSourceJustelUrl =
      'https://www.ejustice.just.fgov.be/eli/arrete/1975/12/01/1975120109/justel';
  static const String officialSourceSpfUrl = 'https://mobilit.belgium.be/';
  static const String officialSourceBrusselsUrl =
      'https://mobilite-mobiliteit.brussels/';
  static const String officialSourceFlandersUrl =
      'https://www.vlaanderen.be/rijbewijs-b';
  static const String officialSourceWalloniaUrl =
      'https://mobilite.wallonie.be/';
  static const String activeRulesetVersion = Question.defaultRulesetVersion;

  static const String appVersion = String.fromEnvironment(
    'APP_VERSION',
    defaultValue: '1.0.4',
  );

  static const String appBuildNumber = String.fromEnvironment(
    'APP_BUILD',
    defaultValue: '6',
  );

  static String get appVersionLabel =>
      appBuildNumber.isEmpty ? 'v$appVersion' : 'v$appVersion ($appBuildNumber)';

  static const List<LocalizedText> bilingualRankTitles = <LocalizedText>[
    LocalizedText(
      fr: 'Piéton Curieux',
      nl: 'Nieuwsgierige Voetganger',
      de: 'Neugieriger Fußgänger',
    ),
    LocalizedText(
      fr: 'Apprenti Conducteur',
      nl: 'Leerling-Bestuurder',
      de: 'Fahrschüler',
    ),
    LocalizedText(
      fr: 'Pilote Urbain',
      nl: 'Stadsbestuurder',
      de: 'Stadtfahrer',
    ),
    LocalizedText(
      fr: 'As de la Priorité',
      nl: 'Voorrangskampioen',
      de: 'Vorrangprofi',
    ),
    LocalizedText(
      fr: 'Maître des Trois Régions',
      nl: 'Meester van de Drie Gewesten',
      de: 'Meister der drei Regionen',
    ),
    LocalizedText(
      fr: 'Permis en Poche',
      nl: 'Rijbewijs op Zak',
      de: 'Führerschein sicher',
    ),
  ];

  final AppLocale locale;

  T _t<T>({required T fr, required T nl, required T de}) => switch (locale) {
    AppLocale.nl => nl,
    AppLocale.de => de,
    AppLocale.fr => fr,
  };

  // --- App & Navigation ---

  String get appName => 'Code de la Route Belgique';

  String get appTagline => _t(
    fr: 'Permis théorique B • Belgique',
    nl: 'Theoretisch rijbewijs B • België',
    de: 'Theoretischer Führerschein B • Belgien',
  );

  String get sidebarTagline => _t(
    fr: 'Permis B • Belgique',
    nl: 'Rijbewijs B • België',
    de: 'Führerschein B • Belgien',
  );

  String get flashcardsTopicsChip =>
      _t(fr: '8 thèmes', nl: '8 thema’s', de: '8 Themen');

  String get navHome => _t(fr: 'Accueil', nl: 'Home', de: 'Start');

  String get navFlashcards =>
      _t(fr: 'Flashcards', nl: 'Flashcards', de: 'Lernkarten');

  String get navExam => _t(fr: 'Examen', nl: 'Examen', de: 'Prüfung');

  String get navProgress =>
      _t(fr: 'Progrès', nl: 'Voortgang', de: 'Fortschritt');

  String get navGuide => _t(fr: 'Mémo', nl: 'Gids', de: 'Memo');

  String get languageToggleTooltip => _t(
    fr: 'Changer de langue (FR / NL / DE)',
    nl: 'Taal wijzigen (FR / NL / DE)',
    de: 'Sprache wechseln (FR / NL / DE)',
  );

  String get soundEnabledTooltip => _t(
    fr: 'Son et vibrations activés',
    nl: 'Geluid en trillingen aan',
    de: 'Ton und Vibration an',
  );

  String get soundDisabledTooltip => _t(
    fr: 'Son et vibrations désactivés',
    nl: 'Geluid en trillingen uit',
    de: 'Ton und Vibration aus',
  );

  // --- Topics, Regions & Ranks ---

  String topicTitle(TopicId topic) {
    return switch (topic) {
      TopicId.speedRegions => _t(
        fr: 'Vitesses & Régions',
        nl: 'Snelheid & Gewesten',
        de: 'Tempo & Regionen',
      ),
      TopicId.roadSigns => _t(
        fr: 'Signalisation routière',
        nl: 'Verkeersborden',
        de: 'Verkehrszeichen',
      ),
      TopicId.signalsAgents => _t(
        fr: 'Signaux, Feux & Agents',
        nl: 'Lichten, Tekens & Bevoegde personen',
        de: 'Ampeln, Zeichen & Polizei',
      ),
      TopicId.priority => _t(
        fr: 'Priorité & Carrefours',
        nl: 'Voorrang & Kruispunten',
        de: 'Vorrang & Kreuzungen',
      ),
      TopicId.parking => _t(
        fr: 'Arrêt & Stationnement',
        nl: 'Stilstaan & Parkeren',
        de: 'Halten & Parken',
      ),
      TopicId.maneuversMotorway => _t(
        fr: 'Position, Dépassement & Autoroutes',
        nl: 'Plaats op de weg, Inhalen & Autosnelwegen',
        de: 'Überholen & Autobahn',
      ),
      TopicId.safetyInfractions => _t(
        fr: 'Sécurité, Usagers & Fautes graves',
        nl: 'Veiligheid, Weggebruikers & Zware overtredingen',
        de: 'Sicherheit & Schwere Verstöße',
      ),
      TopicId.vehicleDocs => _t(
        fr: 'Véhicule, Documents & Éco-conduite',
        nl: 'Voertuig, Documenten & Ecodriving',
        de: 'Fahrzeug, Papiere & Eco-Driving',
      ),
    };
  }

  String topicDescription(TopicId topic) {
    return switch (topic) {
      TopicId.speedRegions => _t(
        fr: 'Bruxelles (30/70), Flandre (50/70), Wallonie (50/90) et zones spéciales.',
        nl: 'Brussel (30/70), Vlaanderen (50/70), Wallonië (50/90) en speciale zones.',
        de: 'Brüssel (30/70), Flandern (50/70), Wallonien (50/90) und Sonderzonen.',
      ),
      TopicId.roadSigns => _t(
        fr: 'Signaux A à F et panneaux additionnels (danger, priorité, interdiction).',
        nl: 'Borden A t.e.m. F en onderborden (gevaar, voorrang, verbod, parkeren).',
        de: 'Zeichen A bis F und Zusatzschilder (Gefahr, Vorrang, Verbot, Parken).',
      ),
      TopicId.signalsAgents => _t(
        fr: 'Hiérarchie des règles, injonctions des agents, feux lumineux et marques routières.',
        nl: 'Hiërarchie van verkeersregels, bevelen van agenten, verkeerslichten en wegmarkeringen.',
        de: 'Rangfolge der Regeln, Weisungen der Polizei, Ampeln und Fahrbahnmarkierungen.',
      ),
      TopicId.priority => _t(
        fr: 'Priorité de droite, ronds-points, trams, usagers faibles et sorties privées.',
        nl: 'Voorrang van rechts, rotondes, trams, zwakke weggebruikers en uitritten.',
        de: 'Rechtsvorrang, Kreisverkehr, Straßenbahn, schwache Verkehrsteilnehmer und Ausfahrten.',
      ),
      TopicId.parking => _t(
        fr: 'Arrêt vs stationnement, distances (5 m/15 m/20 m), ligne jaune et disque bleu.',
        nl: 'Verschil stilstaan en parkeren, afstanden (5 m/15 m/20 m), gele streep en parkeerschijf.',
        de: 'Halten vs. Parken, Abstände (5 m/15 m/20 m), gelbe Linie und Parkscheibe.',
      ),
      TopicId.maneuversMotorway => _t(
        fr: 'Interdictions de dépasser, tirette, couloir de secours, tunnels et autoroutes.',
        nl: 'Inhaalverboden, ritsen, reddingsstrook, tunnels en regels op de autosnelweg.',
        de: 'Überholverbote, Reißverschluss, Rettungsgasse, Tunnel und Autobahnregeln.',
      ),
      TopicId.safetyInfractions => _t(
        fr: 'Alcool (0,5‰), GSM au volant, ceinture, distances d’arrêt et infractions 3e/4e degré.',
        nl: 'Alcohol (0,5‰), gsm achter het stuur, gordel, remafstand en 3e/4e graad overtredingen.',
        de: 'Alkohol (0,5 ‰), Handy am Steuer, Gurt, Anhalteweg und Verstöße 3./4. Grades.',
      ),
      TopicId.vehicleDocs => _t(
        fr: 'Documents de bord, équipements obligatoires, pneus (1,6 mm), chargement et LEZ.',
        nl: 'Boorddocumenten, verplichte uitrusting, bandenprofiel (1,6 mm), lading en LEZ.',
        de: 'Bordpapiere, Pflichtausrüstung, Reifenprofil (1,6 mm), Ladung und Umweltzone (LEZ).',
      ),
    };
  }

  String regionLabel(RegionCode region) {
    return switch (region) {
      RegionCode.all => _t(fr: 'Belgique', nl: 'België', de: 'Belgien'),
      RegionCode.brussels => _t(fr: 'Bruxelles', nl: 'Brussel', de: 'Brüssel'),
      RegionCode.wallonia => _t(
        fr: 'Wallonie',
        nl: 'Wallonië',
        de: 'Wallonien',
      ),
      RegionCode.flanders => _t(
        fr: 'Flandre',
        nl: 'Vlaanderen',
        de: 'Flandern',
      ),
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

  String levelBadge(int level) =>
      _t(fr: 'Niv. $level', nl: 'Niv. $level', de: 'Stufe $level');

  String xpToNextRank(int remainingXp) => _t(
    fr: '$remainingXp XP avant le prochain rang',
    nl: '$remainingXp XP tot volgende rang',
    de: '$remainingXp XP bis zum nächsten Rang',
  );

  String get maxRankReached => _t(
    fr: 'Rang maximum atteint !',
    nl: 'Maximale rang bereikt!',
    de: 'Höchster Rang erreicht!',
  );

  String streakDays(int days) => _t(
    fr: days == 1 ? 'Série : 1 jour' : 'Série : $days jours',
    nl: days == 1 ? 'Reeks: 1 dag' : 'Reeks: $days dagen',
    de: days == 1 ? 'Serie: 1 Tag' : 'Serie: $days Tage',
  );

  String bestStreakDays(int days) => _t(
    fr: days == 1 ? 'Record : 1 jour' : 'Record : $days jours',
    nl: days == 1 ? 'Record: 1 dag' : 'Record: $days dagen',
    de: days == 1 ? 'Rekord: 1 Tag' : 'Rekord: $days Tage',
  );

  String masteryPercent(int percent) => _t(
    fr: 'Maîtrise : $percent%',
    nl: 'Beheersing: $percent%',
    de: 'Beherrschung: $percent%',
  );

  String masteredRatio(int mastered, int total) => _t(
    fr: '$mastered / $total maîtrisées',
    nl: '$mastered / $total beheerst',
    de: '$mastered / $total gemeistert',
  );

  // --- Home Hub ---

  String get homeFlashcardsTitle => _t(
    fr: 'Flashcards Mini-Jeu',
    nl: 'Flashcards Minigame',
    de: 'Lernkarten-Minispiel',
  );

  String get homeFlashcardsSubtitle => _t(
    fr: 'Sprints à 4 choix • Combos, XP & explications immédiates',
    nl: 'Sprints met 4 keuzes • Combo’s, XP & directe uitleg',
    de: 'Sprints mit 4 Optionen • Kombos, XP & direkte Erklärung',
  );

  String get playQuickMixButton =>
      _t(fr: 'Sprint Mix (10)', nl: 'Snelle Mix (10)', de: 'Schnell-Mix (10)');

  String get pickTopicButton =>
      _t(fr: 'Choisir un thème', nl: 'Kies een thema', de: 'Thema wählen');

  String get homeExamTitle => _t(
    fr: 'Examen Blanc (50 questions)',
    nl: 'Proefexamen (50 vragen)',
    de: 'Probeprüfung (50 Fragen)',
  );

  String get homeExamSubtitle => _t(
    fr: '15 s/question • 41/50 requis • Faute grave -5',
    nl: '15 s/vraag • 41/50 nodig • Zware fout -5',
    de: '15 s/Frage • 41/50 nötig • Schwerer Verstoß -5',
  );

  String get startExamButton =>
      _t(fr: 'Lancer l’examen', nl: 'Start examen', de: 'Prüfung starten');

  String lastExamSummary(int score, bool passed) {
    final badge = passed ? examPassedBadge : examFailedBadge;
    return _t(
      fr: 'Dernier : $score/50 ($badge)',
      nl: 'Laatste: $score/50 ($badge)',
      de: 'Letzte: $score/50 ($badge)',
    );
  }

  String get noExamYet => _t(
    fr: 'Aucun examen blanc terminé',
    nl: 'Nog geen proefexamen afgelegd',
    de: 'Noch keine Probeprüfung beendet',
  );

  String reviewMissedBannerTitle(int count) => _t(
    fr: 'Réviser mes erreurs ($count à revoir)',
    nl: 'Fouten herhalen ($count te oefenen)',
    de: 'Fehler wiederholen ($count offen)',
  );

  String get reviewMissedBannerSubtitle => _t(
    fr: '2 bonnes réponses d’affilée pour valider une carte',
    nl: '2 juiste antwoorden op rij om een kaart te beheersen',
    de: '2 richtige Antworten in Folge meistern eine Karte',
  );

  // --- Flashcards Hub, Gameplay & Summary ---

  String get flashcardsHubTitle => _t(
    fr: 'Entraînement Flashcards',
    nl: 'Flashcards Training',
    de: 'Lernkarten-Training',
  );

  String get quickMixDeckTitle => _t(
    fr: 'Mix Rapide (10 cartes)',
    nl: 'Snelle Mix (10 kaarten)',
    de: 'Schnell-Mix (10 Karten)',
  );

  String get quickMixDeckSubtitle => _t(
    fr: 'Questions variées sur les 3 régions et vos points faibles',
    nl: 'Gevarieerde vragen over de 3 gewesten en je werkpunten',
    de: 'Gemischte Fragen zu den 3 Regionen und deinen Schwächen',
  );

  String missedDeckTitle(int count) => _t(
    fr: 'Révision des erreurs ($count)',
    nl: 'Fouten oefenen ($count)',
    de: 'Fehler üben ($count)',
  );

  String get missedDeckEmpty => _t(
    fr: 'Aucune erreur en attente — bravo !',
    nl: 'Geen openstaande fouten — goed bezig!',
    de: 'Keine offenen Fehler — weiter so!',
  );

  String get topicsSectionTitle => _t(
    fr: 'Thèmes officiels (Catégorie B)',
    nl: 'Officiële thema’s (Categorie B)',
    de: 'Offizielle Themen (Klasse B)',
  );

  String get sprint10Button => 'Sprint 10';

  String get fullDeckModeLabel =>
      _t(fr: 'Complet', nl: 'Volledig', de: 'Komplett');

  String fullDeckButton(int count) =>
      _t(fr: 'Tout ($count)', nl: 'Alles ($count)', de: 'Alle ($count)');

  String cardCounter(int current, int total) => '$current / $total';

  String comboMultiplierBadge(double multiplier) {
    final formatted = multiplier == multiplier.roundToDouble()
        ? multiplier.toInt().toString()
        : multiplier.toStringAsFixed(1);
    return 'x$formatted';
  }

  String get correctAnswerHeading =>
      _t(fr: 'Bonne réponse !', nl: 'Juist antwoord!', de: 'Richtige Antwort!');

  String get wrongAnswerHeading =>
      _t(fr: 'Mauvaise réponse', nl: 'Fout antwoord', de: 'Falsche Antwort');

  String get addedToMissedNote => _t(
    fr: 'Ajoutée aux erreurs à revoir',
    nl: 'Toegevoegd aan te oefenen fouten',
    de: 'Zu den offenen Fehlern hinzugefügt',
  );

  String get closeFlashcardsTooltip =>
      _t(fr: 'Quitter la série', nl: 'Reeks sluiten', de: 'Runde beenden');

  String get majorInfractionBadge => _t(
    fr: 'Faute grave (-5 à l’examen)',
    nl: 'Zware overtreding (-5 op examen)',
    de: 'Schwerer Verstoß (-5 in der Prüfung)',
  );

  String ruleReferenceLabel(String ref) =>
      _t(fr: 'Réf. : $ref', nl: 'Ref.: $ref', de: 'Ref.: $ref');

  String get nextQuestionButton =>
      _t(fr: 'Suivant', nl: 'Volgende', de: 'Weiter');

  String get viewRoundSummaryButton =>
      _t(fr: 'Voir le bilan', nl: 'Bekijk resultaat', de: 'Ergebnis ansehen');

  String get roundSummaryTitle =>
      _t(fr: 'Bilan de la série', nl: 'Resultaat van de reeks', de: 'Rundenfazit');

  String get accuracyLabel =>
      _t(fr: 'Précision', nl: 'Nauwkeurigheid', de: 'Trefferquote');

  String get xpEarnedLabel =>
      _t(fr: 'XP gagnés', nl: 'Verdiende XP', de: 'Verdiente XP');

  String roundCompletionBonusLabel(int bonusXp) => _t(
    fr: 'Bonus de série : +$bonusXp XP',
    nl: 'Reeksbonus: +$bonusXp XP',
    de: 'Rundenbonus: +$bonusXp XP',
  );

  String get perfectRoundBadge => _t(
    fr: 'Sans faute ! Bonus parfait',
    nl: 'Foutloze reeks! Perfecte bonus',
    de: 'Fehlerfrei! Perfekter Bonus',
  );

  String get maxComboLabel =>
      _t(fr: 'Meilleur combo', nl: 'Beste combo', de: 'Beste Kombo');

  String rankUpCelebration(String newRankTitle) => _t(
    fr: 'Nouveau rang débloqué : $newRankTitle !',
    nl: 'Nieuwe rang vrijgespeeld: $newRankTitle!',
    de: 'Neuer Rang freigeschaltet: $newRankTitle!',
  );

  String drillMissedCardsButton(int count) => _t(
    fr: 'Travailler mes erreurs ($count)',
    nl: 'Oefen mijn fouten ($count)',
    de: 'Meine Fehler üben ($count)',
  );

  String get playAgainButton =>
      _t(fr: 'Rejouer', nl: 'Opnieuw spelen', de: 'Nochmal spielen');

  String get backToDecksButton =>
      _t(fr: 'Retour aux thèmes', nl: 'Terug naar thema’s', de: 'Zu den Themen');

  // --- 50-Question Exam Intro, HUD & Results ---

  String get examIntroTitle => _t(
    fr: 'Examen Théorique Blanc — Permis B',
    nl: 'Theoretisch Proefexamen — Rijbewijs B',
    de: 'Theoretische Probeprüfung — Klasse B',
  );

  String get examIntroSubtitle => _t(
    fr: 'Conditions officielles belges (Bruxelles, Wallonie, Flandre)',
    nl: 'Officiële Belgische voorwaarden (Brussel, Wallonië, Vlaanderen)',
    de: 'Offizielle belgische Regeln (Brüssel, Wallonien, Flandern)',
  );

  String get examRule50Questions => _t(
    fr: '50 questions uniques couvrant les 8 thèmes et les 3 régions.',
    nl: '50 unieke vragen over alle 8 thema’s en de 3 gewesten.',
    de: '50 verschiedene Fragen zu allen 8 Themen und den 3 Regionen.',
  );

  String get examRule15Seconds => _t(
    fr: '15 secondes maximum par question.',
    nl: 'Maximaal 15 seconden per vraag.',
    de: 'Maximal 15 Sekunden pro Frage.',
  );

  String get examRulePenalties => _t(
    fr: 'Départ à 50/50 : erreur standard ou temps écoulé = -1 pt, faute grave = -5 pts.',
    nl: 'Start op 50/50: gewone fout of tijd op = -1 pt, zware overtreding = -5 ptn.',
    de: 'Start bei 50/50: normaler Fehler oder Zeit abgelaufen = -1 Pkt., schwerer Verstoß = -5 Pkt.',
  );

  String get examRulePassMark => _t(
    fr: 'Réussite à partir de 41/50 (2 fautes graves = échec à 40/50).',
    nl: 'Geslaagd vanaf 41/50 (2 zware overtredingen = gezakt met 40/50).',
    de: 'Bestanden ab 41/50 (2 schwere Verstöße = durchgefallen mit 40/50).',
  );

  String get examRuleNoMidExamReveal => _t(
    fr: 'Aucune correction ni indication de faute grave pendant l’épreuve.',
    nl: 'Geen verbetering of aanduiding van zware overtredingen tijdens het examen.',
    de: 'Keine Korrektur oder Warnung zu schweren Verstößen während der Prüfung.',
  );

  String examQuestionCounter(int current, int total) => _t(
    fr: 'Question $current / $total',
    nl: 'Vraag $current / $total',
    de: 'Frage $current / $total',
  );

  String secondsRemaining(int seconds) => '${seconds}s';

  String get timeExpiredNotice =>
      _t(fr: 'Temps écoulé', nl: 'Tijd op', de: 'Zeit abgelaufen');

  String get exitExamDialogTitle => _t(
    fr: 'Quitter l’examen en cours ?',
    nl: 'Huidig examen verlaten?',
    de: 'Laufende Prüfung abbrechen?',
  );

  String get exitExamDialogMessage => _t(
    fr: 'Votre progression sur cet examen blanc de 50 questions sera perdue.',
    nl: 'Je voortgang in dit proefexamen van 50 vragen gaat verloren.',
    de: 'Dein Fortschritt in dieser Probeprüfung geht verloren.',
  );

  String get keepPlayingButton =>
      _t(fr: 'Continuer', nl: 'Verdergaan', de: 'Weitermachen');

  String get confirmExitExamButton => _t(
    fr: 'Quitter l’examen',
    nl: 'Examen verlaten',
    de: 'Prüfung abbrechen',
  );

  String get examPassedHero =>
      _t(fr: 'RÉUSSI', nl: 'GESLAAGD', de: 'BESTANDEN');

  String get examFailedHero =>
      _t(fr: 'ÉCHOUÉ', nl: 'GEZAKT', de: 'DURCHGEFALLEN');

  String get examPassedBadge =>
      _t(fr: 'Réussi', nl: 'Geslaagd', de: 'Bestanden');

  String get examFailedBadge =>
      _t(fr: 'Échoué', nl: 'Gezakt', de: 'Durchgefallen');

  String get examPassThresholdLabel => _t(
    fr: 'Seuil officiel : 41 / 50',
    nl: 'Officiële slaaggrens: 41 / 50',
    de: 'Bestehensgrenze: 41 / 50',
  );

  String get correctCountLabel =>
      _t(fr: 'Correctes', nl: 'Juist', de: 'Richtig');

  String get standardMistakesLabel =>
      _t(fr: 'Erreurs (-1)', nl: 'Fouten (-1)', de: 'Fehler (-1)');

  String get majorInfractionsLabel => _t(
    fr: 'Fautes graves (-5)',
    nl: 'Zware overtredingen (-5)',
    de: 'Schwere Verstöße (-5)',
  );

  String get timeoutsCountLabel =>
      _t(fr: 'Temps écoulé', nl: 'Tijd op', de: 'Zeit um');

  String get breakdownByTopicTitle => _t(
    fr: 'Résultats par thème',
    nl: 'Resultaat per thema',
    de: 'Ergebnis pro Thema',
  );

  String get breakdownByRegionTitle => _t(
    fr: 'Résultats par région',
    nl: 'Resultaat per gewest',
    de: 'Ergebnis pro Region',
  );

  String get examReviewTitle => _t(
    fr: 'Correction détaillée',
    nl: 'Gedetailleerde verbetering',
    de: 'Detaillierte Auswertung',
  );

  String get filterMistakes => _t(fr: 'Erreurs', nl: 'Fouten', de: 'Fehler');

  String get filterMajorInfractions => _t(
    fr: 'Fautes graves',
    nl: 'Zware overtredingen',
    de: 'Schwere Verstöße',
  );

  String get filterAllQuestions => _t(fr: 'Toutes', nl: 'Alle', de: 'Alle');

  String get yourAnswerLabel =>
      _t(fr: 'Votre réponse', nl: 'Jouw antwoord', de: 'Deine Antwort');

  String get unansweredTimeoutLabel => _t(
    fr: 'Aucune réponse (temps écoulé)',
    nl: 'Geen antwoord (tijd op)',
    de: 'Keine Antwort (Zeit abgelaufen)',
  );

  String get correctAnswerLabel =>
      _t(fr: 'Bonne réponse', nl: 'Juist antwoord', de: 'Richtige Antwort');

  String get practiceMistakesInFlashcardsButton => _t(
    fr: 'Réviser mes erreurs en Flashcards',
    nl: 'Oefen mijn fouten in Flashcards',
    de: 'Fehler als Lernkarten üben',
  );

  String get newExamButton =>
      _t(fr: 'Nouvel examen', nl: 'Nieuw examen', de: 'Neue Prüfung');

  String get backButton => _t(fr: 'Retour', nl: 'Terug', de: 'Zurück');

  String get examRulesCardTitle => _t(
    fr: 'Règles officielles (Catégorie B)',
    nl: 'Officiële examenregels (Categorie B)',
    de: 'Offizielle Prüfungsregeln (Klasse B)',
  );

  String get reviewMajorPenaltyChip => _t(
    fr: 'Faute grave -5',
    nl: 'Zware overtreding -5',
    de: 'Schwerer Verstoß -5',
  );

  String get reviewMajorInfoChip => _t(
    fr: 'Faute grave',
    nl: 'Zware overtreding',
    de: 'Schwerer Verstoß',
  );

  String get reviewStandardPenaltyChip => '-1';

  String get reviewCorrectChip => _t(fr: 'Correct', nl: 'Juist', de: 'Richtig');

  String get noMatchingReviewItems => _t(
    fr: 'Aucune question dans ce filtre.',
    nl: 'Geen vragen in dit filter.',
    de: 'Keine Fragen in diesem Filter.',
  );

  // --- Progress, History, Reset & About/Support ---

  String get progressScreenTitle => _t(
    fr: 'Progression & Historique',
    nl: 'Voortgang & Geschiedenis',
    de: 'Fortschritt & Verlauf',
  );

  String get overallStatsTitle => _t(
    fr: 'Statistiques globales',
    nl: 'Algemene statistieken',
    de: 'Gesamtstatistik',
  );

  String get rankLadderTitle => _t(
    fr: 'Échelle des rangs (6 niveaux)',
    nl: 'Rangenladder (6 niveaus)',
    de: 'Rangleiter (6 Stufen)',
  );

  String get currentRankBadge =>
      _t(fr: 'Rang actuel', nl: 'Huidige rang', de: 'Aktueller Rang');

  String get topicMasteryTitle => _t(
    fr: 'Maîtrise par thème',
    nl: 'Beheersing per thema',
    de: 'Beherrschung pro Thema',
  );

  String get examHistoryTitle => _t(
    fr: 'Historique des examens blancs',
    nl: 'Geschiedenis van proefexamens',
    de: 'Verlauf der Probeprüfungen',
  );

  String get examHistoryEmpty => _t(
    fr: 'Passez votre premier examen blanc de 50 questions pour suivre vos scores ici.',
    nl: 'Leg je eerste proefexamen van 50 vragen af om je scores hier te volgen.',
    de: 'Starte deine erste Probeprüfung (50 Fragen), um hier deine Ergebnisse zu sehen.',
  );

  String examHistoryRowSubtitle(int majorCount, int standardCount) => _t(
    fr: 'Fautes graves : $majorCount • Erreurs : $standardCount',
    nl: 'Zware overtredingen: $majorCount • Fouten: $standardCount',
    de: 'Schwere Verstöße: $majorCount • Fehler: $standardCount',
  );

  String get resetProgressButton => _t(
    fr: 'Réinitialiser la progression',
    nl: 'Voortgang wissen',
    de: 'Fortschritt zurücksetzen',
  );

  String get resetConfirmFirstTitle => _t(
    fr: 'Réinitialiser vos statistiques ?',
    nl: 'Je statistieken wissen?',
    de: 'Statistiken wirklich löschen?',
  );

  String get resetConfirmFirstMessage => _t(
    fr: 'Cela effacera vos XP, votre série, vos cartes maîtrisées et votre historique d’examens.',
    nl: 'Dit wist je XP, je reeks, je beheerste kaarten en je examengeschiedenis.',
    de: 'Dabei werden XP, Serie, gemeisterte Karten und Prüfungsverlauf gelöscht.',
  );

  String get resetConfirmFirstAction =>
      _t(fr: 'Continuer', nl: 'Doorgaan', de: 'Weiter');

  String get resetConfirmSecondTitle => _t(
    fr: 'Confirmation définitive',
    nl: 'Definitieve bevestiging',
    de: 'Endgültige Bestätigung',
  );

  String get resetConfirmSecondMessage => _t(
    fr: 'Cette action est irréversible. Voulez-vous vraiment repartir à zéro ?',
    nl: 'Deze actie is onomkeerbaar. Wil je echt helemaal opnieuw beginnen?',
    de: 'Dies kann nicht rückgängig gemacht werden. Wirklich neu starten?',
  );

  String get resetConfirmSecondAction =>
      _t(fr: 'Tout effacer', nl: 'Alles wissen', de: 'Alles löschen');

  String get cancelAction =>
      _t(fr: 'Annuler', nl: 'Annuleren', de: 'Abbrechen');

  String get aboutSectionTitle => _t(
    fr: 'À propos & Base légale',
    nl: 'Over & Wettelijke basis',
    de: 'Info & Rechtsgrundlage',
  );

  String rulesetBadgeLabel(String version) => _t(
    fr: 'Code de la route actif : $version',
    nl: 'Actieve wegcode: $version',
    de: 'Aktive Straßenverkehrsordnung: $version',
  );

  String appVersionBadgeLabel(String version) => _t(
    fr: 'Version $version',
    nl: 'Versie $version',
    de: 'Version $version',
  );

  String get legalBaselineNote => _t(
    fr: 'Code de la Route Belgique est une application pédagogique indépendante et ne représente aucune entité gouvernementale. Contenu basé sur le Code de la route belge (AR 1 déc. 1975 consolidé 2023–2026) et les règles régionales actives à Bruxelles, en Wallonie et en Flandre.',
    nl: 'Code de la Route Belgique is een onafhankelijke educatieve app en vertegenwoordigt geen enkele overheidsinstantie. Inhoud gebaseerd op de Belgische Wegcode (KB 1 dec. 1975 geconsolideerd 2023–2026) en de actieve gewestelijke regels in Brussel, Wallonië en Vlaanderen.',
    de: 'Code de la Route Belgique ist eine unabhängige Lern-App und vertritt keine staatliche Stelle oder Behörde. Inhalte basierend auf der belgischen Straßenverkehrsordnung (KE 1. Dez. 1975, konsolidiert 2023–2026) und den regionalen Regeln in Brüssel, Wallonien und Flandern.',
  );

  String get officialSourcesTitle => _t(
    fr: 'Sources gouvernementales officielles',
    nl: 'Officiële overheidsbronnen',
    de: 'Offizielle behördliche Quellen',
  );

  String get officialSourcesDisclaimer => _t(
    fr: 'Consultez les textes officiels directement auprès des autorités belges compétentes. Code de la Route Belgique n’est affilié à aucun organisme public.',
    nl: 'Raadpleeg de officiële teksten rechtstreeks bij de bevoegde Belgische overheden. Code de la Route Belgique is niet verbonden aan enige overheidsinstantie.',
    de: 'Prüfen Sie die offiziellen Texte direkt bei den zuständigen belgischen Behörden. Code de la Route Belgique ist mit keiner Behörde verbunden.',
  );

  String get officialSourceJustelTitle => _t(
    fr: 'Moniteur belge / Justel (AR 01/12/1975)',
    nl: 'Belgisch Staatsblad / Justel (KB 01/12/1975)',
    de: 'Belgisches Staatsblatt / Justel (KE 01.12.1975)',
  );

  String get officialSourceSpfTitle => _t(
    fr: 'SPF Mobilité et Transports',
    nl: 'FOD Mobiliteit en Vervoer',
    de: 'FÖD Mobilität und Transportwesen',
  );

  String get officialSourceBrusselsTitle => _t(
    fr: 'Bruxelles Mobilité',
    nl: 'Brussel Mobiliteit',
    de: 'Brüssel Mobilität',
  );

  String get officialSourceFlandersTitle => _t(
    fr: 'Vlaamse overheid (Rijbewijs B)',
    nl: 'Vlaamse overheid (Rijbewijs B)',
    de: 'Flämische Regierung (Führerschein B)',
  );

  String get officialSourceWalloniaTitle => _t(
    fr: 'SPW Mobilité (Wallonie)',
    nl: 'SPW Mobilité (Wallonië)',
    de: 'SPW Mobilité (Wallonien)',
  );

  String get supportCardTitle =>
      _t(fr: 'Soutenir le projet', nl: 'Steun het project', de: 'Projekt unterstützen');

  String get supportCardMessage => _t(
    fr: 'Code de la Route Belgique est 100 % gratuit, hors-ligne et sans publicité. Si l’application vous aide à décrocher votre permis B, vous pouvez offrir un café au développeur !',
    nl: 'Code de la Route Belgique is 100% gratis, offline en reclamevrij. Helpt deze app je slagen voor je rijbewijs B, dan kan je de ontwikkelaar trakteren op een koffie!',
    de: 'Code de la Route Belgique ist 100 % kostenlos, offline und werbefrei. Wenn dir die App beim Führerschein B hilft, spendiere dem Entwickler gern einen Kaffee!',
  );

  String get buyMeACoffeeButton =>
      _t(fr: 'Offrir un café', nl: 'Koop een koffie', de: 'Kaffee spendieren');

  String get visualFallbackLabel => _t(
    fr: 'Illustration routière',
    nl: 'Verkeersillustratie',
    de: 'Verkehrsgrafik',
  );

  // --- Theme & Appearance ---

  String get appearanceSectionTitle =>
      _t(fr: 'Apparence', nl: 'Weergave', de: 'Darstellung');

  String get themeSystem => _t(fr: 'Système', nl: 'Systeem', de: 'System');

  String get themeLight => _t(fr: 'Clair', nl: 'Licht', de: 'Hell');

  String get themeDark => _t(fr: 'Sombre', nl: 'Donker', de: 'Dunkel');

  String get toggleThemeTooltip =>
      _t(fr: 'Changer le thème', nl: 'Thema wisselen', de: 'Design wechseln');

  // --- UX Heuristics: Feedback, Guards, Accessibility & Desktop Hints ---

  String missedCardProgressNote(int consecutive, int target) => _t(
    fr: 'Carte à revoir : $consecutive/$target réussies',
    nl: 'Herhaalkaart: $consecutive/$target juist',
    de: 'Wiederholkarte: $consecutive/$target richtig',
  );

  String get missedCardGraduatedNote => _t(
    fr: 'Carte maîtrisée ! Retirée des erreurs',
    nl: 'Kaart onder de knie! Uit fouten verwijderd',
    de: 'Gemeistert! Aus den Fehlern entfernt',
  );

  String get exitFlashcardsDialogTitle => _t(
    fr: 'Quitter la série ?',
    nl: 'Sessie verlaten?',
    de: 'Runde abbrechen?',
  );

  String get exitFlashcardsDialogMessage => _t(
    fr: 'Votre XP déjà gagnée est sauvegardée, mais le bonus de fin de série ne sera pas attribué.',
    nl: 'Je verdiende XP blijft bewaard, maar de rondebonus wordt niet toegekend.',
    de: 'Deine bisherigen XP bleiben gespeichert, der Rundenbonus entfällt jedoch.',
  );

  String get confirmExitFlashcardsButton =>
      _t(fr: 'Quitter', nl: 'Verlaten', de: 'Beenden');

  String get keyboardShortcutsHint => _t(
    fr: 'Raccourcis : 1–4 ou A–D pour répondre • Entrée pour continuer',
    nl: 'Sneltoetsen: 1–4 of A–D om te antwoorden • Enter om verder te gaan',
    de: 'Tasten: 1–4 oder A–D zum Antworten • Enter für Weiter',
  );

  String get examKeyboardHint => _t(
    fr: 'Raccourcis : 1–4 ou A–D pour répondre',
    nl: 'Sneltoetsen: 1–4 of A–D om te antwoorden',
    de: 'Tasten: 1–4 oder A–D zum Antworten',
  );

  String get progressResetSnackBar => _t(
    fr: 'Progression réinitialisée.',
    nl: 'Voortgang gereset.',
    de: 'Fortschritt zurückgesetzt.',
  );

  String weakestTopicCallout(String topicName, int correct, int total) => _t(
    fr: 'Priorité de révision : $topicName ($correct/$total)',
    nl: 'Focus voor herhaling: $topicName ($correct/$total)',
    de: 'Übungsschwerpunkt: $topicName ($correct/$total)',
  );

  String get choiceSemanticSelected =>
      _t(fr: 'sélectionné', nl: 'geselecteerd', de: 'ausgewählt');

  String get choiceSemanticCorrect =>
      _t(fr: 'correct', nl: 'juist', de: 'richtig');

  String get choiceSemanticWrong =>
      _t(fr: 'incorrect', nl: 'fout', de: 'falsch');

  // --- Visual Guide & Quick Reference ---

  String get guideScreenTitle => _t(
    fr: 'Mémo & Signalisation',
    nl: 'Gids & Verkeersborden',
    de: 'Memo & Verkehrszeichen',
  );

  String get guideTabSigns =>
      _t(fr: 'Signaux', nl: 'Borden', de: 'Schilder');

  String get guideTabSpeeds =>
      _t(fr: 'Vitesses', nl: 'Snelheid', de: 'Tempo');

  String get guideTabDistances =>
      _t(fr: 'Distances', nl: 'Afstanden', de: 'Abstände');

  String get guideTabMajor =>
      _t(fr: 'Fautes graves', nl: 'Zware fouten', de: '−5 Verstöße');

  String get guideSearchHint => _t(
    fr: 'Rechercher (ex. B5, STOP, 30...)',
    nl: 'Zoeken (bv. B5, STOP, 30...)',
    de: 'Suchen (z. B. B5, STOP, 30...)',
  );

  String get guideCategoryAll => _t(fr: 'Tous', nl: 'Alle', de: 'Alle');

  String get guideNoSignsMatch => _t(
    fr: 'Aucun signal ne correspond à votre recherche.',
    nl: 'Geen verkeersbord gevonden voor deze zoekopdracht.',
    de: 'Kein Verkehrszeichen entspricht Ihrer Suche.',
  );

  String guideCategoryLabel(SignCategory category) {
    return switch (category) {
      SignCategory.danger => _t(fr: 'Danger', nl: 'Gevaar', de: 'Gefahr'),
      SignCategory.priority => _t(fr: 'Priorité', nl: 'Voorrang', de: 'Vorrang'),
      SignCategory.prohibition =>
        _t(fr: 'Interdiction', nl: 'Verbod', de: 'Verbot'),
      SignCategory.mandatory =>
        _t(fr: 'Obligation', nl: 'Gebod', de: 'Gebot'),
      SignCategory.parking =>
        _t(fr: 'Stationnement', nl: 'Parkeren', de: 'Parken'),
      SignCategory.indication =>
        _t(fr: 'Indication', nl: 'Aanwijzing', de: 'Hinweis'),
      SignCategory.subPanel =>
        _t(fr: 'Additionnel', nl: 'Onderbord', de: 'Zusatz'),
    };
  }

  String get guideSpeedTableNote => _t(
    fr: 'Rappel des limites par défaut : Bruxelles 30/70, Flandre 50/70, Wallonie 50/90.',
    nl: 'Standaardlimieten: Brussel 30/70, Vlaanderen 50/70, Wallonië 50/90.',
    de: 'Standardlimits: Brüssel 30/70, Flandern 50/70, Wallonien 50/90.',
  );

  String get guideStoppingDistancesTitle => _t(
    fr: 'Distances d’arrêt estimées',
    nl: 'Geschatte stopafstanden',
    de: 'Geschätzte Anhaltewege',
  );

  String get guideStoppingSpeedCol =>
      _t(fr: 'Vitesse', nl: 'Snelheid', de: 'Tempo');

  String get guideStoppingReactionCol =>
      _t(fr: 'Réaction (1 s)', nl: 'Reactie (1 s)', de: 'Reaktion (1 s)');

  String get guideStoppingBrakingCol =>
      _t(fr: 'Freinage sec', nl: 'Remweg droog', de: 'Bremsweg trocken');

  String get guideStoppingDryCol =>
      _t(fr: 'Arrêt sec', nl: 'Stopweg droog', de: 'Anhalteweg trocken');

  String get guideStoppingWetCol =>
      _t(fr: 'Arrêt mouillé', nl: 'Stopweg nat', de: 'Anhalteweg nass');

  String get guideMajorSectionTitle => _t(
    fr: 'Infractions du 3e et 4e degré (−5 pts)',
    nl: 'Overtredingen 3e en 4e graad (−5 ptn)',
    de: 'Verstöße 3. und 4. Grades (−5 Pkt.)',
  );

  String get guideTrapSectionTitle => _t(
    fr: 'Pièges fréquents (2e degré, −1)',
    nl: 'Veelgemaakte valkuilen (2e graad, −1)',
    de: 'Häufige Fallen (2. Grad, −1)',
  );

  String get drillMajorInfractionsButton => _t(
    fr: 'S’entraîner : Fautes graves (10)',
    nl: 'Oefen zware overtredingen (10)',
    de: 'Schwere Verstöße üben (10)',
  );

  String get closeAction =>
      _t(fr: 'Fermer', nl: 'Sluiten', de: 'Schließen');

  String get majorRiskShortBadge =>
      _t(fr: 'Faute grave (−5)', nl: 'Zware fout (−5)', de: '−5 Verstoß');

  String get standardTrapShortBadge =>
      _t(fr: '2e degré (−1)', nl: '2e graad (−1)', de: '2. Grad (−1)');

  // --- Bookmarks, Readiness, Daily Goal & Spaced Repetition ---

  String savedCardsTitle(int count) => _t(
    fr: 'Cartes enregistrées ($count)',
    nl: 'Opgeslagen kaarten ($count)',
    de: 'Gespeicherte Karten ($count)',
  );

  String get savedCardsEmpty => _t(
    fr: 'Aucune carte enregistrée pour le moment.',
    nl: 'Nog geen kaarten opgeslagen.',
    de: 'Noch keine Karten gespeichert.',
  );

  String get bookmarkTooltip => _t(
    fr: 'Enregistrer la question',
    nl: 'Vraag opslaan',
    de: 'Frage speichern',
  );

  String get bookmarkedTooltip => _t(
    fr: 'Retirer des favoris',
    nl: 'Verwijderen uit favorieten',
    de: 'Aus Favoriten entfernen',
  );

  String get readinessTitle => _t(
    fr: 'Prêt pour l’examen',
    nl: 'Klaar voor het examen',
    de: 'Prüfungsreife',
  );

  String get readinessReadyBadge =>
      _t(fr: 'Prêt !', nl: 'Klaar!', de: 'Bereit!');

  String get readinessInProgressBadge =>
      _t(fr: 'En progression', nl: 'In opbouw', de: 'Im Aufbau');

  String readinessSummary(int passes, int total, int masteryPct) => _t(
    fr: '$passes/$total réussis • $masteryPct % maîtrisé',
    nl: '$passes/$total geslaagd • $masteryPct% beheerst',
    de: '$passes/$total bestanden • $masteryPct % gemeistert',
  );

  String get dailyGoalTitle =>
      _t(fr: 'Objectif du jour', nl: 'Dagdoel', de: 'Tagesziel');

  String dailyGoalProgress(int done, int target) => '$done / $target';

  String get dailyGoalReached => _t(
    fr: 'Objectif atteint !',
    nl: 'Dagdoel bereikt!',
    de: 'Tagesziel erreicht!',
  );

  String drillWeakestTopicButton(String topic) => _t(
    fr: 'Travailler : $topic',
    nl: 'Oefenen: $topic',
    de: 'Üben: $topic',
  );

  String dueReviewBannerTitle(int count) => _t(
    fr: 'Rappels espacés ($count)',
    nl: 'Herhalingen klaar ($count)',
    de: 'Fällige Wiederholungen ($count)',
  );

  String get dueReviewBannerSubtitle => _t(
    fr: 'Révision espacée selon le cycle 3 / 7 / 14 jours',
    nl: 'Gespreide herhaling volgens het schema 3 / 7 / 14 dagen',
    de: 'Wiederholung nach dem 3 / 7 / 14-Tage-Rhythmus',
  );

  // --- Audio Voice-Over, Offline & Store Info ---

  String get examVoiceTitle => _t(
    fr: 'Lecture audio des questions',
    nl: 'Vragen voorlezen (audio)',
    de: 'Fragen vorlesen (Audio)',
  );

  String get examVoiceSubtitle => _t(
    fr: 'Le chrono de 15 s démarre après la lecture (comme au centre d’examen)',
    nl: 'De timer van 15 s start na het voorlezen (zoals in het examencentrum)',
    de: 'Der 15-s-Timer startet nach dem Vorlesen (wie im Prüfungszentrum)',
  );

  String get examReadingQuestionBadge => _t(
    fr: 'Lecture…',
    nl: 'Voorlezen…',
    de: 'Vorlesen…',
  );

  String get listenQuestionTooltip => _t(
    fr: 'Écouter la question',
    nl: 'Vraag beluisteren',
    de: 'Frage anhören',
  );

  String get voiceOnTooltip =>
      _t(fr: 'Voix activée', nl: 'Voorlezen aan', de: 'Vorlesen an');

  String get voiceOffTooltip =>
      _t(fr: 'Voix coupée', nl: 'Voorlezen uit', de: 'Vorlesen aus');

  String get offlineReadyBadge =>
      _t(fr: '100 % hors-ligne', nl: '100% offline', de: '100 % offline');

  String get privacyPolicyButton => _t(
    fr: 'Politique de confidentialité',
    nl: 'Privacybeleid',
    de: 'Datenschutzerklärung',
  );

  String get storeOpenSourceNote => _t(
    fr: 'Code de la Route Belgique est 100 % gratuit, hors-ligne et sans publicité.',
    nl: 'Code de la Route Belgique is 100% gratis, offline en reclamevrij.',
    de: 'Code de la Route Belgique ist 100 % kostenlos, offline und werbefrei.',
  );
}
