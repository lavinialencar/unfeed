<h1><img src="docs/hero.png" alt="Unfeed. YouTube, le bruit en moins. Une app Mac native avec bloqueur de publicités intégré. Gratuite et open source."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-fr-dark.png"><img src="docs/buttons/download-fr.png" height="40" alt="Télécharger pour Mac"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-fr-dark.png"><img src="docs/buttons/website-fr.png" height="40" alt="Site web"></picture></a>&nbsp;
  <a href="#installer"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-fr-dark.png"><img src="docs/buttons/install-fr.png" height="40" alt="Installer"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-fr-dark.png"><img src="docs/buttons/guide-fr.png" height="40" alt="Guide"></picture></a>&nbsp;
  <a href="#questions"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-fr-dark.png"><img src="docs/buttons/questions-fr.png" height="40" alt="Questions"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.es.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-es-dark.png"><img src="docs/buttons/language-es.png" height="32" alt="Español"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed ouvre YouTube dans sa propre fenêtre sur Mac, **avec un bloqueur de publicités intégré**, et supprime la majeure partie de ce que YouTube intercale entre vous et une vidéo. Vos abonnements, playlists et historique sont tous présents, car il s'agit de votre propre compte YouTube.

Il est écrit en Swift et utilise le moteur web déjà inclus dans macOS. Le téléchargement pèse environ 11 Mo, et la majeure partie correspond au bloqueur de publicités.

[![Regarder la démo, 103 secondes avec du son. Même vidéo, moins de YouTube : une page YouTube encombrée à côté de la même vidéo dans Unfeed](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[Regarder la démo](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103 secondes. Elle commence sur la page d'accueil de YouTube et se termine dans Unfeed. Plus d'infos sur le [site web](https://lavinialencar.com.br/en/lab/unfeed/).

## Une file d'attente qui reste

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="La file d'attente s'ouvre par-dessus une vidéo, une vidéo est glissée vers le haut, l'application est quittée, et la file d'attente est toujours là le jeudi"></picture>

Cliquez sur le bouton de la file d'attente sur n'importe quelle miniature et la vidéo est placée à la fin de la liste. Glissez pour réorganiser, cliquez sur le X pour supprimer. Lorsqu'une vidéo se termine, la suivante démarre.

La file d'attente est enregistrée lorsque vous quittez l'application, elle est donc toujours présente la prochaine fois que vous l'ouvrez.

## Bloqueur de publicités intégré

![Bloqueur de publicités intégré. L'interrupteur Bloquer les publicités dans les réglages de l'application, activé](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) est inclus dans l'application et est activé dès la première ouverture, sans extension à installer. Il bloque les annonces vidéo et les cartes sponsorisées dans la recherche et à côté de la vidéo. Un interrupteur dans les Réglages permet de le désactiver.

Il nécessite macOS 15.4 ou une version ultérieure. [Ce qu'il faut savoir sur le blocage des publicités sur YouTube](#questions).

## Sélectionner une page entière

![Quatre vidéos sélectionnées sur une page de chaîne, avec une barre pour les mettre dans la file d'attente ou les télécharger](docs/select.png)

Sur n'importe quelle chaîne, dans Abonnements, Accueil ou la recherche, cliquez sur le cercle d'une miniature et continuez à cliquer. Envoyez ensuite le tout dans la file d'attente, ou téléchargez-le, en une seule fois.

## Téléchargements

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="Le menu à trois points s'ouvre, le téléchargement de la vidéo est choisi et la fenêtre passe de la vidéo à l'audio puis à la transcription"></picture>

Ouvrez le menu à 3 points d'une vidéo, sur sa miniature ou sous le lecteur, et choisissez **Télécharger la vidéo…**. Choisissez la qualité, le format de fichier (MP4, MOV, MKV ou WebM) et le dossier. Pour l'audio seul, il y a M4A, MP3, WAV et Opus. Une liste de téléchargement affiche la progression et localise le fichier pour vous. Le même menu enregistre la miniature et la transcription, sous forme de texte brut, de texte avec les horodatages ou de sous-titres SRT.

Les téléchargements utilisent [yt-dlp](https://github.com/yt-dlp/yt-dlp) et [ffmpeg](https://ffmpeg.org), deux programmes gratuits qui ne sont pas fournis avec Unfeed. S'ils sont manquants, l'application propose de les installer. [Ce que vous pouvez télécharger](#questions).

## Vos chaînes, par groupes

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Des chaînes sont ajoutées à un groupe nommé Space, le groupe est créé et les abonnements n'affichent que ses vidéos"></picture>

Commencez depuis Abonnements ou depuis la page Chaînes. Choisissez les chaînes, nommez le groupe, et il devient un filtre en haut de la page Abonnements. Cliquez sur Space et vous ne voyez que les vidéos de vos chaînes sur l'espace. La page Chaînes permet également de rechercher, trier et se désabonner.

## YouTube Music dans la même fenêtre

![YouTube Music ouvert dans son propre onglet dans Unfeed](docs/music.png)

Music possède son propre onglet, à côté de vos abonnements, de sorte que vous n'avez pas besoin d'une seconde application ou d'un onglet de navigateur dédié.

## Uniquement les vidéos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="Les interrupteurs des commentaires et des recommandations sont désactivés un à un, et chaque partie disparaît de la page de la vidéo"></picture>

**Supprimé dès le départ**

- Publicités
- Shorts
- Playables, publications, sondages et autres blocs que YouTube place au milieu de l'Accueil
- La section « Les plus pertinents » dans Abonnements, pour afficher vos chaînes par date
- Boutons Rejoindre, Hype et Thanks

**Vous décidez, avec un interrupteur pour chacun**

- Commentaires
- Vidéos suggérées à côté du lecteur
- Vidéos que vous avez regardées, et vidéos réservées aux membres
- Toute vidéo contenant un mot de votre choix dans le titre

## Continuer à regarder pendant que vous naviguez

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="Une vidéo est en cours de lecture, la page revient à la chaîne de Kurzgesagt et la vidéo continue dans le coin inférieur"></picture>

Ouvrez une autre page et la vidéo se déplace dans le coin. Recouvrez la fenêtre avec une autre application et elle flotte au premier plan.

## Et aussi

- **Réglages par chaîne.** Regardez une chaîne à 1,5x et une autre avec les sous-titres. Unfeed s'en souvient.
- **Titres plus calmes.** Pas de traduction automatique, pas de titres tout en majuscules, pas d'emoji. Survolez pour voir l'original.
- **Doublage et sous-titres** dans la langue de votre choix, activés automatiquement lorsqu'une vidéo est dans une autre langue.
- **Passage des sponsors** avec [SponsorBlock](https://sponsor.ajay.app/). Désactivé tant que vous ne l'activez pas.
- **Les liens YouTube** provenant de Mail, Messages et d'autres applications peuvent s'ouvrir ici.
- **Menus contextuels** et **raccourcis clavier** personnalisables.
- **Sauvegarde.** Exportez vos réglages, groupes et file d'attente vers un fichier, et importez-les sur un autre Mac.
- En 10 langues : anglais, allemand, espagnol, français, italien, portugais, japonais, coréen, ainsi que chinois simplifié et traditionnel. Avec thèmes clair et sombre.

Le [guide (en anglais)](docs/GUIDE.md) couvre chaque clic, raccourci et réglage.

## Installer

Unfeed fonctionne sur macOS 13 ou version ultérieure, sur Apple Silicon et Intel.

**Avec Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**Manuellement**

Téléchargez le fichier zip depuis la [dernière version](https://github.com/lavinialencar/unfeed/releases/latest), décompressez-le et déplacez Unfeed dans Applications.

**À la première ouverture**

macOS indiquera qu'il ne peut pas vérifier Unfeed, car l'application ne dispose pas de la signature payante d'Apple. Cliquez sur **Terminé**, ouvrez Réglages Système, puis Confidentialité et sécurité, et cliquez sur **Ouvrir quand même**. Confirmez dans la fenêtre qui s'affiche. Vous ne le faites qu'une seule fois.

![Trois étapes : ouvrez Unfeed et cliquez sur Terminé, cliquez sur Ouvrir quand même dans Confidentialité et sécurité, puis de nouveau sur Ouvrir quand même pour confirmer](docs/first-open-en.png)

[Regarder l'installation](https://youtu.be/2oCdQ8iv2Ys) dans une vidéo d'une minute, en anglais.

Ensuite, Unfeed demande ce que vous souhaitez voir et vous permet de vous connecter avec Google ou de l'utiliser sans compte.

Si vous préférez, [compilez-le à partir du code source](CONTRIBUTING.md#build-it) avec une seule commande.

## Questions

<details>
<summary><b>Est-ce que l'application bloque les publicités ?</b></summary>

Oui. [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) est intégré à l'application et est activé dès le départ. Cela nécessite macOS 15.4 ou version ultérieure. Sur les versions plus anciennes, tout le reste fonctionne, mais les publicités sont lues.

Pour le désactiver, ouvrez les Réglages et utilisez l'interrupteur **Bloquer les publicités**.

YouTube peut détecter lorsqu'un bloqueur est actif et affiche un avis concernant les interruptions, qu'Unfeed masque. Si les vidéos commencent à saccader un jour, désactivez l'interrupteur et vérifiez si une mise à jour est disponible, car les filtres sont mis à jour avec l'application. Le blocage des publicités va à l'encontre des conditions d'utilisation de YouTube, et les créateurs ne touchent rien sur les publicités que vous ne voyez jamais.

Le passage des sponsors est une fonctionnalité différente : il permet de sauter les segments payants que les créateurs enregistrent au sein de leurs vidéos.
</details>

<details>
<summary><b>Est-il sûr de me connecter à mon compte Google ?</b></summary>

Vous vous connectez sur la page dédiée de Google, et la session est stockée sur votre Mac par macOS. Unfeed ne possède aucun serveur vers lequel l'envoyer. Vous pouvez également utiliser l'application sans être connecté. Le code est entièrement disponible ici si vous souhaitez vérifier.
</details>

<details>
<summary><b>Qu'est-ce qui quitte mon Mac ?</b></summary>

Unfeed ne possède aucun serveur et n'utilise aucun outil d'analyse. Vos groupes, votre file d'attente, vos chaînes masquées et votre liste de visionnage restent sur votre Mac. Outre YouTube et Google, l'application communique avec un seul service :

| Fonctionnalité | Demande | Envoie | Par défaut |
|---|---|---|---|
| Pas de titres racoleurs | sponsor.ajay.app | Les 4 premiers caractères du hachage de l'identifiant de la vidéo | Activé |
| Passer les sponsors | sponsor.ajay.app | Les 4 premiers caractères du hachage de l'identifiant de la vidéo | Désactivé |

Les titres originaux proviennent de YouTube et sont demandés sans votre compte ni vos cookies. Chacune de ces trois options dispose d'un interrupteur dans les Réglages.
</details>

<details>
<summary><b>Puis-je télécharger n'importe quelle vidéo ?</b></summary>

Téléchargez ce qui vous appartient, ce qui dispose d'une licence l'autorisant (comme Creative Commons) ou ce que le créateur vous autorise à conserver. Les conditions d'utilisation de YouTube n'autorisent pas le téléchargement d'autres vidéos, et la responsabilité de ce que vous enregistrez vous incombe.

Unfeed fait appel à yt-dlp installé sur votre Mac, sans utiliser votre compte. Les vidéos privées, réservées aux membres et soumises à une restriction d'âge ne peuvent pas être téléchargées. Si les téléchargements cessent de fonctionner un jour, mettez-le à jour avec la commande `brew upgrade yt-dlp`.
</details>

<details>
<summary><b>Quelque chose ne marche pas. Que faire ?</b></summary>

YouTube modifie son site de temps à autre, et certains comptes reçoivent les changements en premier. [Ouvrez un ticket](https://github.com/lavinialencar/unfeed/issues/new/choose) en joignant une capture d'écran et votre version de macOS.
</details>

## Contribuer

Une seule personne s'occupe d'Unfeed, donc chaque suggestion, rapport de bug et pull request est utile.

| Vous souhaitez | Procédure |
|---|---|
| Suggérer une idée, grande ou petite | [Envoyer une idée](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). Aucun code requis |
| Signaler un dysfonctionnement ou un ralentissement | [Signaler un bug](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) en indiquant les étapes et votre version de macOS |
| Modifier le code | Ouvrir une pull request. Une correction mineure ne nécessite pas de ticket au préalable |
| Ajouter votre langue | Copier [`Strings-en.swift`](Sources/Strings-en.swift) et le traduire. Tous les textes de l'application s'y trouvent |

Les rapports de performance sont particulièrement utiles : indiquez quelle page était lente et combien d'onglets étaient chargés. [CONTRIBUTING.md](CONTRIBUTING.md) explique comment compiler l'application, où se trouve chaque partie du code et où l'aide est la plus nécessaire.

## Crédits

Unfeed est né de [Brisa](https://github.com/pinhoco/Brisa) par pinhoco, sous licence MIT, et conserve son historique dans ce dépôt. Les segments sponsorisés proviennent de [SponsorBlock](https://sponsor.ajay.app/) et les titres de la communauté de [DeArrow](https://dearrow.ajay.app/), tous deux sous licence [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Les publicités sont bloquées par [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home), par Raymond Hill et ses contributeurs. Il s'agit d'un programme distinct, inclus sans modification sous licence [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt), et son code source est disponible sur [gorhill/uBlock](https://github.com/gorhill/uBlock).

La démo est narrée par une voix synthétique, [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). La musique est [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/) par DELOSound, depuis Pixabay.

Les vidéos des images et de la démo sont l'œuvre de [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) et de [NASA Goddard](https://www.youtube.com/@NASAGoddard), qui n'ont aucun lien avec ce projet. Les vidéos, miniatures, couvertures et photos de chaînes appartiennent à leurs créateurs respectifs.

Unfeed est une application non officielle. Elle n'est ni affiliée à, ni approuvée ou sponsorisée par YouTube ou Google. YouTube est une marque déposée de Google LLC.

[Licence MIT](LICENSE), à l'exception d'uBlock Origin Lite, tel que décrit ci-dessus.
