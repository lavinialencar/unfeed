<h1><img src="docs/hero.png" alt="Unfeed. YouTube, senza il rumore. Un’app nativa per Mac con blocco annunci integrato. Gratuita e open source."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-it-dark.png"><img src="docs/buttons/download-it.png" height="40" alt="Scarica per Mac"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-it-dark.png"><img src="docs/buttons/website-it.png" height="40" alt="Sito web"></picture></a>&nbsp;
  <a href="#installa"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-it-dark.png"><img src="docs/buttons/install-it.png" height="40" alt="Installa"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-it-dark.png"><img src="docs/buttons/guide-it.png" height="40" alt="Guida"></picture></a>&nbsp;
  <a href="#domande"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-it-dark.png"><img src="docs/buttons/questions-it.png" height="40" alt="Domande"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed apre YouTube in una sua finestra per Mac, **con un blocco annunci integrato**, ed elimina la maggior parte di ciò che YouTube mette tra te e un video. Le tue iscrizioni, le playlist e la cronologia sono tutte lì, perché si tratta del tuo account YouTube.

È scritto in Swift e usa il motore web già incluso in macOS. Il download è di circa 11 MB, e la maggior parte di questo è il blocco annunci.

[![Guarda la demo, 103 secondi con audio. Stesso video, meno YouTube: una pagina affollata di YouTube accanto allo stesso video in Unfeed](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[Guarda la demo](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103 secondi. Inizia nella home page di YouTube e finisce in Unfeed. Altre informazioni sul [sito web](https://lavinialencar.com.br/en/lab/unfeed/).

## Una coda che resta

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="La coda si apre sopra un video, un video viene trascinato in cima, l'app si chiude e la coda è ancora lì giovedì"></picture>

Fai clic sul pulsante della coda su qualsiasi miniatura e il video va in fondo alla lista. Trascina per riordinare, fai clic sulla X per rimuovere. Quando un video finisce, inizia quello successivo.

La coda viene salvata quando chiudi l'app, quindi è ancora lì la prossima volta che la apri.

## Blocco annunci integrato

![Blocco annunci integrato. L'interruttore Blocca annunci nelle impostazioni dell'app, attivato](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) è incluso nell'app ed è attivo la prima volta che la apri, senza estensioni da installare. Blocca gli annunci video e le schede sponsorizzate nella ricerca e accanto al video. Un interruttore in Impostazioni lo disattiva.

Richiede macOS 15.4 o versioni successive. [Cosa sapere sul blocco degli annunci su YouTube](#domande).

## Seleziona un'intera pagina

![Quattro video selezionati nella pagina di un canale, con una barra per metterli in coda o scaricarli](docs/select.png)

Su qualsiasi canale, su Iscrizioni, Home o nella ricerca, fai clic sul cerchio su una miniatura e continua a fare clic. Poi invia tutto alla coda, o scaricalo, in un solo colpo.

## Download

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="Si apre il menu con i tre puntini, si sceglie di scaricare il video e la finestra passa da video ad audio e trascrizione"></picture>

Apri il menu a 3 puntini di un video, sulla sua miniatura o sotto il lettore, e scegli **Scarica video…**. Scegli la qualità, il formato del file (MP4, MOV, MKV o WebM) e la cartella. Solo per l'audio, ci sono M4A, MP3, WAV e Opus. Un elenco dei download mostra l'avanzamento e individua il file per te. Lo stesso menu salva la miniatura e la trascrizione, come testo normale, testo con orari o sottotitoli SRT.

I download usano [yt-dlp](https://github.com/yt-dlp/yt-dlp) e [ffmpeg](https://ffmpeg.org), due programmi gratuiti che non sono inclusi in Unfeed. Se mancano, si offre di installarli. [Cosa puoi scaricare](#domande).

## I tuoi canali, in gruppi

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Alcuni canali vengono aggiunti a un gruppo chiamato Space, il gruppo viene creato e le iscrizioni mostrano solo i suoi video"></picture>

Inizia da Iscrizioni o dalla pagina Canali. Scegli i canali, dai un nome al gruppo, e questo diventa un filtro in cima a Iscrizioni. Fai clic su Space e vedi solo i video dei tuoi canali sullo spazio. La pagina Canali ti consente anche di cercare, ordinare e annullare l'iscrizione.

## YouTube Music nella stessa finestra

![YouTube Music aperto nella sua scheda interna a Unfeed](docs/music.png)

Music ha la sua scheda, accanto alle tue iscrizioni, così non ti serve una seconda app o una scheda del browser.

## Solo i video

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="Gli interruttori di commenti e consigliati vengono spenti uno alla volta, e ogni parte scompare dalla pagina del video"></picture>

**Rimossi dall'inizio**

- Annunci
- Shorts
- Playables, post, sondaggi e gli altri blocchi che YouTube mette in mezzo a Home
- La sezione "Più pertinenti" in Iscrizioni, così ricevi i tuoi canali in ordine cronologico
- Pulsanti Abbonati, Hype e Thanks

**Decidi tu, con un interruttore per ciascuno**

- Commenti
- Video suggeriti accanto al lettore
- Video che hai guardato e video riservati agli abbonati
- Qualsiasi video con una parola che scegli nel titolo

## Continua a guardare mentre navighi

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="Un video è in riproduzione, la pagina torna al canale di Kurzgesagt e il video continua nell'angolo in basso"></picture>

Apri un'altra pagina e il video si sposta nell'angolo. Copri la finestra con un'altra app e fluttuerà in primo piano.

## E anche

- **Impostazioni per canale.** Guarda un canale a 1,5x e un altro con i sottotitoli. Unfeed se lo ricorda.
- **Titoli più calmi.** Nessuna traduzione automatica, niente maiuscole fisse, niente emoji. Passa sopra con il mouse per vedere l'originale.
- **Doppiaggio e sottotitoli** nella lingua che scegli, attivati automaticamente quando un video è in un'altra lingua.
- **Salto degli sponsor** con [SponsorBlock](https://sponsor.ajay.app/). Disattivato finché non lo attivi.
- **Link di YouTube** da Mail, Messaggi e altre app possono aprirsi qui.
- **Menu contestuali** e **scorciatoie da tastiera** che puoi modificare.
- **Backup.** Esporta le tue impostazioni, i tuoi gruppi e la tua coda in un file e importali su un altro Mac.
- In 10 lingue: inglese, tedesco, spagnolo, francese, italiano, portoghese, giapponese, coreano, e cinese semplificato e tradizionale. Con temi chiaro e scuro.

La [guida (in inglese)](docs/GUIDE.md) copre ogni clic, scorciatoia e impostazione.

## Installa

Unfeed gira su macOS 13 o versioni successive, sia su Apple Silicon che su Intel.

**Con Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**A mano**

Scarica lo zip dall'[ultima release](https://github.com/lavinialencar/unfeed/releases/latest), decomprimilo e sposta Unfeed in Applicazioni.

**La prima volta che lo apri**

macOS dirà che non può verificare Unfeed, perché l'app non ha la firma a pagamento di Apple. Clicca **Fine**, apri Impostazioni di Sistema, poi Privacy e sicurezza, e clicca **Apri comunque**. Conferma nella finestra che compare. Questa operazione si fa una sola volta.

![Tre passaggi: apri Unfeed e fai clic su Fine, fai clic su Apri comunque in Privacy e sicurezza, poi di nuovo su Apri comunque per confermare](docs/first-open-en.png)

[Guarda l'installazione](https://youtu.be/2oCdQ8iv2Ys) in un video di 1 minuto, in inglese.

Poi Unfeed chiede cosa vuoi vedere e ti permette di effettuare l'accesso con Google o di usarlo senza account.

Se preferisci, [compilalo dai sorgenti](CONTRIBUTING.md#build-it) con un solo comando.

## Domande

<details>
<summary><b>Blocca gli annunci?</b></summary>

Sì. [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) è incluso nell'app ed è attivo fin dall'inizio. Richiede macOS 15.4 o versioni successive. Sulle versioni precedenti tutto il resto funziona, ma gli annunci vengono riprodotti.

Per disattivarlo, apri Impostazioni e usa l'interruttore **Blocca annunci**.

YouTube si accorge quando un blocco è attivo e mostra un avviso sulle interruzioni, che Unfeed nasconde. Se un giorno i video iniziano a fermarsi, disattiva l'interruttore e cerca un aggiornamento, perché i filtri vengono aggiornati insieme all'app. Il blocco degli annunci viola i termini di YouTube e i creator non guadagnano dagli annunci che non vedi mai.

Il salto degli sponsor è un'altra cosa: supera i segmenti sponsorizzati che i creator registrano all'interno dei loro video.
</details>

<details>
<summary><b>È sicuro accedere al mio account Google?</b></summary>

Accedi sulla pagina ufficiale di Google e la sessione viene memorizzata sul tuo Mac da macOS. Unfeed non ha alcun server a cui inviarla. Puoi anche usare l'app da disconnesso. Tutto il codice è qui se vuoi verificarlo.
</details>

<details>
<summary><b>Cosa esce dal mio Mac?</b></summary>

Unfeed non ha alcun server né sistemi di analisi. I tuoi gruppi, la coda, i canali nascosti e la lista dei video guardati rimangono sul tuo Mac. Oltre a YouTube e Google, l'app comunica con un solo servizio:

| Funzionalità | Richiede | Invia | Predefinito |
|---|---|---|---|
| Titoli non acchiappaclick | sponsor.ajay.app | I primi 4 caratteri di un hash dell'ID del video | Attivo |
| Salta sponsor | sponsor.ajay.app | I primi 4 caratteri di un hash dell'ID del video | Disattivo |

I titoli originali provengono da YouTube e vengono richiesti senza il tuo account o i tuoi cookie. Ognuna delle tre funzioni ha un interruttore in Impostazioni.
</details>

<details>
<summary><b>Posso scaricare qualsiasi video?</b></summary>

Scarica ciò che è tuo, ciò che ha una licenza che lo consente, come Creative Commons, o ciò che il creator ti permette di conservare. I termini di YouTube non consentono il download di altri video e la responsabilità di ciò che salvi è tua.

Unfeed richiama yt-dlp installato sul tuo Mac, senza il tuo account. I video privati, riservati agli abbonati e con restrizioni di età non vengono scaricati. Se un giorno i download smettono di funzionare, aggiornalo con `brew upgrade yt-dlp`.
</details>

<details>
<summary><b>Qualcosa sembra non funzionare. E adesso?</b></summary>

YouTube modifica il suo sito di tanto in tanto e alcuni account ricevono la modifica per primi. [Apri una segnalazione](https://github.com/lavinialencar/unfeed/issues/new/choose) con uno screenshot e la tua versione di macOS.
</details>

## Dai una mano

Di Unfeed si occupa una sola persona, quindi ogni suggerimento, segnalazione di bug e pull request è utile.

| Vuoi | Fai questo |
|---|---|
| Suggerire qualcosa, grande o piccolo | [Invia un'idea](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). Non serve codice |
| Segnalare qualcosa che non funziona o è lento | [Segnala un bug](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) con i passaggi e la tua versione di macOS |
| Modificare il codice | Apri una pull request. Una piccola correzione non richiede prima una segnalazione |
| Aggiungere la tua lingua | Copia [`Strings-en.swift`](Sources/Strings-en.swift) e traduci. Tutto il testo dell'app si trova lì |

Le segnalazioni sulle prestazioni sono particolarmente utili: indica quale pagina era lenta e quante schede avevi aperte. [CONTRIBUTING.md](CONTRIBUTING.md) mostra come compilare l'app, dove si trova ogni parte del codice e dove c'è più bisogno di aiuto.

## Riconoscimenti

Unfeed è nato da [Brisa](https://github.com/pinhoco/Brisa) di pinhoco, sotto licenza MIT, e mantiene la sua cronologia in questo repository. I segmenti degli sponsor provengono da [SponsorBlock](https://sponsor.ajay.app/) e i titoli della community da [DeArrow](https://dearrow.ajay.app/), entrambi con licenza [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Gli annunci sono bloccati da [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home), di Raymond Hill e contributori. Si tratta di un programma separato, incluso senza modifiche sotto licenza [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt), e il suo codice sorgente si trova su [gorhill/uBlock](https://github.com/gorhill/uBlock).

La demo è narrata da una voce sintetica, [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). La musica è [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/) di DELOSound, da Pixabay.

I video nelle immagini e nella demo sono di [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) e [NASA Goddard](https://www.youtube.com/@NASAGoddard), che non hanno alcun legame con questo progetto. Video, miniature, copertine e immagini dei canali appartengono ai rispettivi creatori.

Unfeed è un'applicazione non ufficiale. Non è affiliata, approvata o sponsorizzata da YouTube o Google. YouTube è un marchio di Google LLC.

[Licenza MIT](LICENSE), ad eccezione di uBlock Origin Lite, come descritto sopra.
