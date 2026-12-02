# Nexus-Dateiupdates für DOS2 DE

[Update-NexusMods.bat](../Update-NexusMods.bat) verwendet die vorhandenen PAKs im Repository. Der Uploader liest die Modulversion aus der PAK und vergleicht UUID und Version mit dem Quellmanifest. Die [Zuordnung](../Tools/NexusTargets.psd1) enthält die gefundenen Seiten auf Nexus Mods.

| Aufruf | Verhalten |
|---|---|
| `Update-NexusMods.bat -LocalOnly` | Prüft die lokalen Pakete und zeigt die Seitenzuordnung sowie vorhandene Changelog-Abschnitte. |
| `Update-NexusMods.bat -Preview` | Vergleicht die aktiven Dateiversionen und zeigt die Changelogs, die zur Veröffentlichung anstehen. |
| `Update-NexusMods.bat -Mod SmallJump_Serp` | Beschränkt Vorschau und Veröffentlichungen auf diese Mod. |
| `Update-NexusMods.bat` | Zeigt den Versionsvergleich und die geplanten Changelogs. Nach Eingabe von `UPDATE` lädt die BAT neuere PAKs jeweils als ZIP hoch, archiviert die Vorversion und veröffentlicht die geplanten Changelogs. |

Die BAT liest aus `changelog.txt` im Mod-Ordner alle vorhandenen Abschnitte nach der aktiven Nexus-Dateiversion bis einschließlich der lokalen PAK-Version. Beim Update von `1.0.0.3` auf `1.0.0.5` veröffentlicht sie also die Abschnitte für `1.0.0.4` und `1.0.0.5` jeweils unter ihrer Versionsnummer. Fehlt der Abschnitt zur PAK-Version, meldet die Vorschau das beim geplanten Dateiupdate. Bereits vorhandene Nexus-Einträge werden übersprungen.

Ist die lokale PAK-Version bereits auf Nexus aktiv, dient die höchste ältere archivierte Version derselben Dateikette als Untergrenze. So kann ein erneuter Lauf nach einem erfolgreichen Dateiupload fehlende Zwischenversionen ergänzen. Ohne eine ältere archivierte Version prüft die BAT in diesem Fall nur den Abschnitt zur aktiven Version.

Der Uploader verwendet standardmäßig die lokale LSLib-v1.20.3-Installation aus dem [Quellenverzeichnis](QUELLEN.md). Ein anderer Pfad ist mit `-DivinePath` möglich. Der vorhandene Windows-DPAPI-Schlüssel aus dem Stronghold-Workspace kann unter demselben Benutzerkonto verwendet werden. Mit `-ApiKeyPath` lässt sich eine andere DPAPI-Datei wählen. Ist kein Schlüssel hinterlegt, fragt die BAT den persönlichen Nexus-API-Key verdeckt für diesen Aufruf ab.

Das Repository ist öffentlich. Eigene Schlüsseldateien außerhalb des Repositorys ablegen und `-ApiKeyPath` nur den Pfad zur verschlüsselten Datei übergeben. Git ignoriert `*.dpapi` und lokale Dateien mit dem Namen `.nexusmods-api-key` oder diesem Namenspräfix mit Dateiendung.

Bei einer Seite mit genau einer aktiven Hauptdatei ermittelt die BAT die Dateikette über die API. Bei mehreren Varianten kann die Zuordnung `FileNames` oder die interne v3-`FileId` enthalten. Die Vorschau zeigt aktive Namen und IDs, wenn die Auswahl mehrdeutig ist. Die beiden Varianten von More Surface Effects haben eigene Einträge.

Der Ablauf nutzt die v3-Upload-API für Dateien auf vorhandenen Modseiten. [Offizielle Nexus-Upload-Action](https://github.com/Nexus-Mods/upload-action)
