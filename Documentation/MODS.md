# Serps Mods und Fallstudien

Die folgenden Pfade zeigen in die Quellordner. Die Originalbeschreibungen, Credits, Versionswerte und Abhängigkeiten stehen in den jeweiligen `meta.lsx`. Die [Modmetadaten](MODMETADATEN.md) ermöglichen die Suche nach ihrem Paket- oder Modulnamen. Für Änderungen gibt es die [Wartungsübersicht](MOD-WARTUNG.md) und die [konkreten Befunde](MOD-BEFUNDE.md).

## Regeländerungen und Bewegung

| Mod | Eingriff und Fundstelle |
|---|---|
| [SmallChanges](../SmallChanges_Serp) | `Shared_Serp.lua` bündelt ExtraData-Werte, Stats-Patches und Serverfunktionen für Segen/Fluch, Summoning, Leadership, NPC-Schwierigkeit, LoreMaster, Granaten, Speere und Nahrung. `BootstrapClient.lua` lädt die Stats-Änderungen. `BootstrapServer.lua` verarbeitet Spielereignisse und LeaderLib-Änderungen. In `info.txt` und `changelog.txt` sind weitere Details, etwa der UndeadFoodFix und der Hannag-Storyentwurf. Die Abdeckung eines konkreten Features anhand der aktiven Hooks und des PAKs ermitteln. |
| [APFreeMovement](../APFreeMovement_Serp) | Im Client-Stats-Load wird die Pawn-Freibewegung auf 4 AP gesetzt, Bewegung und aus Statseinträgen stammende Bewegungsboni werden angepasst. Der Server verteilt Talent und `MOVEMENTSPEED_HALF_SERP` und behandelt unter anderem Party-Beitritt, Kampfeintritt, Save-Laden und Wiederbelebung. Der Changelog erklärt die Korrektur des Basis-Werts sowie die Grenzen statischer Tooltips. |
| [SmallJump](../SmallJump_Serp) | Fügt `Projectile_CatFlight_Serp` als Jump-Stat hinzu. Serverlogik vergibt oder entfernt den Skill, die Client-Validierung begrenzt die Reichweite bei Höhenunterschieden. LeaderLib-Einstellungen ändern Reichweite, Kosten und Cooldown. Der Changelog nennt die Hotbar-Zuweisung für im Kampf erzeugte Beschwörungen. |
| [NoCooldownsOutsideCombat](../NoCooldownsOutsideCombat_Serp) | Setzt den ExtraData-Schlüssel für den Echtzeit-Cooldown von Once-per-Combat-Skills statisch auf 1. Der serverseitige `SkillCast`-Listener setzt außerhalb des Kampfes einen nichtnulligen `NRD_SkillGetCooldown` von bis zu 60 Sekunden auf 0, sofern der Charakter den Skill besitzt. |
| [CrossbowsScaleStrength](../CrossbowsScaleStrength_Serp) | Client-Bootstrap ändert bei `_Crossbows` und direkten Ableitungen Finesse-Requirements über `Ext.Stats.GetRaw`. Bei Crossbow-DeltaMods ersetzt er Finesse-Boost-Namen durch entsprechende Strength-Namen. Kommentar und Changelog erklären die Wahl von GetRaw und die nachträglich ergänzten Boosts. Für abweichende Vererbung und Ausrüstung mit unbekannten Boost-Namen gesondert vergleichen. |

## Rüstung, Status und Kontrollverlust

| Mod | Eingriff und Fundstelle |
|---|---|
| [ArmorBasedSavingThrows](../ArmorBasedSavingThrows_Serp) | Serverhook `BeforeStatusApply` verwendet eine Rest-/Maximalrüstungsquote und Modifikatoren. Er setzt je nach Wurf `PreventStatusApply` oder `ForceStatus`. Eigene Tabellen ergänzen bekannte Engine-Statuswerte. Ausnahmen berücksichtigen unter anderem erzwungene Anwendungen, Torturer, StatusTick und GM. Der zweite Hook behandelt `CanEnterChance`. Kommentar zur LeaderLib-Priorität beim Kombinieren beachten. |
| [ArmorPiercing](../ArmorPiercing_Serp) | `BeforeCharacterApplyDamage` konvertiert voreingestellt 10 % des geeigneten Schadens in `Piercing`. `ConvertDamageTypeTo` führt die Teilschäden zusammen, direkte Rüstungsschäden sind ausgenommen. Der alternative `ComputeCharacterHit`-Pfad ist auskommentiert. |
| [BalancedIndomitableForAll](../BalancedIndomitableForAll) | Server-Listener auf `CharacterStatusRemoved`; `Shared_Serp.lua` vergibt für definierte CC-Status `INDOMITABLE_SERP`. Dauer in Runden wird für Osiris mit 6 multipliziert. Der Mod verwendet einen eigenen Status neben dem offiziellen Talent. Der Changelog hält die Ergänzung für Fear fest. |
| [DebuffsInsteadChainCC](../DebuffsInsteadChainCC_Serp) | `Shared_Serp.lua` verwaltet Momentum/Lingering nach CC und ersetzt ausgewählte erneute gegnerische Kontrollversuche durch Debuffs. Aktive Pfade nutzen Entfernung und `BeforeStatusApply`, ergänzt um Status-Stats und LeaderLib-Regler. Bei Kombination mit anderen Status-Hooks ForceStatus, Listener-Priorität und Quelltyp prüfen. |
| [RandomTalentStatusEnemies](../RandomTalentStatusEnemies_Serp) | Server-Bootstrap vergibt gewichtete Buffs und Talente bei `ObjectEnteredCombat` in der `before`-Phase. `Shared_Serp.lua` enthält Auswahl, Startbedingungen und Stats-Korrekturen. `CMP_Talents_override.txt` ist eine separate Story-Quelle. Der [offizielle Magic-Cycles-Goal](VANILLA.md#story-und-offizielle-zusatzmodule) schränkt auf Spieler ein. Die tatsächliche Paket-/Story-Wirkung zusammen verifizieren. |

## Beschwörungen und Infusionen

| Mod | Eingriff und Fundstelle |
|---|---|
| [SuperchargeAnyone](../SuperchargeAnyone_Serp) | Kleinster Stats-Patch. Der Client ersetzt in `StatsLoaded` bei `Target_Supercharge` den Vanilla-Filter `Summon&!Dead` durch `Character&!Dead`. |
| [BuffAnySummon](../BuffAnySummon_Serp) | Helaene-basierte Lösung mit zwei automatisch vergebenen Infusions-Skills und Ice-Infusion-Daten. `Shared_Serp.lua` enthält die Stats-Transformationen, der Server vergibt die Skills nach Save-Laden, Party-Beitritt und Summoning-Änderungen. Die Metadaten verweisen auf PetPower als Nachfolger. |
| [PetPower](../PetPower_Serp) | Das eigentliche Modul heißt `SumImpr_Serp`. `Shared_Serp.lua` passt Infusions- und Beschwörungs-Stats an und ordnet Fähigkeiten je nach Element und Summon-Typ zu. `Server_ChangeDamageType.lua` enthält die im Server eingebundene Reforge-Logik. `Server_SurfacePath.lua` ist vorhanden, aber die Einbindung ist im Bootstrap auskommentiert. Die Beschreibung sieht PetPower als Alternative zum offiziellen Gift Bag. Infusionszuordnung und Element beim Beschwören auf Oberflächen sind im Changelog dokumentierte Fehlerstellen. |

## Oberflächen und Tooltips

| Mod | Eingriff und Fundstelle |
|---|---|
| [MoreSurfaceEffects](../MoreSurfaceEffects_Serp) | `RootTemplates/Surfaces.lsx` und `.lsf` enthalten die eigenen Oberflächendaten, dazu kommen `FOGBLIND_SERP` und der zugehörige Potion-Stat. Der Server-Bootstrap dokumentiert Template-Lookup und frühere Lua-Versuche, Statuslisten zur Laufzeit zu schreiben. Der lange auskommentierte Ersatzpfad ist historische Implementierung. |
| [MoreSurfaceEffectsWOBlind](../MoreSurfaceEffectsWOBlind_Serp) | Variante mit angepassten Elementstatus und Laufzeiten ohne FogBlind. Sie verwendet dieselbe Modul-UUID wie MoreSurfaceEffects. Als alternative Paketvariante behandeln. |
| [SmokeNoSightBlock](../SmokeNoSightBlock_Serp) | Setzt `CanSeeThrough` bei vier Smoke-Cloud-Templates auf `True`. In beiden MoreSurfaceEffects-Varianten steht das Feld etwa bei `SurfaceSmokeCloud` und `SurfaceSmokeCloudCursed` auf `False`. Für die Kombination die überlappenden Template-IDs und alle beabsichtigten Werte zusammen prüfen. |
| [ImprovedTooltips](../ImprovedTooltips_Serp) | Client-Bootstrap verknüpft Tooltip-Hooks, optionale Epip-Features, Shift-Eingabe und Konfiguration. `Shared.lua` bereitet Skills, Gegenstände, Status und Oberflächen auf. `helpers/GetSurfaces.lua` liest Rasterflags, `helpers/gameScriptStatusLogic.lua` bildet Teile der Vanilla-Regeln für Beschreibungstext nach. `helpers/non` enthält Hilfsstände und Dumps. `EpipCodex/Stati.lua` erweitert den Epip-Codex. LeaderLib-Einstellungen werden serverseitig gesendet und beim Client verarbeitet. |

## Skills, Rezepte und Ausrüstung

| Mod | Eingriff und Fundstelle |
|---|---|
| [AutoLearnSkills](../AutoLearnSkills_Serp) | Intern `AutoLearnSkill_Serp`. Der Server baut Skillbuch-Zuordnungen und prüft Level, Fähigkeiten und weitere Voraussetzungen. Er vergibt neue Skills in Timer-Blöcken und berücksichtigt Epips Unlearn-Feature. Die Konfigurationsdatei im Extender-Benutzerdatenbereich, Kommentare zu Respec und `unlearnableskills.txt` gehören zur Fehlersuche. Unbekannte Anforderungen werden laut Changelog als nicht automatisch lernbar behandelt. |
| [LearnALLSkillsOnSaveLoad](../LearnALLSkillsOnSaveLoad_Serp) | Nach `SavegameLoaded` weist der Server Skills per Warteschlange und `ProcObjectTimerFinished` zu. Die Notiz nennt Lag und mögliche Abstürze bei massenhafter Vergabe in einem Durchlauf. Hier werden auch versteckte und NPC-Skills einbezogen. |
| [SkillRefundEpip](../SkillRefundEpip_Serp) | Beide Bootstraps binden Epips `Features.UnlearnSkills` und `SkillbookTemplates` an. Beim Entlernen wird über den Server das passende Buch zurückgegeben. Version des konkreten Epip-Exports prüfen. |
| [Skill Collection](../Skill_Collection_Serp) | Neue Skills und Status, Buch-/Crafting-/Loot-Daten, Templates, Lokalisierung und Assets aus mehreren Modvorlagen. Server-Listener ergänzen reaktive Effekte, Statuswechsel und Skillvergabe. `Helaene_Ranger_Scripts.txt` ist ein Story-Goal. `OsiToolsConfig.json` verwendet denselben `ModTable`-Wert wie AutoLearnSkills. Die Namensraumzuordnung beim gemeinsamen Laden ist prüfbedürftig. Credits stehen in den Metadaten. |
| [Skilledup](../Skilledup_Serp) | Händler-NPCs in mehreren Akten über `Levels/*/Characters`, RootTemplates und `TreasureTable.txt`. Bei Händleränderungen Charakterinstanz, Template, Stats und Loot-Tabelle gemeinsam verfolgen. |
| [UnlockAllRecipes](../UnlockAllRecipes_Serp) | Server-Bootstrap reagiert auf Save-Laden und schaltet Rezepte frei. Rezeptdaten und Freischaltzustand im Save getrennt untersuchen. |
| [EquipmentSets](../EquipmentSets_Serp) | Rucksack und Umschaltobjekt sind eigene Stats/Templates. `ExchangeEquipment` verarbeitet Inventar und Ausrüstungsslots über NRD-Ausrüstungsfunktionen. Der Server reagiert auf Itembenutzung, Save-Laden und Kampfeintritt. Prüffälle für Zweihand und Offhand, uninteressante Gegenstände, unpassende Voraussetzungen, mehrfaches Wechseln und knappe AP. |

## Mod-Verwaltung, Paketreferenz und Diagnose

| Mod | Eingriff und Fundstelle |
|---|---|
| [ModsEnabler](../ModsEnabler_Serp) | Zieht Module über die Dependencies in `meta.lsx` ein. Die lokale `Info.txt` enthält eine historische Kopie der Liste und nennt Animal Empathy und Divine Talents als im Spiel zusätzlich aktivierte Gift Bags für bestimmte Charakterbogen-Anzeigen. Verfügbarkeit und UUIDs in der aktuellen Metadatei kontrollieren. |
| [CrashModExtender](../CrashModExtender) | Isolierte v60-Reproquelle. Der Client-Bootstrap enthält den problematischen `StatsLoaded`-/Sync-Pfad und kommentierte Varianten. Einzelbeobachtung für den lokalen Stand. |
| [Sadha Expansion Redo](../Sadha_ExpansionRedo_25b61429-1f31-4a5d-83c3-e6e21d5fc155.pak) | Im Repo als PAK. Externe entpackte Referenz `unpacked Mods/Sadha_ExpansionRedo/Mods/ATestRedo_25b61429-1f31-4a5d-83c3-e6e21d5fc155` mit Mod- und Kampagnenressourcen. Metadaten beschreiben erweiterte Interaktionen mit Sadha. Vor einer Änderung die Paket-/Exportversion abgleichen. |

## Querverbindungen für Änderungen

- **Historische Notizen abgleichen.** `SmallChanges_Serp/info.txt` nennt die direkte Vergabe von BeastMaster. Der Changelog erklärt den Wechsel zu versteckten Status. Im aktuellen `Shared_Serp.lua` verarbeitet `ChangeBeastMaster` mehrere einzelne `MAX_SUMMONS_INC_SERP_*`-Status. Bei einer Änderung dieses Features sind daher der aktive Statuspfad und der Umgang mit bestehenden Saves maßgeblich.
- **Status-Hooks.** Für eine Kombination von ArmorBasedSavingThrows, DebuffsInsteadChainCC und BalancedIndomitable eine Spur vom Statusversuch über Armor/Immunität bis zu Entfernung oder Folgeeffekt aufzeichnen. Jeweils ergebnislosen und erfolgreichen Statusversuch einbeziehen.
- **Stats und Tempo.** APFreeMovement, SmallJump und SmallChanges berühren unterschiedliche Aspekte der Mobilität. Die Kosten einer Aktion, zurücklegbare Distanz, Animationstempo und Client-Reichweitenanzeige getrennt vergleichen.
- **Infusionen.** Bei BuffAnySummon, PetPower und dem Gift Bag dieselben Skill-/Status-IDs, Story-Abhängigkeiten, erteilte Skills und Template-Regeln auf Konflikte prüfen. Besonders relevant sind ursprünglicher Beschwörungstyp, aktuelle Infusion, Boden und Wiederladen.
- **Epip.** `unpacked Mods/Epip` ist die Funktionsreferenz für Feature-IDs und Tooltips. `Osiris Data/Epip` ist der getrennte Einstellungsstand. Bei gemeinsamem Einsatz von AutoLearnSkills und SkillRefund den Weg Entlernen → Buchrückgabe → Reload/Respec prüfen.
- **LeaderLib.** Die entpackte Referenz enthält `Shared/Settings/ModSettingsConfigLoader.lua` und `Shared/Classes/ModSettings/ModSettings.lua`. Diese Stellen erklären, wie das modseitige `ModSettingsConfig.json` verarbeitet wird. Die GitHub- und lokale Serp-Variante als getrennte Versionen behandeln.
