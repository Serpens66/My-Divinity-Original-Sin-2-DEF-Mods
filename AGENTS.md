# Arbeitsanweisungen für Divinity: Original Sin 2

Dieses Repository enthält Serps Mods für **Divinity: Original Sin 2 – Definitive Edition (DE)**. Die lokale GOG-Installation liegt in `E:\Spiele\GOG Games\Divinity - Original Sin 2`. Für DE sind `DefEd\bin` und `DefEd\Data` die relevanten Unterordner. Die Installation enthält auch Classic-Daten. Für Versionsangaben und Vanilla-Vergleiche den konkreten DE-Stand prüfen.

## Einstieg

| Aufgabe | Arbeitsgrundlage |
|---|---|
| Quellen, Spielstände, Werkzeuge oder Exporte finden | [Quellen und Pfade](Documentation/QUELLEN.md) |
| Vanilla-Verhalten oder eine Spielregel untersuchen | [Vanilla](Documentation/VANILLA.md) |
| Paket, Stats, Osiris, Lua, UI oder Lokalisierung bearbeiten | [Modding](Documentation/MODDING.md) |
| Einen vorhandenen Mod ändern oder eine Lösung wiederverwenden | [Wartungsübersicht](Documentation/MOD-WARTUNG.md), [Modübersicht](Documentation/MODS.md) |
| Einen konkreten Fehler nachstellen | [Befunde](Documentation/MOD-BEFUNDE.md) |
| Ergebnisse einordnen oder einen Spieltest planen | [Prüfung und Abdeckung](Documentation/PRUEFUNG.md) |
| Dateien auf bestehenden Nexus-Modseiten aktualisieren | [Nexus-Dateiupdates](Documentation/NEXUS.md) |

## Arbeitsweise

- Textdateien im Arbeitsverzeichnis mit CRLF speichern und die vorhandene Zeichenkodierung beibehalten. LF verwenden, wenn das Format oder ein ausführendes Werkzeug es technisch erfordert, etwa bei direkt ausführbaren Unix-Shellskripten. Solche Ausnahmen in `.gitattributes` festhalten und begründen. Git speichert normalisierte Textdateien intern mit LF. Binärdateien und PAKs von der Zeilenenden-Konvertierung ausnehmen.
- Vor einer Änderung den Git-Arbeitsstand prüfen und vorhandene Nutzeränderungen erhalten. Im betroffenen Mod Metadaten, Extender-Konfiguration, Einstiegspunkte sowie Kommentare und Notizen zum Verhalten lesen. Die Modulidentität, UUID und Abhängigkeiten aus meta.lsx entnehmen. Äußere Ordner, Paketname und interner Modulordner können voneinander abweichen.
- Für Änderungen am Spielverhalten den konkreten Vanilla-Pfad bis zur relevanten Verarbeitung verfolgen. Engine-Verhalten, Vanilla-Daten, Vanilla-Story, Extender-Implementierung, Fremdmod und eigener Patch jeweils mit ihrer Quelle belegen. Lua-Kommentare und dekompilierte Story als Hinweise behandeln und am Zielstand überprüfen.
- Beim Vergleich Spiel-/Paketstand, Shared/DivinityOrigins und gegebenenfalls offizielle Add-ons, Modversion und Lade-Reihenfolge festhalten. Save-Exporte und unbenannte Entpackstände beim Zitieren als Momentaufnahme kennzeichnen.
- Bestehende APIs und Muster wiederverwenden. Bei einem einzelnen vorhandenen Stats-Feld prüfen, ob eine gezielte Änderung nach dem Laden der Stats denselben Zweck erfüllt wie ein statischer Override. Neue Inhalte und vollständige Overrides auf kollidierende IDs und Referenzen prüfen.
- Für Lua die Client-/Serverseite, den Ladezeitpunkt und die benötigte Extender-Version am konkreten Einstiegspunkt bestimmen. Änderungen an gemeinsam relevanten Stats auf beiden Seiten prüfen. Für Spielzustand und Save-Migration den Serverpfad verfolgen und erneutes Laden, Levelwechsel sowie gegebenenfalls Host und Mitspieler berücksichtigen.
- Quellordner bearbeiten. Bei einem Paketauftrag die vorgesehenen Mods-/Public-Teilbäume und weitere Laufzeitdateien erfassen, Modulmetadaten und Paketinhalt prüfen und den Buildstand angeben. Eigene und fremde Assets anhand der Metadaten und Credits zurückverfolgen. Für Veröffentlichungen die Freigabe fremder Beiträge klären.
- Lokale Referenzordner, Werkzeuginstallationen, Spielprofile und fremde Mods als Lesequellen verwenden. Keine lokalen Profil- oder Save-Inhalte in Git übernehmen. Die spielerorientierte Root-README dient als Modübersicht und Ressourcenliste.
- Wissen mit Fundstelle und Geltungsbereich in Documentation nachtragen. Statische Daten, beobachteten Code, historische Notizen und Ingame-Ergebnisse als solche kennzeichnen und offene Fragen mit einem konkreten Prüfschritt versehen.

## Lokale gemeinsame Werkzeuge und Richtlinien

Bei Bedarf die allgemeinen Richtlinien, Programmhinweise und bereits vorhandenen Werkzeuge unter [AI Agent Tools](<D:/CDesktopLink/Unterlagen/AI Agent Tools/AGENTS.md>) nutzen. Dieser optionale Hinweis gilt nur bei lokalem Zugriff auf den Ordner; er ist keine Voraussetzung für Cloud-/GitHub-Chats. Die projektspezifischen Vorgaben dieser Datei bleiben bestehen.
