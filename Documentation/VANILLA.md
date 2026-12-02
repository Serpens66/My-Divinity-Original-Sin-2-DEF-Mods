# Vanilla-Verhalten und Implementierung

Die Pfade beginnen, soweit angegeben, in [`UnpackedVanillaPAK`](QUELLEN.md). `Public/Shared` liefert die gemeinsamen Regeln und Ressourcen. `Public/DivinityOrigins_1301db3d-1f54-4e98-9be5-5094030916e4` ergänzt Inhalte der Kampagne. Bei doppelten Einträgen die Herkunft und Ladereihenfolge prüfen. Das Kapitel hält Befunde aus dem lokalen Export fest. Die Funktionen innerhalb des Spiel-Executables bleiben beim Lesen dieser Dateien offen.

## Gemeinsame Spielregeln und Skills

| Regel | Befund im DE-Export | Eigener Eingriff |
|---|---|---|
| Schleichen, Gedächtnis, Lebensraub, Leadership | `Public/Shared/Stats/Generated/Data/Data.txt` enthält `SneakDefaultAPCost=4` (Z. 261), `CharacterBaseMemoryCapacity=3` (177), `SkillAbilityLifeStealPerPoint=10` (327) und `LeadershipRange=8` (207). | [SmallChanges](MODS.md#regeländerungen-und-bewegung) schreibt 2, 5, 7 und 12 über `Ext.ExtraData` und besitzt zusätzliche Leadership-Logik. |
| Abklingzeit außerhalb des Kampfes | Dieselbe Datei setzt `Once Per Combat Skill Realtime Cooldown` auf 60 (Z. 29). Skills besitzen davon getrennt ihr jeweiliges Feld `Cooldown`. | [NoCooldownsOutsideCombat](MODS.md#regeländerungen-und-bewegung) setzt den globalen Schlüssel auf 1 und behandelt kurze aktive Cooldowns im Server-Listener. |
| Armbrüste | `Public/Shared/Stats/Generated/Data/Weapon.txt:1707` definiert `_Crossbows` mit `Requirements "Finesse 12"`. Konkrete Waffen können davon erben. | CrossbowsScaleStrength bearbeitet das Requirement und passende DeltaMod-Boosts. Der native Pfad der Schadensskalierung ist separat zu verifizieren. |
| Bless | `Public/Shared/Stats/Generated/Data/Skill_Target.txt:412` definiert `Target_Bless` mit 1 AP, 1 Source, 1 Memory, Cooldown 3 und der Eigenschaft `BLESSED,100,2;Bless`. `!Tagged:BLOCK_BLESS` schließt markierte Ziele aus. | SmallChanges ändert unter anderem Kosten und Erhalt von Bless und Curse. Kampagnenvergabe zusätzlich in der Story verfolgen. |
| Supercharge und Power Infusion | In derselben Datei beschränkt `Target_Supercharge` (Z. 5478) Ziele per `Summon&!Dead` und trägt `SUPERCHARGE,100,2` auf. `Target_PowerInfusion` (Z. 892) prüft `MySummon` und die Incarnate-Tags, dann greift `INF_POWER`. | SuperchargeAnyone öffnet den Zielfilter. BuffAnySummon und PetPower ändern außerdem Infusionspfade und vergebene Fähigkeiten. |

`Stats/Generated/Structure/Modifiers.txt` und `Structure/Base/ValueLists.txt` beschreiben Felder und Werte. Bei einem Skill die `using`-Kette, `SkillProperties`, `TargetConditions`, Anforderungen, Flags und die Template-/Lokalisierungsreferenzen verfolgen. `SkillSet.txt` beschreibt Skillgruppen. `Equipment.txt`, `TreasureTable.txt` und `ItemCombos.txt` helfen beim Nachvollziehen von Ausrüstung, Händlern und Rezepten. Ein Skill, das zugehörige Buch, die Händlerverfügbarkeit und ein Crafting-Rezept sind getrennte Dateneinträge.

## Schaden, Rüstung und Status

1. In `Public/Shared/Stats/Generated/Data/Status_*.txt` Status-ID, Typ, `SavingThrow`, Stack-ID, Immunitätsdaten und verlinkten Effekt ermitteln. `Status_KNOCKED_DOWN.txt:13` weist `KNOCKED_DOWN` der physischen Rüstung zu. `Status_INCAPACITATED.txt` enthält `FROZEN`.
2. In [Statuses.gameScript](../../../UnpackedVanillaPAK/Public/Shared/Scripts/Game/Statuses.gameScript) die Wechselwirkung lesen. Der WET-Block ab Z. 161 kann `BURNING` zur Entfernung vormerken oder bei `CHILLED` zu `FROZEN` wechseln. Weitere Zweige behandeln vorhandene Zustände. Für Reinigung sowohl die eingehende Status-ID als auch die entfernten Status-IDs suchen.
3. Rüstungsprüfung, Statusversuch, tatsächliches Anwenden und Folgeeffekt separat verfolgen. Bei ungeklärtem Verhalten die Fälle mit einer vorhandenen Immunität, erzwungenem Status, Torturer oder Quelle Oberfläche wiederholen. Die öffentlich zugänglichen Daten geben das konfigurierte SavingThrow-Feld an. Die exakte native Auswertungsreihenfolge ist für den konkreten Fall offen.
4. Für Schadensformeln dient das lokale Extender-`LuaScripts/Libs/Game.Math.lua` als Vergleichsimplementierung. Es gehört zum Extender. Ein weiterer Anker ist dessen `Lua/Server/LuaServer.cpp`, das vor Statusanwendung und vor Schadensanwendung Events auslöst.

[ArmorBasedSavingThrows, ArmorPiercing und die CC-Mods](MODS.md#rüstung-status-und-kontrollverlust) greifen an verschiedenen Punkten dieser Kette ein. Für einen neuen Status-Mod zuerst entscheiden, welcher Punkt die gewünschte Wirkung steuert.

## Oberflächen und Sicht

Oberflächentypen und Template-Eigenschaften wie Lifetime, Sichtblockade und zugewiesene Statuslisten in den `RootTemplates` und in `Public/Shared/Scripts/Game/Surfaces.gameScript` suchen. Boden und Wolke, ihre Transformationen und Statusfolgen als getrennte Pfade verfolgen. Die Konvertierung des Templates nach LSX macht insbesondere Template-UUID, Name, Statusbedingungen und Flags lesbar.

Für den sichtbaren Tooltip verwendet ImprovedTooltips die Rasterflags und Daten aus Status und Oberfläche. Der Tooltip ist eine abgeleitete Darstellung. [MoreSurfaceEffects und SmokeNoSightBlock](MODS.md#oberflächen-und-tooltips) ändern Oberflächenressourcen.

## Story und offizielle Zusatzmodule

- **Basisspiel.** `Mods/Shared/Story/RawFiles/Goals` enthält gemeinsame Goals wie `__Combat.txt`, `_Global_SavegamePatching.txt`, `_Trade.txt` und `GLO_Resting.txt`. Die Origins-Modulstruktur enthält Kampagnen- und Levelbezug, Dialoge und Figuren. `story_header.div` dient zur Signatursuche. `story.div` ist kompilierte Story. Eine vorhandene `story.div.osi` als Exportansicht mit dem Goal-Quelltext abgleichen.
- **Divine Talents.** `Mods/CMP_DivineTalents_Kamil/Story/RawFiles/Goals/CMP_Talents.txt` behandelt Indomitable, dessen Cooldown und Magic Cycles. Nach Entfernung von `INDOMITABLE` setzt der Goal `INDOMITABLE_CD` für 12 Sekunden (Z. 66–68). Ein eigener Zweig für `CharacterStatusAttempt` entfernt vorhandenes `KNOCKED_DOWN` (Z. 70–76). Magic Cycles prüft beim Kampfeintritt das Talent und die Spielerzuordnung (ab Z. 81). [RandomTalentStatusEnemies und BalancedIndomitable](MODS.md#rüstung-status-und-kontrollverlust) ändern andere Teile dieses Ablaufs.
- **Pet Power.** In `Public/CMP_SummoningImproved_Kamil/Stats/Generated/Data` stehen die Gift-Bag-Varianten von Infusionen. Beispielsweise kommt `Target_IceInfusion` sowohl in Shared als auch in diesem Modul vor. Für eine Baseline mit aktivem Gift Bag beide Definitionen vergleichen. [PetPower_Serp](MODS.md#beschwörungen-und-infusionen) liefert eine alternative Umsetzung.
- **Weitere offizielle Inhalte.** Unter anderem `ArmorSets`, `CMP_FTJRespec_Kamil`, `AS_BlackCatPlus`, `CMP_CraftingOverhaul` und `Shared_DOS` im Export separat benennen. Modulmetadaten und das Ladeprofil belegen, ob sie beim untersuchten Durchlauf aktiv waren.

### Fallvergleich Hannag

Im Origins-Goal `Story/RawFiles/Goals/RC_BF_CorneredSourcerer.txt` ab Z. 399 registriert die Story den Annäherungstrigger für die Magister und lässt Hannag beim Eintritt eines solchen Magisters in den Trigger zur Selbstverbrennung übergehen. Im [Serp-Quelltext](../SmallChanges_Serp/Mods/SmallChanges_Serp/Story/RawFiles/RC_BF_CorneredSourcerer_Serp.txt) kommen bei der Triggerregistrierung **und** beim Auslösen Bedingungen hinzu, die Hannag im Kampf voraussetzen. Das PAK enthält die Textdatei. SmallChanges registriert den Dateipfad in `Shared_Serp.lua:1165` als Override. Für die Wirkung im Spiel bleibt relevant, wann der Story-Loader diesen Pfad bei neuem und bestehendem Save nutzt.
