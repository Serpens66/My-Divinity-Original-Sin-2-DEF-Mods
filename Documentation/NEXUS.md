# Nexus-Dateiupdates für DOS2 DE

[Update-NexusMods.bat](../Update-NexusMods.bat) verwendet die vorhandenen PAKs im Repository. Der Uploader liest die Modulversion aus der PAK und vergleicht UUID und Version mit dem Quellmanifest. Die [Zuordnung](../Tools/NexusTargets.psd1) enthält die gefundenen Seiten auf Nexus Mods.

| Aufruf | Verhalten |
|---|---|
| `Update-NexusMods.bat -LocalOnly` | Prüft die lokalen Pakete und zeigt die Seitenzuordnung. |
| `Update-NexusMods.bat -Preview` | Liest aktive Dateiketten und vergleicht die Versionen. |
| `Update-NexusMods.bat -Mod SmallJump_Serp` | Beschränkt die Vorschau und den anschließenden Upload auf diese Mod. |
| `Update-NexusMods.bat` | Zeigt den Versionsvergleich. Nach Eingabe von `UPDATE` lädt die BAT neuere PAKs jeweils als ZIP hoch, ersetzt die aktive Dateiversion, archiviert die vorherige und prüft das Ergebnis. |

Der Uploader verwendet standardmäßig die lokale LSLib-v1.20.3-Installation aus dem [Quellenverzeichnis](QUELLEN.md). Ein anderer Pfad ist mit `-DivinePath` möglich. Der vorhandene Windows-DPAPI-Schlüssel aus dem Stronghold-Workspace kann unter demselben Benutzerkonto verwendet werden. Mit `-ApiKeyPath` lässt sich eine andere DPAPI-Datei wählen. Ist kein Schlüssel hinterlegt, fragt die BAT den persönlichen Nexus-API-Key verdeckt für diesen Aufruf ab.

Bei einer Seite mit genau einer aktiven Hauptdatei ermittelt die BAT die Dateikette über die API. Bei mehreren Varianten kann die Zuordnung `FileNames` oder die interne v3-`FileId` enthalten. Die Vorschau zeigt aktive Namen und IDs, wenn die Auswahl mehrdeutig ist. Die beiden Varianten von More Surface Effects haben eigene Einträge.

Der Ablauf nutzt die v3-Upload-API für Dateien auf vorhandenen Modseiten. [Offizielle Nexus-Upload-Action](https://github.com/Nexus-Mods/upload-action)
