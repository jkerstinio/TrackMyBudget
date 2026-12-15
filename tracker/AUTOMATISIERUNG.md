# Automatische Erfassung

Quelle der Wahrheit ist die **ING**. Der Sammler (`tracker/collector`) holt täglich per FinTS die gebuchten **und vorgemerkten** Umsätze der Girokonten Persönlich und Gemeinsam sowie den Depotwert. Aus Gmail kommen Zusatzinfos: PDF-Belege und Rechnungen, PayPal-Zahlungen (echter Händler), Amazon-Bestellungen mit Artikeln und alle übrigen Kauf-, Rechnungs- und Zahlungsmails mit Euro-Beträgen. Der Sammler sucht dafür selbst mit Gmail-Suchen; Labels oder Filter braucht es nicht. MacroDroid wird nicht mehr gebraucht.

Der Tracker übernimmt alles auf der Seite **„Neue Umsätze“**.

## Ablauf je Umsatz

| Reihenfolge | Fall | Ergebnis |
|---|---|---|
| 1 | schon verknüpft | Betrag/Status werden aktualisiert |
| 2 | gebucht, passende vorgemerkte Buchung (Konto, Betrag, ±4 Tage) | wird zu „gebucht“, Kategorie bleibt |
| 3 | von Hand erfasst (Konto, Betrag, ±3 Tage) | wird verknüpft statt doppelt angelegt |
| 4 | passt zu fälliger Wiederkehrend-Buchung (±1 %, −10…+6 Tage) | automatisch gebucht, Fälligkeit rückt weiter |
| 5 | bekannte Gegenseite (gelernte Regel) | „Neue Umsätze“ mit Ein-Klick-Vorschlag „Als … buchen“ (nicht automatisch: ein Händler wie Lidl kann verschiedene Kategorien haben) |
| 6 | sonst | „Neue Umsätze“: Kategorie wählen, wird als Vorschlag für die Gegenseite gemerkt |

- **Verrechnung:** Eine Wiederkehrend-Reihe kann „verrechnet mit“ einer anderen sein (z. B. Jobrad mit dem Gehalt). Kommt ein Eingang über Hauptbetrag + Abzüge (±1 %), wird er automatisch aufgeteilt: Hauptbuchung (vorgebuchte wird verknüpft) plus je Abzug eine Teilbuchung mit Kategorie und Tags der Reihe. Ist nichts eingestellt, erkennt der Tracker das selbst, wenn der Eingang genau Haupt-Reihe + eine kleinere Gegen-Reihe ergibt, und merkt sich die Verrechnung.
- **Fixkosten erkennen:** Auf der Seite „Fixkosten“ (früher „Wiederkehrend“) schlägt der Tracker Reihen vor: mindestens 3 Buchungen mit gleicher Gegenseite und gleichem Konto, ähnlichem Betrag (±10 %, mind. 2 €) und regelmäßigem Abstand (wöchentlich, monatlich, vierteljährlich, jährlich), die noch im Takt laufen. „Als Fixkosten übernehmen“ legt die Reihe vorausgefüllt an und verknüpft die gefundenen Buchungen; „Kein Fixkosten“ merkt sich die Ablehnung. Angelegt wird nie ohne dich.
- **PayPal:** Abbuchung „PayPal“ + PayPal-Mail mit gleichem Betrag (±5 Tage) → Händler aus der Mail.
- **Umbuchungen** zwischen eigenen Konten sind markiert. „Umbuchung ignorieren“ blendet nur diese eine Buchung aus (es wird keine Regel gelernt).
- **Kassenbon:** „Zuordnen“ sucht die Bankbuchung mit gleichem Betrag (±4 Tage) und teilt sie nach Kategorien auf (Pfand getrennt). Die Bankbuchung bleibt verknüpft.
- **Vorgemerkt, nie gebucht:** eigene Liste zum Löschen oder Behalten.
- **Depot:** neuer Depotwert von der ING mit einem Klick übernehmen (Rendite wird gebucht).

## Einrichtung

- **Gmail im Tracker (empfohlen mit Google Drive):** Einstellungen → „Gmail verbinden“. Der Tracker liest Belege, PayPal-Zahlungen und -Rückzahlungen, Amazon-Bestellungen und Rechnungsmails selbst über die Gmail-API (nur lesend, letzte 40 Tage, beim Öffnen und alle 30 Minuten). Ergebnis: `mail_inbox.json` und PDFs im Drive-Unterordner `mailbelege`. Solange das an ist, ignoriert der Tracker die Gmail-Daten des Sammlers; Schritt 1 und die Gmail-Adresse in `config.toml` entfallen dann. Voraussetzung im Google-Cloud-Projekt: Gmail-API aktiviert, Bereich `gmail.readonly` freigegeben, Nutzer als Testnutzer eingetragen.
- **PayPal-Rückzahlung:** Die Mail „Die Rückzahlung von … ist unterwegs“ liefert Händler und Gutschriftsdatum. Die spätere PayPal-Gutschrift der ING bekommt den Händler und als Vorschlag die Kategorie der ursprünglichen Zahlung.
- **Amazon vorab buchen:** Bestellungen, die die ING noch nicht gebucht hat, stehen unter „Belege zuordnen“. „Buchen“ öffnet den Beleg-Dialog mit den Artikeln (Rabatt/Versand als eigene Zeile) und bucht sofort. Kommt die Abbuchung, wird sie über die Bestellnummer im Verwendungszweck mit der Vorab-Buchung verknüpft; weitere Teilabbuchungen derselben Bestellung hängen an derselben Buchung statt als neuer Umsatz aufzutauchen.
1. **Gmail**: nur ein App-Passwort unter myaccount.google.com/apppasswords erzeugen und mit `einrichten.cmd` ablegen. Belege, die nicht von selbst gefunden werden (z. B. Kaufland, dm-App), an sich selbst schicken mit „Beleg“ im Betreff oder mit dem Label `TMB/Belege` versehen.
2. `tracker/collector/config.toml` prüfen (Produkt-ID, Konten, Gmail-Adresse; optional `login` = ING-Benutzername).
3. **`einrichten.cmd`** starten: ING-Passwort und Gmail-App-Passwort im Windows-Speicher ablegen, erster Abruf mit Freigabe in der ING-App.
   - Blockiert Windows (Smart App Control) den Doppelklick, weil die Datei „aus dem Internet“ stammt: Rechtsklick auf die `.cmd`-Datei → Eigenschaften → „Zulassen“ → OK. Am besten schon die ZIP vor dem Entpacken so freigeben, dann gilt das für alle Dateien. Mit `git clone` passiert das nicht. Auch Google Drive für Desktop kann aus der Cloud nachgeladene Dateien so markieren.
4. Tracker öffnen → „Neue Umsätze“ → **Übernahme-Datum** wählen (Vorschlag: Tag nach der letzten eigenen Buchung; überlappende Handeinträge werden verknüpft).
5. **`aufgabe_anlegen.cmd`** starten: täglicher Abruf um 7:00 und bei der Anmeldung, ohne Fenster.

## Google Drive (optional)

Statt im lokalen Ordner können die Daten in Google Drive liegen. Dann öffnet man den Tracker auf jedem Gerät, klickt auf **„Mit Google Drive verbinden“** und muss keinen Ordner wählen. Der Tracker legt in Drive den Ordner **„TrackMyBudget“** an und sieht nur diesen (Zugriff `drive.file`).

- **Umzug:** Tracker mit dem bisherigen Ordner öffnen → Einstellungen → **„Zu Google Drive umziehen“**. Alle Daten, die Bank-Inbox und offene Belege werden hochgeladen.
- **Sammler:** In `config.toml` unter `[drive]` die Desktop-Client-ID und das Secret eintragen, **`drive_verbinden.cmd`** einmal starten und `enabled = true` setzen. Danach holt der Sammler bei jedem Lauf die Tracker-Daten aus Drive in den lokalen Datenordner (dient zugleich als Sicherung) und lädt `bank_inbox.json` und neue Belege hoch.
- **Sicherung:** Der Tracker legt in Drive täglich eine Kopie unter `backups/JJJJ-MM-TT` an (30 Tage).
- **Zwei Geräte gleichzeitig:** Hat ein anderes Gerät inzwischen gespeichert, überschreibt der Tracker nichts, sondern meldet „Neu laden“.
- **Voraussetzung:** ein Google-Cloud-Projekt mit aktivierter Drive API, je ein OAuth-Client für die Web-App (Herkunft = Pages-Adresse) und die Desktop-App. Die Web-Client-ID steht in `index.html` (`GDRIVE.clientId`), sie ist kein Geheimnis.

## Im Alltag

- Tracker öffnen, „Neue Umsätze“ abarbeiten. Die Seite liest `bank_inbox.json` beim Öffnen, beim Zurückkehren ins Fenster und alle 2 Minuten neu.
- Meldet der Tracker **„Die ING möchte eine Freigabe“** (meist alle 90 Tage): `abrufen.cmd` starten und in der ING-App bestätigen.
- **Weiter zurück abrufen:** `abrufen.cmd` fragt nach der Anzahl Tage (Enter = Standard 35, dauerhaft änderbar mit `days` unter `[fints]` in `config.toml`). Über 90 Tage verlangt die ING meist eine Freigabe in der App. Damit ältere Umsätze in „Neue Umsätze“ landen, das Übernahme-Datum im Tracker entsprechend früher setzen.
- **Aufteilen:** Bei jeder ING-Buchung (Neue Umsätze, Übernommen, Transaktionsliste, Bearbeiten) gibt es „Aufteilen“: weitere Positionen eintragen, die erste rechnet sich als Rest, „+“ bzw. „Pfand-Rückgabe“ für Einnahmen. Gespeichert wird erst, wenn die Summe dem Bankbetrag entspricht.
- Kategorie einer Bankbuchung später ändern (Bearbeiten oder in „Übernommen“) → der Vorschlag für die Gegenseite wird angepasst. Jede Zuordnung hat einen Zeitstempel; die Reiter „Automatisch“ und „Von dir“ trennen Wiederkehrend-Buchungen von eigenen Zuordnungen.

## Dateien

| Datei | Inhalt |
|---|---|
| `tracker/collector/collector.py` | Sammler: `setup`, `run`, `run -i`, `status`, `forget` |
| `tracker/collector/bank.py` | Händlernamen bereinigen, Kaufdatum, Kennung (Tests: `test_bank.py`) |
| `tracker/collector/mail.py` | Gmail IMAP, PayPal-Parser (Tests: `test_mail.py`) |
| `tracker/collector/config.toml` | lokale Konfiguration mit Produkt-ID, **nicht in Git** |
| `tracker/data/bank_inbox.json` | letzter Abruf (wird bei jedem Lauf ersetzt) |
| `tracker/data/inbox/receipts/` | PDF-Belege aus Gmail, bis sie zugeordnet sind |
| `tracker/data/bank_rules.json` | gelernte Gegenseiten → Kategorie |
| `tracker/data/bank_ack.json` | Übernahme-Datum, ignorierte Umsätze, erledigte Belege |
| `%LOCALAPPDATA%\TrackMyBudget\` | Python-Umgebung, FinTS-Sitzung, `collector.log` (außerhalb von OneDrive) |

## Sicherheit

- ING-Passwort und Gmail-App-Passwort liegen nur im Windows-Anmeldeinformationsspeicher. `collector.py forget` löscht sie.
- Der Sammler liest nur: Umsätze, Salden, Depotbestand. Überweisungen sind nicht eingebaut.
- Gmail: gelesen werden nur Treffer der Suchen in `mail.py` (Werbung, soziale Netzwerke und gesendete Mails ausgenommen, letzte 40 Tage). Gelesene Mail-IDs merkt sich der Sammler in `data/inbox/mail_seen.json`; zugeordnete PDF-Belege bekommen in Gmail das Label `TMB/erledigt`. Ergebnisse: `data/inbox/paypal.json`, `orders.json` (Amazon), `mails.json` (Beträge), `receipts/` (PDFs).
