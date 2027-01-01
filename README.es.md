<h1><img src="docs/hero.png" alt="Unfeed. YouTube, sin el ruido. Una app nativa para Mac con bloqueador de anuncios integrado. Gratis y de código abierto."></h1>

<p align="center">
  <a href="https://github.com/lavinialencar/unfeed/releases/latest"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/download-es-dark.png"><img src="docs/buttons/download-es.png" height="40" alt="Descargar para Mac"></picture></a>&nbsp;
  <a href="https://lavinialencar.com.br/en/lab/unfeed/"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/website-es-dark.png"><img src="docs/buttons/website-es.png" height="40" alt="Sitio web"></picture></a>&nbsp;
  <a href="#instalar"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/install-es-dark.png"><img src="docs/buttons/install-es.png" height="40" alt="Instalar"></picture></a>&nbsp;
  <a href="docs/GUIDE.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/guide-es-dark.png"><img src="docs/buttons/guide-es.png" height="40" alt="Guía"></picture></a>&nbsp;
  <a href="#preguntas"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/questions-es-dark.png"><img src="docs/buttons/questions-es.png" height="40" alt="Preguntas"></picture></a>
</p>

<p align="center">
  <a href="README.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-en-dark.png"><img src="docs/buttons/language-en.png" height="32" alt="English"></picture></a>
  <a href="README.de.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-de-dark.png"><img src="docs/buttons/language-de.png" height="32" alt="Deutsch"></picture></a>
  <a href="README.fr.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-fr-dark.png"><img src="docs/buttons/language-fr.png" height="32" alt="Français"></picture></a>
  <a href="README.it.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-it-dark.png"><img src="docs/buttons/language-it.png" height="32" alt="Italiano"></picture></a>
  <a href="README.pt-BR.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-pt-dark.png"><img src="docs/buttons/language-pt.png" height="32" alt="Português"></picture></a>
  <a href="README.ja.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ja-dark.png"><img src="docs/buttons/language-ja.png" height="32" alt="日本語"></picture></a>
  <a href="README.ko.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-ko-dark.png"><img src="docs/buttons/language-ko.png" height="32" alt="한국어"></picture></a>
  <a href="README.zh-CN.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zh-dark.png"><img src="docs/buttons/language-zh.png" height="32" alt="简体中文"></picture></a>
  <a href="README.zh-TW.md"><picture><source media="(prefers-color-scheme: dark)" srcset="docs/buttons/language-zhHant-dark.png"><img src="docs/buttons/language-zhHant.png" height="32" alt="繁體中文"></picture></a>
</p>

Unfeed abre YouTube en su propia ventana de Mac, **con un bloqueador de anuncios integrado**, y deja fuera la mayor parte de lo que YouTube pone entre ti y un video. Tus suscripciones, listas e historial están ahí, porque es tu propia cuenta de YouTube.

Está escrito en Swift y usa el motor web que ya viene con macOS. La descarga pesa unos 11 MB, y la mayor parte de eso es el bloqueador de anuncios.

[![Mira la demo, 103 segundos con sonido. El mismo video, menos YouTube: una página de YouTube llena junto al mismo video en Unfeed](docs/demo-cover.jpg)](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7)

[Mira la demo](https://lavinialencar.com.br/assets/unfeed-demo.mp4?v=7), 103 segundos. Empieza en la página de inicio de YouTube y termina en Unfeed. Hay más en el [sitio web](https://lavinialencar.com.br/en/lab/unfeed/).

## Una cola que se queda

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/queue.png"><img src="docs/queue-en.gif" alt="La cola se abre sobre un video, un video se arrastra hasta la parte superior, la aplicación se cierra y la cola sigue ahí el jueves"></picture>

Haz clic en el botón de la cola en cualquier miniatura y el video irá al final de la lista. Arrastra para reordenar, haz clic en la X para eliminar. Cuando un video termina, empieza el siguiente.

La cola se guarda cuando cierras la aplicación, así que sigue ahí la próxima vez que la abras.

## Bloqueador de anuncios integrado

![Bloqueador de anuncios integrado. El interruptor de Bloquear anuncios de los ajustes de la aplicación, activado](docs/adblock.png)

[uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) viene dentro de la aplicación y está activo la primera vez que la abres, sin extensiones que instalar. Bloquea anuncios en video y las tarjetas patrocinadas en las búsquedas y junto al video. Un interruptor en Ajustes lo desactiva.

Necesita macOS 15.4 o posterior. [Qué debes saber sobre el bloqueo de anuncios en YouTube](#preguntas).

## Selecciona una página entera

![Cuatro videos seleccionados en la página de un canal, con una barra para ponerlos en la cola o descargarlos](docs/select.png)

En cualquier canal, en Suscripciones, Inicio o búsquedas, haz clic en el círculo de una miniatura y sigue haciendo clic. Luego envía todo a la cola, o descárgalo, de una sola vez.

## Descargas

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/download.png"><img src="docs/download.gif" alt="Se abre el menú de tres puntos, se hace clic en descargar el video y la ventana cambia entre video, audio y transcripción"></picture>

Abre el menú de 3 puntos de un video, en su miniatura o debajo del reproductor, y elige **Descargar video…**. Elige la calidad, el formato de archivo (MP4, MOV, MKV o WebM) y la carpeta. Solo para audio, están M4A, MP3, WAV y Opus. Una lista de descargas muestra el progreso y encuentra el archivo por ti. El mismo menú guarda la miniatura y la transcripción, como texto plano, texto con marcas de tiempo o subtítulos SRT.

Las descargas usan [yt-dlp](https://github.com/yt-dlp/yt-dlp) y [ffmpeg](https://ffmpeg.org), dos programas gratuitos que no vienen con Unfeed. Si faltan, ofrece instalarlos. [Qué puedes descargar](#preguntas).

## Tus canales, en grupos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/groups.png"><img src="docs/groups.gif" alt="Se añaden canales a un grupo llamado Space, se crea el grupo y las suscripciones muestran solo sus videos"></picture>

Empieza desde Suscripciones o desde la página de Canales. Elige los canales, ponle nombre al grupo y se convierte en un filtro en la parte superior de Suscripciones. Haz clic en Space y ves solo los videos de tus canales sobre el espacio. La página de Canales también te permite buscar, ordenar y cancelar suscripciones.

## YouTube Music en la misma ventana

![YouTube Music abierto en su propia pestaña dentro de Unfeed](docs/music.png)

Music tiene su propia pestaña, junto a tus suscripciones, para que no necesites una segunda aplicación ni una pestaña del navegador para usarlo.

## Solo los videos

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/clean.png"><img src="docs/clean.gif" alt="Los interruptores de comentarios y recomendaciones se apagan uno a uno, y cada parte desaparece de la página del video"></picture>

**Eliminado desde el principio**

- Anuncios
- Shorts
- Playables, publicaciones, encuestas y los otros bloques que YouTube pone en medio de Inicio
- La sección "Más relevante" en Suscripciones, para que obtengas tus canales por fecha
- Botones Unirse, Hype y Thanks

**Tú decides, con un interruptor para cada uno**

- Comentarios
- Videos sugeridos al lado del reproductor
- Videos que ya has visto y videos solo para miembros
- Cualquier video con una palabra que elijas en el título

## Sigue viendo mientras navegas

<picture><source media="(prefers-reduced-motion: reduce)" srcset="docs/miniplayer.png"><img src="docs/miniplayer.gif" alt="Un video se está reproduciendo, la página vuelve al canal de Kurzgesagt y el video sigue en la esquina inferior"></picture>

Abre otra página y el video se mueve a la esquina. Cubre la ventana con otra aplicación y flotará encima.

## Y también

- **Ajustes por canal.** Mira un canal a 1.5x y otro con subtítulos. Unfeed lo recuerda.
- **Títulos más tranquilos.** Sin traducción automática, sin mayúsculas sostenidas, sin emoji. Pasa el cursor por encima para ver el original.
- **Doblaje y subtítulos** en el idioma que elijas, activados por sí solos cuando un video está en otro idioma.
- **Omisión de patrocinios** con [SponsorBlock](https://sponsor.ajay.app/). Desactivado hasta que lo enciendas.
- **Enlaces de YouTube** desde Mail, Mensajes y otras aplicaciones se pueden abrir aquí.
- **Menús contextuales** (clic derecho) y **atajos de teclado** que puedes cambiar.
- **Copia de seguridad.** Exporta tus ajustes, grupos y cola a un archivo, e impórtalos en otro Mac.
- En 10 idiomas: inglés, alemán, español, francés, italiano, portugués, japonés, coreano, y chino simplificado y tradicional. Con temas claro y oscuro.

La [guía (en inglés)](docs/GUIDE.md) cubre cada clic, atajo y ajuste.

## Instalar

Unfeed funciona en macOS 13 o posterior, en Apple Silicon e Intel.

**Con Homebrew**

```bash
brew tap lavinialencar/unfeed https://github.com/lavinialencar/unfeed
brew install --cask lavinialencar/unfeed/unfeed
```

**Manualmente**

Descarga el archivo zip desde la [última versión](https://github.com/lavinialencar/unfeed/releases/latest), descomprímelo y mueve Unfeed a Aplicaciones.

**La primera vez que lo abras**

macOS dirá que no puede verificar Unfeed porque la aplicación no tiene la firma de pago de Apple. Haz clic en **Listo** (**Aceptar** en España), abre Configuración del Sistema (Ajustes del Sistema en España), luego Privacidad y seguridad, y haz clic en **Abrir de todos modos** (**Abrir igualmente** en España). Confirma en la ventana que aparece. Solo haces esto una vez.

![Tres pasos: abre Unfeed y haz clic en Listo, haz clic en Abrir de todos modos en Privacidad y seguridad, y luego haz clic en Abrir de todos modos de nuevo para confirmar](docs/first-open-en.png)

[Mira la instalación](https://youtu.be/2oCdQ8iv2Ys) en un video de 1 minuto, en inglés.

Luego Unfeed te pregunta qué quieres ver y te permite iniciar sesión con Google o usarlo sin una cuenta.

Si lo prefieres, [compílalo desde el código fuente](CONTRIBUTING.md#build-it) con un comando.

## Preguntas

<details>
<summary><b>¿Bloquea anuncios?</b></summary>

Sí. [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home) viene dentro de la aplicación y está activado desde el principio. Necesita macOS 15.4 o posterior. En versiones anteriores todo lo demás funciona, pero los anuncios se reproducen.

Para desactivarlo, abre Ajustes y usa el interruptor de **Bloquear anuncios**.

YouTube puede detectar cuando hay un bloqueador activo y muestra un aviso sobre interrupciones, el cual Unfeed oculta. Si los videos empiezan a detenerse un día, desactiva el interruptor y busca una actualización, ya que los filtros se actualizan con la aplicación. Bloquear anuncios va en contra de los términos de YouTube y los creadores no ganan con los anuncios que nunca ves.

Omitir patrocinios es otra cosa: salta los segmentos pagados que los creadores graban dentro de sus videos.
</details>

<details>
<summary><b>¿Es seguro iniciar sesión en mi cuenta de Google?</b></summary>

Inicias sesión en la propia página de Google y la sesión se almacena en tu Mac por medio de macOS. Unfeed no tiene ningún servidor al cual enviarla. También puedes usar la aplicación con la sesión cerrada. Todo el código está aquí si quieres revisarlo.
</details>

<details>
<summary><b>¿Qué sale de mi Mac?</b></summary>

Unfeed no tiene servidor ni análisis. Tus grupos, cola, canales ocultos y lista de vistos se quedan en tu Mac. Aparte de YouTube y Google, la aplicación se comunica con un servicio:

| Característica | Pide | Envía | Predeterminado |
|---|---|---|---|
| Títulos sin cebo | sponsor.ajay.app | Los primeros 4 caracteres de un hash del ID del video | Activado |
| Omitir patrocinios | sponsor.ajay.app | Los primeros 4 caracteres de un hash del ID del video | Desactivado |

Los títulos originales provienen de YouTube, pedidos sin tu cuenta ni cookies. Cada uno de los tres tiene un interruptor en Ajustes.
</details>

<details>
<summary><b>¿Puedo descargar cualquier video?</b></summary>

Descarga lo que sea tuyo, lo que tenga una licencia que lo permita, como Creative Commons, o lo que el creador te permita conservar. Los términos de YouTube no permiten descargar otros videos y la responsabilidad de lo que guardas es tuya.

Unfeed llama al yt-dlp instalado en tu Mac, sin tu cuenta. Los videos privados, exclusivos para miembros y con restricción de edad no se descargan. Si las descargas dejan de funcionar un día, actualízalo con `brew upgrade yt-dlp`.
</details>

<details>
<summary><b>Algo se ve mal. ¿Qué hago ahora?</b></summary>

YouTube cambia su sitio de vez en cuando y algunas cuentas reciben el cambio primero. [Abre una incidencia](https://github.com/lavinialencar/unfeed/issues/new/choose) con una captura de pantalla y tu versión de macOS.
</details>

## Ayuda a mejorarla

Unfeed lo mantiene una sola persona, así que cada sugerencia, reporte de error y pull request ayuda.

| Quieres | Haz esto |
|---|---|
| Sugerir algo, grande o pequeño | [Enviar una idea](https://github.com/lavinialencar/unfeed/issues/new?template=idea.yml). No se necesita código |
| Reportar algo roto o lento | [Reportar un error](https://github.com/lavinialencar/unfeed/issues/new?template=bug.yml) con los pasos y tu versión de macOS |
| Cambiar el código | Abre una pull request. Una corrección pequeña no necesita una incidencia previa |
| Agregar tu idioma | Copia [`Strings-en.swift`](Sources/Strings-en.swift) y tradúcelo. Todo el texto de la aplicación vive ahí |

Los reportes de velocidad son especialmente útiles: di qué página era lenta y cuántas pestañas tenías cargadas. [CONTRIBUTING.md](CONTRIBUTING.md) muestra cómo compilar la aplicación, dónde vive cada parte del código y dónde se necesita más ayuda.

## Créditos

Unfeed comenzó a partir de [Brisa](https://github.com/pinhoco/Brisa) de pinhoco, bajo la licencia MIT, y conserva su historial en este repositorio. Los segmentos de patrocinio provienen de [SponsorBlock](https://sponsor.ajay.app/) y los títulos de la comunidad de [DeArrow](https://dearrow.ajay.app/), ambos bajo [CC BY-NC-SA 4.0](https://creativecommons.org/licenses/by-nc-sa/4.0/).

Los anuncios son bloqueados por [uBlock Origin Lite](https://github.com/uBlockOrigin/uBOL-home), de Raymond Hill y colaboradores. Es un programa independiente, incluido sin modificaciones bajo [GPL-3.0](https://github.com/gorhill/uBlock/blob/master/LICENSE.txt), y su código fuente está en [gorhill/uBlock](https://github.com/gorhill/uBlock).

La demostración está narrada por una voz sintética, [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M). La música es [Real Estate Construction Architecture](https://pixabay.com/music/corporate-real-estate-construction-architecture-432212/) de DELOSound, de Pixabay.

Los videos en las imágenes y en la demostración son de [Kurzgesagt, In a Nutshell](https://www.youtube.com/@kurzgesagt) y [NASA Goddard](https://www.youtube.com/@NASAGoddard), quienes no tienen relación con este proyecto. Los videos, miniaturas, portadas e imágenes de canales pertenecen a sus creadores.

Unfeed es una aplicación no oficial. No está afiliada, respaldada ni patrocinada por YouTube o Google. YouTube es una marca comercial de Google LLC.

[Licencia MIT](LICENSE), excepto uBlock Origin Lite, como se describe anteriormente.
