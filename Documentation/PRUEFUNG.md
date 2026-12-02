# Prüfung und Abdeckung

Stand 2. Dezember 2026. Die Dokumentation baut auf dem lokalen Daten- und Quellstand auf.

## Belegarten

| Beleg | Was er trägt |
|---|---|
| Vanilla-Ressource | Konkreter Wert, Statuszweig, Story-Regel oder Verknüpfung im Export. Die aktive Modulreihenfolge entscheidet über die Wirkung im Zielprofil. |
| Mod- oder Extender-Quellcode | Registrierter Hook, Datentransformation oder API-Implementierung im untersuchten Stand. Inaktive Zweige und Diagnosecode separat erkennen. |
| PAK-Vergleich | Einträge, Pfade und Bytegleichheit des ausgelieferten Pakets gegenüber einer angegebenen Quelle. |
| Kommentar, Changelog, lokale Notiz | Motivation, früher beobachtetes Verhalten, verworfener Versuch oder offene Idee. Als historische Beobachtung zitieren. |
| Ingame-Beleg | Konkrete Spiel-/Extender-Version, Modprofil, reproduzierbarer Ablauf und Ergebnis. In dieser Dokumentationsrunde wurden keine Spieltests durchgeführt. |

## Sichtung der Divinity-Wurzel

Automatischer Lesedurchlauf über die benachbarten Ordner einschließlich des Repos unter `Mods`. Er hat Dateien inventarisiert und Inhalte gängiger Text-/Quellformate gelesen, darunter Lua, Stats, LSX, JSON, XML, C++, Osiris-Exporte und Engine-Skripte. Binäre Dateien und Archive wurden im Verzeichnisdurchlauf über Typ und Fundstelle erfasst. Gezielt geöffnet und miteinander verglichen wurden insbesondere die Quellmanifest- und Bootstrap-Dateien, Repo-Kommentare und Aufzeichnungen, Vanilla-Stats und Goals, Extender-Events sowie Referenzstellen in Begleitmods. Bei den ausgedehnten Exportschichten ist der Lesedurchlauf eine Quellenkartierung. Eine vollständige manuelle Analyse jedes Goals, externen Mods, Savelogs und Assets steht aus.

| Lokaler Ordner | Dateien im Durchlauf | Gelesene Text-/Quelldateien |
|---|---:|---:|
| `16` | 9 | 1 |
| `21` | 12 | 0 |
| `Divinity Original Sin 2 Definitive Edition` | 267 | 7 |
| `entpackt` | 1.807 | 76 |
| `ExportTool-latest` | 86 | 20 |
| `Mods` einschließlich Repo | 7.153 | 2.727 |
| `Osiris Data` | 32 | 32 |
| `SaveEditor` | 43 | 10 |
| `Script Extender` | 354 | 237 |
| `The Divinity Engine 2 DefEd` | 16.580 | 6.094 |
| `unpacked Mods` | 28.730 | 10.528 |
| `UnpackedVanillaPAK` | 63.996 | 5.580 |

Die Zählung schließt Git-Interna aus. Einzeldateien an der Wurzel sind in [Quellen und Pfade](QUELLEN.md) aufgeführt. Die Modübersicht erfasst 26 Mod-Quellordner und das separat vorliegende Sadha-PAK. 26 Quellmanifeste, 22 Extender-Konfigurationen und 62 Dependency-Einträge wurden strukturiert ausgelesen. Der externe Index erfasst 124 Manifeste. Bei sechs LSX-Dateien aus offiziellen Zusatzmodulen, die der XML-Parser ablehnte, wurden die Indexfelder direkt im jeweiligen `ModuleInfo`-Block geprüft.

## PAK-Vergleich vor den Korrekturen

Alle **27 Repo-PAKs** wurden mit LSLib v1.20.3 entpackt und anhand relativer Pfade und Dateibytes verglichen. 21 Pakete stimmen datei- und bytegenau mit ihren Quellordnern überein. Für die übrigen PAKs gilt der folgende Vergleich.

| Paket | Abweichung |
|---|---|
| `BuffAnySummon_Serp` | Zweimal unterschiedliche Dateibytes. `meta.lsx` enthält im Quellordner den Hinweis auf PetPower. Die Ice-Infusion in `Skill_Target_ICE.txt` hat im Paket `IsEnemySkill=Yes`, in der Quelle `No`. |
| `CrossbowsScaleStrength_Serp` | Eine Einrückung in `BootstrapClient.lua`. |
| `ImprovedTooltips_Serp` | Ein zusätzlicher Changelog-Eintrag im Quellordner. |
| `MoreSurfaceEffects_Serp` | Ein zusätzlicher Lua-Kommentar zu Deathfog im Quellordner. |
| `SkillRefundEpip_Serp` | Abweichung im Beschreibungstext in `meta.lsx`. |
| `Sadha_ExpansionRedo_25b61429-1f31-4a5d-83c3-e6e21d5fc155` | Externer Vergleich mit `unpacked Mods/Sadha_ExpansionRedo`. 77 Paketdateien, 7 gemeinsame Dateien mit abweichenden Bytes, 1 Datei nur im Paket und 26 Dateien nur im Export. Die Paketversion in `meta.lsx` ist 268435503, der externe Stand 268435502. Das Paket enthält zusätzlich `KF_ATRD_SadhaLuaImmortality.lua`. |

Die ältere Divine-CLI brach bei tiefen Pfaden in PetPower und Sadha ab. Der zweite Durchlauf mit `ExportTool-v1.20.3/Tools/Divine.exe` hat beide vollständig gelesen.

## Vergleich mit der GOG-Installation

Für fünf Pfade wurden `Shared.pak`, `Origins.pak` und alle `Patch*.pak` in der installierten [DE-Datenwurzel](QUELLEN.md#installiertes-spiel) nach gleichnamigen Einträgen durchsucht. Treffer wurden einzeln gelesen und mit dem lokalen Vanilla-Export verglichen. Die Stichprobe belegt Dateiherkunft. Die tatsächlich aktive Auswahl hängt auch von Spiel-/Modprofil und Engine-Ladereihenfolge ab.

| Datei | Bytegleich zum Export | Weitere installierte Fassung |
|---|---|---|
| Shared `Data.txt` | `Patch1.pak` | `Shared.pak` weicht ab |
| Shared `Skill_Target.txt` | `Patch3.pak` | `Shared.pak`, `Patch1.pak` und `Patch2.pak` weichen ab |
| Shared `Statuses.gameScript` | `Shared.pak` | `Patch2.pak` ergänzt einen Event für `VEILED_UNDEAD` |
| Origins `RC_BF_CorneredSourcerer.txt` | `Patch1.pak` | `Origins.pak` weicht ab |
| Divine Talents `CMP_Talents.txt` | `Patch8.pak` | `Patch7.pak` weicht ab |

Die vertiefte Modprüfung umfasst zusätzlich Syntax und isolierte Lua-Aufrufe. Konkrete Repros und ihre Grenzen stehen unter [Befunde](MOD-BEFUNDE.md).

## Prüfung der Korrekturen

- **Lua.** 49 Mod-Lua-Dateien im Quellbaum und die geänderten Lua-Dateien aus dem Sadha-PAK wurden mit Lua 5.3 geparst. `ImprovedTooltips_Serp/.../helpers/non/chatgpt_base.lua` besteht aus archiviertem Prompttext mit Lua-Ausschnitten und wird vom Mod nicht geladen. Funktionsprüfungen liefen mit nachgebildeten Spielaufrufen. Fälle und Ergebnisse stehen unter [Befunde und Korrekturen](MOD-BEFUNDE.md).
- **PAK.** Die zehn betroffenen Pakete wurden aus ihrem vorhandenen Inhalt und den gezielt geänderten Dateien neu gebaut. Nach erneutem Entpacken wurden die Pfade und SHA-256-Werte aller enthaltenen Dateien verglichen. Die Buildnummer jedes korrigierten Moduls wurde um eins erhöht und der jeweilige Changelog mitgepackt. Modul-UUIDs, PAK-Format, Anzahl der Archivteile, Priorität, Flags und die Kompression vorhandener Dateien wurden beibehalten. Bei Sadha wurde das ursprüngliche `AllowMemoryMapping`-Flag explizit über LSLib übernommen. [LSLib-Paketformat](https://github.com/Norbyte/lslib/blob/master/LSLib/LS/PackageFormat.cs)
- **Spielprüfung.** Offen sind insbesondere die native Zweihand-/Offhand-Behandlung von EquipmentSets, der serverseitige SmallJump-Cast sowie die Story-Overrides in bestehenden Spielständen. Der Durchlauf verwendet die Repo-Pakete und die lokale DE-Installation als Lesequelle.

### Nachprüfung für AutoLearnSkills und SmallJump

Die isolierten Repros prüfen bei AutoLearnSkills 1.0.0.6 das Entlernen zwischen zwei Timer-Blöcken und bei SmallJump 1.0.0.5 Gruppenschalter während laufender Kämpfe. Für SmallJump sind auch eine geladene Beschwörung außerhalb des Kampfs, ein früherer Kampfteilnehmer mit noch vorhandenem Sprung und ein unbeteiligter NPC im Test enthalten. Beide PAKs wurden neu gebaut und nach dem Entpacken geprüft. Jeweils der Server-Bootstrap, die Modulversion und der Changelog wurden ersetzt. Dateiliste, Paketflags und Kompression der einzelnen PAK-Einträge stimmen mit dem bisherigen Paketformat überein. Ingame wurden die beiden Folgefixes noch nicht geprüft.

## Prüfen bei der nächsten Modänderung

1. Relevanten Vanilla-Datensatz, Story-Goal oder Extender-Einstieg finden und die Referenz mit dem tatsächlich aktiven Profil abgleichen.
2. Betroffene Quell- und PAK-Dateien, UUIDs, Namen der Stats, optionale Bibliotheken und Übergänge zwischen Client und Server bestimmen. Bei einem Eingriff in die Story auch Kompilierung und bestehende Saves prüfen.
3. Für den veränderten Pfad mindestens einen erwarteten Effekt und einen unveränderten Kontrollfall erfassen. Bei Save- oder Party-Logik zusätzlich Reload und erneuten Trigger, bei synchronisiertem Zustand zusätzlich Host und Mitspieler prüfen.
4. Ergebnis mit Versions- und Profilstand nachtragen. Offene Punkte wie native Rüstungsreihenfolge, Skillstate-Validierung auf beiden Seiten, konkrete Oberflächenrätsel oder fremde Modkombinationen anhand eines gezielten Szenarios eingrenzen.

### Schnelle Suche

Aus der Repo-Wurzel in PowerShell, mit einer spezifischeren ID für den jeweiligen Auftrag.

    rg -n 'Target_Supercharge|INDOMITABLE_SERP' -g '*.lua' -g '*.txt'
    rg -n 'Target_FirstAid|KNOCKED_DOWN' '..\..\UnpackedVanillaPAK\Public\Shared\Stats\Generated'
    rg -n 'BeforeStatusApply|StatsLoaded' '..\..\Script Extender\ScriptExtender' -g '*.cpp' -g '*.lua'
    rg -n 'CharacterStatusAttempt|CharacterStatusRemoved' '..\..\UnpackedVanillaPAK\Mods' -g '*.txt'
