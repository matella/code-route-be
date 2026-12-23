import 'package:flutter/foundation.dart';

import 'models/question.dart';

/// Official Belgian road-sign category grouping for the reference catalog.
enum SignCategory {
  danger,
  priority,
  prohibition,
  mandatory,
  parking,
  indication,
  subPanel,
}

/// Immutable trilingual catalog entry matching a bundled SVG asset in
/// `assets/signs/<code>.svg`.
@immutable
class SignCatalogEntry {
  const SignCatalogEntry({
    required this.code,
    required this.category,
    required this.title,
    required this.rule,
    required this.ruleRef,
    this.isMajorRisk = false,
  });

  /// Exact SVG basename inside `assets/signs/` (without `.svg`).
  final String code;

  /// Sign family classification.
  final SignCategory category;

  /// Official localized sign name (FR / NL / Belgian DE).
  final LocalizedText title;

  /// Concise practical exam rule for this sign.
  final LocalizedText rule;

  /// Legal citation from the Belgian Highway Code (`AR 01/12/1975` and
  /// `AR 30/09/2005`, ruleset `be-1975-2026`).
  final String ruleRef;

  /// Whether disregarding the core obligation signaled here constitutes a
  /// 3rd- or 4th-degree infraction (`-5` points on the theory exam).
  ///
  /// Note: `B5` (STOP) is intentionally `false` (2nd degree, AR 30/09/2005
  /// Art. 2, `-1` point).
  final bool isMajorRisk;
}

/// Regional speed-limit comparison row (Brussels / Flanders / Wallonia).
@immutable
class SpeedRuleRow {
  const SpeedRuleRow({
    required this.label,
    required this.brussels,
    required this.flanders,
    required this.wallonia,
    required this.note,
    this.signRef,
  });

  final LocalizedText label;
  final String brussels;
  final String flanders;
  final String wallonia;
  final LocalizedText note;
  final String? signRef;
}

/// Key numeric distance, dimension, or threshold tested in the Belgian exam.
@immutable
class DistanceRuleEntry {
  const DistanceRuleEntry({
    required this.value,
    required this.label,
    required this.detail,
    required this.ruleRef,
    this.signRef,
  });

  final String value;
  final LocalizedText label;
  final LocalizedText detail;
  final String ruleRef;
  final String? signRef;
}

/// Stopping-distance row computed with the Belgian exam rule-of-thumb formulas:
/// - Reaction distance (1 s): `(speedKmh / 10) * 3`
/// - Braking distance (dry): `((speedKmh / 10)^2) / 2`
/// - Wet braking distance: `brakingDryM * 2`
@immutable
class StoppingDistanceRow {
  const StoppingDistanceRow({
    required this.speedKmh,
    required this.reactionM,
    required this.brakingDryM,
    required this.totalDryM,
    required this.totalWetM,
  });

  final int speedKmh;
  final double reactionM;
  final double brakingDryM;
  final double totalDryM;
  final double totalWetM;
}

/// Exam checklist entry covering 3rd/4th-degree (`-5`) infractions and
/// classic 2nd-degree (`-1`) exam traps.
@immutable
class InfractionGuideEntry {
  const InfractionGuideEntry({
    required this.title,
    required this.detail,
    required this.degree,
    required this.penalty,
    required this.ruleRef,
    this.isTrapSecondDegree = false,
    this.signRef,
  });

  final LocalizedText title;
  final LocalizedText detail;
  final String degree;
  final int penalty;
  final String ruleRef;
  final bool isTrapSecondDegree;
  final String? signRef;
}

/// Static Belgian road-sign catalog and quick-reference cheat-sheet data
/// (`be-1975-2026`).
class SignCatalog {
  const SignCatalog._();

  /// Complete catalog of all 68 SVG signs bundled under `assets/signs/`.
  static const List<SignCatalogEntry> entries = <SignCatalogEntry>[
    // ── Danger signs (A) — 10 ──────────────────────────────────────────────
    SignCatalogEntry(
      code: 'A1a',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Virage dangereux à gauche',
        nl: 'Gevaarlijke bocht naar links',
        de: 'Gefährliche Kurve nach links',
      ),
      rule: LocalizedText(
        fr: 'Placé environ 150 m avant le virage. Ralentissez avant d’entrer dans la courbe.',
        nl: 'Geplaatst op ongeveer 150 m vóór de bocht. Vertraag voor u de bocht ingaat.',
        de: 'Etwa 150 m vor der Kurve aufgestellt. Verringern Sie die Geschwindigkeit vor der Einfahrt in die Kurve.',
      ),
      ruleRef: 'Art. 66.4 — A1a',
    ),
    SignCatalogEntry(
      code: 'A7a',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Rétrécissement de la chaussée des deux côtés',
        nl: 'Versmalling van de rijbaan langs beide kanten',
        de: 'Fahrbahnverengung von beiden Seiten',
      ),
      rule: LocalizedText(
        fr: 'La chaussée se rétrécit symétriquement. Adaptez votre vitesse et anticipez le croisement.',
        nl: 'De rijbaan versmalt langs beide zijden. Pas uw snelheid aan en anticipeer op tegenliggers.',
        de: 'Die Fahrbahn verengt sich beidseitig. Passen Sie Ihre Geschwindigkeit an und rechnen Sie mit Gegenverkehr.',
      ),
      ruleRef: 'Art. 66.4 — A7a',
    ),
    SignCatalogEntry(
      code: 'A14',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Cassis ou dos d’âne (dispositif surélevé)',
        nl: 'Verkeersdrempel / verhoogde inrichting',
        de: 'Bremsschwelle / Aufpflasterung',
      ),
      rule: LocalizedText(
        fr: 'Sur un dispositif surélevé signalé, la vitesse est limitée à 30 km/h et le dépassement par la gauche est interdit.',
        nl: 'Op een aangeduide verhoogde inrichting is de snelheid beperkt tot 30 km/u en is links inhalen verboden.',
        de: 'Auf einer gekennzeichneten Aufpflasterung gilt Tempo 30 km/h und Überholen links ist verboten.',
      ),
      ruleRef: 'Art. 22ter & 66.4 — A14',
    ),
    SignCatalogEntry(
      code: 'A21',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Passage pour piétons annoncé',
        nl: 'Aankondiging oversteekplaats voor voetgangers',
        de: 'Vorwarnung Fußgängerüberweg',
      ),
      rule: LocalizedText(
        fr: 'Annonce un passage pour piétons à environ 150 m. Soyez prêt à céder le passage aux piétons.',
        nl: 'Kondigt een zebrapad aan op ongeveer 150 m. Wees klaar om voorrang te verlenen aan voetgangers.',
        de: 'Kündigt einen Fußgängerüberweg in etwa 150 m an. Seien Sie bereit, Fußgängern den Vorrang zu gewähren.',
      ),
      ruleRef: 'Art. 66.4 — A21',
    ),
    SignCatalogEntry(
      code: 'A23',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Endroit fréquenté par des enfants',
        nl: 'Plaats waar veel kinderen komen',
        de: 'Kinder / Schulbereich',
      ),
      rule: LocalizedText(
        fr: 'À proximité d’une école ou d’une aire de jeux : redoublez de prudence et ralentissez.',
        nl: 'Nabij een school of speelplaats: wees extra voorzichtig en vertraag.',
        de: 'In der Nähe von Schulen oder Spielplätzen: besonders vorsichtig fahren und Tempo drosseln.',
      ),
      ruleRef: 'Art. 66.4 — A23',
    ),
    SignCatalogEntry(
      code: 'A25',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Débouché de cyclistes',
        nl: 'Fietsers of oversteekplaats voor fietsers',
        de: 'Radfahrer kreuzen',
      ),
      rule: LocalizedText(
        fr: 'Annonce l’arrivée ou la traversée de cyclistes. Adaptez votre vitesse et gardez la distance latérale.',
        nl: 'Kondigt fietsers of een fietsoversteekplaats aan. Pas uw snelheid aan en bewaar zijdelingse afstand.',
        de: 'Warnt vor kreuzenden Radfahrern. Passen Sie Ihre Geschwindigkeit an und halten Sie Seitenabstand.',
      ),
      ruleRef: 'Art. 66.4 — A25',
    ),
    SignCatalogEntry(
      code: 'A31',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Travaux sur la chaussée',
        nl: 'Werken op de rijbaan',
        de: 'Baustelle auf der Fahrbahn',
      ),
      rule: LocalizedText(
        fr: 'Annonce un chantier. Respectez la signalisation temporaire et la vitesse réduite.',
        nl: 'Kondigt wegwerken aan. Respecteer de tijdelijke signalisatie en verlaagde snelheid.',
        de: 'Kündigt Straßenarbeiten an. Beachten Sie die vorübergehende Beschilderung und Geschwindigkeitsbegrenzung.',
      ),
      ruleRef: 'Art. 66.4 — A31',
    ),
    SignCatalogEntry(
      code: 'A45',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Passage à niveau avec barrières',
        nl: 'Overweg met slagbomen',
        de: 'Bahnübergang mit Schranken',
      ),
      rule: LocalizedText(
        fr: 'Risque majeur (4e degré) : interdiction absolue de s’engager si les barrières sont en mouvement/fermées ou si les feux rouges clignotent.',
        nl: 'Zwaar risico (4e graad): absoluut verboden over te steken als de slagbomen bewegen/dicht zijn of de rode lichten knipperen.',
        de: 'Schwerwiegendes Risiko (4. Grad): Absolutes Überquerungsverbot bei schließenden/geschlossenen Schranken oder rotem Blinklicht.',
      ),
      ruleRef: 'Art. 20.3 & AR 30/09/2005 (4e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'A47',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Passage à niveau sans barrières',
        nl: 'Overweg zonder slagbomen',
        de: 'Bahnübergang ohne Schranken',
      ),
      rule: LocalizedText(
        fr: 'Risque majeur (3e degré) : il est interdit de dépasser par la gauche un véhicule attelé ou à plus de 2 roues à l’approche d’un passage à niveau sans barrières ni feux.',
        nl: 'Zwaar risico (3e graad): links inhalen van een gespan of voertuig op meer dan 2 wielen is verboden aan een overweg zonder slagbomen of lichten.',
        de: 'Schwerwiegendes Risiko (3. Grad): Überholen links eines Gespanns oder mehrspurigen Fahrzeugs ist an einem unbeschrankten Bahnübergang ohne Lichtanlage verboten.',
      ),
      ruleRef: 'Art. 17.2, 2° & AR 30/09/2005 (3e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'A51',
      category: SignCategory.danger,
      title: LocalizedText(
        fr: 'Danger non désigné par un symbole spécifique',
        nl: 'Gevaar dat niet door een speciaal symbool wordt aangeduid',
        de: 'Sonstige Gefahr',
      ),
      rule: LocalizedText(
        fr: 'Prudence accrue. Un panneau additionnel précise généralement la nature du danger.',
        nl: 'Verhoogde voorzichtigheid. Een onderbord verduidelijkt meestal de aard van het gevaar.',
        de: 'Erhöhte Vorsicht. Eine Zusatztafel erläutert in der Regel die Art der Gefahr.',
      ),
      ruleRef: 'Art. 66.4 — A51',
    ),

    // ── Priority signs (B) — 8 ─────────────────────────────────────────────
    SignCatalogEntry(
      code: 'B1',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Céder le passage',
        nl: 'Voorrang verlenen',
        de: 'Vorrang gewähren',
      ),
      rule: LocalizedText(
        fr: 'Cédez le passage aux conducteurs circulant sur la voie publique que vous allez aborder (infraction du 2e degré si non respecté).',
        nl: 'Verleen voorrang aan bestuurders op de openbare weg die u oprijdt (overtreding van de 2e graad bij negeren).',
        de: 'Gewähren Sie den Fahrern auf der kreuzenden öffentlichen Straße Vorrang (Verstoß 2. Grades bei Missachtung).',
      ),
      ruleRef: 'Art. 67.3 — B1 & AR 30/09/2005 Art. 2',
    ),
    SignCatalogEntry(
      code: 'B5',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Arrêt obligatoire (STOP)',
        nl: 'Verplicht stoppen (STOP)',
        de: 'Halt! Vorrang gewähren (STOP)',
      ),
      rule: LocalizedText(
        fr: 'Piège d’examen : marquez l’arrêt complet et cédez le passage. Ne pas respecter B5 est une infraction du 2e degré (−1 point), et NON du 3e/4e degré.',
        nl: 'Examenvraag: stop volledig en verleen voorrang. B5 negeren is een overtreding van de 2e graad (−1 punt), en NIET van de 3e/4e graad.',
        de: 'Prüfungsfalle: Halten Sie vollständig an und gewähren Sie Vorrang. Die Missachtung von B5 ist ein Verstoß 2. Grades (−1 Punkt), NICHT 3./4. Grades.',
      ),
      ruleRef: 'Art. 67.3 — B5 & AR 30/09/2005 Art. 2 (2e degré)',
      isMajorRisk: false,
    ),
    SignCatalogEntry(
      code: 'B9',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Voie prioritaire',
        nl: 'Voorrangsweg',
        de: 'Vorrangstraße',
      ),
      rule: LocalizedText(
        fr: 'Vous bénéficiez de la priorité à tous les carrefours jusqu’au signal B11 (fin de voie prioritaire).',
        nl: 'U hebt voorrang op alle kruispunten tot aan het bord B11 (einde voorrangsweg).',
        de: 'Sie haben an allen Kreuzungen Vorrang bis zum Schild B11 (Ende der Vorrangstraße).',
      ),
      ruleRef: 'Art. 67.3 — B9',
    ),
    SignCatalogEntry(
      code: 'B11',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Fin de voie prioritaire',
        nl: 'Einde van voorrangsweg',
        de: 'Ende der Vorrangstraße',
      ),
      rule: LocalizedText(
        fr: 'À partir du prochain carrefour, la priorité à droite s’applique à nouveau (sauf signalisation contraire).',
        nl: 'Vanaf het volgende kruispunt geldt opnieuw de voorrang van rechts (tenzij anders gesignaleerd).',
        de: 'Ab der nächsten Kreuzung gilt wieder der Rechtsvorrang (sofern nichts anderes beschildert ist).',
      ),
      ruleRef: 'Art. 67.3 — B11',
    ),
    SignCatalogEntry(
      code: 'B15',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Priorité au prochain carrefour',
        nl: 'Voorrang op het volgende kruispunt',
        de: 'Vorrang an der nächsten Kreuzung',
      ),
      rule: LocalizedText(
        fr: 'Vous avez la priorité uniquement au carrefour immédiatement suivant (contrairement au B9).',
        nl: 'U hebt enkel voorrang op het eerstvolgende kruispunt (in tegenstelling tot B9).',
        de: 'Sie haben nur an der unmittelbar nächsten Kreuzung Vorrang (im Gegensatz zu B9).',
      ),
      ruleRef: 'Art. 67.3 — B15',
    ),
    SignCatalogEntry(
      code: 'B17',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Carrefour où la priorité à droite est applicable',
        nl: 'Kruispunt waar voorrang van rechts geldt',
        de: 'Kreuzung mit Rechtsvorrang',
      ),
      rule: LocalizedText(
        fr: 'Cédez le passage à tout conducteur venant de votre droite, sauf tramway (qui a toujours priorité).',
        nl: 'Verleen voorrang aan elke bestuurder die van rechts komt, behalve de tram (die altijd voorrang heeft).',
        de: 'Gewähren Sie jedem von rechts kommenden Fahrer Vorrang (Straßenbahnen haben stets Vorrang).',
      ),
      ruleRef: 'Art. 12.3.1 & 67.3 — B17',
    ),
    SignCatalogEntry(
      code: 'B19',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Passage étroit : cédez le passage aux venant en sens inverse',
        nl: 'Smalle doorgang: voorrang verlenen aan tegenliggers',
        de: 'Engstelle: Gegenverkehr hat Vorrang',
      ),
      rule: LocalizedText(
        fr: 'Votre flèche est rouge : laissez d’abord passer les conducteurs circulant en sens inverse.',
        nl: 'Uw pijl is rood: laat eerst de tegenliggers doorrijden.',
        de: 'Ihr Pfeil ist rot: Lassen Sie zuerst den Gegenverkehr passieren.',
      ),
      ruleRef: 'Art. 67.3 — B19',
    ),
    SignCatalogEntry(
      code: 'B21',
      category: SignCategory.priority,
      title: LocalizedText(
        fr: 'Passage étroit : priorité par rapport aux venant en sens inverse',
        nl: 'Smalle doorgang: voorrang op tegenliggers',
        de: 'Engstelle: Vorrang vor Gegenverkehr',
      ),
      rule: LocalizedText(
        fr: 'Votre flèche est blanche sur fond bleu : vous avez priorité sur le trafic en sens inverse.',
        nl: 'Uw pijl is wit op blauwe achtergrond: u hebt voorrang op tegenliggers.',
        de: 'Ihr Pfeil ist weiß auf blauem Grund: Sie haben Vorrang gegenüber dem Gegenverkehr.',
      ),
      ruleRef: 'Art. 67.3 — B21',
    ),

    // ── Prohibition signs (C) — 20 ─────────────────────────────────────────
    SignCatalogEntry(
      code: 'C1',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Sens interdit pour tout conducteur',
        nl: 'Verboden richting voor iedere bestuurder',
        de: 'Einfahrt verboten für alle Fahrer',
      ),
      rule: LocalizedText(
        fr: 'Infraction du 3e degré (−5 points) : accès interdit dans ce sens, sauf catégorie mentionnée sur panneau additionnel (ex. M2/M3).',
        nl: 'Overtreding van de 3e graad (−5 punten): verboden toegang in deze richting, behalve uitzondering op onderbord (bv. M2/M3).',
        de: 'Verstoß 3. Grades (−5 Punkte): Einfahrt in dieser Richtung verboten, außer Ausnahme laut Zusatztafel (z. B. M2/M3).',
      ),
      ruleRef: 'Art. 68.3 — C1 & AR 30/09/2005 (3e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'C3',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit dans les deux sens',
        nl: 'Verboden toegang in beide richtingen',
        de: 'Verbot der Durchfahrt in beiden Richtungen',
      ),
      rule: LocalizedText(
        fr: 'Infraction du 3e degré (−5 points) : aucun conducteur ne peut s’y engager, sauf dérogation indiquée par un panneau additionnel.',
        nl: 'Overtreding van de 3e graad (−5 punten): geen enkele bestuurder mag hier inrijden, behalve uitzondering op een onderbord.',
        de: 'Verstoß 3. Grades (−5 Punkte): Kein Fahrer darf einfahren, außer bei entsprechender Ausnahme auf einer Zusatztafel.',
      ),
      ruleRef: 'Art. 68.3 — C3 & AR 30/09/2005 (3e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'C5',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux véhicules à moteur à plus de 2 roues',
        nl: 'Verboden toegang voor motorvoertuigen op meer dan 2 wielen',
        de: 'Verbot für Kraftfahrzeuge mit mehr als 2 Rädern',
      ),
      rule: LocalizedText(
        fr: 'Interdit aussi aux motocyclettes avec side-car. Les cyclistes et motos à 2 roues sans side-car restent autorisés.',
        nl: 'Ook verboden voor motorfietsen met zijspan. Fietsers en tweewielige motorfietsen zonder zijspan mogen door.',
        de: 'Auch für Motorräder mit Beiwagen verboten. Radfahrer und zweirädrige Motorräder ohne Beiwagen dürfen durchfahren.',
      ),
      ruleRef: 'Art. 68.3 — C5',
    ),
    SignCatalogEntry(
      code: 'C11',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux cyclistes',
        nl: 'Verboden toegang voor fietsers',
        de: 'Einfahrt verboten für Radfahrer',
      ),
      rule: LocalizedText(
        fr: 'Les cyclistes ne peuvent pas circuler à vélo sur cette voie (un piéton tenant son vélo à la main peut passer).',
        nl: 'Fietsers mogen hier niet fietsen (een voetganger met de fiets aan de hand mag wel door).',
        de: 'Radfahrer dürfen hier nicht fahren (ein Fußgänger, der sein Fahrrad schiebt, darf passieren).',
      ),
      ruleRef: 'Art. 68.3 — C11',
    ),
    SignCatalogEntry(
      code: 'C21',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux véhicules dépassant la masse en charge indiquée (3,5 t)',
        nl: 'Verboden toegang voor voertuigen waarvan de massa in beladen toestand hoger is dan 3,5 t',
        de: 'Verbot für Fahrzeuge mit einer tatsächlichen Gesamtmasse über 3,5 t',
      ),
      rule: LocalizedText(
        fr: 'S’applique à la masse en charge réelle (poids effectif au moment du passage) et NON à la MMA inscrite sur les papiers.',
        nl: 'Geldt voor de werkelijke massa in beladen toestand (effectief gewicht op dat moment) en NIET voor de MTM.',
        de: 'Gilt für die tatsächliche Masse im beladenen Zustand (aktuelles Gewicht) und NICHT für die höchstzulässige Gesamtmasse (zGG).',
      ),
      ruleRef: 'Art. 68.3 — C21',
    ),
    SignCatalogEntry(
      code: 'C23',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux véhicules affectés au transport de choses',
        nl: 'Verboden toegang voor voertuigen bestemd voor goederenvervoer',
        de: 'Verbot für Fahrzeuge zur Güterbeförderung',
      ),
      rule: LocalizedText(
        fr: 'Interdit les camions et camionnettes de transport de marchandises. Complété par un panneau de tonnage, il vise la MMA (contrairement à C21).',
        nl: 'Verbiedt voertuigen bestemd voor het vervoer van zaken. Met een onderbord van tonnage geldt de MTM (in tegenstelling tot C21).',
        de: 'Verbietet Fahrzeuge zur Güterbeförderung. Mit einer Gewichtszusatztafel gilt die höchstzulässige Gesamtmasse (im Gegensatz zu C21).',
      ),
      ruleRef: 'Art. 68.3 — C23',
    ),
    SignCatalogEntry(
      code: 'C25',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux véhicules d’une largeur supérieure à 2,0 m',
        nl: 'Verboden toegang voor voertuigen breder dan 2,0 m',
        de: 'Verbot für Fahrzeuge mit einer Breite über 2,0 m',
      ),
      rule: LocalizedText(
        fr: 'Largeur maximale autorisée chargement compris (y compris les éléments saillants / rétroviseurs).',
        nl: 'Maximale toegelaten breedte, lading inbegrepen (inclusief uitstekende delen / spiegels).',
        de: 'Maximal zulässige Breite einschließlich Ladung (sowie überstehender Teile / Außenspiegel).',
      ),
      ruleRef: 'Art. 68.3 — C25',
    ),
    SignCatalogEntry(
      code: 'C27',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux véhicules d’une hauteur supérieure à 3,5 m',
        nl: 'Verboden toegang voor voertuigen hoger dan 3,5 m',
        de: 'Verbot für Fahrzeuge mit einer Höhe über 3,5 m',
      ),
      rule: LocalizedText(
        fr: 'Hauteur totale maximale chargement compris (coffre de toit, vélos sur le toit, cargaison).',
        nl: 'Maximale totale hoogte, lading inbegrepen (dakkoffer, fietsen op het dak, vracht).',
        de: 'Maximale Gesamthöhe einschließlich Ladung (Dachbox, Fahrräder auf dem Dach, Fracht).',
      ),
      ruleRef: 'Art. 68.3 — C27',
    ),
    SignCatalogEntry(
      code: 'C29',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Accès interdit aux véhicules ou trains de véhicules de plus de 10 m de long',
        nl: 'Verboden toegang voor voertuigen of slepen langer dan 10 m',
        de: 'Verbot für Fahrzeuge oder Fahrzeugzüge über 10 m Länge',
      ),
      rule: LocalizedText(
        fr: 'Longueur totale maximale chargement compris, remorque ou caravane incluse.',
        nl: 'Maximale totale lengte, lading inbegrepen, inclusief aanhangwagen of caravan.',
        de: 'Maximale Gesamtlänge einschließlich Ladung, Anhänger oder Wohnwagen.',
      ),
      ruleRef: 'Art. 68.3 — C29',
    ),
    SignCatalogEntry(
      code: 'C31a',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Interdiction de tourner à gauche',
        nl: 'Verboden links af te slaan',
        de: 'Abbiegen nach links verboten',
      ),
      rule: LocalizedText(
        fr: 'Au prochain carrefour, il est interdit de tourner à gauche (infraction du 2e degré).',
        nl: 'Op het volgende kruispunt is links afslaan verboden (overtreding van de 2e graad).',
        de: 'An der nächsten Kreuzung ist das Linksabbiegen verboten (Verstoß 2. Grades).',
      ),
      ruleRef: 'Art. 68.3 — C31a',
    ),
    SignCatalogEntry(
      code: 'C31b',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Interdiction de tourner à droite',
        nl: 'Verboden rechts af te slaan',
        de: 'Abbiegen nach rechts verboten',
      ),
      rule: LocalizedText(
        fr: 'Au prochain carrefour, il est interdit de tourner à droite (infraction du 2e degré).',
        nl: 'Op het volgende kruispunt is rechts afslaan verboden (overtreding van de 2e graad).',
        de: 'An der nächsten Kreuzung ist das Rechtsabbiegen verboten (Verstoß 2. Grades).',
      ),
      ruleRef: 'Art. 68.3 — C31b',
    ),
    SignCatalogEntry(
      code: 'C33',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Interdiction de faire demi-tour',
        nl: 'Verboden te keren',
        de: 'Wendeverbot',
      ),
      rule: LocalizedText(
        fr: 'Il est interdit de faire demi-tour depuis le signal jusqu’au prochain carrefour inclus.',
        nl: 'Het is verboden te keren vanaf het bord tot en met het volgende kruispunt.',
        de: 'Das Wenden ist ab dem Schild bis einschließlich der nächsten Kreuzung verboten.',
      ),
      ruleRef: 'Art. 68.3 — C33',
    ),
    SignCatalogEntry(
      code: 'C35',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Interdiction de dépasser par la gauche',
        nl: 'Inhaalverbod langs links',
        de: 'Überholverbot links',
      ),
      rule: LocalizedText(
        fr: 'Infraction du 3e degré (−5 points) : interdit de dépasser par la gauche un véhicule attelé ou un véhicule à plus de 2 roues.',
        nl: 'Overtreding van de 3e graad (−5 punten): verboden een gespan of voertuig op meer dan 2 wielen links in te halen.',
        de: 'Verstoß 3. Grades (−5 Punkte): Überholen links eines Gespanns oder eines mehrspurigen Fahrzeugs verboten.',
      ),
      ruleRef: 'Art. 68.3 — C35 & AR 30/09/2005 (3e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'C39',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Interdiction de dépasser pour les véhicules de transport de choses (> 3,5 t MMA)',
        nl: 'Inhaalverbod voor voertuigen bestemd voor goederenvervoer (> 3,5 t MTM)',
        de: 'Überholverbot für Güterkraftfahrzeuge (> 3,5 t zGG)',
      ),
      rule: LocalizedText(
        fr: 'Interdit uniquement aux véhicules ou trains de transport de choses dont la MMA dépasse 3,5 t. Une voiture particulière (cat. B) peut donc dépasser.',
        nl: 'Geldt enkel voor goederenvervoer waarvan de MTM hoger is dan 3,5 t. Een personenwagen (cat. B) mag dus wel inhalen.',
        de: 'Gilt nur für Fahrzeuge/Züge zur Güterbeförderung mit über 3,5 t zGG. Ein Pkw (Kl. B) darf daher überholen.',
      ),
      ruleRef: 'Art. 68.3 — C39',
    ),
    SignCatalogEntry(
      code: 'C43_30',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Limitation de vitesse : 30 km/h',
        nl: 'Snelheidsbeperking: 30 km/u',
        de: 'Geschwindigkeitsbegrenzung: 30 km/h',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale autorisée de 30 km/h dès le signal jusqu’au prochain carrefour, C45 ou C46.',
        nl: 'Maximumsnelheid van 30 km/u vanaf het bord tot het volgende kruispunt, C45 of C46.',
        de: 'Zulässige Höchstgeschwindigkeit 30 km/h ab dem Schild bis zur nächsten Kreuzung, C45 oder C46.',
      ),
      ruleRef: 'Art. 68.3 — C43',
    ),
    SignCatalogEntry(
      code: 'C43_50',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Limitation de vitesse : 50 km/h',
        nl: 'Snelheidsbeperking: 50 km/u',
        de: 'Geschwindigkeitsbegrenzung: 50 km/h',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale autorisée de 50 km/h jusqu’au prochain carrefour ou signal mettant fin à l’interdiction.',
        nl: 'Maximumsnelheid van 50 km/u tot het volgende kruispunt of opheffingsbord.',
        de: 'Zulässige Höchstgeschwindigkeit 50 km/h bis zur nächsten Kreuzung oder einem Aufhebungsschild.',
      ),
      ruleRef: 'Art. 68.3 — C43',
    ),
    SignCatalogEntry(
      code: 'C43_70',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Limitation de vitesse : 70 km/h',
        nl: 'Snelheidsbeperking: 70 km/u',
        de: 'Geschwindigkeitsbegrenzung: 70 km/h',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale autorisée de 70 km/h. S’applique aussi sur la section concernée jusqu’à fin ou carrefour.',
        nl: 'Maximumsnelheid van 70 km/u tot het volgende kruispunt of opheffingsbord.',
        de: 'Zulässige Höchstgeschwindigkeit 70 km/h bis zur nächsten Kreuzung oder einem Aufhebungsschild.',
      ),
      ruleRef: 'Art. 68.3 — C43',
    ),
    SignCatalogEntry(
      code: 'C43_90',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Limitation de vitesse : 90 km/h',
        nl: 'Snelheidsbeperking: 90 km/u',
        de: 'Geschwindigkeitsbegrenzung: 90 km/h',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale de 90 km/h (vitesse ordinaire par défaut hors agglomération en Wallonie).',
        nl: 'Maximumsnelheid van 90 km/u (standaard buiten bebouwde kom in Wallonië).',
        de: 'Höchstgeschwindigkeit 90 km/h (Standard außerhalb geschlossener Ortschaften in der Wallonie).',
      ),
      ruleRef: 'Art. 68.3 — C43',
    ),
    SignCatalogEntry(
      code: 'C45',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Fin de limitation de vitesse (70 km/h)',
        nl: 'Einde snelheidsbeperking (70 km/u)',
        de: 'Ende der Geschwindigkeitsbegrenzung (70 km/h)',
      ),
      rule: LocalizedText(
        fr: 'Met fin à la limitation affichée (70 km/h). La vitesse légale générale de la Région et du type de route s’applique à nouveau.',
        nl: 'Beëindigt de aangeduide beperking (70 km/u). De algemene snelheidslimiet van het Gewest en wegtype geldt opnieuw.',
        de: 'Hebt die angezeigte Begrenzung (70 km/h) auf. Es gilt wieder das allgemeine Tempolimit der Region und Straßenart.',
      ),
      ruleRef: 'Art. 68.3 — C45',
    ),
    SignCatalogEntry(
      code: 'C46',
      category: SignCategory.prohibition,
      title: LocalizedText(
        fr: 'Fin de toutes les interdictions locales pour véhicules en mouvement',
        nl: 'Einde van alle plaatselijke verboden voor rijdende voertuigen',
        de: 'Ende aller örtlichen Verbote für fahrende Fahrzeuge',
      ),
      rule: LocalizedText(
        fr: 'Lève notamment C35 et C43, mais ne met pas fin aux interdictions de stationnement ni aux zones (F4a, F12a, F111).',
        nl: 'Heft onder meer C35 en C43 op, maar niet de parkeerverboden noch zones (F4a, F12a, F111).',
        de: 'Hebt u. a. C35 und C43 auf, jedoch keine Parkverbote und keine Zonen (F4a, F12a, F111).',
      ),
      ruleRef: 'Art. 68.3 — C46',
    ),

    // ── Mandatory signs (D) — 5 ────────────────────────────────────────────
    SignCatalogEntry(
      code: 'D1',
      category: SignCategory.mandatory,
      title: LocalizedText(
        fr: 'Obligation de suivre la direction indiquée (tout droit)',
        nl: 'Verplichting de aangeduide richting te volgen (rechtdoor)',
        de: 'Vorgeschriebene Fahrtrichtung (geradeaus)',
      ),
      rule: LocalizedText(
        fr: 'Suivez obligatoirement la direction de la flèche blanche (ici tout droit).',
        nl: 'Volg verplicht de richting van de witte pijl (hier rechtdoor).',
        de: 'Folgen Sie zwingend der Richtung des weißen Pfeils (hier geradeaus).',
      ),
      ruleRef: 'Art. 69.3 — D1',
    ),
    SignCatalogEntry(
      code: 'D5',
      category: SignCategory.mandatory,
      title: LocalizedText(
        fr: 'Sens giratoire obligatoire (rond-point)',
        nl: 'Verplichte rotonde',
        de: 'Vorgeschriebener Kreisverkehr',
      ),
      rule: LocalizedText(
        fr: 'Circulez dans le sens des flèches. En principe accompagné de B1/B5 : les véhicules déjà engagés ont priorité.',
        nl: 'Rij in de richting van de pijlen. Meestal samen met B1/B5: verkeer op de rotonde heeft voorrang.',
        de: 'Fahren Sie in Pfeilrichtung. Meist mit B1/B5 kombiniert: Der Verkehr im Kreisverkehr hat Vorrang.',
      ),
      ruleRef: 'Art. 69.3 — D5',
    ),
    SignCatalogEntry(
      code: 'D7',
      category: SignCategory.mandatory,
      title: LocalizedText(
        fr: 'Piste cyclable obligatoire',
        nl: 'Verplicht fietspad',
        de: 'Benutzungspflichtiger Radweg',
      ),
      rule: LocalizedText(
        fr: 'Réservé aux cyclistes (et cyclomoteurs classe A si autorisés). Interdit d’y circuler, s’arrêter ou stationner en voiture.',
        nl: 'Voorbehouden aan fietsers (en bromfietsen klasse A indien toegelaten). Verboden te rijden, stil te staan of te parkeren met de auto.',
        de: 'Radfahrern vorbehalten (und Kleinkrafträdern Klasse A falls erlaubt). Halten, Parken und Fahren mit dem Auto verboten.',
      ),
      ruleRef: 'Art. 69.3 & 24 — D7',
    ),
    SignCatalogEntry(
      code: 'D9',
      category: SignCategory.mandatory,
      title: LocalizedText(
        fr: 'Parties juxtaposées réservées aux cyclistes et aux piétons',
        nl: 'Aangrenzende delen voor fietsers en voetgangers',
        de: 'Getrennter Rad- und Fußweg',
      ),
      rule: LocalizedText(
        fr: 'La ligne verticale sépare la partie réservée aux cyclistes (gauche) de celle réservée aux piétons (droite).',
        nl: 'De verticale lijn scheidt het fietspadgedeelte (links) van het voetgangersgedeelte (rechts).',
        de: 'Die senkrechte Linie trennt den Radweg (links) vom Fußweg (rechts).',
      ),
      ruleRef: 'Art. 69.3 — D9',
    ),
    SignCatalogEntry(
      code: 'D10',
      category: SignCategory.mandatory,
      title: LocalizedText(
        fr: 'Partie de la voie publique réservée aux piétons et aux cyclistes (sans séparation)',
        nl: 'Deel van de openbare weg voorbehouden aan voetgangers en fietsers (zonder scheiding)',
        de: 'Gemeinsamer Geh- und Radweg (ohne Trennlinie)',
      ),
      rule: LocalizedText(
        fr: 'Sans ligne de séparation : espace obligatoire partagé entre piétons et cyclistes (contrairement au D9 où les deux parties sont juxtaposées).',
        nl: 'Zonder scheidingslijn: verplichte gedeelde weg voor voetgangers en fietsers (in tegenstelling tot D9 met gescheiden delen).',
        de: 'Ohne Trennlinie: verpflichtender gemeinsamer Weg für Fußgänger und Radfahrer (im Gegensatz zum getrennten D9).',
      ),
      ruleRef: 'Art. 69.3 — D10',
    ),

    // ── Parking & stopping signs (E) — 6 ───────────────────────────────────
    SignCatalogEntry(
      code: 'E1',
      category: SignCategory.parking,
      title: LocalizedText(
        fr: 'Stationnement interdit',
        nl: 'Parkeerverbod',
        de: 'Parkverbot',
      ),
      rule: LocalizedText(
        fr: 'Un seul trait rouge : stationnement interdit du côté du panneau jusqu’au prochain carrefour. L’arrêt (embarquement/déchargement) reste autorisé.',
        nl: 'Eén rode schuine streep: parkeren verboden aan de zijde van het bord tot het volgende kruispunt. Stilstaan blijft toegelaten.',
        de: 'Ein roter Schrägbalken: Parken ab dem Schild bis zur nächsten Kreuzung verboten. Halten zum Ein-/Aussteigen oder Be-/Entladen bleibt erlaubt.',
      ),
      ruleRef: 'Art. 70.2.1 — E1',
    ),
    SignCatalogEntry(
      code: 'E3',
      category: SignCategory.parking,
      title: LocalizedText(
        fr: 'Arrêt et stationnement interdits',
        nl: 'Stilstaan- en parkeerverbod',
        de: 'Halte- und Parkverbot',
      ),
      rule: LocalizedText(
        fr: 'Croix rouge : même un bref arrêt pour déposer un passager ou charger un colis est interdit du côté du panneau.',
        nl: 'Rood kruis: zelfs kort stilstaan om iemand af te zetten of te laden is verboden aan de zijde van het bord.',
        de: 'Rotes Kreuz: Selbst kurzes Halten zum Aussteigenlassen oder Be-/Entladen ist auf der Schilderseite verboten.',
      ),
      ruleRef: 'Art. 70.2.1 — E3',
    ),
    SignCatalogEntry(
      code: 'E5',
      category: SignCategory.parking,
      title: LocalizedText(
        fr: 'Stationnement interdit du 1er au 15 du mois',
        nl: 'Parkeerverbod van de 1e tot en met de 15e van de maand',
        de: 'Parkverbot vom 1. bis 15. des Monats',
      ),
      rule: LocalizedText(
        fr: 'Chiffres blancs 1 – 15 (1re quinzaine). Changement de côté le 15 entre 19h30 et 20h00.',
        nl: 'Witte cijfers 1 – 15 (1e helft). Kantwissel op de 15e tussen 19u30 en 20u00.',
        de: 'Weiße Zahlen 1 – 15 (1. Monatshälfte). Seitenwechsel am 15. zwischen 19:30 und 20:00 Uhr.',
      ),
      ruleRef: 'Art. 26 & 70.2.1 — E5',
    ),
    SignCatalogEntry(
      code: 'E7',
      category: SignCategory.parking,
      title: LocalizedText(
        fr: 'Stationnement interdit du 16 à la fin du mois',
        nl: 'Parkeerverbod van de 16e tot het einde van de maand',
        de: 'Parkverbot vom 16. bis Monatsende',
      ),
      rule: LocalizedText(
        fr: 'Chiffres blancs 16 – 31 (2e quinzaine). Changement de côté le dernier jour du mois entre 19h30 et 20h00.',
        nl: 'Witte cijfers 16 – 31 (2e helft). Kantwissel op de laatste dag van de maand tussen 19u30 en 20u00.',
        de: 'Weiße Zahlen 16 – 31 (2. Monatshälfte). Seitenwechsel am letzten Tag des Monats zwischen 19:30 und 20:00 Uhr.',
      ),
      ruleRef: 'Art. 26 & 70.2.1 — E7',
    ),
    SignCatalogEntry(
      code: 'E9a',
      category: SignCategory.parking,
      title: LocalizedText(
        fr: 'Stationnement autorisé',
        nl: 'Parkeren toegelaten',
        de: 'Parkplatz / Parken erlaubt',
      ),
      rule: LocalizedText(
        fr: 'Autorise le stationnement (sur autoroute, uniquement sur ces aires signalées E9a). Respectez les panneaux additionnels.',
        nl: 'Laat parkeren toe (op autosnelwegen enkel op aangeduide parkeerterreinen E9a). Respecteer onderborden.',
        de: 'Erlaubt das Parken (auf Autobahnen nur auf ausgewiesenen Parkplätzen E9a). Zusatztafeln beachten.',
      ),
      ruleRef: 'Art. 70.2.1 — E9a',
    ),
    SignCatalogEntry(
      code: 'E9a_disc',
      category: SignCategory.parking,
      title: LocalizedText(
        fr: 'Stationnement autorisé avec disque bleu',
        nl: 'Parkeren met blauwe parkeerschijf',
        de: 'Parken mit blauer Parkscheibe',
      ),
      rule: LocalizedText(
        fr: 'Réglez la flèche sur le trait suivant l’heure d’arrivée. Durée par défaut : 2 heures (lun.–sam. 9h–18h hors jours fériés).',
        nl: 'Zet de pijl op het streepje volgend op het aankomstuur. Standaardduur: 2 uur (ma–za 9u–18u behalve feestdagen).',
        de: 'Stellen Sie den Zeiger auf den nächsten Strich nach der Ankunftszeit. Standarddauer: 2 Stunden (Mo–Sa 9–18 Uhr außer Feiertagen).',
      ),
      ruleRef: 'Art. 27.1 & 70.2.1 — E9a + disque',
    ),

    // ── Indication signs (F) — 14 ──────────────────────────────────────────
    SignCatalogEntry(
      code: 'F1a',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Entrée d’agglomération',
        nl: 'Begin bebouwde kom',
        de: 'Beginn der geschlossenen Ortschaft',
      ),
      rule: LocalizedText(
        fr: 'Vitesse par défaut : 30 km/h à Bruxelles, 50 km/h en Flandre et en Wallonie (sauf signalisation contraire).',
        nl: 'Standaardsnelheid: 30 km/u in Brussel, 50 km/u in Vlaanderen en Wallonië (tenzij anders gesignaleerd).',
        de: 'Standardtempo: 30 km/h in Brüssel, 50 km/h in Flandern und der Wallonie (sofern nichts anderes beschildert ist).',
      ),
      ruleRef: 'Art. 11.1 & 71.2 — F1a',
    ),
    SignCatalogEntry(
      code: 'F3a',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Sortie d’agglomération',
        nl: 'Einde bebouwde kom',
        de: 'Ende der geschlossenen Ortschaft',
      ),
      rule: LocalizedText(
        fr: 'Hors agglomération (route ordinaire) : 70 km/h à Bruxelles et en Flandre, 90 km/h en Wallonie.',
        nl: 'Buiten de bebouwde kom (gewone weg): 70 km/u in Brussel en Vlaanderen, 90 km/u in Wallonië.',
        de: 'Außerhalb geschlossener Ortschaften (normale Straße): 70 km/h in Brüssel und Flandern, 90 km/h in der Wallonie.',
      ),
      ruleRef: 'Art. 11.2 & 71.2 — F3a',
    ),
    SignCatalogEntry(
      code: 'F4a',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Entrée de zone 30',
        nl: 'Begin zone 30',
        de: 'Beginn der Zone 30',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale de 30 km/h dans toute la zone jusqu’au panneau F4b (les carrefours n’annulent pas une zone).',
        nl: 'Maximumsnelheid 30 km/u in de hele zone tot bord F4b (kruispunten heffen een zone niet op).',
        de: 'Höchstgeschwindigkeit 30 km/h in der gesamten Zone bis Schild F4b (Kreuzungen heben eine Zone nicht auf).',
      ),
      ruleRef: 'Art. 71.2 — F4a',
    ),
    SignCatalogEntry(
      code: 'F4b',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Fin de zone 30',
        nl: 'Einde zone 30',
        de: 'Ende der Zone 30',
      ),
      rule: LocalizedText(
        fr: 'Met fin à la zone 30. La vitesse générale de la voirie (selon la Région) redevient applicable.',
        nl: 'Beëindigt de zone 30. De algemene snelheidslimiet (volgens het Gewest) geldt opnieuw.',
        de: 'Beendet die Zone 30. Es gilt wieder das allgemeine Tempolimit (je nach Region).',
      ),
      ruleRef: 'Art. 71.2 — F4b',
    ),
    SignCatalogEntry(
      code: 'F5',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Autoroute',
        nl: 'Autosnelweg',
        de: 'Autobahn',
      ),
      rule: LocalizedText(
        fr: 'Vitesse : min. 70 km/h, max. 120 km/h. Demi-tour, marche arrière ou sens inverse = 4e degré (Art. 21.4). Arrêt sur la bande d’arrêt d’urgence = 2e degré.',
        nl: 'Snelheid: min. 70 km/u, max. 120 km/u. Keren, achteruitrijden of spookrijden = 4e graad (Art. 21.4). Stilstaan op pechstrook = 2e graad.',
        de: 'Tempo: min. 70 km/h, max. 120 km/h. Wenden, Rückwärtsfahren oder Geisterfahren = 4. Grad (Art. 21.4). Halten auf dem Pannenstreifen = 2. Grad.',
      ),
      ruleRef: 'Art. 21 & 71.2 — F5',
    ),
    SignCatalogEntry(
      code: 'F9',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Route pour automobiles',
        nl: 'Autoweg',
        de: 'Kraftfahrstraße',
      ),
      rule: LocalizedText(
        fr: 'Mêmes interdictions d’accès et de manœuvre que sur autoroute (Art. 22.2), mais pas de vitesse minimale de 70 km/h.',
        nl: 'Zelfde toegangs- en manoeuvreverboden als op de autosnelweg (Art. 22.2), maar geen minimumsnelheid van 70 km/u.',
        de: 'Gleiche Zugangs- und Manöververbote wie auf der Autobahn (Art. 22.2), aber keine Mindestgeschwindigkeit von 70 km/h.',
      ),
      ruleRef: 'Art. 22.2 & 71.2 — F9',
    ),
    SignCatalogEntry(
      code: 'F12a',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Zone résidentielle / zone de rencontre',
        nl: 'Woonerf / erven',
        de: 'Wohnbereich / Begegnungszone',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale 20 km/h. Piétons sur toute la largeur de la voirie et stationnement uniquement aux emplacements marqués (P).',
        nl: 'Maximumsnelheid 20 km/u. Voetgangers mogen de hele breedte gebruiken; parkeren enkel in gemarkeerde vakken (P).',
        de: 'Höchstgeschwindigkeit 20 km/h. Fußgänger dürfen die gesamte Straßenbreite nutzen; Parken nur in markierten Feldern (P).',
      ),
      ruleRef: 'Art. 22bis & 71.2 — F12a',
    ),
    SignCatalogEntry(
      code: 'F17',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Bande réservée aux autobus',
        nl: 'Busstrook',
        de: 'Busfahrstreifen',
      ),
      rule: LocalizedText(
        fr: 'Interdit d’y circuler en voiture (sauf pour contourner un obstacle ou dans les derniers mètres avant un carrefour pour tourner).',
        nl: 'Verboden er met de auto te rijden (behalve om een obstakel te ontwijken of vlak voor een kruispunt om af te slaan).',
        de: 'Befahren mit dem Pkw verboten (außer zum Umfahren eines Hindernisses oder unmittelbar vor einer Kreuzung zum Abbiegen).',
      ),
      ruleRef: 'Art. 71.2 & 72.5 — F17',
    ),
    SignCatalogEntry(
      code: 'F19',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Chaussée à sens unique',
        nl: 'Eenrichtingsverkeer',
        de: 'Einbahnstraße',
      ),
      rule: LocalizedText(
        fr: 'Tous les véhicules circulent dans le sens de la flèche (sauf cyclistes si un panneau additionnel M2/M3 est présent).',
        nl: 'Alle voertuigen rijden in de richting van de pijl (behalve fietsers bij onderbord M2/M3).',
        de: 'Alle Fahrzeuge fahren in Pfeilrichtung (außer Radfahrer bei Zusatztafel M2/M3).',
      ),
      ruleRef: 'Art. 71.2 — F19',
    ),
    SignCatalogEntry(
      code: 'F45',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Voie sans issue (cul-de-sac)',
        nl: 'Doodlopende weg',
        de: 'Sackgasse',
      ),
      rule: LocalizedText(
        fr: 'La rue se termine en impasse pour les véhicules. Si un passage subsiste pour piétons et cyclistes, on utilise le signal F45b.',
        nl: 'De straat loopt dood voor voertuigen. Als er een doorgang is voor voetgangers en fietsers, wordt bord F45b gebruikt.',
        de: 'Die Straße endet für Fahrzeuge als Sackgasse. Bei einem Durchgang für Fußgänger und Radfahrer wird Schild F45b verwendet.',
      ),
      ruleRef: 'Art. 71.2 — F45',
    ),
    SignCatalogEntry(
      code: 'F49',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Passage pour piétons',
        nl: 'Oversteekplaats voor voetgangers',
        de: 'Fußgängerüberweg',
      ),
      rule: LocalizedText(
        fr: 'Infraction du 3e degré (−5 points) : cédez le passage au piéton engagé ou s’apprêtant à traverser et ne dépassez jamais un véhicule ralenti ou arrêté devant F49.',
        nl: 'Overtreding van de 3e graad (−5 punten): verleen voorrang aan voetgangers en haal nooit een vertragend of stilstaand voertuig vóór F49 in.',
        de: 'Verstoß 3. Grades (−5 Punkte): Gewähren Sie Fußgängern Vorrang und überholen Sie niemals ein vor F49 verlangsamtes oder haltendes Fahrzeug.',
      ),
      ruleRef: 'Art. 40.4.2, 17.2.5° & AR 30/09/2005 (3e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'F99a',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Chemin réservé aux piétons, cyclistes, cavaliers et véhicules agricoles',
        nl: 'Weg voorbehouden aan voetgangers, fietsers, ruiters en landbouwvoertuigen',
        de: 'Sonderweg für Fußgänger, Radfahrer, Reiter und landwirtschaftliche Fahrzeuge',
      ),
      rule: LocalizedText(
        fr: 'Accès interdit aux voitures particulières. Réservé aux piétons, cyclistes, cavaliers, speed pedelecs et véhicules agricoles (30 km/h max).',
        nl: 'Verboden voor personenwagens. Voorbehouden aan voetgangers, fietsers, ruiters, speed pedelecs en landbouwvoertuigen (max 30 km/u).',
        de: 'Für Pkw gesperrt. Vorbehalten für Fußgänger, Radfahrer, Reiter, Speed-Pedelecs und landwirtschaftliche Fahrzeuge (max. 30 km/h).',
      ),
      ruleRef: 'Art. 22quinquies & 71.2 — F99a',
    ),
    SignCatalogEntry(
      code: 'F111',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Zone cyclable',
        nl: 'Fietszone',
        de: 'Fahrradzone',
      ),
      rule: LocalizedText(
        fr: 'Vitesse maximale 30 km/h pour les véhicules à moteur et interdiction stricte de dépasser les cyclistes (même s’il y a de la place).',
        nl: 'Maximumsnelheid 30 km/u voor motorvoertuigen en strikt verbod om fietsers in te halen (ook al is er ruimte).',
        de: 'Höchstgeschwindigkeit 30 km/h für Kraftfahrzeuge und striktes Überholverbot gegenüber Radfahrern (auch bei ausreichend Platz).',
      ),
      ruleRef: 'Art. 22novies & 71.2 — F111',
    ),
    SignCatalogEntry(
      code: 'F117',
      category: SignCategory.indication,
      title: LocalizedText(
        fr: 'Zone de basses émissions (LEZ)',
        nl: 'Lage-emissiezone (LEZ)',
        de: 'Umweltzone (LEZ)',
      ),
      rule: LocalizedText(
        fr: 'Entrée d’une zone à accès restreint selon les normes environnementales du véhicule (ex. Bruxelles, Anvers, Gand).',
        nl: 'Begin van een zone met beperkte toegang op basis van milieunormen (bv. Brussel, Antwerpen, Gent).',
        de: 'Beginn einer Umweltzone mit Zufahrtsbeschränkung je nach Abgasnorm (z. B. Brüssel, Antwerpen, Gent).',
      ),
      ruleRef: 'Art. 22decies & 71.2 — F117',
    ),

    // ── Sub-panels (B22, G, M, Xa) — 5 ─────────────────────────────────────
    SignCatalogEntry(
      code: 'B22',
      category: SignCategory.subPanel,
      title: LocalizedText(
        fr: 'Tourner à droite autorisé pour les cyclistes au feu rouge/orange',
        nl: 'Rechtsaf vrij voor fietsers bij rood of oranje licht',
        de: 'Rechtsabbiegen für Radfahrer bei Rot oder Gelb erlaubt',
      ),
      rule: LocalizedText(
        fr: 'Autorise uniquement les cyclistes à franchir le feu rouge/orange pour tourner à droite, en cédant le passage à tous les autres usagers. Une voiture qui brûle le feu commet une infraction du 3e degré (−5 pts).',
        nl: 'Laat enkel fietsers toe het rode/oranje licht voorbij te rijden om rechts af te slaan, mits voorrang te verlenen aan alle andere weggebruikers. Een auto door rood is 3e graad (−5 ptn).',
        de: 'Erlaubt nur Radfahrern, bei Rot/Gelb rechts abzubiegen, sofern sie allen anderen Vorrang gewähren. Ein Pkw bei Rot ist ein Verstoß 3. Grades (−5 Pkt.).',
      ),
      ruleRef: 'Art. 67.3 — B22 & AR 30/09/2005 (3e degré)',
      isMajorRisk: true,
    ),
    SignCatalogEntry(
      code: 'G_rain',
      category: SignCategory.subPanel,
      title: LocalizedText(
        fr: 'Panneau additionnel : chaussée mouillée / pluie',
        nl: 'Onderbord: nat wegdek / regen',
        de: 'Zusatztafel: nasse Fahrbahn / Regen',
      ),
      rule: LocalizedText(
        fr: 'La règle du signal principal (souvent une limitation de vitesse ou un danger) s’applique par temps de pluie ou chaussée mouillée.',
        nl: 'De regel van het hoofdbord (vaak snelheidsbeperking of gevaar) geldt bij regen of nat wegdek.',
        de: 'Die Regel des Hauptschildes (meist Tempolimit oder Gefahr) gilt bei Regen oder nasser Fahrbahn.',
      ),
      ruleRef: 'Art. 65.2 — Panneau additionnel',
    ),
    SignCatalogEntry(
      code: 'M2',
      category: SignCategory.subPanel,
      title: LocalizedText(
        fr: 'Excepté cyclistes',
        nl: 'Uitgezonderd fietsers',
        de: 'Ausgenommen Radfahrer',
      ),
      rule: LocalizedText(
        fr: 'Exempte les cyclistes de l’interdiction du signal principal (ex. sens unique limité autorisant les vélos à contresens).',
        nl: 'Stelt fietsers vrij van het verbod van het hoofdbord (bv. beperkt eenrichtingsverkeer voor fietsers).',
        de: 'Nimmt Radfahrer vom Verbot des Hauptschildes aus (z. B. Radfahren entgegen der Einbahnstraße).',
      ),
      ruleRef: 'Art. 65.2 — M2',
    ),
    SignCatalogEntry(
      code: 'M3',
      category: SignCategory.subPanel,
      title: LocalizedText(
        fr: 'Excepté cyclistes et cyclomoteurs classe A',
        nl: 'Uitgezonderd fietsers en bromfietsen klasse A',
        de: 'Ausgenommen Radfahrer und Kleinkrafträder Klasse A',
      ),
      rule: LocalizedText(
        fr: 'Exempte les cyclistes et les cyclomoteurs classe A (max 25 km/h), mais PAS les classes B ni les speed pedelecs (P).',
        nl: 'Stelt fietsers en bromfietsen klasse A (max 25 km/u) vrij, maar NIET klasse B noch speed pedelecs (P).',
        de: 'Nimmt Radfahrer und Kleinkrafträder Klasse A (max. 25 km/h) aus, jedoch NICHT Klasse B oder Speed-Pedelecs (P).',
      ),
      ruleRef: 'Art. 65.2 — M3',
    ),
    SignCatalogEntry(
      code: 'Xa_150m',
      category: SignCategory.subPanel,
      title: LocalizedText(
        fr: 'Distance jusqu’au danger ou à la prescription (150 m)',
        nl: 'Afstand tot het gevaar of voorschrift (150 m)',
        de: 'Entfernung bis zur Gefahrenstelle oder Vorschrift (150 m)',
      ),
      rule: LocalizedText(
        fr: 'Indique la distance exacte (sans flèches) séparant le panneau du début du danger ou de la règle annoncée.',
        nl: 'Geeft de exacte afstand (zonder pijlen) aan tussen het bord en het begin van het gevaar of voorschrift.',
        de: 'Gibt ohne Pfeile die genaue Entfernung bis zum Beginn der Gefahr oder der angekündigten Regel an.',
      ),
      ruleRef: 'Art. 65.2 — Type Xa',
    ),
  ];

  /// Regional speed limits comparison table (km/h unless stated otherwise).
  static const List<SpeedRuleRow> regionalSpeedRows = <SpeedRuleRow>[
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Agglomération',
        nl: 'Bebouwde kom',
        de: 'Geschlossene Ortschaft',
      ),
      brussels: '30 km/h',
      flanders: '50 km/h',
      wallonia: '50 km/h',
      note: LocalizedText(
        fr: 'Ville 30 généralisée à Bruxelles depuis le 01/01/2021.',
        nl: 'Stad 30 algemeen in Brussel sinds 01/01/2021.',
        de: 'Tempo 30 flächendeckend in Brüssel seit 01.01.2021.',
      ),
      signRef: 'F1a',
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Hors agglomération (route ordinaire)',
        nl: 'Buiten bebouwde kom (gewone weg)',
        de: 'Außerhalb geschlossener Ortschaften',
      ),
      brussels: '70 km/h',
      flanders: '70 km/h',
      wallonia: '90 km/h',
      note: LocalizedText(
        fr: 'Piège majeur : 70 km/h à Bruxelles/Flandre, 90 km/h en Wallonie.',
        nl: 'Grote valkuil: 70 km/u in Brussel/Vlaanderen, 90 km/u in Wallonië.',
        de: 'Wichtige Falle: 70 km/h in Brüssel/Flandern, 90 km/h in der Wallonie.',
      ),
      signRef: 'F3a',
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: '2×2 bandes avec séparation matérielle',
        nl: '2×2 rijstroken met fysieke middenberm',
        de: '2×2 Fahrstreifen mit baulicher Trennung',
      ),
      brussels: '120 km/h',
      flanders: '120 km/h',
      wallonia: '120 km/h',
      note: LocalizedText(
        fr: 'Uniquement avec séparation physique (terre-plein, glissière) et sans signalisation contraire.',
        nl: 'Enkel met fysieke scheiding (middenberm, vangrail) en zonder afwijkend bord.',
        de: 'Nur mit baulicher Trennung (Mittelstreifen, Leitplanke) und ohne abweichende Beschilderung.',
      ),
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Autoroute',
        nl: 'Autosnelweg',
        de: 'Autobahn',
      ),
      brussels: '70–120 km/h',
      flanders: '70–120 km/h',
      wallonia: '70–120 km/h',
      note: LocalizedText(
        fr: 'Vitesse minimale 70 km/h (en conditions normales de circulation).',
        nl: 'Minimumsnelheid 70 km/u (bij normale verkeersomstandigheden).',
        de: 'Mindestgeschwindigkeit 70 km/h (bei normalen Verkehrsbedingungen).',
      ),
      signRef: 'F5',
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Zone 30',
        nl: 'Zone 30',
        de: 'Zone 30',
      ),
      brussels: '30 km/h',
      flanders: '30 km/h',
      wallonia: '30 km/h',
      note: LocalizedText(
        fr: 'Reste valable après un carrefour jusqu’au panneau F4b.',
        nl: 'Blijft gelden voorbij een kruispunt tot bord F4b.',
        de: 'Gilt über Kreuzungen hinweg bis zum Schild F4b.',
      ),
      signRef: 'F4a',
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Zone cyclable',
        nl: 'Fietszone',
        de: 'Fahrradzone',
      ),
      brussels: '30 km/h',
      flanders: '30 km/h',
      wallonia: '30 km/h',
      note: LocalizedText(
        fr: 'Interdiction stricte aux véhicules à moteur de dépasser les cyclistes.',
        nl: 'Motorvoertuigen mogen fietsers strikt niet inhalen.',
        de: 'Striktes Überholverbot für Kraftfahrzeuge gegenüber Radfahrern.',
      ),
      signRef: 'F111',
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Zone résidentielle / de rencontre',
        nl: 'Woonerf / erven',
        de: 'Wohnbereich / Begegnungszone',
      ),
      brussels: '20 km/h',
      flanders: '20 km/h',
      wallonia: '20 km/h',
      note: LocalizedText(
        fr: 'Piétons prioritaires sur toute la largeur ; jeux autorisés.',
        nl: 'Voetgangers op volledige breedte; spelen toegelaten.',
        de: 'Fußgänger auf ganzer Breite; Spielen erlaubt.',
      ),
      signRef: 'F12a',
    ),
    SpeedRuleRow(
      label: LocalizedText(
        fr: 'Zone piétonne',
        nl: 'Voetgangerszone',
        de: 'Fußgängerzone',
      ),
      brussels: 'Au pas',
      flanders: 'Stapvoets',
      wallonia: 'Au pas',
      note: LocalizedText(
        fr: 'Accès très restreint ; allure du pas (~5 km/h) et priorité absolue aux piétons.',
        nl: 'Zeer beperkte toegang; stapvoets (~5 km/u) en absolute voorrang voor voetgangers.',
        de: 'Stark eingeschränkte Zufahrt; Schrittgeschwindigkeit (~5 km/h) und Vorrang für Fußgänger.',
      ),
    ),
  ];

  /// Essential distances, clearances, and statutory thresholds.
  static const List<DistanceRuleEntry> keyDistances = <DistanceRuleEntry>[
    DistanceRuleEntry(
      value: '5 m',
      label: LocalizedText(
        fr: 'Passage piétons, carrefour & piste cyclable',
        nl: 'Zebrapad, kruispunt & fietspad',
        de: 'Fußgängerüberweg, Kreuzung & Radweg',
      ),
      detail: LocalizedText(
        fr: 'Interdiction de s’arrêter et de stationner à moins de 5 m devant un passage pour piétons/cyclistes et à moins de 5 m d’un carrefour.',
        nl: 'Verbod om stil te staan en te parkeren op minder dan 5 m vóór een oversteekplaats en op minder dan 5 m van een kruispunt.',
        de: 'Halte- und Parkverbot innerhalb von 5 m vor einem Fußgänger-/Radüberweg sowie innerhalb von 5 m vor und nach einer Kreuzung.',
      ),
      ruleRef: 'Art. 24, 4° & 8°',
      signRef: 'F49',
    ),
    DistanceRuleEntry(
      value: '15 m',
      label: LocalizedText(
        fr: 'Arrêt de bus ou de tram',
        nl: 'Bus- of tramhalte',
        de: 'Bus- oder Straßenbahnhaltestelle',
      ),
      detail: LocalizedText(
        fr: 'Stationnement interdit à moins de 15 m de part et d’autre du panneau d’arrêt. L’arrêt (embarquement/déchargement) reste autorisé.',
        nl: 'Parkeren verboden op minder dan 15 m aan weerszijden van het haltebord. Stilstaan blijft toegelaten.',
        de: 'Parkverbot innerhalb von 15 m vor und nach dem Haltestellenschild. Halten bleibt erlaubt.',
      ),
      ruleRef: 'Art. 25.1, 2°',
    ),
    DistanceRuleEntry(
      value: '20 m',
      label: LocalizedText(
        fr: 'Feux de signalisation et signaux',
        nl: 'Verkeerslichten en verkeersborden',
        de: 'Verkehrsampeln und Verkehrsschilder',
      ),
      detail: LocalizedText(
        fr: 'Arrêt et stationnement interdits à moins de 20 m devant un feu ou signal si le véhicule risque de le masquer.',
        nl: 'Stilstaan en parkeren verboden op minder dan 20 m vóór een licht of bord als het voertuig dit kan verbergen.',
        de: 'Halte- und Parkverbot innerhalb von 20 m vor einer Ampel oder einem Schild, falls die Sicht verdeckt werden könnte.',
      ),
      ruleRef: 'Art. 24, 9°',
    ),
    DistanceRuleEntry(
      value: '1 m',
      label: LocalizedText(
        fr: 'Écartement en agglomération & stationnement',
        nl: 'Zijdelingse afstand bebouwde kom & parkeren',
        de: 'Seitenabstand in geschlossener Ortschaft & Parken',
      ),
      detail: LocalizedText(
        fr: 'Distance latérale minimale de 1 m pour dépasser un cycliste/piéton en agglomération, et 1 m d’espace devant/derrière un autre véhicule stationné.',
        nl: 'Minstens 1 m zijdelingse afstand bij inhalen van een fietser/voetganger in de bebouwde kom, en 1 m tussen geparkeerde voertuigen.',
        de: 'Mindestens 1 m Seitenabstand beim Überholen von Radfahrern/Fußgängern innerorts sowie 1 m Abstand vor/hinter parkenden Fahrzeugen.',
      ),
      ruleRef: 'Art. 40ter & 25.1, 7°',
    ),
    DistanceRuleEntry(
      value: '1,5 m',
      label: LocalizedText(
        fr: 'Écartement cycliste hors agglomération',
        nl: 'Zijdelingse afstand fietser buiten bebouwde kom',
        de: 'Seitenabstand Radfahrer außerorts',
      ),
      detail: LocalizedText(
        fr: 'Distance latérale minimale de 1,5 m pour dépasser un cycliste, cyclomoteur ou piéton hors agglomération.',
        nl: 'Minstens 1,5 m zijdelingse afstand bij het inhalen van een fietser, bromfietser of voetganger buiten de bebouwde kom.',
        de: 'Mindestens 1,5 m Seitenabstand beim Überholen von Radfahrern, Kleinkrafträdern oder Fußgängern außerhalb geschlossener Ortschaften.',
      ),
      ruleRef: 'Art. 40ter',
    ),
    DistanceRuleEntry(
      value: '3 m',
      label: LocalizedText(
        fr: 'Passage libre minimal sur la chaussée',
        nl: 'Minimale vrije doorgang op de rijbaan',
        de: 'Mindestbreite für freie Durchfahrt',
      ),
      detail: LocalizedText(
        fr: 'Stationnement interdit si la largeur de passage libre laissée sur la chaussée est inférieure à 3 m.',
        nl: 'Parkeren verboden wanneer de vrije doorgang op de rijbaan minder dan 3 m bedraagt.',
        de: 'Parkverbot, wenn die verbleibende freie Durchfahrtsbreite auf der Fahrbahn weniger als 3 m beträgt.',
      ),
      ruleRef: 'Art. 25.1, 7°',
    ),
    DistanceRuleEntry(
      value: '30 m / 100 m',
      label: LocalizedText(
        fr: 'Triangle de danger (panne)',
        nl: 'Gevarendriehoek (pech)',
        de: 'Warndreieck (Panne)',
      ),
      detail: LocalizedText(
        fr: 'Placé à au moins 30 m sur route ordinaire et au moins 100 m sur autoroute ou route pour automobiles (visible à 50 m).',
        nl: 'Op minstens 30 m op gewone wegen en minstens 100 m op autosnelwegen of autowegen (zichtbaar op 50 m).',
        de: 'Mindestens 30 m vor dem Fahrzeug auf normalen Straßen und mindestens 100 m auf Autobahnen/Kraftfahrstraßen (auf 50 m sichtbar).',
      ),
      ruleRef: 'Art. 51.2',
      signRef: 'F5',
    ),
    DistanceRuleEntry(
      value: '< 100 m',
      label: LocalizedText(
        fr: 'Feux antibrouillard arrière',
        nl: 'Achtermistlicht',
        de: 'Nebelschlussleuchte',
      ),
      detail: LocalizedText(
        fr: 'Obligatoire lorsque la visibilité est réduite à moins de 100 m (brouillard, chute de neige) et par forte pluie.',
        nl: 'Verplicht bij zichtbaarheid minder dan 100 m (mist, sneeuwval) en bij felle regen.',
        de: 'Pflicht bei Sichtweiten unter 100 m (Nebel, Schneefall) sowie bei starkem Regen.',
      ),
      ruleRef: 'Art. 30.1, 2°',
      signRef: 'G_rain',
    ),
    DistanceRuleEntry(
      value: '1,6 mm',
      label: LocalizedText(
        fr: 'Profondeur minimale des rainures de pneu',
        nl: 'Minimale profieldiepte van banden',
        de: 'Mindestprofiltiefe der Reifen',
      ),
      detail: LocalizedText(
        fr: 'Minimum légal de 1,6 mm dans les rainures principales sur au moins 3/4 de la bande de roulement.',
        nl: 'Wettelijk minimum van 1,6 mm in de hoofdgroeven over minstens 3/4 van het loopvlak.',
        de: 'Gesetzliches Minimum von 1,6 mm in den Hauptprofilrillen über mindestens 3/4 der Lauffläche.',
      ),
      ruleRef: 'AR 15/03/1968 Art. 34',
    ),
    DistanceRuleEntry(
      value: '0,5 ‰ / 0,2 ‰',
      label: LocalizedText(
        fr: 'Taux d’alcoolémie maximum',
        nl: 'Maximaal alcoholgehalte',
        de: 'Alkoholgrenzwert im Blut',
      ),
      detail: LocalizedText(
        fr: '0,5 g/l (0,22 mg/l air) pour les conducteurs ordinaires ; 0,2 g/l (0,09 mg/l air) pour les conducteurs professionnels.',
        nl: '0,5 g/l (0,22 mg/l uitgeademde lucht) voor gewone bestuurders; 0,2 g/l (0,09 mg/l) voor beroepsbestuurders.',
        de: '0,5 g/l (0,22 mg/l Atemluft) für normale Fahrer; 0,2 g/l (0,09 mg/l) für Berufskraftfahrer.',
      ),
      ruleRef: 'Loi 16/03/1968 Art. 34',
    ),
    DistanceRuleEntry(
      value: '1 m / 3 m',
      label: LocalizedText(
        fr: 'Dépassement arrière du chargement',
        nl: 'Uitstekende lading achteraan',
        de: 'Überstehende Ladung nach hinten',
      ),
      detail: LocalizedText(
        fr: 'Max 1 m en temps normal ; jusqu’à 3 m pour une charge indivisible signalée par un panneau carré rouge/blanc (50×50 cm).',
        nl: 'Max 1 m normaal; tot 3 m voor ondeelbare lading gemarkeerd met een rood-wit vierkant bord (50×50 cm).',
        de: 'Max. 1 m normal; bis zu 3 m bei unteilbarer Ladung mit rot-weißer Warntafel (50×50 cm).',
      ),
      ruleRef: 'Art. 46 & 47',
    ),
  ];

  /// Stopping distances based on the Belgian theory-exam rule-of-thumb:
  /// - `reactionM` = `(v / 10) * 3` (1 s reaction time)
  /// - `brakingDryM` = `((v / 10)^2) / 2`
  /// - `totalWetM` = `reactionM + brakingDryM * 2`
  static const List<StoppingDistanceRow> stoppingDistances =
      <StoppingDistanceRow>[
        StoppingDistanceRow(
          speedKmh: 30,
          reactionM: 9,
          brakingDryM: 4.5,
          totalDryM: 13.5,
          totalWetM: 18,
        ),
        StoppingDistanceRow(
          speedKmh: 50,
          reactionM: 15,
          brakingDryM: 12.5,
          totalDryM: 27.5,
          totalWetM: 40,
        ),
        StoppingDistanceRow(
          speedKmh: 70,
          reactionM: 21,
          brakingDryM: 24.5,
          totalDryM: 45.5,
          totalWetM: 70,
        ),
        StoppingDistanceRow(
          speedKmh: 90,
          reactionM: 27,
          brakingDryM: 40.5,
          totalDryM: 67.5,
          totalWetM: 108,
        ),
        StoppingDistanceRow(
          speedKmh: 120,
          reactionM: 36,
          brakingDryM: 72,
          totalDryM: 108,
          totalWetM: 180,
        ),
      ];

  /// High-yield Belgian exam checklist contrasting 3rd/4th-degree (`-5`)
  /// infractions against classic 2nd-degree (`-1`) traps.
  static const List<InfractionGuideEntry> majorInfractionChecklist =
      <InfractionGuideEntry>[
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Feu rouge brûlé',
            nl: 'Door rood licht rijden',
            de: 'Rote Ampel überfahren',
          ),
          detail: LocalizedText(
            fr: 'Ne pas s’arrêter devant un feu rouge fixe ou clignotant d’un passage à niveau.',
            nl: 'Niet stoppen voor een vast rood licht of rood knipperlicht aan een overweg.',
            de: 'Nichthalten bei roter Ampel oder rotem Blinklicht am Bahnübergang.',
          ),
          degree: '3e degré',
          penalty: -5,
          ruleRef: 'AR 30/09/2005, Art. 3, 1°',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Sens interdit / accès interdit (C1, C3)',
            nl: 'Verboden richting / toegang (C1, C3)',
            de: 'Einfahrt-/Durchfahrtsverbot (C1, C3)',
          ),
          detail: LocalizedText(
            fr: 'Franchir un signal C1 ou C3 sans bénéficier d’une dérogation (panneau additionnel M2/M3).',
            nl: 'Een bord C1 of C3 negeren zonder uitzonderingsonderbord (M2/M3).',
            de: 'Ein Schild C1 oder C3 ohne gültige Ausnahme (Zusatztafel M2/M3) missachten.',
          ),
          degree: '3e degré',
          penalty: -5,
          ruleRef: 'AR 30/09/2005, Art. 3, 2°',
          signRef: 'C1',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Téléphone en main ou hors support fixe',
            nl: 'Smartphone in de hand of buiten vaste houder',
            de: 'Handy in der Hand oder ohne feste Halterung',
          ),
          detail: LocalizedText(
            fr: 'Tenir, utiliser ou manipuler un appareil électronique mobile avec écran non fixé (y compris à l’arrêt au feu rouge).',
            nl: 'Een mobiel apparaat met scherm vasthouden of bedienen buiten een houder (ook voor rood licht).',
            de: 'Ein mobiles Gerät mit Bildschirm außerhalb einer festen Halterung halten oder bedienen (auch an roter Ampel).',
          ),
          degree: '3e degré',
          penalty: -5,
          ruleRef: 'Art. 8.4 & AR 30/09/2005',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Dépassement interdit (C35 / passage piétons / ligne continue)',
            nl: 'Verboden inhalen (C35 / zebrapad / doorlopende streep)',
            de: 'Überholverbot (C35 / Fußgängerüberweg / durchgezogene Linie)',
          ),
          detail: LocalizedText(
            fr: 'Dépasser par la gauche malgré C35, un véhicule arrêté devant F49, à un passage à niveau sans barrières (A47) ou en franchissant une ligne blanche continue.',
            nl: 'Links inhalen ondanks C35, een voertuig dat stopt voor F49, aan een overweg zonder slagbomen (A47) of over een doorlopende witte lijn.',
            de: 'Überholen links trotz C35, eines vor F49 haltenden Fahrzeugs, am unbeschrankten Bahnübergang (A47) oder über eine durchgezogene Linie.',
          ),
          degree: '3e degré',
          penalty: -5,
          ruleRef: 'Art. 17.2 & AR 30/09/2005, Art. 3',
          signRef: 'C35',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Non-respect d’un passage pour piétons (F49)',
            nl: 'Voetgangers geen voorrang verlenen op zebrapad (F49)',
            de: 'Vorrang am Fußgängerüberweg (F49) missachten',
          ),
          detail: LocalizedText(
            fr: 'Mettre en danger ou ne pas céder le passage à un piéton engagé ou s’apprêtant à traverser un passage F49.',
            nl: 'Geen voorrang verlenen aan een voetganger die oversteekt of op het punt staat over te steken.',
            de: 'Einen Fußgänger am Überweg F49 gefährden oder ihm den Vorrang verweigern.',
          ),
          degree: '3e degré',
          penalty: -5,
          ruleRef: 'Art. 40.4.2 & AR 30/09/2005, Art. 3, 19°',
          signRef: 'F49',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Autoroute / F9 : marche arrière, demi-tour ou sens inverse',
            nl: 'Autosnelweg / F9: achteruitrijden, keren of spookrijden',
            de: 'Autobahn / F9: Rückwärtsfahren, Wenden oder Geisterfahren',
          ),
          detail: LocalizedText(
            fr: 'Parmi les fautes les plus graves du Code belge : poursuivez toujours jusqu’à la prochaine aire ou sortie.',
            nl: 'Een van de zwaarste overtredingen in België: rijd altijd door tot de volgende parking of afrit.',
            de: 'Einer der schwersten Verstöße im belgischen Recht: Fahren Sie stets bis zur nächsten Ausfahrt oder Raststätte weiter.',
          ),
          degree: '4e degré',
          penalty: -5,
          ruleRef: 'Art. 21.4, 2° & 3° & AR 30/09/2005, Art. 4',
          signRef: 'F5',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'Passage à niveau fermé ou en cours de fermeture (A45)',
            nl: 'Gesloten of dalende slagbomen negeren (A45)',
            de: 'Geschlossenen oder schließenden Bahnübergang (A45) passieren',
          ),
          detail: LocalizedText(
            fr: 'Franchir un passage à niveau alors que les barrières bougent/sont abaissées ou que le signal sonore/lumineux est actif.',
            nl: 'Een overweg oversteken wanneer de slagbomen bewegen/dicht zijn of de lichten/bel werken.',
            de: 'Einen Bahnübergang überqueren, während sich die Schranken schließen/geschlossen sind oder Warnzeichen aktiv sind.',
          ),
          degree: '4e degré',
          penalty: -5,
          ruleRef: 'Art. 20.3 & AR 30/09/2005, Art. 4',
          signRef: 'A45',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'PIÈGE : ne pas respecter le panneau STOP (B5)',
            nl: 'VALKUIL: stopbord B5 negeren',
            de: 'FALLE: STOP-Schild (B5) missachten',
          ),
          detail: LocalizedText(
            fr: 'Contrairement à l’intuition, brûler un STOP (B5) ou un cédez-le-passage (B1) est une infraction du 2e degré (−1 point), et NON du 3e/4e degré.',
            nl: 'In tegenstelling tot wat velen denken, is een STOP (B5) of B1 negeren een overtreding van de 2e graad (−1 punt), en NIET 3e/4e graad.',
            de: 'Anders als oft vermutet ist das Überfahren eines STOP-Schilds (B5) oder B1 ein Verstoß 2. Grades (−1 Punkt), NICHT 3./4. Grades.',
          ),
          degree: '2e degré',
          penalty: -1,
          ruleRef: 'AR 30/09/2005, Art. 2',
          isTrapSecondDegree: true,
          signRef: 'B5',
        ),
        InfractionGuideEntry(
          title: LocalizedText(
            fr: 'PIÈGE : s’arrêter sur la bande d’arrêt d’urgence hors panne',
            nl: 'VALKUIL: stilstaan op de pechstrook zonder pech',
            de: 'FALLE: Halten auf dem Pannenstreifen ohne Panne',
          ),
          detail: LocalizedText(
            fr: 'S’arrêter ou stationner sur autoroute hors aire E9a sans panne ni accident (Art. 21.4, 4°) est du 2e degré (−1 point), alors que reculer/faire demi-tour est du 4e degré.',
            nl: 'Stilstaan of parkeren op de autosnelweg buiten E9a zonder pech (Art. 21.4, 4°) is 2e graad (−1 punt); keren/achteruitrijden is 4e graad.',
            de: 'Halten oder Parken auf der Autobahn außerhalb von E9a ohne Panne (Art. 21.4, 4°) ist 2. Grad (−1 Punkt); Wenden/Rückwärtsfahren ist 4. Grad.',
          ),
          degree: '2e degré',
          penalty: -1,
          ruleRef: 'Art. 21.4, 4° & AR 30/09/2005, Art. 2',
          isTrapSecondDegree: true,
          signRef: 'F5',
        ),
      ];

  /// Returns the catalog entry for the given SVG [code], or `null` if missing.
  static SignCatalogEntry? byCode(String code) {
    for (final entry in entries) {
      if (entry.code == code) {
        return entry;
      }
    }
    return null;
  }

  /// Returns all catalog entries belonging to [category].
  static List<SignCatalogEntry> byCategory(SignCategory category) {
    return entries
        .where((entry) => entry.category == category)
        .toList(growable: false);
  }
}
