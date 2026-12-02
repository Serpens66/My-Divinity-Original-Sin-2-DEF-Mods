# Befunde und Korrekturen

Stand 2. Dezember 2026. **Lua-Test** bedeutet, dass der konkrete Repo-Code isoliert unter Lua 5.3 mit nachgebildeten Spielaufrufen ausgeführt wurde. **Quellbefund** bezeichnet direkt überprüfte Aufrufe, Dateien oder Bedingungen. Die Wirkung im Spiel ist separat zu prüfen. Die zugehörigen Einstiege und Prüffälle sämtlicher Mods stehen in der [Wartungsübersicht](MOD-WARTUNG.md).

## Aktueller Korrekturstand

| Mod | Änderung und Prüfung |
|---|---|
| SmallJump | Der Server wertet die Osiris-Integer-Rückgabe ausdrücklich aus. Der Client begrenzt den Höhenbonus bei 50 %. Seit 1.0.0.5 werden die Einstellungen beim Laden und bei Änderungen für Hauptfiguren, Teilnehmer laufender Kämpfe, aktive Beschwörungen und geladene Figuren mit bereits vorhandenem Sprung angewendet. Unbeteiligte NPCs ohne Sprung erhalten ihn weiterhin erst bei Kampfeintritt. Der Repro mit dem Umschalten im laufenden Kampf besteht isoliert. Der tatsächliche Cast bleibt Ingame-Prüfpunkt. |
| SmallChanges | Beschwörungsstufen 9–11 erhalten dieselben drei Zusatzstatus. Schwellen und Wechsel in beide Richtungen getestet. Der Hannag-Override bleibt ein eigener Ingame-Prüfpunkt. |
| EquipmentSets | Erst nach Bestätigung des ausgerüsteten Items im Zielslot werden verdrängte Gegenstände bewegt und AP-Zähler, Cooldown und Erfolgsmeldung aktualisiert. Der Code lässt die Engine die Offhand beim Zweihandwechsel behandeln und verschiebt sie anschließend, falls sie verdrängt wurde. Tests mit abgelehntem Ausrüsten, anschließendem Erfolg und Zweihandwechsel bestanden. Verhalten der nativen Equip-Funktion bei AP-Mangel, gesperrtem Schild und im Mehrspieler weiterhin im Spiel prüfen. |
| AutoLearnSkills und LearnALLSkillsOnSaveLoad | Eigene Timer-Namen, maximal 50 Einträge pro Batch und Abbruch der vorherigen Planung beim Neustart der jeweiligen Warteschlange. Alte gemeinsame Timer können auslaufen. Beim Laden wird die Warteschlange aus dem tatsächlichen Skillbesitz neu aufgebaut. Bei mehreren Büchern behält AutoLearn das erste zulässige Buch als Quelle für Anforderungen und Preis. Der Test mit 52 Skills und einem unzulässigen ersten Buch prüft beide Timer und die gezielte Preisänderung. |
| AutoLearnSkills und SkillRefundEpip | Wrapper werden nur um eine vorhandene Funktion gelegt. Sie reagieren jeweils auf den Übergang von vorhandenem zu entferntem Skill und reichen die Rückgabewerte der ursprünglichen Funktion durch. Beide Ladereihenfolgen, Ablehnung, wiederholter Aufruf und fehlende aufrufbare Epip-Funktion isoliert geprüft. Seit AutoLearnSkills 1.0.0.6 liest jeder Timer-Block die aktuelle Entlernliste erneut. Im Repro mit 52 Skills blieb der zwischen zwei Blöcken entlernte Skill entfernt. Der nächste berechtigte Skill wurde vergeben. |
| Skill Collection | Eigener Lua-Namensraum `Skill_Collection_Serp`. Beide Namensräume koexistieren im Test mit dem Extender-Bootstrap. Die Modul-UUID und AutoLearns savegebundene Variable behalten ihre Identität. |
| RandomTalentStatusEnemies | Die Override-Ziele zeigen auf das eigene Modul. Der optionale Osiris-Call verwendet die übergebene GUID. Zielpfade im neuen PAK und Call mit gültiger GUID geprüft. Den kompilierten Gift-Bag-Story-Stand im Spiel prüfen. |
| PetPower | Der ins Leere zeigende Story-Override wurde entfernt. Der Modulbeschreibung entsprechend läuft PetPower mit deaktiviertem offiziellen Pet-Power-Gift-Bag. Der auskommentiert eingebundene SurfacePath-Versuch ist wieder parsbar und bleibt deaktiviert. |
| Sadha Expansion Redo | PAK-seitige Reparatur in 1.0.0.48, auf Basis von 1.0.0.47. Der Server lädt das Lua-Skript mit dem modulrelativen Include und vergleicht die UUID des übergebenen Objekts. Der Client registriert keinen Osiris-Listener. Die Konfiguration nennt den bereits vom Extender als Fallback verwendeten UUID-Namensraum ausdrücklich. Isoliert mit Sadha in drei GUID-Darstellungen, einem anderen Charakter und einem Item geprüft. Das CharacterScript und die Kampagnenressourcen bleiben Teil desselben Pakets. |

[Paketprüfung und offene Ingame-Abdeckung](PRUEFUNG.md#prüfung-der-korrekturen)

### Neue Versionen und Changelogs

| Version | Mods |
|---|---|
| 1.0.0.1 | [LearnALLSkillsOnSaveLoad](../LearnALLSkillsOnSaveLoad_Serp/changelog.txt), [SkillRefundEpip](../SkillRefundEpip_Serp/changelog.txt), [Skill Collection](../Skill_Collection_Serp/changelog.txt) |
| 1.0.0.2 | [EquipmentSets](../EquipmentSets_Serp/changelog.txt) |
| 1.0.0.5 | [SmallJump](../SmallJump_Serp/changelog.txt), [RandomTalentStatusEnemies](../RandomTalentStatusEnemies_Serp/changelog.txt), [PetPower](../PetPower_Serp/changelog.txt) |
| 1.0.0.6 | [AutoLearnSkills](../AutoLearnSkills_Serp/changelog.txt) |
| 1.0.0.8 | [SmallChanges](../SmallChanges_Serp/changelog.txt) |
| 1.0.0.48 | [Sadha Expansion Redo](../Sadha_ExpansionRedo_changelog.txt) |

## Befunde vor der Korrektur

Die folgenden Repros beschreiben den Ausgangsstand. Dateizeilen beziehen sich auf diesen Stand.

## SmallJump

- **Lua-Test, NPC-Schalter.** Im Server-`BootstrapServer.lua` ab Z. 44 wird `Osi.CharacterIsPlayer(charGUID)` direkt als Bedingung verwendet. Der Vanilla-Header deklariert einen Integer-Ausgabewert. Bei Rückgabe 0 für einen NPC, `AddForNPC=0` und `AddForSummons=1` hat der echte `ObjectEnteredCombat`-Handler im isolierten Test dennoch den Sprung vergeben. In Lua zählt 0 als wahr. Dieselbe Abfrage wird beim Hotbar-Pfad verwendet. Beide Stellen und die Verteilung beim Umschalten des Settings gemeinsam prüfen.
- **Lua-Test, Höhenlimit.** Im Client-`BootstrapClient.lua` ab Z. 17 ist der Höhenanteil linear und läuft über die beschriebenen 50 % hinaus. Bei Basisradius 7 m und Höhenunterschied 8 m akzeptierte der Custom-Validator ein 12,04 m entferntes Ziel. Die vorgesehene Obergrenze wäre 10,5 m. Für eine Änderung auch die Distanzberechnung, die Default-Validierung der Engine und den serverseitigen Cast prüfen.

## SmallChanges

- **Lua-Test, Summoning 11.** `Shared_Serp.lua` in `ChangeBeastMaster` hat einen Zweig für 9 bis unter 11 und dann für 12 bis unter 15. Bei 11 führt der Aufruf keine Statusänderung aus. Nach einem Wechsel von oben, von unten oder einem frischen Save kann deshalb unterschiedlicher vorheriger Zustand erhalten bleiben. Die gewünschte Zuordnung für 11 am Schwellenmodell bestätigen und beim Test beide Wechselrichtungen abdecken.
- **Quellbefund, Hannag.** Der Pfad-Override ist bei Lua-Bootstrap aktiv und zeigt auf die vorhandene Textdatei. Der Vanilla-Goal aus installiertem `Patch1.pak` ist bytegleich mit der Referenz. Zu prüfen bleibt die Auswahl des Goals bei Story-Kompilierung bzw. Merge beim Laden eines vorhandenen Spielstands.

## EquipmentSets

- **Lua-Test, fehlgeschlagener Tausch.** Der Wechsel ruft `NRD_CharacterEquipItem` in `BootstrapServer.lua` ab Z. 125 auf. Die Extender-Implementierung in `Osiris/Functions/CharacterFunctions.cpp:238` ist ein Call ohne Erfolgsausgabe und kann vor der Mutation zurückkehren. Mit einem nachgebildeten No-Op-Equip verschob der Mod trotzdem das vorherige Item, meldete einen Erfolg und startete den Cooldown. Bei einer Korrektur den Zielslot nach dem Call prüfen und die Zweihand-Vorabmutation und AP-/Cooldown-Buchung gemeinsam behandeln. Ob der Fehler im echten Spiel beispielsweise bei zu wenig AP eintritt, bleibt Ingame-Prüfpunkt.

## AutoLearnSkills, Skill Collection und SkillRefund

- **Lua-Test, ModTable.** Beide Manifeste von AutoLearnSkills und Skill Collection tragen `AutoLearnSkill_Serp` in `OsiToolsConfig.json`. Mit der tatsächlichen Funktion `Ext._LoadBootstrap` aus `BuiltinLibrary.lua:78` überschreibt die zweite Registrierung den gemeinsamen öffentlichen `Mods`-Eintrag, während das zuerst erzeugte Environment weiterhin eigenständig existiert. Eine Namensänderung für Skill Collection an den dortigen Verwendungen, externen Zugriffen und möglichen Save-Daten prüfen. Die UUID-basierte Variable `UnlearnedSkills` von AutoLearnSkills separat behandeln.
- **Quellbefund, Timer-Namen.** AutoLearnSkills und LearnALLSkillsOnSaveLoad veröffentlichen beide `ProcObjectTimer(..., "LearnNextXSkills", ...)` und abonnieren denselben Abschlussnamen. Beide Funktionen bearbeiten eigene Warteschlangen, wenn dieser Name eintrifft. Bei gemeinsam geladenen Mods den Abschluss eines einzelnen Timers an beiden Callbacks verfolgen. Für eine Umbenennung bestehende Timer in Saves berücksichtigen.
- **Quellbefund, Buchauswahl.** AutoLearn liest mehrere Bücher zu einem Skill, bricht jedoch die Iteration nach dem ersten Fund ab, auch wenn dieses Buch im Filter scheitert. Ein Skill mit gesperrtem ersten Buch und regulärem zweitem Buch ist der gezielte Prüffall. Die Auswahlregel und Wertänderung von Büchern im selben Auftrag bewusst festlegen.
- **Lua-Test, SkillRefund-Wrapper.** `BootstrapServer.lua:29` prüft `type(old_UnlearnSkill=="function")`. Verglichen wird damit der Wert und der Typ des daraus resultierenden Booleans. Ein wahrer, nicht aufrufbarer Wert führte im isolierten Test zunächst zur Buchvergabe und anschließend zu einem Lua-Fehler. Im untersuchten Epip-Export ist das ursprüngliche Feld eine Funktion. Der Pfad zur Ablehnung eines Unlearn oder zu einem Hook eines weiteren Mods ist die relevante Integrationsprüfung. Der lokale Epip-Export unterstützt den alten Namen `Features.UnlearnSkills` über die Präfixauflösung in `Tables/Epip.lua`.

## Datei-Overrides und Osiris-Einstieg

- **Quellbefund, RandomTalentStatusEnemies.** Die beiden aktiven Override-Ziele in `Shared_Serp.lua:407` zeigen auf `SmallChanges_Serp`. Der abgeglichene SmallChanges-Quellordner und sein PAK enthalten die Zieldateien dort nicht. `CMP_Talents_override.txt` und `Skill_Projectile.txt` liegen im Quellordner und PAK von RandomTalentStatusEnemies. Nach einem Pfadfix den Gift-Bag-Goal und die Projektil-Stats mit und ohne Divine Talents vergleichen.
- **Lua-Test, RandomTalentStatusEnemies.** Der separat registrierte Osiris-Call nimmt `charGuid` entgegen, verwendet anschließend `charGUID`. Bei `HowToAddRandomTalents="Live"` erreicht der Pfad die Ally-Prüfung mit `nil`. Der reguläre Kampf-Listener übergibt seinen Parameter an `OnUnitCombatEntered`, sodass der Befund den zusätzlichen Einstieg betrifft.
- **Quellbefund, PetPower.** Ein aktiver `AddPathOverride` in `Shared_Serp.lua:528` zielt auf `CMP_SummoningImproved_Statuses_Serp.txt`. Im bytegleichen Quell-/PAK-Stand existiert nur `CMP_SummoningImproved_Statuses_Serp - outcommented.txt`. Der Infusionspfad über den Lua-Statuslistener und die gültigen CharacterScript-Overrides sind separate Einstiege. Bei einer Änderung das beabsichtigte Verhalten bei aktivem und inaktivem Gift Bag klären und den Story-Pfad passend prüfen.
- **Lua-Test, Sadha-PAK.** Die ausgelieferte Version 268435503 enthält `KF_ATRD_SadhaLuaImmortality.lua`. Der Listener erhält `objectGUID`, verwendet im Vergleich aber `charGUID`. Der direkt aus dem PAK extrahierte Listener hat bei Übergabe der exakten Sadha-GUID im isolierten Test `CharacterSetImmortal` nicht aufgerufen. Beide Bootstraps versuchen, die Datei einzubinden. Ingame den serverseitigen Einstieg und die Wechselwirkung mit dem separaten SmallChanges-Immortality-Pfad prüfen.

## Lua-Syntax und Nutzung

Alle **50 Lua-Dateien** unter dem Story-Lua-Baum der Mod-Quellen mit Lua 5.3 geparst. 48 waren syntaktisch gültig. Die folgenden zwei Dateien liegen als Hilfs- oder Versuchscode im Quellbaum und in den jeweiligen PAKs.

| Datei | Befund und aktiver Bezug |
|---|---|
| `ImprovedTooltips_Serp/.../helpers/non/chatgpt_base.lua` | Syntaxfehler nahe `the` in Z. 4. Die Bootstraps binden `Shared.lua`, die vorgesehenen Helfer und ggf. den Codex ein. Für diese Datei wurde kein aktiver Include gefunden. |
| `PetPower_Serp/.../Server_SurfacePath.lua` | Syntaxfehler am Ende des Osiris-Callbacks ab Z. 29. Der einzige Bootstrap-Include ist auskommentiert. Relevanz entsteht, wenn das Feature später aktiviert wird. |
