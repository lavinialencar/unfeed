<h1><img src="docs/hero.png" alt="Unfeed. YouTube ohne den Lärm. Eine native Mac-App mit integriertem Werbeblocker. Kostenlos und Open Source."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-de-dark.png"><img src="docs/buttons/download-de.png" height="40" alt="Für Mac laden"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-de-dark.png"><img src="docs/buttons/website-de.png" height="40" alt="Website"></picture></a>&nbsp;
  <a href="#installieren"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-de-dark.png"><img src="docs/buttons/install-de.png" height="40" alt="Installieren"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-de-dark.png"><img src="docs/buttons/guide-de.png" height="40" alt="Anleitung"></picture></a>&nbsp;
  <a href="#fragen"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-de-dark.png"><img src="docs/buttons/questions-de.png" height="40" alt="Fragen"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed öffnet YouTube in einem eigenen Mac-Fenster, **mit integriertem Werbeblocker**, und lässt das Meiste weg, was YouTube zwischen dich und ein Video stellt. Deine Abos, Playlists und dein Verlauf sind alle da, weil es dein eigener YouTube-Konto ist.

Es ist in Swift geschrieben und nutzt die Web-Engine, die bereits in macOS enthalten ist. Der Download ist ca. 11 MB groß, und der größte Teil davon ist der Werbeblocker.

[![Demo ansehen, 103 Sekunden mit Ton. Dasselbe Video, weniger YouTube: eine überfüllte YouTube-Seite neben demselben Video in Unfeed](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[Demo ansehen](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103 Sekunden. Es startet auf der YouTube-Startseite und endet in Unfeed. Mehr dazu auf der [Website](https://lavinialencar.com.br/en/lab/unfeed/).

## Eine Warteschlange, die bleibt

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="Die Warteschlange öffnet sich über einem Video, ein Video wird an den Anfang gezogen, die App wird geschlossen und die Warteschlange ist am Donnerstag immer noch da"></picture>

Klicke bei einer beliebigen Miniaturansicht auf den Warteschlangen-Button, und das Video wandert an das Ende der Liste. Zum Neuordnen ziehen, zum Entfernen auf das X klicken. Wenn ein Video zu Ende ist, startet das nächste.

Die Warteschlange wird beim Beenden gespeichert, sodass sie beim nächsten Öffnen der App immer noch da ist.

## Werbeblocker integriert

![Werbeblocker integriert. Der Schalter zum Werbung blockieren in den App-Einstellungen ist eingeschaltet](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) ist in der App enthalten und beim ersten Öffnen direkt aktiv, ohne dass eine Erweiterung installiert werden muss. Es blockiert Videowerbung sowie die gesponserten Karten in der Suche und neben dem Video. Ein Schalter in den Einstellungen schaltet es aus.

Es erfordert macOS 15.4 oder neuer. [Was du über das Blockieren von Werbung auf YouTube wissen musst](#fragen).

## Eine ganze Seite auswählen

![Vier Videos auf einer Kanalseite ausgewählt, mit einer Leiste zum Einreihen in die Warteschlange oder zum Herunterladen](docs/select.png)

Klicke auf einem beliebigen Kanal, unter Abos, Startseite oder in der Suche auf den Kreis einer Miniaturansicht und klicke weiter. Sende dann alles auf einmal in die Warteschlange oder lade es herunter.

## Downloads

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="Das Drei-Punkte-Menü öffnet sich, „Video herunterladen“ wird angeklickt, und das Fenster wechselt zwischen Video, Audio und Transkript"></picture>

Öffne das Drei-Punkte-Menü eines Videos (auf dessen Miniaturansicht oder unter dem Player) und wähle **Video herunterladen…**. Wähle die Qualität, das Dateiformat (MP4, MOV, MKV oder WebM) und den Ordner. Für reines Audio stehen M4A, MP3, WAV und Opus zur Verfügung. Eine Download-Liste zeigt den Fortschritt und findet die Datei für dich. Dasselbe Menü speichert die Miniaturansicht und das Transkript als Klartext, Text mit Zeitangaben oder SRT-Untertitel.

Downloads nutzen [yt-dlp](https://github.com/yt-dlp/yt-dlp) und [ffmpeg](https://ffmpeg.org), zwei kostenlose Programme, die nicht in Unfeed enthalten sind. Wenn sie fehlen, bietet die App an, sie zu installieren. [Was du herunterladen kannst](#fragen).

## Deine Kanäle in Gruppen

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Kanäle werden zu einer Gruppe namens Space hinzugefügt, die Gruppe wird erstellt, und die Abos zeigen nur ihre Videos"></picture>

Starte bei den Abos oder auf der Kanalseite. Wähle die Kanäle aus, benenne die Gruppe, und sie wird zu einem Filter oben in den Abos. Klicke auf Space, und du siehst nur Videos von deinen Space-Kanälen. Auf der Kanalseite kannst du außerdem suchen, sortieren und Abos beenden.

## YouTube Music im selben Fenster

![YouTube Music in einem eigenen Tab in Unfeed geöffnet](docs/music.png)

Music hat einen eigenen Tab neben deinen Abos, sodass du keine zweite App oder einen Browser-Tab dafür brauchst.

## Nur die Videos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="Die Schalter für Kommentare und Empfehlungen werden nacheinander ausgeschaltet, und der jeweilige Bereich verschwindet von der Videoseite"></picture>

**Von Anfang an weg**

- Werbung
- Shorts
- Playables, Posts, Umfragen und die anderen Blöcke, die YouTube in die Mitte der Startseite stellt
- Die „Relevanteste“-Leiste in Abos, damit du deine Kanäle nach Datum sortiert bekommst
- Buttons für Kanalmitgliedschaften, Hype und Thanks

**Du entscheidest, mit einem Schalter für jedes Element**

- Kommentare
- Empfohlene Videos neben dem Player
- Videos, die du dir angesehen hast, und Videos nur für Mitglieder
- Jedes Video, das ein von dir gewähltes Wort im Titel hat

## Beim Stöbern weiterschauen

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="Ein Video läuft, die Seite wechselt zurück zum Kanal von Kurzgesagt, und das Video läuft unten in der Ecke weiter"></picture>

Öffne eine andere Seite, und das Video wandert in die Ecke. Verdeckt eine andere App das Fenster, schwebt das Video darüber.

## Außerdem

- **Einstellungen pro Kanal.** Schaue dir einen Kanal mit 1,5-facher Geschwindigkeit und einen anderen mit Untertiteln an. Unfeed merkt sich das.
- **Ruhigere Titel.** Keine automatische Übersetzung, keine durchgehende Großschreibung, keine Emojis. Bewege den Mauszeiger darüber, um das Original zu sehen.
- **Synchronisation und Untertitel** in der von dir gewählten Sprache, die automatisch aktiviert werden, wenn ein Video in einer anderen Sprache ist.
- **Sponsoren überspringen** mit [SponsorBlock](https://sponsor.ajay.app/). Ist so lange aus, bis du es einschaltest.
- **YouTube-Links** aus Mail, Nachrichten und anderen Apps können hier geöffnet werden.
- **Rechtsklick-Menüs** und anpassbare **Tastaturkürzel**.
- **Backup.** Exportiere deine Einstellungen, Gruppen und Warteschlange in eine Datei und importiere sie auf einem anderen Mac.
- In 10 Sprachen: Englisch, Deutsch, Spanisch, Französisch, Italienisch, Portugiesisch, Japanisch, Koreanisch sowie Vereinfachtes und Traditionelles Chinesisch. Mit hellem und dunklem Design.

Der [Leitfaden (auf Englisch)](docs/GUIDE.md) behandelt jeden Klick, jedes Tastaturkürzel und jede Einstellung.

## Installieren

Unfeed läuft auf macOS 13 oder neuer, auf Apple Silicon und Intel.

**Mit Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**Manuell**

Lade die Zip-Datei aus dem [neuesten Release](https://github.com/lavinialencar/unfeed/releases/latest) herunter, entpacke sie und verschiebe Unfeed in den Ordner „Programme“.

**Beim ersten Öffnen**

macOS zeigt an, dass Unfeed nicht verifiziert werden kann, da die App nicht über Apples kostenpflichtige Signatur verfügt. Klicke auf **Fertig**, öffne die Systemeinstellungen, gehe zu Datenschutz & Sicherheit und klicke auf **Dennoch öffnen**. Bestätige dies in dem sich öffnenden Fenster. Das musst du nur einmal machen.

![Drei Schritte: Unfeed öffnen und auf Fertig klicken, in Datenschutz & Sicherheit auf Dennoch öffnen klicken und dann zur Bestätigung nochmals auf Dennoch öffnen klicken](docs/first-open-en.png)

[Installation ansehen](https://youtu.be/2oCdQ8iv2Ys), ein Video von 1 Minute auf Englisch.

Danach fragt Unfeed, was du sehen möchtest, und lässt dich mit Google anmelden oder die App ohne Konto nutzen.

Wenn du möchtest, kannst du die App mit einem Befehl [aus dem Quelltext erstellen](CONTRIBUTING.md#build-it).

## Fragen

<details>
<summary><b>Blockiert die App Werbung?</b></summary>

Ja. [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) ist in der App enthalten und von Anfang an eingeschaltet. Dafür wird macOS 15.4 oder neuer benötigt. Auf älteren Versionen funktioniert alles andere, aber Werbung wird abgespielt.

Um es auszuschalten, öffne die Einstellungen und verwende den Schalter **Werbung blockieren**.

YouTube erkennt, wenn ein Blocker aktiv ist, und zeigt einen Hinweis zu Unterbrechungen an, den Unfeed ausblendet. Wenn Videos eines Tages ins Stocken geraten, schalte den Schalter aus und suche nach einem Update, da die Filter zusammen mit der App aktualisiert werden. Das Blockieren von Werbung verstößt gegen die Nutzungsbedingungen von YouTube, und Creator verdienen nichts an Werbung, die du nie siehst.

Das Überspringen von Sponsoren ist etwas anderes: Dabei werden bezahlte Segmente übersprungen, die Creator in ihren Videos aufgenommen haben.
</details>

<details>
<summary><b>Ist es sicher, mich mit meinem Google-Konto anzumelden?</b></summary>

Du meldest dich auf der offiziellen Seite von Google an, und die Sitzung wird von macOS auf deinem Mac gespeichert. Unfeed hat keinen Server, an den sie gesendet wird. Du kannst die App auch abgemeldet verwenden. Der Quellcode ist komplett hier einsehbar, falls du ihn überprüfen möchtest.
</details>

<details>
<summary><b>Was verlässt meinen Mac?</b></summary>

Unfeed hat keinen Server und keine Analysetools. Deine Gruppen, deine Warteschlange, ausgeblendete Kanäle und die Liste gesehener Videos bleiben auf deinem Mac. Abgesehen von YouTube und Google kommuniziert die App mit einem Dienst:

| Funktion | Fragt an | Sendet | Standard |
|---|---|---|---|
| Keine Clickbait-Titel | sponsor.ajay.app | Die ersten 4 Zeichen eines Hashs der Video-ID | Ein |
| Sponsoren überspringen | sponsor.ajay.app | Die ersten 4 Zeichen eines Hashs der Video-ID | Aus |

Die Originaltitel stammen von YouTube und werden ohne dein Konto und ohne Cookies abgefragt. Jede dieser drei Funktionen hat einen Schalter in den Einstellungen.
</details>

<details>
<summary><b>Kann ich jedes Video herunterladen?</b></summary>

Lade herunter, was dir gehört, was eine Lizenz hat, die es erlaubt (wie etwa Creative Commons), oder was der Creator dir zu behalten erlaubt. Die Nutzungsbedingungen von YouTube erlauben das Herunterladen anderer Videos nicht, und du trägst die Verantwortung für das, was du speicherst.

Unfeed greift auf das auf deinem Mac installierte yt-dlp zurück, ohne dein Konto zu verwenden. Private Videos, Videos nur für Mitglieder und altersbeschränkte Videos werden nicht heruntergeladen. Wenn Downloads nicht mehr funktionieren sollten, aktualisiere es mit `brew upgrade yt-dlp`.
</details>

<details>
<summary><b>Etwas sieht fehlerhaft aus. Was nun?</b></summary>

YouTube ändert seine Website von Zeit zu Zeit, und manche Konten erhalten die Änderung zuerst. [Öffne ein Issue](https://github.com/lavinialencar/unfeed/issues/new/choose) mit einem Screenshot und deiner macOS-Version.
</details>

## Hilf mit

Hinter Unfeed steht nur eine Person, daher hilft jeder Vorschlag, jeder Bugreport und jeder Pull Request.

| Du möchtest | Das tust du |
|---|---|
| Einen Vorschlag machen, ob groß oder klein | [Eine Idee senden](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). Kein Code erforderlich |
| Einen Fehler oder eine Verlangsamung melden | [Einen Bug melden](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) mit den Schritten und deiner macOS-Version |
| Den Code ändern | Einen Pull Request öffnen. Für einen kleinen Fix ist vorab kein Issue nötig |
| Deine Sprache hinzufügen | [`Strings-en.swift`](Sources/Strings-en.swift) kopieren und übersetzen. Jeder Text der App befindet sich dort |

Hinweise zur Geschwindigkeit sind besonders nützlich: Gib an, welche Seite langsam war und wie viele Tabs du geladen hattest. In [CONTRIBUTING.md](CONTRIBUTING.md) wird erklärt, wie du die App baust, wo sich die einzelnen Teile des Codes befinden und wo Hilfe am meisten benötigt wird.

## Credits

Unfeed basiert auf [Brisa](https://github.com/pinhoco/Brisa) von pinhoco unter der MIT-Lizenz und behält dessen Historie in diesem Repository bei. Sponsorensegmente stammen von [SponsorBlock](https://sponsor.ajay.app/) und Community-Titel von [DeArrow](https://dearrow.ajay.app/), beide unter [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Werbung wird durch [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) von Raymond Hill und Mitwirkenden blockiert. Es ist ein separates Programm, das unverändert unter [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt) enthalten ist, und sein Quellcode befindet sich unter [gorhill/uBlock](https://github.com/gorhill/uBlock).

Die Demo wird von einer synthetischen Stimme, [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M), gesprochen. Die Musik ist [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/) von DELOSound, von Pixabay.

Die Videos in den Bildern und in der Demo stammen von [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) und [NASA Goddard](https://www.youtube.com/@NASAGoddard), die in keiner Verbindung zu diesem Projekt stehen. Videos, Miniaturansichten, Cover und Kanalbilder gehören ihren jeweiligen Erstellern.

Unfeed ist eine inoffizielle App. Sie ist weder mit YouTube oder Google verbunden noch wird sie von ihnen unterstützt oder gesponsert. YouTube ist eine Marke von Google LLC.

[MIT-Lizenz](LICENSE), mit Ausnahme von uBlock Origin Lite wie oben beschrieben.
