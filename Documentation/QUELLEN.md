# Quellen und Pfade

Quellenstand 2. Dezember 2026. **Divinity-Wurzel** bezeichnet lokal den Ordner `D:\CDesktopLink\Unterlagen\Mods\Divinity Original Sin 2`. Das Repo liegt darunter in `Mods\My-Divinity-Original-Sin-2-DEF-Mods`. Von der Repo-Wurzel aus erreicht man die Divinity-Wurzel über `..\..`.

## Installiertes Spiel

| Ort | Vor Ort geprüft |
|---|---|
| `E:\Spiele\GOG Games\Divinity - Original Sin 2` | GOG-Installation mit DE- und Classic-Daten. |
| `DefEd\bin\EoCApp.exe` | Dateiversion **3.6.117.3735**. |
| `DefEd\bin\dxgi.dll` | Extender **60.0.0.0**. SHA-256 stimmt mit der Repo-Kopie überein. `libprotobuf-lite.dll` stimmt ebenfalls mit der Repo-Kopie überein. |
| `DefEd\Data` | Unter anderem `Shared.pak`, `Origins.pak`, `SharedDOS.pak`, `Patch1.pak` bis `Patch10.pak` und zusätzliche Patchpakete. Für eine Vanilla-Regel gleichnamige Einträge in den Paketen nachschlagen. |

[Stichprobe zum Vergleich der installierten Pakete und des lokalen Vanilla-Exports](PRUEFUNG.md#vergleich-mit-der-gog-installation)

## Lokale Arbeits- und Exportordner

| Quelle relativ zur Divinity-Wurzel | Zweck und Geltungsbereich |
|---|---|
| `UnpackedVanillaPAK` | Spielressourcen mit `Public`, `Mods`, `Localization`, `Engine`, `Projects`, `PlayerProfiles`, `PakInfo`, `Cursors`, `Fonts` und `Shaders`. Der Name des Exportordners enthält keine Spielbuildnummer. Basis, Kampagne, andere Spielmodi und Zusatzmodule sind enthalten. |
| `unpacked Mods` | Entpackte Vergleichsmods, darunter Epip, LeaderLib, Vanilla Plus, IceInfused, Helaene-Mods, EquipmentSets und Sadha Expansion. Varianten wie `combatsneakDE` und `combatsneakVA` getrennt untersuchen. Von einem ähnlichen Namen nie auf dieselbe UUID schließen. |
| `Mods` | Repo und zusätzliche PAKs. `Mods/nogithub` enthält unter anderem TalentFix, LeaderLib, BonusUniques und eine Testvariante von RandomTalentStatusEnemies. Bei Zitaten den konkreten Stand nennen. |
| `entpackt` und `GravewalkerClass_*.pak` | Entpackte GravewalkerClass-Referenz mit eigener Modul-ID in beiden Teilbäumen. Beispiele etwa für Klasseninhalte und verknüpfte Assets. |
| `Script Extender` | Lokaler v60-Binärstand und C++-/Lua-Quellen unter `ScriptExtender`. `LuaScripts/Libs/Game.Math.lua` und `Game.Tooltip*.lua`, `Misc/ExtIdeHelpers.lua`, `CustomSkillStateHelpers.lua` und `v56_Compatibility.lua` sind Nachschlagequellen. Die Übereinstimmung von Quellbaum und Binärdatei für einen versionskritischen Befund separat prüfen. |
| `ExportTool-latest` | Zwei Werkzeugstände. Auf oberster Ebene die ältere `ConverterApp.exe` und `divine.exe`, darunter `ExportTool-v1.20.3` mit eigener ConverterApp und `Tools/Divine.exe`. `info.txt` enthält Arbeitsnotizen zu Batch-Konvertierung, Pfadlänge und PAK-Dateiendung. |
| `The Divinity Engine 2 DefEd` | Editor-Archiv, `Editor`, `Mods` und `Projects`; `!ReadMe.txt` erklärt die Zuordnung zu `DefEd/Data`. Projekte `Origins`, `Shared`, `Arena` und `Game_Master` und vorhandene Editor-Kopien der Story sind Vergleichsquellen. |
| `SaveEditor` | `GlEd.exe` mit eigenen Daten, Sprachdateien und Voreinstellungen. Separates Werkzeug für Spielstände. |
| `16`, `21` | Spielstand-Exporte mit `meta.lsf`, `globals.lsf` und `levelcache`; `16` enthält zusätzlich konvertiertes `globals.lsx`. Zustände aus einzelnen Saves, ggf. mit Mods. |
| `Divinity Original Sin 2 Definitive Edition` | Kopie einer Benutzer-Datenstruktur mit `Mods`, `PlayerProfiles`, `LevelCache`, `GMCampaigns`, `Temp` und Grafikeinstellungen. Die `modsettings.lsx` eines konkreten Profils ist ein Ladebeleg für dieses Profil. |
| `Osiris Data/Epip` | Benutzerdaten wie `CustomScripts.json`, Feature-Einstellungen und Eingabekonfiguration. Die Epip-Implementierung liegt im entpackten Epip-Mod. |
| `TODO.txt` | Entwurf für einen „Helfen“-Skill zum Löschen von Brennen und Aufhelfen bei Knockdown. [Ausgangspunkt für die Umsetzung](MODDING.md#projektidee-helfen). |

## Werkzeugwahl

- **PAK und Ressourcen** mit LSLib öffnen. Unterstützte Typen und Funktionen hängen vom konkreten Build ab. Für PAK-Erstellungen die Endung `.pak` angeben. Für LSF → LSX nennt die lokale Notiz die GUI-Funktion **Batch Convert**. Bei Fehlern mit tief verschachtelten UUID-Pfaden ein kurzes Staging-Verzeichnis wählen. Die lokale ältere Divine-CLI akzeptiert `dos2de` und `list-package` nicht, obwohl beides im aktuellen Upstream steht. Vor automatisierten Befehlen deshalb die lokal installierte Variante prüfen. [LSLib](https://github.com/Norbyte/lslib) · [Divine-CLI-Quellcode](https://github.com/Norbyte/lslib/blob/master/Divine/CLI/CommandLineArguments.cs)
- **Editor** für Projekte, Story-Kompilierung, Level, Templates und Editor-Ressourcen verwenden. Verbindung zum konkreten `DefEd/Data` im Editor einstellen. [Larian zur Story-Versionierung](https://docs.larian.game/Modding%3A_Versioning)
- **Script Extender** für DOS2, mit `OsiToolsConfig.json` im Modul und ggf. `OsirisExtenderSettings.json` für die lokale Installation. Das Repo enthält unter `Script Extender v 60` einen lokalen Binärstand und eine [Installationsnotiz](../Script%20Extender%20v%2060/README.md). [Norbytes Projekt und Releases](https://github.com/Norbyte/ositools)

Mit LSLib v1.20.3 erfolgreich verwendetes Auslesemuster in PowerShell, aus der Repo-Wurzel und mit einem gewählten Ausgabeordner:

    $divine = '..\..\ExportTool-latest\ExportTool-v1.20.3\Tools\Divine.exe'
    & $divine -g dos2de -a extract-package -s '.\SuperchargeAnyone_Serp.pak' -d $ausgabeordner

## Referenzen zum Nachschlagen

Der [Index der externen Modulmanifeste](REFERENZMODULE.md) erschließt Exportpfade, Namen, UUIDs und Versionswerte aus den offiziellen Modulen, den entpackten Begleitmods und den privaten Arbeitsständen.

- Lua-API, Ladephasen, Objekte und ältere `Ext.*`-Bezeichner. Die v56-Migration und spätere Änderungen für den Zielstand mitlesen. [Norbytes Lua-Dokumentation](https://github.com/Norbyte/ositools/blob/master/Docs/LuaAPIDocs.md)
- Osiris-Erweiterungen und natives Story-System. [Norbytes Osiris-API](https://github.com/Norbyte/ositools/blob/master/Docs/APIDocs.md) · [Larian zu Osiris](https://docs.larian.game/Osiris)
- Engine-Skripte für Figuren und Gegenstände. [Larian zu Scripting](https://docs.larian.game/Scripting)

## Vorbilder aus den beiden Workspaces

- Stronghold Crusader DE verwendet eine Root-`AGENTS.md` als Einstieg, verlinkt Spezialthemen und hält technische Befunde in `Findings` und `Guides`. Hier stehen die dauerhaft geltenden Arbeitsanweisungen ebenfalls an der Wurzel.
- Civ 5 verwendet `Documentation/README.md` als Suchindex mit Pfadregister, Vanilla-Analysen, Modfallstudien und dokumentiertem Prüfstand. Diese Struktur dient als Vorlage für die Entwicklerdokumentation.
