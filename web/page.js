// Screen: rules that run inside youtube.com in the app.
// Swift prefixes this file with the line `const TELA_CSS = "...";` containing style.css.
(() => {
  if (window.__tela) return;
  window.__tela = true;

  const INICIO = '/feed/subscriptions';
  let TESTE = ''; try { TESTE = localStorage.getItem('tela-teste') || ''; } catch (e) {}

  // ---------- paths: home becomes Subscriptions, Shorts becomes normal video ----------
  function destino(url) {
    let u;
    try { u = new URL(url, location.href); } catch (e) { return null; }
    if (!/(^|\.)youtube\.com$/.test(u.hostname)) return null;
    // YouTube's home page is the Home tab: no longer redirects
    const m = u.pathname.match(/^\/shorts\/([\w-]{6,})/);
    if (m) return '/watch?v=' + m[1];
    if (u.pathname === '/feed/shorts') return INICIO;
    return null;
  }
  const agora = destino(location.href);
  if (agora) { location.replace(agora); return; }

  // dark theme always and theater mode enabled (player on top, two columns below)
  document.cookie = 'wide=1; domain=.youtube.com; path=/; max-age=31536000; secure';
  // theme: dark by default; the native bar's sun/moon button toggles it (Swift injects TELA_CLARO before this file)
  const html = document.documentElement;
  let claro = typeof TELA_CLARO !== 'undefined' && TELA_CLARO === true;
  const aplicarTema = () => {
    if (claro) {
      if (html.hasAttribute('dark')) html.removeAttribute('dark');
      if (!html.hasAttribute('tela-claro')) html.setAttribute('tela-claro', '');
    } else {
      if (!html.hasAttribute('dark')) html.setAttribute('dark', '');
      if (html.hasAttribute('tela-claro')) html.removeAttribute('tela-claro');
    }
  };
  aplicarTema();
  new MutationObserver(aplicarTema).observe(html, { attributes: true, attributeFilter: ['dark', 'tela-claro'] });
  window.telaTema = (c) => { claro = !!c; aplicarTema(); };

  // "Up next" column on the video page: Swift injects TELA_SEM_REC; telaRecomendacoes(true/false) toggles it instantly
  let semRec = typeof TELA_SEM_REC !== 'undefined' && TELA_SEM_REC === true;
  const aplicarRec = () => { if (semRec) html.setAttribute('tela-sem-recomendacoes', ''); else html.removeAttribute('tela-sem-recomendacoes'); };
  aplicarRec();
  window.telaRecomendacoes = (mostrar) => { semRec = !mostrar; aplicarRec(); };
  // comments and Shorts can also be toggled in Settings
  // uBlock Origin Lite replaces this property with its own, so this says if the blocker is on in this page
  const bloqueando = () => { const d = Object.getOwnPropertyDescriptor(window, 'ytInitialPlayerResponse'); return !!d && !!(d.get || d.set); };
  const verBloqueio = () => html.toggleAttribute('tela-sem-anuncio', bloqueando());
  verBloqueio(); ['DOMContentLoaded', 'load', 'yt-navigate-finish'].forEach((n) => window.addEventListener(n, verBloqueio));
  html.toggleAttribute('tela-sem-comentarios', typeof TELA_SEM_COMENT !== 'undefined' && TELA_SEM_COMENT === true);
  html.toggleAttribute('tela-com-shorts', typeof TELA_COM_SHORTS !== 'undefined' && TELA_COM_SHORTS === true);
  window.telaOpcao = (nome, ligado) => html.toggleAttribute(nome, !!ligado);

  // style
  function porEstilo() {
    if (TESTE.includes('semcss') || document.getElementById('tela-estilo')) return;
    const s = document.createElement('style');
    s.id = 'tela-estilo';
    let css = typeof TELA_CSS === 'string' ? TELA_CSS : '';
    const faixa = TESTE.match(/css(\d+)-(\d+)/);
    if (faixa) { // test: only rules from a to b
      const regras = []; let prof = 0, ini = 0;
      const limpo = css.replace(/\/\*[\s\S]*?\*\//g, '');
      for (let i = 0; i < limpo.length; i++) {
        if (limpo[i] === '{') prof++;
        else if (limpo[i] === '}') { prof--; if (prof === 0) { regras.push(limpo.slice(ini, i + 1)); ini = i + 1; } }
      }
      window.__telaRegras = regras;
      css = regras.slice(+faixa[1], +faixa[2]).join('\n');
    }
    const [geral, lista, canais] = css.split(/\/\*@(?:lista|canais)\b/).map((x, i) => i ? '/*' + x : x);
    s.textContent = geral;
    (document.head || html).appendChild(s);
    const outra = (id, texto) => { if (!texto) return; const f = document.createElement('style'); f.id = id; f.textContent = texto; s.after(f); return f; };
    const c = outra('tela-estilo-canais', canais); if (c) c.media = html.hasAttribute('tela-canais') ? 'all' : 'not all';
    if (typeof TELA_PLAYER === 'undefined' || !TELA_PLAYER) outra('tela-estilo-lista', lista);
  }
  porEstilo();
  document.addEventListener('DOMContentLoaded', porEstilo);

  // clicks on Shorts links or the logo: intercepts before YouTube navigates
  document.addEventListener('click', (ev) => {
    const a = ev.target.closest && ev.target.closest('a[href]');
    if (!a) return;
    if (rotear(a.href, ev)) return;
    const d = destino(a.href);
    if (!d) return;
    ev.preventDefault();
    ev.stopImmediatePropagation();
    ir(d);
  }, true);

  function ir(caminho) { location.assign(caminho); }

  // ---------- single player ----------
  // In a tab, clicking a video sends it to the app player (which shrinks to the corner when navigating).
  // In the player, clicking a channel, playlist, etc. opens in the tab and the video keeps playing in the corner.
  const PAPEL = (typeof TELA_PLAYER !== 'undefined' && TELA_PLAYER === true) ? 'player' : 'aba';
  window.telaPapel = PAPEL;
  function caminhoDeVideo(url) {
    let u; try { u = new URL(url, location.href); } catch (e) { return null; }
    if (!/(^|\.)youtube\.com$/.test(u.hostname) || u.hostname === 'music.youtube.com') return null;
    const sh = u.pathname.match(/^\/shorts\/([\w-]{11})/);
    if (sh) return '/watch?v=' + sh[1];
    if (u.pathname !== '/watch' || !/^[\w-]{11}$/.test(u.searchParams.get('v') || '')) return null;
    return u.pathname + u.search;
  }
  function caminhoInterno(url) {
    let u; try { u = new URL(url, location.href); } catch (e) { return null; }
    if (!/^(www\.)?youtube\.com$/.test(u.hostname)) return null;
    if (u.pathname === '/watch' || u.pathname === '/redirect' || u.pathname.startsWith('/signin') || u.pathname === location.pathname && u.search === location.search) return null;
    return u.pathname + u.search;
  }
  // the clicked card or name stores the full destination; with it, switching happens internally without reloading
  function pontoDe(e, caminho) {
    const achar = (x, n) => {
      if (!x || typeof x !== 'object' || n > 9) return null;
      if (x.browseEndpoint && x.commandMetadata?.webCommandMetadata?.url === caminho) return x;
      for (const k in x) { let v; try { v = achar(x[k], n + 1); } catch (er) {} if (v) return v; }
      return null;
    };
    for (let i = 0; e && i < 14; i++, e = e.parentElement || e.getRootNode()?.host) {
      let d = null; try { d = e.data; if (!d && e.rawProps?.data) d = typeof e.rawProps.data === 'function' ? e.rawProps.data() : e.rawProps.data; } catch (er) {}
      const p = d && typeof d === 'object' && achar(d, 0);
      if (p) return JSON.parse(JSON.stringify({ commandMetadata: p.commandMetadata, browseEndpoint: p.browseEndpoint }));
      if (/^ytd-(watch-flexy|app)$/i.test(e.tagName || '')) break;
    }
    return null;
  }
  function rotear(href, ev) {
    if (ev && (ev.button > 0)) return false;
    const v = caminhoDeVideo(href);
    if (PAPEL === 'aba' && v) {
      ev.preventDefault(); ev.stopImmediatePropagation();
      avisar({ acao: 'video', caminho: v });
      return true;
    }
    if (PAPEL === 'player' && !v) {
      const c = caminhoInterno(href);
      if (!c) return false;
      ev.preventDefault(); ev.stopImmediatePropagation();
      avisar({ acao: 'naAba', caminho: c, ponto: pontoDe(ev.target, c) });
      return true;
    }
    return false;
  }
  // if YouTube navigates internally without a click event (shortcut, different card), undo and route
  let desfazer = false;
  window.addEventListener('yt-navigate-start', (ev) => {
    const url = ev.detail?.url || ev.detail?.endpoint?.commandMetadata?.webCommandMetadata?.url;
    if (!url) return;
    const v = caminhoDeVideo(url);
    if (PAPEL === 'aba' && v) { desfazer = true; avisar({ acao: 'video', caminho: v }); }
    else if (PAPEL === 'player' && !v && !telaNavegando) {
      const c = caminhoInterno(url);
      if (c) { desfazer = true; avisar({ acao: 'naAba', caminho: c }); }
    }
  });
  window.addEventListener('yt-navigate-finish', () => {
    if (!desfazer) return;
    desfazer = false;
    document.querySelectorAll('video').forEach((x) => { try { x.pause(); } catch (e) {} });
    history.back();
  });
  // Swift calls telaTocar(id) to switch videos in the player without reloading the page
  let telaNavegando = false;
  // can the page video be watched? (member-only, private, or removed: no)
  function tocavel() {
    const p = document.getElementById('movie_player');
    const r = p && p.getPlayerResponse && p.getPlayerResponse();
    const st = r && r.playabilityStatus && r.playabilityStatus.status;
    return !st || st === 'OK' || st === 'LIVE_STREAM_OFFLINE';
  }
  window.telaTocavel = tocavel;
  // "90", "90s" or "1h2m3s", as in the links people share
  function segundosDe(t) {
    const m = /^(?:(\d+)h)?(?:(\d+)m)?(?:(\d+)s?)?$/.exec(t || '');
    return m ? (+m[1] || 0) * 3600 + (+m[2] || 0) * 60 + (+m[3] || 0) : 0;
  }
  window.telaIrAoTempo = (t) => { const p = document.getElementById('movie_player'), s = segundosDe(t); if (s && p && p.seekTo) p.seekTo(s, true); };
  window.telaTocar = (id, caminho) => new Promise((pronto) => {
    const app = document.querySelector('ytd-app');
    if (!app || (location.pathname === '/watch' ? !tocavel() : PAPEL !== 'player')) return pronto(false);
    const endpoint = {
      commandMetadata: { webCommandMetadata: { url: caminho || ('/watch?v=' + id), webPageType: 'WEB_PAGE_TYPE_WATCH', rootVe: 3832 } },
      watchEndpoint: { videoId: id },
    };
    // playlist video: without this, switching would lose the playlist (playing only that video)
    const lista = new URLSearchParams((caminho || '').split('?')[1] || '').get('list');
    if (lista) endpoint.watchEndpoint.playlistId = lista;
    const de = segundosDe(new URLSearchParams((caminho || '').split('?')[1] || '').get('t'));
    if (de) endpoint.watchEndpoint.startTimeSeconds = de;
    if (window.telaQuerTocar) window.telaQuerTocar();
    telaNavegando = true;
    try { app.dispatchEvent(new CustomEvent('yt-navigate', { bubbles: true, composed: true, detail: { endpoint } })); }
    catch (e) { telaNavegando = false; return pronto(false); }
    const inicio = Date.now();
    const olhar = setInterval(() => {
      const ok = new URLSearchParams(location.search).get('v') === id;
      if (ok || Date.now() - inicio > 3000) { clearInterval(olhar); telaNavegando = false; pronto(ok); }
    }, 60);
  });
  window.telaIr = ir;
  // the closed player waits with its page covered, so the next video never flashes the previous one
  let descobrir = 0;
  window.telaGuardar = (sim) => {
    clearTimeout(descobrir); html.toggleAttribute('tela-guardado', !!sim);
  };
  if (PAPEL === 'player') {
    const mostrar = () => { if (html.hasAttribute('tela-guardado')) { clearTimeout(descobrir); descobrir = setTimeout(() => window.telaGuardar(false), 60); } };
    window.addEventListener('yt-navigate-finish', mostrar);
    document.addEventListener('loadeddata', (e) => { if (e.target.tagName === 'VIDEO') mostrar(); }, true);
  }

  // internal YouTube navigation (without reloading the page)
  window.addEventListener('yt-navigate-start', (ev) => {
    // optional chaining: the event sometimes comes with commandMetadata without webCommandMetadata
    const url = ev.detail?.url || ev.detail?.endpoint?.commandMetadata?.webCommandMetadata?.url;
    const d = url && !desfazer && destino(url);   // already sent to the player or to a tab: nothing to replace here
    if (d) { location.replace(d); }
  });

  // ---------- page cleanup ----------
  function teatro() {
    const flexy = document.querySelector('ytd-watch-flexy:not([hidden])');
    if (!flexy || location.pathname !== '/watch') return true;
    if (flexy.hasAttribute('theater') || flexy.hasAttribute('fullscreen')) return true;
    const b = document.querySelector('.ytp-size-button');
    if (b) { b.click(); return flexy.hasAttribute('theater'); }
    return false;
  }

  window.telaTeatro = teatro;
  // YouTube's T key leaves theater mode: here there is only theater. Its I key opens YouTube's own small player
  window.addEventListener('keydown', (e) => {
    if (/^[ti]$/i.test(e.key) && !e.metaKey && !e.ctrlKey && !e.altKey && location.pathname === '/watch' && !(e.target.closest && e.target.closest('input, textarea, [contenteditable]'))) e.stopImmediatePropagation();
  }, true);

  // high-res thumbnails: in Watch Later, YouTube sends the small thumbnail (built for a narrow list)
  function capaBoa(img) {
    const m = (img.getAttribute('src') || '').match(/^https:\/\/i\.ytimg\.com\/vi(?:_webp)?\/([\w-]{11})\/(?!hq720)/);
    if (!m || !img.closest('ytd-playlist-video-renderer')) return;
    const id = m[1];
    // YouTube reuses the same image for another video: what was learned about the previous one does not count
    if (img.dataset.telaId !== id) { img.dataset.telaId = id; delete img.dataset.telaCapa; }
    const baixa = () => { if (img.dataset.telaCapa === 'baixa') return; img.dataset.telaCapa = 'baixa'; img.src = 'https://i.ytimg.com/vi/' + img.dataset.telaId + '/hqdefault.jpg'; };
    // notifications next to YouTube's, never replacing them: it uses "loaded" to show the thumbnail
    if (!img.dataset.telaOuve) {
      img.dataset.telaOuve = '1';
      img.addEventListener('error', baixa);
      // without the high-res version, YouTube sometimes returns a gray 120px image instead of an error
      img.addEventListener('load', () => { if (img.naturalWidth && img.naturalWidth < 400 && /hq720/.test(img.src)) baixa(); });
    }
    if (img.dataset.telaCapa !== 'baixa') img.src = 'https://i.ytimg.com/vi/' + id + '/hq720.jpg';
  }
  const olheiroCapas = new MutationObserver((ms) => {
    for (const m of ms) {
      if (m.type === 'attributes' && m.target.tagName === 'IMG') capaBoa(m.target);
      else for (const n of m.addedNodes) if (n.nodeType === 1) {
        if (n.tagName === 'IMG') capaBoa(n); else if (n.querySelectorAll) n.querySelectorAll('ytd-playlist-video-renderer img').forEach(capaBoa);
      }
    }
  });

  // channel photo on Watch Later cards: YouTube doesn't send it on this page,
  // so it fetches once per channel and stores in localStorage
  const AVATARES = 'tela-avatares';
  let avatares = {};
  try { avatares = JSON.parse(localStorage.getItem(AVATARES) || '{}'); } catch (e) {}
  const buscando = {}, falhas = {};
  let gravar = null;
  function guardarAvatares() {
    clearTimeout(gravar);
    gravar = setTimeout(() => { try { localStorage.setItem(AVATARES, JSON.stringify(avatares)); } catch (e) {} }, 800);
  }
  let emCurso = 0; const fila = [];
  const vez = () => new Promise((ok) => { if (emCurso < 3) { emCurso++; ok(); } else fila.push(ok); });
  const liberar = () => { const prox = fila.shift(); if (prox) prox(); else emCurso--; };
  async function buscarAvatar(id) {
    if (buscando[id]) return buscando[id];
    buscando[id] = (async () => {
      await vez();
      try {
      const ctx = window.ytcfg && ytcfg.get && ytcfg.get('INNERTUBE_CONTEXT');
      if (!ctx) return null;
      const r = await fetch('/youtubei/v1/browse?prettyPrint=false', {
        method: 'POST', credentials: 'omit', headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ context: ctx, browseId: id }),
      });
      const t = await r.text();
      const m = t.match(/"avatar":\{(?:"avatarViewModel":\{"image":\{"sources"|"thumbnails"):\[\{"url":"([^"]+)"/);
      if (!m) return null;
      const url = m[1].replace(/=s\d+-/, '=s88-');
      avatares[id] = url; guardarAvatares();
      return url;
      } finally { liberar(); }
    })().catch(() => null).then((url) => { if (!url && (falhas[id] = (falhas[id] || 0) + 1) < 3) delete buscando[id]; return url; });
    return buscando[id];
  }
  function canalDoCartao(el) {
    const d = el.data || (el.__data && el.__data.data);
    const run = d && d.shortBylineText && d.shortBylineText.runs && d.shortBylineText.runs[0];
    const id = run && run.navigationEndpoint && run.navigationEndpoint.browseEndpoint && run.navigationEndpoint.browseEndpoint.browseId;
    return id && /^UC[\w-]{22}$/.test(id) ? id : null;
  }
  function porAvatares() {
    if (document.hidden || location.pathname !== '/playlist') return;
    document.querySelectorAll('ytd-browse:not([hidden]) ytd-playlist-video-renderer').forEach((el) => {
      const id = canalDoCartao(el);
      const meta = el.querySelector('#meta');
      let a = el.querySelector('a.tela-avatar');
      if (!id || !meta) { if (a) a.remove(); return; }
      if (!a || a.parentElement !== meta) {
        if (a) a.remove();
        a = document.createElement('a'); a.className = 'tela-avatar';
        a.appendChild(document.createElement('img'));
        meta.prepend(a);
      }
      if (a.dataset.canal === id) return;   // YouTube reuses the card for another video: always verify
      a.dataset.canal = id;
      a.href = '/channel/' + id;
      const img = a.firstChild;
      img.removeAttribute('src');
      const usar = (url) => { if (a.dataset.canal !== id) return; if (url) img.src = url; else if (falhas[id] < 3) delete a.dataset.canal; };
      if (avatares[id]) usar(avatares[id]); else buscarAvatar(id).then(usar);
    });
  }
  // high-res thumbnails and channel photos only apply to playlists: outside of them, nothing is enabled
  let relogioAvatares = null, olhandoCapas = false;
  function ligarPlaylist() {
    const naPlaylist = location.pathname === '/playlist';
    if (naPlaylist && !olhandoCapas) {
      olheiroCapas.observe(document, { subtree: true, childList: true, attributes: true, attributeFilter: ['src'] });
      olhandoCapas = true;
      document.querySelectorAll('ytd-playlist-video-renderer img').forEach(capaBoa);
      porAvatares();
      relogioAvatares = setInterval(porAvatares, 1200);
    } else if (!naPlaylist && olhandoCapas) {
      olheiroCapas.disconnect(); olhandoCapas = false;
      clearInterval(relogioAvatares); relogioAvatares = null;
    }
  }
  window.addEventListener('yt-navigate-finish', ligarPlaylist);
  document.addEventListener('DOMContentLoaded', ligarPlaylist);

  // ---------- cinema mode: only the video in the window, with Apple TV style controls ---------- 
  // Enabled by Swift (TV button on the bar, ⌘⇧C). The page notifies Swift via the "tela" channel.
  const avisar = (msg) => { try { window.webkit.messageHandlers.tela.postMessage(msg); } catch (e) {} };
  const player = () => document.getElementById('movie_player');
  let cinema = false, painel = null, sumir = null, relogio = null, arrastando = false;
  // YouTube does not allow HTML creation from text (Trusted Types), so everything is built element by element
  const SVG = 'http://www.w3.org/2000/svg';
  const ICONES = {
    voltar: { p: ['M11.5 4.5V2L7 5.5l4.5 3.5V6.5a6.5 6.5 0 1 1-6.36 7.8 1 1 0 1 0-1.96.4A8.5 8.5 0 1 0 11.5 4.5z'], t: '10' },
    avancar: { p: ['M12.5 4.5V2L17 5.5l-4.5 3.5V6.5a6.5 6.5 0 1 0 6.36 7.8 1 1 0 1 1 1.96.4A8.5 8.5 0 1 1 12.5 4.5z'], t: '10' },
    tocar: { p: ['M8 5.2v13.6c0 .8.9 1.3 1.6.8l10.2-6.8a1 1 0 0 0 0-1.6L9.6 4.4C8.9 3.9 8 4.4 8 5.2z'] },
    pausar: { p: ['M7.2 4.5h1.8c.66 0 1.2.54 1.2 1.2v12.6c0 .66-.54 1.2-1.2 1.2H7.2c-.66 0-1.2-.54-1.2-1.2V5.7c0-.66.54-1.2 1.2-1.2z', 'M15 4.5h1.8c.66 0 1.2.54 1.2 1.2v12.6c0 .66-.54 1.2-1.2 1.2H15c-.66 0-1.2-.54-1.2-1.2V5.7c0-.66.54-1.2 1.2-1.2z'] },
    videoAntes: { p: ['M4 4 a1 1 0 0 0 -1 1 v14 a1 1 0 1 0 2 0 V5 a1 1 0 0 0 -1 -1 Z m14.955 .23 L7.943 10.837 L6 12.003 l1.943 1.167 l11.012 6.605 A1.35 1.35 0 0 0 21 18.617 V5.387 a1.35 1.35 0 0 0 -2.045 -1.157 Z'] },
    videoDepois: { p: ['M20 20 a1 1 0 0 0 1 -1 V5 a1 1 0 0 0 -2 0 v14 a1 1 0 0 0 1 1 Z m-14.955 -.226 l11.012 -6.607 L18 12.001 l-1.943 -1.166 L5.045 4.228 A1.35 1.35 0 0 0 3 5.386 v13.23 a1.35 1.35 0 0 0 2.045 1.158 Z'] },
    capAntes: { p: ['M6 6h2v12H6z', 'M18.4 16.6 13.8 12l4.6-4.6L17 6l-6 6 6 6z'] },
    capDepois: { p: ['M16 6h2v12h-2z', 'M5.6 7.4 10.2 12l-4.6 4.6L7 18l6-6-6-6z'] },
    sair: { p: ['M6.4 5 5 6.4 10.6 12 5 17.6 6.4 19l5.6-5.6 5.6 5.6 1.4-1.4-5.6-5.6L19 6.4 17.6 5 12 10.6z'] },
    menos: { p: ['M6 11h12a1 1 0 1 1 0 2H6a1 1 0 1 1 0-2z'] },
    mais: { p: ['M11 6a1 1 0 1 1 2 0v5h5a1 1 0 1 1 0 2h-5v5a1 1 0 1 1-2 0v-5H6a1 1 0 1 1 0-2h5z'] },
  };
  function icone(nome) {
    const d = ICONES[nome], svg = document.createElementNS(SVG, 'svg');
    svg.setAttribute('viewBox', '0 0 24 24');
    d.p.forEach((c) => { const path = document.createElementNS(SVG, 'path'); path.setAttribute('d', c); svg.appendChild(path); });
    if (d.t) {
      const t = document.createElementNS(SVG, 'text');
      t.setAttribute('x', '12'); t.setAttribute('y', '16.2'); t.setAttribute('text-anchor', 'middle');
      t.textContent = d.t; svg.appendChild(t);
    }
    return svg;
  }
  function el(tag, classe, filhos, titulo) {
    const e = document.createElement(tag);
    if (classe) e.className = classe;
    if (titulo) e.title = titulo;
    (filhos || []).forEach((f) => e.appendChild(typeof f === 'string' ? document.createTextNode(f) : f));
    return e;
  }
  const relogioTexto = (t) => {
    t = Math.max(0, Math.floor(t || 0));
    const h = Math.floor(t / 3600), m = Math.floor((t % 3600) / 60), sg = t % 60;
    return (h ? h + ':' + String(m).padStart(2, '0') : m) + ':' + String(sg).padStart(2, '0');
  };
  function tocando() { const p = player(); return p && p.getPlayerState ? p.getPlayerState() === 1 : false; }
  function alternarPlay() { const p = player(); if (!p) return; tocando() ? p.pauseVideo() : p.playVideo(); atualizarPainel(); mostrarControles(); }
  function pularCinema(seg) { const p = player(); if (!p || !p.getCurrentTime) return; p.seekTo(Math.max(0, p.getCurrentTime() + seg), true); atualizarPainel(); mostrarControles(); }
  function montarPainel() {
    if (painel) return painel;
    const bSair = el('button', 'tc-sair', [icone('sair')], textos.sair || 'Sair do modo cinema (Esc)');
    const bVolta = el('button', 'tc-pulo', [icone('voltar')], textos.voltar || 'Voltar 10 segundos (←)'); bVolta.dataset.seg = '-10';
    const bPlay = el('button', 'tc-play', [], textos.tocar || 'Tocar ou pausar (espaço)');
    const bAvanca = el('button', 'tc-pulo', [icone('avancar')], textos.avancar || 'Avançar 10 segundos (→)'); bAvanca.dataset.seg = '10';
    painel = el('div', '', [
      el('div', 'tc-topo', [bSair, el('div', 'tc-titulo')]),
      el('div', 'tc-meio', [bVolta, bPlay, bAvanca]),
      el('div', 'tc-base', [el('span', 'tc-agora', ['0:00']), el('div', 'tc-trilho', [el('div', 'tc-feito'), el('div', 'tc-bola')]), el('span', 'tc-resta', ['0:00'])]),
    ]);
    painel.id = 'tela-cinema';
    painel.querySelector('.tc-sair').onclick = (e) => { e.stopPropagation(); avisar({ acao: 'sairCinema' }); };
    painel.querySelector('.tc-play').onclick = (e) => { e.stopPropagation(); alternarPlay(); };
    painel.querySelectorAll('.tc-pulo').forEach((b) => { b.onclick = (e) => { e.stopPropagation(); pularCinema(+b.dataset.seg); }; });
    // single click on video plays/pauses; double click toggles fullscreen
    painel.addEventListener('click', (e) => { if (e.target === painel || e.target.classList.contains('tc-meio')) alternarPlay(); });
    painel.addEventListener('dblclick', (e) => { if (e.target === painel || e.target.classList.contains('tc-meio')) avisar({ acao: 'telaCheia' }); });   // the two clicks already undid each other
    painel.addEventListener('mousemove', mostrarControles);
    const trilho = painel.querySelector('.tc-trilho');
    const irPara = (e) => {
      const p = player(); if (!p || !p.getDuration) return;
      const r = trilho.getBoundingClientRect();
      const f = Math.min(1, Math.max(0, (e.clientX - r.left) / r.width));
      p.seekTo(f * p.getDuration(), true); atualizarPainel(f);
    };
    trilho.addEventListener('mousedown', (e) => { e.stopPropagation(); arrastando = true; irPara(e); });
    window.addEventListener('mousemove', (e) => { if (arrastando) irPara(e); });
    window.addEventListener('mouseup', () => { arrastando = false; });
    trilho.addEventListener('click', (e) => e.stopPropagation());
    document.body.appendChild(painel);
    return painel;
  }
  function atualizarPainel(fracao) {
    if (!painel) return;
    const p = player();
    const dur = p && p.getDuration ? p.getDuration() : 0;
    const agora = p && p.getCurrentTime ? p.getCurrentTime() : 0;
    const f = fracao != null ? fracao : (dur ? agora / dur : 0);
    painel.querySelector('.tc-feito').style.width = (f * 100) + '%';
    painel.querySelector('.tc-bola').style.left = (f * 100) + '%';
    const por = (c, x) => { const e = painel.querySelector(c); if (e.textContent !== x) e.textContent = x; };   // runs 4 times a second: only touches the page when it changes
    por('.tc-agora', relogioTexto(fracao != null ? f * dur : agora));
    por('.tc-resta', '-' + relogioTexto(dur - (fracao != null ? f * dur : agora)));
    const play = painel.querySelector('.tc-play');
    const est = tocando() ? 'pausar' : 'tocar';
    if (play.dataset.est !== est) { play.dataset.est = est; play.replaceChildren(icone(est)); }
    const titulo = (document.querySelector('ytd-watch-metadata h1 .tela-titulo') || document.querySelector('ytd-watch-metadata h1') || {}).textContent || document.title.replace(/ - YouTube$/, '');
    por('.tc-titulo', titulo.trim());
  }
  function mostrarControles() {
    if (!cinema) return;
    html.setAttribute('tela-cinema-controles', '');
    avisar({ acao: 'controles', ver: true });
    clearTimeout(sumir);
    sumir = setTimeout(() => {
      if (!cinema || arrastando || !tocando()) return;
      if (painel && painel.matches(':hover') && document.querySelector('#tela-cinema button:hover, #tela-cinema .tc-trilho:hover')) { mostrarControles(); return; }
      html.removeAttribute('tela-cinema-controles');
      avisar({ acao: 'controles', ver: false });
    }, 2600);
  }
  function teclasCinema(e) {
    if (!cinema || e.metaKey || e.ctrlKey || e.altKey) return;
    const k = e.key;
    let usou = true;
    if (k === ' ' || k === 'k' || k === 'K') alternarPlay();
    else if (k === 'ArrowLeft' || k === 'j' || k === 'J') pularCinema(-10);
    else if (k === 'ArrowRight' || k === 'l' || k === 'L') pularCinema(10);
    else if (k === 'Escape') avisar({ acao: 'sairCinema' });
    else usou = false;
    if (usou) { e.preventDefault(); e.stopImmediatePropagation(); }
  }
  window.addEventListener('keydown', teclasCinema, true);
  window.telaMostrarControles = mostrarControles;
  window.telaCinema = (ligar) => {
    ligar = !!ligar && location.pathname === '/watch';
    if (ligar === cinema) return cinema;
    if (ligar) { try { montarPainel(); } catch (e) { painel = null; return false; } }
    cinema = ligar;
    if (ligar) {
      html.setAttribute('tela-cinema', '');
      if (document.activeElement && document.activeElement.blur) document.activeElement.blur();
      atualizarPainel();
      relogio = setInterval(() => { if (html.hasAttribute('tela-cinema-controles')) atualizarPainel(); }, 250);
      mostrarControles();
    } else {
      html.removeAttribute('tela-cinema');
      html.removeAttribute('tela-cinema-controles');
      clearInterval(relogio); clearTimeout(sumir);
      avisar({ acao: 'controles', ver: true });
    }
    // YouTube player recalculates video size on resize
    setTimeout(() => window.dispatchEvent(new Event('resize')), 30);
    setTimeout(() => window.dispatchEvent(new Event('resize')), 300);
    return cinema;
  };
  window.addEventListener('yt-navigate-start', () => { if (cinema) avisar({ acao: 'sairCinema' }); });

  // colored glow on hover: YouTube writes a color extracted from the thumbnail onto the card to paint the background,
  // which the style overrides. Here the color goes to --tela-brilho, and the thumbnail shadow uses it.
  // The attribute filter wakes the observer only when a card enters or leaves hover.
  // YouTube writes the color to the card shortly after mouse enter (via attribute or class,
  // depending on the version), so it reads on mouse enter without a page-wide observer
  function lerBrilho(el) {
    const c = (el.style.backgroundColor || '').match(/rgba?\((\d+),\s*(\d+),\s*(\d+)/);
    if (c) el.style.setProperty('--tela-brilho', c[1] + ',' + c[2] + ',' + c[3]);
    return !!c;
  }
  let cartaoAtual = null;
  document.addEventListener('mouseover', (e) => {
    const el = e.target.closest && e.target.closest('ytd-rich-item-renderer');
    if (!el || el === cartaoAtual) return;
    cartaoAtual = el;
    if (!lerBrilho(el)) [80, 250, 600].forEach((t) => setTimeout(() => { if (cartaoAtual === el) lerBrilho(el); }, t));
  }, { passive: true, capture: true });

  // ---------- tab switching inside the site (without reloading the whole YouTube) ----------
  // Bar tabs call telaNavegar(caminho). It requests the switch from YouTube itself, the same way
  // as clicking a site link, and waits for the URL to change. If it doesn't change in 2.5s, it returns false
  // and Swift reloads the page as before.
  const PAGINAS = {
    '/feed/subscriptions': { id: 'FEsubscriptions', tipo: 'WEB_PAGE_TYPE_BROWSE' },
    '/': { id: 'FEwhat_to_watch', tipo: 'WEB_PAGE_TYPE_BROWSE' },
    '/playlist?list=WL': { id: 'VLWL', tipo: 'WEB_PAGE_TYPE_PLAYLIST' },
    '/feed/history': { id: 'FEhistory', tipo: 'WEB_PAGE_TYPE_BROWSE' },
    '/feed/playlists': { id: 'FEplaylist_aggregation', tipo: 'WEB_PAGE_TYPE_BROWSE' },
    '/feed/channels': { id: 'FEchannels', tipo: 'WEB_PAGE_TYPE_CHANNELS' },
  };
  const aqui = () => location.pathname + location.search;
  window.telaNavegar = (caminho) => new Promise((pronto) => {
    const p = PAGINAS[caminho];
    const app = document.querySelector('ytd-app');
    if (!p || !app) return pronto(false);
    // clicked the active tab: scrolls back to the top, like Apple apps
    if (aqui() === caminho) { window.scrollTo({ top: 0, behavior: 'smooth' }); return pronto(true); }
    const endpoint = {
      commandMetadata: { webCommandMetadata: { url: caminho, webPageType: p.tipo, rootVe: 0 } },
      browseEndpoint: { browseId: p.id },
    };
    try {
      app.dispatchEvent(new CustomEvent('yt-navigate', { bubbles: true, composed: true, detail: { endpoint } }));
    } catch (e) { return pronto(false); }
    const inicio = Date.now();
    const olhar = setInterval(() => {
      if (aqui() === caminho) { clearInterval(olhar); pronto(true); }
      else if (Date.now() - inicio > 2500) { clearInterval(olhar); pronto(false); }
    }, 50);
  });

  // opens a page by full destination (link clicked in video). False = app reloads the standard way.
  window.telaIr = (caminho, ponto) => new Promise((pronto) => {
    const app = document.querySelector('ytd-app');
    if (!app || !ponto) return pronto(false);
    if (aqui() === caminho) { window.scrollTo(0, 0); return pronto(true); }
    let ok = false;
    const fim = () => { if (aqui() === caminho) { ok = true; sair(true); } };
    const sair = (r) => { window.removeEventListener('yt-navigate-finish', fim); pronto(r); };
    window.addEventListener('yt-navigate-finish', fim);
    try { app.dispatchEvent(new CustomEvent('yt-navigate', { bubbles: true, composed: true, detail: { endpoint: ponto } })); } catch (e) { return sair(false); }
    setTimeout(() => { if (!ok) sair(aqui() === caminho); }, 4000);
  });
  // is the requested page already rendered? (correct address, no mid-switch, and content visible)
  window.telaChegou = (caminho) => {
    const semFim = (s) => decodeURIComponent(s).replace(/\/$/, '').toLowerCase();
    if (semFim(aqui()) !== semFim(caminho) && semFim(location.pathname) !== semFim(caminho.split('?')[0])) return false;
    const chave = (c) => { const q = new URLSearchParams(c.split('?')[1] || ''); return (q.get('list') || '') + '|' + (q.get('search_query') || ''); };
    if (caminho.includes('?') && chave(aqui()) !== chave(caminho)) return false;
    if (html.hasAttribute('tela-navegando')) return false;
    const p = document.querySelector('ytd-page-manager > :not([hidden])');
    if (!p || (caminho !== '/' && p.getAttribute('page-subtype') === 'home')) return false;
    if (/^\/(@|channel\/|c\/|user\/)/.test(caminho)) return [...p.querySelectorAll('h1')].some((h) => h.offsetParent && h.textContent.trim());
    return [...p.querySelectorAll('h1, h3, #video-title')].some((h) => h.offsetParent && h.textContent.trim());
  };

  // player fullscreen: browser notifies on enter and exit; style uses html[tela-tela-cheia].
  // (inside the app YouTube doesn't mark ytd-watch-flexy as fullscreen, so we can't rely on it)
  function marcarTelaCheia() {
    const el = document.fullscreenElement || document.webkitFullscreenElement;
    if (el) html.setAttribute('tela-tela-cheia', ''); else html.removeAttribute('tela-tela-cheia');
    // to check later which element went fullscreen (test mode)
    window.__telaTelaCheia = el ? (el.tagName.toLowerCase() + (el.id ? '#' + el.id : '')) : null;
    setTimeout(() => window.dispatchEvent(new Event('resize')), 50);
  }
  document.addEventListener('fullscreenchange', marcarTelaCheia);
  document.addEventListener('webkitfullscreenchange', marcarTelaCheia);

  // ---------- language for texts added by Unfeed to the page ----------
  // Swift provides TELA_TEXTOS (Strings.swift) in the chosen language; telaIdioma() switches instantly.
  let textos = (typeof TELA_TEXTOS === 'object' && TELA_TEXTOS) || {};
  const T = (pt) => textos[pt] || pt;   // the key is the Portuguese text, as in Strings.swift
  function aplicarTextos() {
    let st = document.getElementById('tela-textos');
    if (!st) { st = document.createElement('style'); st.id = 'tela-textos'; (document.head || html).appendChild(st); }
    st.textContent = ':root{--tela-a-seguir:' + JSON.stringify(textos.aSeguir || 'A seguir') + '}';
    if (painel) {
      const dicas = [['.tc-sair', textos.sair], ['.tc-play', textos.tocar]];
      dicas.forEach(([sel, txt]) => { const b = painel.querySelector(sel); if (b && txt) b.title = txt; });
      const pulos = painel.querySelectorAll('.tc-pulo');
      if (pulos[0] && textos.voltar) pulos[0].title = textos.voltar;
      if (pulos[1] && textos.avancar) pulos[1].title = textos.avancar;
    }
  }
  aplicarTextos();
  document.addEventListener('DOMContentLoaded', aplicarTextos);
  window.telaIdioma = (t) => { textos = t || {}; aplicarTextos(); };

  function arrumar() {
    porEstilo();
    let n = 0;
    const tentar = () => { if (!teatro() && n++ < 20) setTimeout(tentar, 250); };
    tentar();
  }
  window.addEventListener('yt-navigate-finish', arrumar);
  document.addEventListener('DOMContentLoaded', arrumar);

  // ---------- thumbnail buttons, queue, and notices ----------
  const CARTOES = 'ytd-rich-item-renderer, ytd-video-renderer, ytd-compact-video-renderer, ytd-grid-video-renderer, ytd-playlist-video-renderer, ytd-playlist-panel-video-renderer, yt-lockup-view-model, ytd-reel-item-renderer, ytd-movie-renderer, ytm-shorts-lockup-view-model, .tela-g-cartao';
  function idDaCapa(a) { const c = a && caminhoDeVideo(a.href); return c ? new URLSearchParams(c.split('?')[1]).get('v') : null; }
  function dadosDaCapa(a) {
    const id = idDaCapa(a); if (!id) return null;
    const card = a.closest(CARTOES) || a.parentElement;
    const q = (sel) => { const e = card && card.querySelector(sel); const n = e && e.querySelector('.tela-titulo'); return n ? n.textContent : e ? (e.getAttribute('title') || e.textContent || '').trim() : ''; };
    const titulo = q('#video-title, .yt-lockup-metadata-view-model__title, .yt-lockup-metadata-view-model-wiz__title, h3 a, h3') || (a.getAttribute('title') || '').trim();
    const canal = q('.tela-g-canal, ytd-channel-name #text, #channel-name #text, ytd-channel-name a, .yt-content-metadata-view-model__metadata-text, .yt-content-metadata-view-model-wiz__metadata-text');
    return { id, titulo, canal };
  }
  // short footer notice ("In queue", "Saved to Watch Later"): the sender knows the result
  let aviso = null, sumirAviso = null;
  window.telaAviso = (texto, botao, aoClicar) => {
    if (!document.body) return;
    if (!aviso || !aviso.isConnected) { aviso = el('div', 'tela-aviso'); aviso.setAttribute('role', 'status'); document.body.appendChild(aviso); aviso.getBoundingClientRect(); }
    aviso.textContent = texto; aviso.classList.add('ver'); aviso.classList.toggle('com-botao', !!botao);
    if (botao) { const b = el('button', '', [botao]); b.type = 'button'; b.addEventListener('click', () => { aviso.classList.remove('ver'); aoClicar(); }); aviso.appendChild(b); }
    clearTimeout(sumirAviso);
    sumirAviso = setTimeout(() => aviso.classList.remove('ver'), botao ? 6000 : 2200);
  };
  // a click inside the page with no internet: YouTube draws its own offline page, which only comes back by hand.
  // That page is small, so looking at the first few hundred values is enough to know it by its icon, in any language
  const semInternet = (raiz) => {
    const vez = [raiz];
    for (let i = 0; i < vez.length && i < 400; i++) {
      const o = vez[i]; if (!o || typeof o !== 'object' || o instanceof Node) continue;
      if (o.iconType === 'OFFLINE_NO_CONTENT') return true;
      for (const k in o) vez.push(o[k]);
    }
    return false;
  };
  // in the lists it is drawn a little later, as a card
  const cartaoSemInternet = () => [...document.querySelectorAll('ytd-background-promo-renderer')].some((c) => c.offsetHeight && c.data && c.data.icon && c.data.icon.iconType === 'OFFLINE_NO_CONTENT');
  let olharRede = [];
  document.addEventListener('yt-navigate-finish', (e) => {
    const falta = () => { olharRede.forEach(clearTimeout); avisar({ acao: 'semrede', url: location.href }); };
    olharRede.forEach(clearTimeout); olharRede = [];
    try { if (semInternet(e.detail && e.detail.response)) return falta(); } catch (x) {}
    olharRede = [300, 1000, 2500, 6000, 12000].map((t) => setTimeout(() => { if (cartaoSemInternet()) falta(); }, t));
  });
  window.telaVersao = (texto, botao) => { if (!document.body || document.fullscreenElement || document.webkitFullscreenElement) return false; window.telaAviso(texto, botao, () => avisar({ acao: 'versaonova' })); return true; };
  // ---------- notifications: YouTube panel styled like Settings, with an X ----------
  const NOTIF = 'ytd-multi-page-menu-renderer[menu-style="multi-page-menu-style-type-notifications"]';
  const caixaNotif = () => { const p = document.querySelector('ytd-popup-container ' + NOTIF); return p && p.closest('tp-yt-iron-dropdown'); };
  const notifAberta = () => { const c = caixaNotif(); return !!c && getComputedStyle(c).display !== 'none'; };
  let foraDaNotif = false, vigiaNotif = 0;
  const fecharNotif = () => { const c = caixaNotif(); if (c && c.close) c.close(); };
  // clicking the backdrop only closes the panel: does not open the video underneath
  ['pointerdown', 'mousedown', 'mouseup', 'click'].forEach((t) => window.addEventListener(t, (e) => {
    if (!e.isTrusted || e.button !== 0) return;
    if (t === 'pointerdown') foraDaNotif = notifAberta() && !caixaNotif().contains(e.target) && !(e.target.closest && e.target.closest('ytd-popup-container'));
    if (!foraDaNotif) return;
    e.preventDefault(); e.stopImmediatePropagation();
    if (t === 'click') { foraDaNotif = false; fecharNotif(); }
  }, true));
  window.telaNotificacoes = () => {
    if (notifAberta()) { fecharNotif(); return true; }
    const b = document.querySelector('ytd-notification-topbar-button-renderer button, #notification-button button');
    if (!b) return false;
    b.click();
    // YouTube opens an empty panel and rebuilds the header when the list arrives: the X returns while open
    let n = 0, abriu = false;
    clearInterval(vigiaNotif);
    vigiaNotif = setInterval(() => {
      if (notifAberta()) abriu = true;
      else { if (abriu || ++n > 200) clearInterval(vigiaNotif); return; }
      const cab = caixaNotif().querySelector('ytd-simple-menu-header-renderer');
      if (!cab || cab.querySelector('.tela-notif-x')) return;
      const x = el('button', 'tela-notif-x', [], T('Fechar'));
      x.type = 'button'; x.setAttribute('aria-label', T('Fechar'));
      const NS = 'http://www.w3.org/2000/svg', s = document.createElementNS(NS, 'svg'), p = document.createElementNS(NS, 'path');
      s.setAttribute('viewBox', '0 0 16 16'); s.setAttribute('aria-hidden', 'true'); p.setAttribute('d', 'M4 4l8 8M12 4l-8 8'); s.appendChild(p); x.appendChild(s);
      x.addEventListener('click', (e) => { e.preventDefault(); e.stopPropagation(); fecharNotif(); });
      cab.appendChild(x);
    }, 100);
    return true;
  };
  // a playlist or a Mix: its cover links to the first video, but the card is not that video.
  // The link alone does not tell: ordinary music videos also come with list= and start_radio=
  const eLista = (card) => !card.matches('ytd-playlist-video-renderer') && (card.matches('ytd-radio-renderer, ytd-playlist-renderer') || !!card.querySelector('a[href*="/playlist?list="], yt-collection-thumbnail-view-model, yt-collections-stack, ytd-radio-renderer'));
  function linkDoCartao(card) {
    return card && !eLista(card) && !card.closest('ytd-ad-slot-renderer') ? [...card.querySelectorAll('a[href*="watch?v="], a[href*="/shorts/"]')].find(idDaCapa) : null;
  }
  function porNaFila(a) {
    const d = dadosDaCapa(a); if (!d) return false;
    avisar(Object.assign({ acao: 'fila' }, d));   // the app responds with telaAviso
    return true;
  }

  // The two thumbnail buttons (Watch Later and queue). YouTube doesn't always render its own on hover,
  // so they are always Unfeed's, in the same place and design. It's a single pair that moves between thumbnails on hover.
  const P_RELOGIO = 'M12 2a10 10 0 1 0 0 20 10 10 0 0 0 0-20Zm0 2a8 8 0 1 1 0 16 8 8 0 0 1 0-16Zm1 3h-2v6l4.6 2.8 1-1.7-3.6-2.1V7Z';
  const P_FILA = 'M2 2.864v6.277a.5.5 0 00.748.434L9 6.002 2.748 2.43A.5.5 0 002 2.864ZM21 5h-9a1 1 0 100 2h9a1 1 0 100-2Zm0 6H9a1 1 0 000 2h12a1 1 0 000-2Zm0 6H9a1 1 0 000 2h12a1 1 0 000-2Z';
  const P_FEITO = 'M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4Z';
  const salvos = new Set();
  let acoes = null, bMais = null, bFila = null, cartaoAcoes = null, videoAcoes = '';
  const tirarAcoes = () => { if (!cartaoAcoes) return; cartaoAcoes = null; acoes.remove(); if (bMarca) bMarca.remove(); };
  function desenho(b, caminho) {
    const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg'), c = document.createElementNS('http://www.w3.org/2000/svg', 'path');
    svg.setAttribute('viewBox', '0 0 24 24'); c.setAttribute('d', caminho); svg.appendChild(c); b.replaceChildren(svg);
  }
  function montarAcoes() {
    bMais = el('button', 'tela-capa-b', [], T('Assistir mais tarde')); desenho(bMais, P_RELOGIO);
    bFila = el('button', 'tela-capa-b', [], T('Adicionar à fila')); desenho(bFila, P_FILA);
    [bMais, bFila].forEach((b) => { b.type = 'button'; b.setAttribute('aria-label', b.title); });
    acoes = el('div', 'tela-capa-acoes', [bMais, bFila]);
  }
  function pintarMais(id) {
    const ja = salvos.has(id);
    desenho(bMais, ja ? P_FEITO : P_RELOGIO);
    bMais.title = ja ? T('Tirar do Assistir mais tarde') : T('Assistir mais tarde');
    bMais.setAttribute('aria-label', bMais.title);
  }
  document.addEventListener('mouseover', (e) => {
    const card = e.target.closest && e.target.closest(CARTOES);
    if (!card || card.closest('#movie_player')) return tirarAcoes();
    const a = linkDoCartao(card), id = idDaCapa(a);
    if (card === cartaoAcoes && id === videoAcoes && card.contains(acoes)) return;   // YouTube reuses the same card for another video
    const capa = a && card.querySelector('yt-thumbnail-view-model, ytd-thumbnail, .tela-g-capa');
    if (!capa) return tirarAcoes();
    const largura = capa.getBoundingClientRect().width;
    if (largura < 130) return tirarAcoes();
    if (!acoes) montarAcoes();
    cartaoAcoes = card; videoAcoes = id;
    pintarMais(id); desenho(bFila, P_FILA);
    bMais.hidden = location.pathname === '/playlist' && /[?&]list=WL\b/.test(location.search);   // the video is already saved there
    acoes.classList.toggle('pequeno', largura < 230);
    capa.appendChild(acoes);
    if (!bMarca) { bMarca = el('button', 'tela-capa-b tela-capa-marca', [], T('Selecionar')); bMarca.type = 'button'; bMarca.setAttribute('aria-label', bMarca.title); desenho(bMarca, P_FEITO); }
    bMarca.classList.toggle('pequeno', largura < 230);
    if (!semVideos()) capa.appendChild(bMarca);
  }, { passive: true, capture: true });
  html.addEventListener('mouseleave', tirarAcoes);

  // save to Watch Later: the same request the YouTube site makes, using this page's login
  async function mudarMaisTarde(id, por) {
    const cfg = (k) => { try { return window.ytcfg.get(k); } catch (e) { return null; } };
    if (!cfg('LOGGED_IN')) return 'login';
    const biscoito = document.cookie.match(/(?:^|; )(?:SAPISID|__Secure-3PAPISID)=([^;]+)/);
    const ctx = cfg('INNERTUBE_CONTEXT');
    if (!biscoito || !ctx) return 'erro';
    const agora = Math.floor(Date.now() / 1000), origem = location.origin;
    const soma = await crypto.subtle.digest('SHA-1', new TextEncoder().encode(agora + ' ' + biscoito[1] + ' ' + origem));
    const hash = [...new Uint8Array(soma)].map((n) => n.toString(16).padStart(2, '0')).join('');
    const cabecalho = { 'Content-Type': 'application/json', Authorization: 'SAPISIDHASH ' + agora + '_' + hash, 'X-Origin': origem, 'X-Goog-AuthUser': String(cfg('SESSION_INDEX') || 0) };
    const marca = cfg('DELEGATED_SESSION_ID'); if (marca) cabecalho['X-Goog-PageId'] = marca;
    const r = await fetch('/youtubei/v1/browse/edit_playlist?prettyPrint=false', {
      method: 'POST', credentials: 'include', headers: cabecalho,
      body: JSON.stringify({ context: ctx, playlistId: 'WL', actions: [por ? { action: 'ACTION_ADD_VIDEO', addedVideoId: id } : { action: 'ACTION_REMOVE_VIDEO_BY_VIDEO_ID', removedVideoId: id }] }),
    });
    const j = await r.json();
    return r.ok && j.status === 'STATUS_SUCCEEDED' ? 'ok' : 'erro';
  }
  const clicouMais = (a) => clicouMaisId(idDaCapa(a));
  async function clicouMaisId(id) {
    const por = !salvos.has(id);
    let r; try { r = await mudarMaisTarde(id, por); } catch (e) { r = 'erro'; }
    if (r === 'ok') {
      if (por) salvos.add(id); else salvos.delete(id);
      if (cartaoAcoes && idDaCapa(linkDoCartao(cartaoAcoes)) === id) pintarMais(id);
      avisar({ acao: 'mudouMaisTarde' });
      window.telaAviso(por ? T('Salvo em Assistir mais tarde') : T('Tirado do Assistir mais tarde'));
    } else window.telaAviso(r === 'login' ? T('Entre na sua conta pra salvar vídeos') : T('Não deu pra salvar agora'));
  }

  // The "Add to queue" item from the 3-dot menu used to open YouTube's own queue, with a player over ours.
  // Now it adds to the Unfeed queue. Works by text or icon, in any language.
  const RE_FILA = /^\s*(adicionar à fila|add to queue|añadir a la cola)\s*$/i;
  const ITENS_MENU = 'yt-list-item-view-model, ytd-menu-service-item-renderer, tp-yt-paper-item';
  let cartaoDoMenu = null;
  function itemDeFila(alvo) {
    const it = alvo.closest(ITENS_MENU);
    if (!it || !it.closest('tp-yt-iron-dropdown, ytd-popup-container, ytd-menu-popup-renderer')) return null;
    return RE_FILA.test(it.textContent || '') || [...it.querySelectorAll('path')].some((x) => (x.getAttribute('d') || '').startsWith('M2 2.864v6.277')) ? it : null;
  }
  ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click'].forEach((tipo) => window.addEventListener(tipo, (e) => {
    const t = e.target; if (!t || !t.closest) return;
    const parar = () => { e.preventDefault(); e.stopImmediatePropagation(); };
    const meu = t.closest('.tela-capa-acoes');
    if (meu) {   // not even the gap between the two buttons opens the video
      parar();
      if (tipo !== 'click') return;
      const a = linkDoCartao(meu.closest(CARTOES)); if (!a) return;
      if (bMais.contains(t)) clicouMais(a);
      else if (bFila.contains(t) && porNaFila(a)) desenho(bFila, P_FEITO);
      return;
    }
    const item = itemDeFila(t);
    if (item) {
      const a = linkDoCartao(cartaoDoMenu);
      if (!a) return;
      parar();
      if (tipo !== 'click') return;
      porNaFila(a);
      const caixa = item.closest('tp-yt-iron-dropdown');
      if (caixa && caixa.close) caixa.close();
      return;
    }
    if (tipo === 'click') { const b = t.closest('button, yt-icon-button'), c = b && b.closest(CARTOES); if (c) { cartaoDoMenu = c; completarMenu(); } else if (b && b.closest('ytd-watch-metadata #actions ytd-menu-renderer') && !b.closest('#top-level-buttons-computed, #flexible-item-buttons')) completarMenu(true); }
  }, true));
  // Two more items in the same 3-dot menu: download the video and download its cover.
  // YouTube's own Download only works with Premium, so it leaves the menu.
  const P_BAIXAR = 'M12 2a1 1 0 0 0-1 1v11.586l-4.293-4.293a1 1 0 1 0-1.414 1.414L12 18.414l6.707-6.707a1 1 0 1 0-1.414-1.414L13 14.586V3a1 1 0 0 0-1-1Zm7 18H5a1 1 0 1 0 0 2h14a1 1 0 1 0 0-2Z';
  const P_TEXTO = 'M14 2 H6 a2 2 0 0 0 -2 2 v16 a2 2 0 0 0 2 2 h12 a2 2 0 0 0 2 -2 V8 Z M18 20 H6 V4 h7 v5 h5 v11 Z M8 12 h8 v2 H8 Z M8 16 h6 v2 H8 Z';
  const P_CAPA = 'M20 3H4a2 2 0 0 0-2 2v14a2 2 0 0 0 2 2h16a2 2 0 0 0 2-2V5a2 2 0 0 0-2-2ZM4 5h16v9.586l-3.293-3.293a1 1 0 0 0-1.414 0L11 15.586l-2.293-2.293a1 1 0 0 0-1.414 0L4 16.586V5Zm0 14v-.586l4-4L12.586 19H4Zm11.414 0-3-3L16 12.414l4 4V19h-4.586ZM8 7a2 2 0 1 0 0 4 2 2 0 0 0 0-4Z';
  const P_SELECIONAR = 'M12 1a11 11 0 1 0 0 22 11 11 0 0 0 0-22Zm0 2a9 9 0 1 1 0 18 9 9 0 0 1 0-18Zm4.293 5.293L10.5 14.086l-2.793-2.793a1 1 0 1 0-1.414 1.414l4.207 4.207 7.207-7.207a1 1 0 1 0-1.414-1.414Z';
  const RE_BAIXAR = /^\s*(fazer download|baixar|download|descargar)\s*$/i;
  const semVideos = () => location.pathname === '/watch';   // selecting is for pages with a list, not for the player
  let vigiaMenu = 0;
  // the video that is open, for the 3 dots next to Like and Share
  const videoAberto = () => {
    const id = new URLSearchParams(location.search).get('v'), txt = (s) => { const e = document.querySelector(s); return e ? e.textContent.trim() : ''; };
    return id && { id, titulo: txt('ytd-watch-metadata h1 .tela-titulo') || txt('ytd-watch-metadata h1') || document.title.replace(/ - YouTube$/, ''), canal: txt('ytd-watch-metadata ytd-channel-name a') };
  };
  const limparMenu = () => { document.querySelectorAll('.tela-menu-item').forEach((i) => i.remove()); document.querySelectorAll('.tela-menu-fora').forEach((i) => i.classList.remove('tela-menu-fora')); };
  function completarMenu(doAberto = false) {
    clearInterval(vigiaMenu); limparMenu(); let n = 0, minha = null;
    vigiaMenu = setInterval(() => {
      if (++n > 40 && !minha) return clearInterval(vigiaMenu);
      if (minha && n % 4) return;   // already in place: a lighter look is enough
      // YouTube uses this same menu for comments and the account: ours leaves as soon as it closes
      if (minha && !(minha.getClientRects().length && getComputedStyle(minha).display !== 'none')) { clearInterval(vigiaMenu); return limparMenu(); }
      const caixa = [...document.querySelectorAll('ytd-popup-container tp-yt-iron-dropdown')].find((c) => c.getClientRects().length && getComputedStyle(c).display !== 'none');
      if (!caixa) return;
      const itens = [...caixa.querySelectorAll(ITENS_MENU)].filter((i) => !i.classList.contains('tela-menu-item'));
      const daFila = itens.find(itemDeFila); if (doAberto ? !itens.length : !daFila) return;
      // YouTube reuses these items for other options: the mark follows the text
      itens.forEach((i) => i.classList.toggle('tela-menu-fora', RE_BAIXAR.test(i.textContent || '')));
      if (!doAberto && !linkDoCartao(cartaoDoMenu)) return;
      if (caixa.querySelector('.tela-menu-item')) return;
      const card = cartaoDoMenu, novo = (rotulo, icone, f) => {
        const i = el('button', 'tela-menu-item', [el('span', 'tela-menu-icone'), el('span', '', [rotulo])]); i.type = 'button'; desenho(i.firstChild, icone);
        i.addEventListener('click', () => { if (caixa.close) caixa.close(); f(doAberto ? videoAberto() : linkDoCartao(card)); });
        return i;
      };
      const meus = [novo(T('Baixar vídeo…'), P_BAIXAR, (a) => a && avisar({ acao: 'baixar', videos: [doAberto ? a : dadosDaCapa(a)] })), novo(T('Baixar a transcrição…'), P_TEXTO, (a) => a && avisar({ acao: 'baixar', tipo: 'texto', videos: [doAberto ? a : dadosDaCapa(a)] })), novo(T('Baixar a capa'), P_CAPA, (a) => a && avisar({ acao: 'baixarcapa', videos: [doAberto ? a : dadosDaCapa(a)] }))];
      if (!semVideos()) meus.push(novo(T('Selecionar vídeos'), P_SELECIONAR, (a) => window.telaSelecionar(idDaCapa(a))));
      if (doAberto) itens[0].before(...meus); else daFila.after(...meus);
      minha = caixa;
      // YouTube measured the menu before these arrived: measures again so nothing falls off the window
      if (caixa.refit) { caixa.refit(); if (doAberto) requestAnimationFrame(() => caixa.refit()); }
    }, 50);
  }

  // ---------- selecting several videos: queue or download them together ----------
  let selecao = null, ultimoSel = null, barraSel = null, bMarca = null, relogioSel = 0, casaSel = '';
  function videosDaPagina() {
    const vistos = new Set(), l = [];
    document.querySelectorAll(CARTOES).forEach((c) => {
      if (!c.getClientRects().length || c.parentElement.closest(CARTOES)) return;
      const a = linkDoCartao(c), id = idDaCapa(a);
      if (id && !vistos.has(id)) { vistos.add(id); l.push({ id, a, c }); }
    });
    return l;
  }
  const cartaoDeFora = (t) => { let c = t.closest(CARTOES); while (c && c.parentElement.closest(CARTOES)) c = c.parentElement.closest(CARTOES); return c; };
  function pintarSelecao() {
    if (!selecao) return;
    videosDaPagina().forEach(({ id, c }) => { c.toggleAttribute('tela-video', true); c.toggleAttribute('tela-sel', selecao.has(id)); });
    const n = selecao.size, [conta, fila, baixar] = barraSel.partes;
    conta.textContent = n === 0 ? T('Clique nos vídeos') : T(n === 1 ? '%d selecionado' : '%d selecionados').replace('%d', n);
    fila.disabled = baixar.disabled = n === 0;
  }
  function marcar(id, a, sim) {
    if (sim) { const d = dadosDaCapa(a); if (d) selecao.set(id, d); } else selecao.delete(id);
  }
  window.telaSelecionar = (id) => {
    if (semVideos()) return;
    if (!selecao) {
      selecao = new Map(); ultimoSel = null; casaSel = location.href;
      const b = (r, f, forte) => { const x = el('button', 'tela-g-filtro' + (forte ? ' tela-s-forte' : ''), [r]); x.type = 'button'; x.addEventListener('click', f); return x; };
      const enviar = (acao) => () => { const videos = [...selecao.values()]; if (videos.length) avisar({ acao, videos }); sairDaSelecao(); };
      const conta = el('span', 'tela-s-conta'), fila = b(T('Pôr na fila'), enviar('variosnafila'), true), baixar = b(T('Baixar'), enviar('baixar'));
      conta.setAttribute('role', 'status');
      barraSel = el('div', 'tela-s-barra', [conta, fila, baixar, b(T('Marcar todos'), () => { videosDaPagina().forEach((v) => marcar(v.id, v.a, true)); pintarSelecao(); }), b(T('Cancelar'), sairDaSelecao)]);
      barraSel.partes = [conta, fila, baixar];
      document.body.appendChild(barraSel);
      document.documentElement.setAttribute('tela-selecionando', '');
      // videos that arrive while scrolling also need their circle
      relogioSel = setInterval(() => { if (location.href !== casaSel) sairDaSelecao(); else if (!document.hidden) pintarSelecao(); }, 400);
    }
    if (id) { const v = videosDaPagina().find((x) => x.id === id); if (v) { marcar(id, v.a, true); ultimoSel = id; } }
    pintarSelecao();
  };
  function sairDaSelecao() {
    if (!selecao) return;
    clearInterval(relogioSel); selecao = null;
    const barra = barraSel; barraSel = null; barra.classList.add('sai'); setTimeout(() => barra.remove(), 160);
    document.documentElement.removeAttribute('tela-selecionando');
    document.querySelectorAll('[tela-video]').forEach((c) => { c.removeAttribute('tela-video'); c.removeAttribute('tela-sel'); });
  }
  window.addEventListener('keydown', (e) => { if (selecao && e.key === 'Escape') { e.preventDefault(); e.stopImmediatePropagation(); sairDaSelecao(); } }, true);
  // while selecting, a card is a big check box: nothing in it opens
  ['pointerdown', 'mousedown', 'pointerup', 'mouseup', 'click', 'dragstart'].forEach((tipo) => window.addEventListener(tipo, (e) => {
    const t = e.target; if (!t || !t.closest || (e.button || 0) !== 0) return;
    const noCirculo = bMarca && bMarca.contains(t);
    if (!selecao && !noCirculo) return;
    const c = cartaoDeFora(t), a = linkDoCartao(c), id = idDaCapa(a); if (!id) return;
    e.preventDefault(); e.stopImmediatePropagation();
    if (tipo !== 'click') return;
    if (!selecao) { window.telaSelecionar(id); return; }
    const sim = !selecao.has(id), l = videosDaPagina(), de = l.findIndex((v) => v.id === ultimoSel), ate = l.findIndex((v) => v.id === id);
    if (e.shiftKey && de >= 0 && ate >= 0) { const passo = de < ate ? 1 : -1; for (let i = de; i !== ate + passo; i += passo) marcar(l[i].id, l[i].a, true); }
    else marcar(id, a, sim);
    ultimoSel = id; pintarSelecao();
  }, true));

  // ---------- right click: the app builds the menu, the page only says what is under the mouse ----------
  const LINK_CANAL = 'a[href^="/@"], a[href^="/channel/UC"], a[href^="/c/"], a[href^="/user/"]';
  const raizCanal = (h) => { const m = (h || '').match(/^\/(?:@[^\/?#]+|(?:channel|c|user)\/[^\/?#]+)/); return m ? m[0] : ''; };
  const texto = (e) => ((e && (e.getAttribute('title') || e.textContent)) || '').replace(/\s+/g, ' ').trim();
  function dadosDoComponente(c) {   // not all cards allow reading data: returns empty
    try { let d = c.rawProps && c.rawProps.data; if (typeof d === 'function') d = d(); if (!d || typeof d === 'symbol') d = typeof c.data === 'object' ? c.data : null; return d ? JSON.stringify(d) || '' : ''; } catch (e) { return ''; }
  }
  function canalDe(card) {
    const a = card.querySelector(LINK_CANAL);
    if (a) return raizCanal(a.getAttribute('href'));
    const m = [card, ...card.querySelectorAll('yt-lockup-view-model')].map(dadosDoComponente).join('').match(/"browseId":"(UC[\w-]{22})"/);
    return m ? '/channel/' + m[1] : raizCanal(location.pathname);
  }
  const nomeDaPagina = () => document.title.replace(/^\(\d+\)\s*/, '').replace(/\s+-\s+YouTube$/, '').trim();
  let cartaoDireito = null;
  function alvoDoMenu(t) {
    const linkCanal = t.closest(LINK_CANAL), card = t.closest(CARTOES);
    const video = card && linkDoCartao(card), dv = video && dadosDaCapa(video);
    const noAvatar = card && t.closest('ytd-channel-name, #channel-name, #avatar-link, .tela-avatar, yt-decorated-avatar-view-model, yt-avatar-shape');
    if (linkCanal || noAvatar) {
      const caminho = linkCanal ? raizCanal(linkCanal.getAttribute('href')) : canalDe(card);
      const dono = t.closest('#owner, ytd-video-owner-renderer, ytd-channel-renderer, #author-thumbnail, #header-author, ytd-comment-view-model');
      const nome = (linkCanal && texto(linkCanal)) || (dv && dv.canal) || texto(dono && dono.querySelector('#channel-name a, ytd-channel-name #text, #author-text')) || caminho.replace(/^\/(@|channel\/)?/, '');
      if (caminho) return { tipo: 'canal', caminho, nome };
    }
    if (!card) {
      const c = t.closest('ytd-channel-renderer'), a = c && c.querySelector(LINK_CANAL);
      return a ? { tipo: 'canal', caminho: raizCanal(a.getAttribute('href')), nome: texto(c.querySelector('ytd-channel-name #text')) } : null;
    }
    const verLista = card.querySelector('a[href*="/playlist?list="]');
    if (verLista && !card.matches('ytd-playlist-video-renderer')) {
      const lista = new URL(verLista.href).searchParams.get('list'), primeiro = card.querySelector('a[href*="watch?v="]');
      return { tipo: 'lista', lista, nome: texto(card.querySelector('h3')) || 'Playlist', tocar: primeiro ? caminhoDeVideo(primeiro.href) : '' };
    }
    if (!dv) return null;
    const caminhoCanal = canalDe(card);
    if (!dv.canal && caminhoCanal) dv.canal = texto(card.querySelector('.ytContentMetadataViewModelMetadataRow'));   // video side
    return Object.assign({ tipo: 'video', caminho: caminhoDeVideo(video.href), caminhoCanal, salvo: salvos.has(dv.id), selecionar: !semVideos(), meu: card.matches('.tela-g-cartao'), conta: !!(window.ytcfg && ytcfg.get('LOGGED_IN')) }, dv,
      card.querySelector(LINK_CANAL) || !raizCanal(location.pathname) ? {} : { canal: nomeDaPagina() });
  }
  let tinhaSelecao = false;
  const temSelecao = () => { const s = window.getSelection(); return !!s && !s.isCollapsed && !!s.toString().trim(); };
  document.addEventListener('mousedown', (e) => { if (e.button === 2 || e.ctrlKey) tinhaSelecao = temSelecao(); }, true);
  document.addEventListener('contextmenu', (e) => {
    const t = e.target;
    if (!t || !t.closest || t.closest('#movie_player, input, textarea, [contenteditable], ytd-ad-slot-renderer')) return;
    if (tinhaSelecao && temSelecao()) return;   // text selected by the user: show copy menu
    const d = alvoDoMenu(t);
    if (!d) return;
    e.preventDefault(); e.stopImmediatePropagation();
    const s = window.getSelection(); if (s) s.removeAllRanges();   // right click used to select the word under the mouse
    cartaoDireito = t.closest(CARTOES);
    avisar(Object.assign({ acao: 'menu' }, d));
  }, true);
  const espera = (f, ms) => new Promise((ok) => { const t0 = Date.now(); (function v() { const r = f(); if (r || Date.now() - t0 > ms) ok(r || null); else setTimeout(v, 60); })(); });
  // YouTube native options (save to playlist, not interested): uses the card's 3-dot menu without showing it
  const OPCOES = {
    salvar: /^\s*(salvar na playlist|salvar|save to playlist|save|guardar.*)\s*$/i,
    interesse: /^\s*(não tenho interesse|sem interesse|not interested|no me interesa)\s*$/i,
    recomendar: /^\s*(não recomendar.*canal|don.t recommend channel|no recomendar.*canal.*)\s*$/i,
    compartilhar: /^\s*(compartilhar|share|compartir)\s*$/i,
  };
  window.telaOpcaoDoCartao = async (qual) => {
    const card = cartaoDireito; if (!card || !card.isConnected) return 'sumiu';
    const bs = [...card.querySelectorAll('button')].filter((b) => !b.closest('.tela-capa-acoes, yt-thumbnail-view-model, ytd-thumbnail') && b.getBoundingClientRect().width);
    const b = bs.filter((x) => /menu|menü|mais aç|more act|más acc|weitere akt|autres act|altre az|メニュー|메뉴|추가 작업|菜单|選單/i.test(x.getAttribute('aria-label') || '')).pop() || bs.pop();
    if (!b) return 'sem menu';
    html.setAttribute('tela-menu-oculto', '');
    try {
      b.click();
      const item = await espera(() => [...document.querySelectorAll('tp-yt-iron-dropdown yt-list-item-view-model, tp-yt-iron-dropdown ytd-menu-service-item-renderer')]
        .find((x) => x.getBoundingClientRect().width && OPCOES[qual].test(x.textContent || '')), 2500);
      if (!item) {
        document.querySelectorAll('tp-yt-iron-dropdown').forEach((d) => d.close && d.close());
        window.telaAviso(T('O YouTube não dá essa opção neste vídeo'));
        return 'sem item';
      }
      (item.querySelector('button, tp-yt-paper-item') || item).click();
      return 'ok';
    } finally { setTimeout(() => html.removeAttribute('tela-menu-oculto'), 250); }
  };
  window.telaMaisTarde = (id) => clicouMaisId(id);
  // videos from a channel or playlist, read from the YouTube page itself (using the user's login)
  async function dadosDaPagina(endereco) {
    const h = await (await fetch(endereco)).text();
    const m = h.match(/var ytInitialData = (\{.*?\});<\/script>/s);
    return { h, d: m ? JSON.parse(m[1]) : null };
  }
  function videosDe(d, max) {
    const o = [], ja = new Set();
    const por = (id, titulo) => { if (/^[\w-]{11}$/.test(id || '') && titulo && !ja.has(id)) { ja.add(id); o.push({ id, titulo }); } };
    (function v(x) {
      if (!x || typeof x !== 'object' || o.length >= max) return;
      const l = x.lockupViewModel, r = x.videoRenderer || x.playlistVideoRenderer || x.gridVideoRenderer;
      if (l) { try { por(l.contentId, l.metadata.lockupMetadataViewModel.title.content); } catch (e) {} return; }
      if (r) { if (r.isPlayable !== false) por(r.videoId, r.title && (r.title.simpleText || (r.title.runs || []).map((y) => y.text).join(''))); return; }
      for (const k in x) v(x[k]);
    })(d);
    return o;
  }
  window.telaCanal = async (caminho) => {
    const { h, d } = await dadosDaPagina(caminho + '/videos');
    const c = d && d.metadata && d.metadata.channelMetadataRenderer; if (!c) return null;
    const arroba = (c.vanityChannelUrl || '').match(/\/(@[^\/]+)$/);
    return { id: c.externalId || '', arroba: arroba ? '/' + arroba[1] : '', nome: c.title || '', videos: videosDe(d.contents, 8) };
  };
  window.telaLista = async (id, max) => {
    const { d } = await dadosDaPagina('/playlist?list=' + encodeURIComponent(id));
    return d ? videosDe(d.contents, max || 8) : [];
  };
  // Home filters (All, Music, Gaming...): the ones YouTube chose for the user's account
  const FILTROS = 'ytd-browse[page-subtype="home"] ytd-feed-filter-chip-bar-renderer yt-chip-cloud-chip-renderer';
  window.telaFiltros = () => [...document.querySelectorAll(FILTROS)].map((c) => ({ nome: texto(c), atual: !!c.querySelector('[aria-selected="true"]') })).filter((c) => c.nome);
  window.telaFiltrar = async (nome) => {
    const c = await espera(() => [...document.querySelectorAll(FILTROS)].find((x) => texto(x) === nome), 6000);
    if (!c) return false;
    window.scrollTo(0, 0); (c.querySelector('button') || c).click(); return true;
  };
  // channels hidden by the user: disappear from Home, Subscriptions, and search
  window.telaEsconder = (caminhos) => {
    let st = document.getElementById('tela-escondidos');
    if (!st) { st = document.createElement('style'); st.id = 'tela-escondidos'; (document.head || html).appendChild(st); }
    const links = caminhos.map((c) => 'a[href="' + CSS.escape(c) + '" i]').join(', ');
    st.textContent = links ? 'ytd-browse:not([page-subtype="channels"]) ytd-rich-item-renderer:has(' + links + '), ytd-search :is(ytd-video-renderer, ytd-channel-renderer, yt-lockup-view-model):has(' + links + ') { display: none !important; }' : '';
  };
  const aplicarEscondidos = () => { if (typeof TELA_ESCONDIDOS !== 'undefined') window.telaEsconder(TELA_ESCONDIDOS); };
  if (document.head) aplicarEscondidos(); else document.addEventListener('DOMContentLoaded', aplicarEscondidos);
  // ---------- hidden words: titles containing any of them disappear from Home, Subscriptions, search, and suggestions ----------
  const simples = (s) => (s || '').normalize('NFD').replace(/\p{M}/gu, '').toLowerCase();
  let rePalavras = null, filtros = (typeof TELA_FILTROS !== 'undefined' && TELA_FILTROS) || {};
  const ONDE_PALAVRAS = 'ytd-browse:is([page-subtype="home"], [page-subtype="subscriptions"]), ytd-search, #secondary #related, #tela-grupo';
  // in search, anyone looking for a watched video wants to find it; and in a channel, the list remains complete
  const ONDE_VISTOS = 'ytd-browse:is([page-subtype="home"], [page-subtype="subscriptions"]), #secondary #related, #tela-grupo';
  const ONDE_MEMBROS = ONDE_PALAVRAS + ', ytd-browse[page-subtype="channels"]';
  const TITULO = '#video-title, .ytLockupMetadataViewModelTitle, .yt-lockup-metadata-view-model__title, .tela-g-titulo, h3';
  const originais = new WeakMap();   // title swapped -> { id, original }
  const semNosso = (t) => { const n = t && t.querySelector('.tela-titulo'); return n ? (originais.get(n) || {}).original || '' : t ? t.getAttribute('title') || t.textContent : ''; };

  // already watched: YouTube red bar passed 90%, or the video passed 90% here in the app
  const vistos = new Set(typeof TELA_VISTOS !== 'undefined' ? TELA_VISTOS : []);
  const BARRA = '.ytThumbnailOverlayProgressBarHostWatchedProgressBarSegment, [class*="ThumbnailOverlayResumePlayback"] [style*="width"], ytd-thumbnail-overlay-resume-playback-renderer #progress';
  const jaVisto = (c, id) => vistos.has(id) || [...c.querySelectorAll(BARRA)].some((b) => /%$/.test(b.style.width) && parseFloat(b.style.width) >= 90);
  window.telaVisto = (id) => { vistos.add(id); marcarCartoes(); };
  // members only: the badge has no code, only text in the account language
  const MEMBROS = /membro|member|miembro|membre|mitglied|abbonat|leden|medlem|członk|üye|участник|спонсор|メンバー|회원|会员|會員|सदस्य|anggota|عضو|الأعضاء/i;
  const soMembros = (c) => [...c.querySelectorAll('.ytBadgeShapeCommerce, .badge-style-type-members-only')].some((b) => MEMBROS.test(b.textContent));

  // ---------- no clickbait: calm title and a video frame instead of the thumbnail ----------
  // The YouTube title stays there, just hidden: ours goes next to it. That way, when YouTube recycles the
  // card for another video, nothing gets the wrong name, and turning it off in Settings reverts instantly.
  const novos = new Map(), pedidos = new Set();   // new: "id|original title" -> new title
  let aPedir = [];
  function folhaDoTitulo(t) {   // go down to the element that only has the text (next to it there might be an icon or hidden badge)
    let f = t, c;
    while ((c = [...f.children].find((y) => !y.classList.contains('tela-titulo') && y.textContent.trim() && soOriginal(y) === soOriginal(f)))) f = c;
    return f;
  }
  const soOriginal = (f) => { const n = f.querySelector('.tela-titulo'), t = f.textContent; return (n ? t.replace(n.textContent, '') : t).trim(); };
  function trocarTitulo(t, id) {
    const folha = folhaDoTitulo(t); if (/^(A|H3)$/.test(folha.tagName)) return;   // without a text-only element, ours would fall outside the link
    let nosso = folha.nextElementSibling; if (nosso && !nosso.classList.contains('tela-titulo')) nosso = null;
    const original = filtros.isca || filtros.original ? folha.textContent.trim() : '', chave = id + '|' + original, novo = original && novos.get(chave);
    if (original && !pedidos.has(chave)) {
      pedidos.add(chave); aPedir.push({ id, titulo: original });
      if (aPedir.length === 1) queueMicrotask(() => { avisar({ acao: 'titulos', lista: aPedir, lingua: html.lang }); aPedir = []; });
    }
    if (!novo || novo === original) { if (nosso) nosso.remove(); return; }
    if (!nosso) { nosso = el('span', folha.className + ' tela-titulo'); folha.after(nosso); }
    if (nosso.textContent !== novo) nosso.textContent = novo;
    if (nosso.title !== original) nosso.title = original;
    originais.set(nosso, { id, original });
  }
  window.telaTitulos = (l) => {
    for (const x of l) { if (x.para) novos.set(x.id + '|' + x.de, x.para); }
    marcarCartoes();
  };
  // in the channel "Members only" filter, hiding would leave the page empty
  const pediuMembros = () => [...document.querySelectorAll('ytd-browse[page-subtype="channels"]:not([hidden]) [aria-selected="true"]')].some((b) => MEMBROS.test(b.textContent));
  function olharCartoes() {
    const membros = filtros.membros && !pediuMembros();
    document.querySelectorAll(CARTOES).forEach((c) => {
      if (c.parentElement && c.parentElement.closest(CARTOES)) return;
      const t = c.querySelector(TITULO), a = linkDoCartao(c), id = a && idDaCapa(a);
      const marca = (nome, some) => { if (c.classList.contains(nome) !== some) c.classList.toggle(nome, some); };
      marca('tela-palavra', !!(rePalavras && t && c.closest(ONDE_PALAVRAS) && [semNosso(t), (t.querySelector('.tela-titulo') || t).textContent].some((x) => rePalavras.test(simples(x)))));
      marca('tela-visto', !!(filtros.vistos && id && c.closest(ONDE_VISTOS) && jaVisto(c, id)));
      marca('tela-membro', !!(membros && c.closest(ONDE_MEMBROS) && soMembros(c)));
      if (!id) return;
      if (t) trocarTitulo(t, id);
    });
    const h = location.pathname === '/watch' && document.querySelector('ytd-watch-metadata #title h1 yt-formatted-string'), v = h && new URLSearchParams(location.search).get('v');
    if (v && h.textContent.trim()) trocarTitulo(h, v);
  }
  let pedidoCartoes = 0, olheiro = null;
  const algumFiltro = () => !!(rePalavras || filtros.isca || filtros.original || filtros.vistos || filtros.membros);
  const marcarCartoes = () => { if (algumFiltro() && !pedidoCartoes) pedidoCartoes = requestAnimationFrame(() => { pedidoCartoes = 0; olharCartoes(); }); };
  function religarOlheiro() {
    if (algumFiltro() && !olheiro && document.documentElement) { olheiro = new MutationObserver((ms) => { const fora = [document.getElementById('movie_player'), document.querySelector('ytd-watch-flexy:not([hidden]) ytd-comments')].filter(Boolean); if (ms.some((m) => !fora.some((f) => f.contains(m.target)))) marcarCartoes(); }); olheiro.observe(document.documentElement, { childList: true, subtree: true, characterData: true, attributes: true, attributeFilter: ['src', 'href', 'aria-selected'] }); }
    if (!algumFiltro() && olheiro) { olheiro.disconnect(); olheiro = null; }
    olharCartoes();
  }
  window.telaPalavras = (l) => {
    const p = (l || []).map((x) => simples(x).trim().replace(/[.*+?^${}()|[\]\\]/g, '\\$&').replace(/\s+/g, '\\s+')).filter(Boolean);
    // Japanese and Chinese are written without spaces: there the word counts anywhere in the title
    const colada = (x) => /[\p{sc=Han}\p{sc=Hiragana}\p{sc=Katakana}]/u.test(x), soltas = p.filter((x) => !colada(x)), coladas = p.filter(colada);
    const partes = [...(soltas.length ? ['(?:^|[^\\p{L}\\p{N}])(?:' + soltas.join('|') + ')(?![\\p{L}\\p{N}])'] : []), ...coladas];
    rePalavras = partes.length ? new RegExp(partes.join('|'), 'u') : null;
    religarOlheiro();
  };
  window.telaFiltrosDeVideo = (f) => {
    f = f || {}; if (!!f.isca !== !!filtros.isca || !!f.original !== !!filtros.original) { novos.clear(); pedidos.clear(); }
    filtros = f; religarOlheiro(); };
  window.telaPalavras(typeof TELA_PALAVRAS !== 'undefined' ? TELA_PALAVRAS : []);

  // ---------- channel groups: a banner above Subscriptions, and each group with its own date-ordered feed ----------
  // The feed comes from each channel's public RSS (the 15 newest, with exact dates), without depending on what YouTube shows.
  let grupos = (typeof TELA_GRUPOS !== 'undefined' && TELA_GRUPOS) || [], grupoAtual = '', vezGrupo = 0;
  const guardados = new Map();   // channel -> { when, videos }
  const semCodigo = (s) => (s || '').replace(/&(?:#(\d+)|#x([\da-f]+)|(\w+));/gi, (m, d, h, n) => d ? String.fromCodePoint(+d) : h ? String.fromCodePoint(parseInt(h, 16)) : ({ amp: '&', lt: '<', gt: '>', quot: '"', apos: "'" })[n] || m);
  async function novosDoCanal(c) {
    const g = guardados.get(c.caminho); if (g && Date.now() - g.quando < 6e5) return g.videos;
    let id = (c.caminho.match(/^\/channel\/(UC[\w-]{22})/) || [])[1];
    if (!id) { const r = await window.telaCanal(c.caminho); id = r && r.id; }
    if (!id) throw new Error('canal sem id');
    const r = await fetch('/feeds/videos.xml?channel_id=' + id); if (!r.ok) throw new Error('rss ' + r.status);
    const x = await r.text(), pega = (e, re) => semCodigo((e.match(re) || [])[1]);
    const videos = x.split('<entry>').slice(1).map((e) => ({
      id: pega(e, /<yt:videoId>([\w-]{11})</), titulo: pega(e, /<title>([^<]*)</), canal: pega(e, /<name>([^<]*)</) || c.nome,
      caminhoCanal: '/channel/' + id, data: Date.parse(pega(e, /<published>([^<]*)</)), curto: /href="[^"]*\/shorts\//.test(e),
    })).filter((v) => v.id);
    guardados.set(c.caminho, { quando: Date.now(), videos });
    return videos;
  }
  function haQuanto(ms) {
    const s = Math.max(60, (Date.now() - ms) / 1000), f = new Intl.RelativeTimeFormat(T('pt-BR'), { numeric: 'auto' });
    for (const [u, n] of [['year', 31536000], ['month', 2592000], ['week', 604800], ['day', 86400], ['hour', 3600], ['minute', 60]]) if (s >= n) return f.format(-Math.floor(s / n), u);
  }
  function cartaoDoGrupo(v) {
    const foto = el('img', ''); foto.loading = 'lazy'; foto.alt = ''; foto.src = 'https://i.ytimg.com/vi/' + v.id + '/hq720.jpg';
    foto.onload = () => { foto.onload = null; if (foto.naturalWidth <= 120) foto.src = 'https://i.ytimg.com/vi/' + v.id + '/mqdefault.jpg'; };
    foto.onerror = () => { foto.onerror = null; foto.src = 'https://i.ytimg.com/vi/' + v.id + '/mqdefault.jpg'; };
    const capa = el('a', 'tela-g-capa', [foto]), titulo = el('a', '', [el('span', '', [v.titulo])]), canal = el('a', 'tela-g-canal', [v.canal]);
    capa.href = titulo.href = '/watch?v=' + v.id; capa.tabIndex = -1; canal.href = v.caminhoCanal; titulo.title = v.titulo;
    return el('div', 'tela-g-cartao', [capa, el('h3', 'tela-g-titulo', [titulo]), el('div', 'tela-g-dados', [canal, el('span', '', [haQuanto(v.data)])])]);
  }
  const casaDosGrupos = () => location.pathname === '/feed/subscriptions' && document.querySelector('ytd-browse[page-subtype="subscriptions"]:not([hidden])');
  // The strip is there even before the first group, so people find out that groups exist. Signed out there are no subscriptions to group.
  const temFaixa = () => { try { return grupos.length > 0 || !!window.ytcfg.get('LOGGED_IN'); } catch (e) { return false; } };
  function desenharGrupos() {
    const casa = casaDosGrupos(); let caixa = document.getElementById('tela-grupo');
    if (!grupos.length) grupoAtual = '';
    if (!casa || !temFaixa()) { if (caixa && !temFaixa()) caixa.remove(); html.toggleAttribute('tela-em-grupo', !!(casa && grupoAtual)); return !!casa; }
    if (!caixa || caixa.parentElement !== casa) {
      if (caixa) caixa.remove();
      caixa = el('div', '', [el('div', 'tela-g-faixa'), el('div', 'tela-g-grade')]); caixa.id = 'tela-grupo'; casa.prepend(caixa);
    }
    if (grupoAtual && !grupos.some((g) => g.nome === grupoAtual)) grupoAtual = '';
    const faixa = caixa.firstChild;
    const botao = (rotulo, f) => { const b = el('button', 'tela-g-filtro', [rotulo]); b.type = 'button'; b.addEventListener('click', f); return b; };
    const filtros = (grupos.length ? ['', ...grupos.map((g) => g.nome)] : []).map((n) => {
      const b = botao(n || T('Todos'), () => window.telaAbrirGrupo(n)); b.setAttribute('aria-pressed', String(n === grupoAtual));
      if (n) b.addEventListener('contextmenu', (e) => { e.preventDefault(); e.stopPropagation(); avisar({ acao: 'menu', tipo: 'grupo', nome: n }); });
      return b;
    });
    // creating and editing happen on the Channels page, where the channels are, and saving comes back here
    const novo = botao(T('Novo grupo'), () => avisar({ acao: 'montargrupo', nome: '' })); novo.classList.toggle('tela-c-novo', grupos.length > 0);
    const fim = grupoAtual ? [botao(T('Editar grupo'), () => avisar({ acao: 'montargrupo', nome: grupoAtual }))] : [];
    fim.forEach((b) => b.classList.add('tela-c-ver'));
    faixa.replaceChildren(...filtros, novo, ...(grupos.length ? [] : [el('span', 'tela-g-dica', [T('Junte canais por assunto e veja só os vídeos deles')])]), ...fim);
    html.toggleAttribute('tela-em-grupo', !!grupoAtual);
    return true;
  }
  async function encherGrupo() {
    const vez = ++vezGrupo, caixa = document.getElementById('tela-grupo'), g = grupos.find((x) => x.nome === grupoAtual);
    if (!caixa) return; const grade = caixa.lastChild;
    if (!g) { grade.replaceChildren(); return; }
    const recado = (t) => grade.replaceChildren(el('p', 'tela-g-recado', [t]));
    if (!g.canais.length) return recado(T('Este grupo ainda não tem canal. Clique com o botão direito num canal pra pôr aqui.'));
    recado(T('Buscando os vídeos mais novos…'));
    let falhas = 0; const todos = [], filaDeCanais = [...g.canais];
    await Promise.all([1, 2, 3, 4, 5, 6].map(async () => { for (let c; (c = filaDeCanais.shift());) { try { todos.push(...await novosDoCanal(c)); } catch (e) { falhas++; } } }));
    if (vez !== vezGrupo) return;
    const curtos = html.hasAttribute('tela-com-shorts'), lista = todos.filter((v) => curtos || !v.curto).sort((a, b) => b.data - a.data).slice(0, 120);
    if (!lista.length) return recado(T(falhas ? 'Não deu pra buscar os vídeos agora. Tente recarregar.' : 'Nenhum vídeo novo por aqui.'));
    grade.replaceChildren(...lista.map(cartaoDoGrupo));
    [...grade.children].slice(0, 12).forEach((c) => c.classList.add('tela-g-entra'));   // only what fits on screen
    if (falhas) window.telaAviso(T('Alguns canais não responderam agora'));
    marcarCartoes();
  }
  window.telaAbrirGrupo = (nome) => {
    if (!casaDosGrupos() || (nome && !grupos.some((g) => g.nome === nome))) return false;
    grupoAtual = nome || ''; desenharGrupos(); encherGrupo(); window.scrollTo(0, 0); return true;
  };
  window.telaGrupos = (g) => { grupos = g || []; if (grupoSalvo && grupos.some((x) => x.nome === grupoSalvo)) { canaisNoGrupo = grupoSalvo; grupoSalvo = ''; } desenharGrupos(); if (grupoAtual) encherGrupo(); arrumarCanais(); };

  // ---------- Channels page: the list remains YouTube's, in smaller cards, with groups on top ----------
  const SEM_GRUPO = '\u0000';
  let canaisNoGrupo = '', canaisBusca = '', olhoCanais = null, vezCanais = 0;
  const casaDosCanais = () => location.pathname === '/feed/channels' && [...document.querySelectorAll('ytd-browse:not([hidden])')].find((b) => b.querySelector('ytd-channel-renderer'));
  const chavesDoCanal = (c) => {
    const id = c.data && c.data.channelId, a = c.querySelector(LINK_CANAL);
    return [id && '/channel/' + id, a && raizCanal(a.getAttribute('href'))].filter(Boolean);
  };
  // ---------- create or edit a group without leaving the page: name on top, click channels, save ----------
  let montagem = null, grupoSalvo = '';
  const mesmoCanal = (x, chaves) => (x.outros || [x.caminho]).some((k) => chaves.includes(k));
  function comecarGrupo(original, primeiro) {
    const g = grupos.find((x) => x.nome === original);
    montagem = { original: g ? g.nome : '', nome: g ? g.nome : '', apagar: false, canais: g ? g.canais.map((x) => ({ caminho: x.caminho, nome: x.nome, outros: x.chaves || [x.caminho], foto: '' })) : [] };
    if (primeiro) alternarNoGrupo(primeiro);
    if (!g) canaisNoGrupo = '';
    canaisBusca = ''; const busca = document.querySelector('.tela-c-busca'); if (busca) busca.value = '';
    arrumarCanais(); window.scrollTo(0, 0);
    const campo = document.querySelector('.tela-m-nome'); if (campo) { campo.value = montagem.nome; campo.focus(); }
  }
  function alternarNoGrupo(c) {
    const chaves = chavesDoCanal(c); if (!chaves.length) return;
    const i = montagem.canais.findIndex((x) => mesmoCanal(x, chaves));
    if (i >= 0) montagem.canais.splice(i, 1);
    else montagem.canais.push({ caminho: chaves[0], nome: texto(c.querySelector('ytd-channel-name #text')), outros: chaves, foto: '' });
  }
  const largarGrupo = () => { montagem = null; arrumarCanais(); };
  const nomeEmUso = () => !!montagem && montagem.nome !== montagem.original && grupos.some((g) => simples(g.nome) === simples(montagem.nome) && g.nome !== montagem.original);
  const podeSalvar = () => !!montagem.nome && !nomeEmUso() && (!!montagem.original || montagem.canais.length > 0);
  function salvarGrupo() {
    if (!montagem || !podeSalvar()) return;
    const m = montagem; grupoSalvo = m.nome; montagem = null;
    avisar({ acao: 'salvargrupo', original: m.original, nome: m.nome, canais: m.canais.map((x) => ({ caminho: x.caminho, nome: x.nome, outros: x.outros })) });
    if (m.volta) avisar({ acao: 'abrirgrupo', nome: m.nome });
    arrumarCanais(); window.scrollTo(0, 0);
  }
  window.telaNovoGrupo = (caminho) => {
    if (!casaDosCanais()) return false;
    comecarGrupo('', [...document.querySelectorAll('ytd-channel-renderer')].find((c) => chavesDoCanal(c).includes(caminho))); return true;
  };
  // asked for in Subscriptions: opens the assembly here and goes back to the group's videos after saving
  window.telaMontarGrupo = (nome) => {
    if (!casaDosCanais() || (nome && !grupos.some((g) => g.nome === nome))) return false;
    comecarGrupo(nome || ''); montagem.volta = true; return true;
  };
  function painelDoGrupo() {
    const nome = el('input', 'tela-m-nome'); nome.type = 'text'; nome.maxLength = 40; nome.autocomplete = 'off'; nome.spellcheck = false;
    nome.addEventListener('input', () => { if (montagem) { montagem.nome = nome.value.trim(); pintarPainel(); } });
    nome.addEventListener('keydown', (e) => { if (e.key === 'Enter' && !e.isComposing) salvarGrupo(); });
    const b = (classe, f) => { const x = el('button', 'tela-g-filtro ' + classe, ['']); x.type = 'button'; x.addEventListener('click', f); return x; };
    const p = el('div', 'tela-m-painel', [nome, el('span', 'tela-m-conta'),
      b('tela-m-apagar', () => { if (!montagem.apagar) { montagem.apagar = true; pintarPainel(); return; } const n = montagem.original; montagem = null; canaisNoGrupo = ''; avisar({ acao: 'apagargrupo', nome: n }); arrumarCanais(); }),
      b('tela-m-cancelar', largarGrupo), b('tela-m-salvar', salvarGrupo), el('div', 'tela-m-fotos')]);
    p.addEventListener('keydown', (e) => { if (e.key === 'Escape') { e.stopPropagation(); largarGrupo(); } });
    return p;
  }
  function pintarPainel() {
    const p = document.querySelector('.tela-m-painel'); if (!p || !montagem) return;
    const por = (e, k, v) => { if (e[k] !== v) e[k] = v; }, n = montagem.canais.length, [nome, conta, apagar, cancelar, salvar, fotos] = p.children;
    por(nome, 'placeholder', T('Nome do grupo')); nome.setAttribute('aria-label', T('Nome do grupo'));
    por(conta, 'textContent', nomeEmUso() ? T('Já existe um grupo com esse nome') : n + ' ' + T(n === 1 ? 'canal' : 'canais'));
    por(apagar, 'hidden', !montagem.original); por(apagar, 'textContent', T(montagem.apagar ? 'Apagar mesmo?' : 'Apagar grupo'));
    por(cancelar, 'textContent', T('Cancelar')); por(salvar, 'textContent', T(montagem.original ? 'Salvar' : 'Criar grupo')); por(salvar, 'disabled', !podeSalvar());
    const marca = JSON.stringify(montagem.canais.map((x) => [x.caminho, x.foto])); if (fotos.dataset.marca === marca) return;
    fotos.dataset.marca = marca;
    fotos.replaceChildren(...montagem.canais.map((x) => {
      const f = el('button', 'tela-m-foto', [x.foto ? el('img', '') : (x.nome || '?').slice(0, 1).toUpperCase()]); f.type = 'button';
      if (x.foto) { f.firstChild.src = x.foto; f.firstChild.alt = ''; }
      f.title = T('Tirar do grupo') + ': ' + x.nome; f.setAttribute('aria-label', f.title);
      f.addEventListener('click', () => { montagem.canais = montagem.canais.filter((y) => y !== x); arrumarCanais(); }); return f;
    }));
  }
  function barraDosCanais(casa) {
    let barra = document.getElementById('tela-canais');
    if (!barra || barra.parentElement !== casa) {
      if (barra) barra.remove();
      const campo = el('input', 'tela-c-busca'); campo.type = 'search'; campo.value = canaisBusca;
      campo.addEventListener('input', () => { canaisBusca = campo.value; arrumarCanais(); });
      barra = el('div', '', [painelDoGrupo(), el('div', 'tela-g-faixa'), el('p', 'tela-m-dica'), campo, el('p', 'tela-g-recado')]); barra.id = 'tela-canais'; casa.prepend(barra);
    }
    const [, faixa, dicaDoGrupo, campo, vazio] = barra.children;
    // only when it changes: writing the same text again counts as a change and calls this function back, forever
    const por = (e, t) => { if (e.textContent !== t) e.textContent = t; };
    por(dicaDoGrupo, T('Clique nos canais pra pôr ou tirar do grupo'));
    campo.placeholder = T('Buscar nos seus canais'); campo.setAttribute('aria-label', campo.placeholder);
    por(vazio, T('Nenhum canal por aqui.'));
    const marca = JSON.stringify([grupos.map((g) => [g.nome, g.canais.length]), canaisNoGrupo, T('Todos')]);
    if (faixa.dataset.marca === marca) return barra;
    faixa.dataset.marca = marca;
    const botao = (n, rotulo, f) => { const b = el('button', 'tela-g-filtro', [rotulo]); b.type = 'button'; b.addEventListener('click', f); if (n !== null) b.setAttribute('aria-pressed', String(n === canaisNoGrupo)); return b; };
    const filtro = (n, rotulo) => botao(n, rotulo, () => { canaisNoGrupo = n; arrumarCanais(); window.scrollTo(0, 0); });
    const doGrupo = grupos.map((g) => {
      const b = filtro(g.nome, g.nome); b.dataset.n = g.canais.length;
      b.addEventListener('contextmenu', (e) => { e.preventDefault(); e.stopPropagation(); avisar({ acao: 'menu', tipo: 'grupo', nome: g.nome }); });
      return b;
    });
    const novo = botao(null, T('Novo grupo'), () => comecarGrupo('')); novo.classList.add('tela-c-novo');
    faixa.replaceChildren(filtro('', T('Todos')), ...doGrupo, ...(grupos.length ? [filtro(SEM_GRUPO, T('Sem grupo'))] : []), novo);
    if (grupos.some((g) => g.nome === canaisNoGrupo)) { const ed = botao(null, T('Editar grupo'), () => comecarGrupo(canaisNoGrupo)); ed.classList.add('tela-c-ver'); faixa.append(ed); const v = botao(null, T('Ver os vídeos deste grupo'), () => avisar({ acao: 'abrirgrupo', nome: canaisNoGrupo })); v.classList.add('tela-c-ver'); faixa.append(v); }
    return barra;
  }
  // cancel is from YouTube: opens the bell menu and chooses the option; their confirmation is used.
  // If they change the menu and the option is not found, the menu stays open for manual selection.
  async function cancelarInscricao(c) {
    const sino = c.querySelector('#buttons button'); if (!sino) return;
    html.setAttribute('tela-menu-oculto', '');
    sino.click();
    const opcao = await espera(() => [...document.querySelectorAll('tp-yt-iron-dropdown :is(yt-list-item-view-model, ytd-menu-service-item-renderer, tp-yt-paper-item)')]
      .find((e) => e.getBoundingClientRect().width && /^\s*(cancelar (a )?inscri[cç][aã]o|unsubscribe|cancelar (la )?suscripci[oó]n|anular (la )?suscripci[oó]n|deabonnieren|abo beenden|se désabonner|annulla (l')?iscrizione|disiscriviti|(チャンネル)?登録(を)?解除|구독 ?취소|取消订阅|取消訂閱)\s*$/i.test(e.textContent)), 2500);
    if (opcao) (opcao.querySelector('button, a, tp-yt-paper-item') || opcao).click();
    setTimeout(() => html.removeAttribute('tela-menu-oculto'), opcao ? 250 : 0);
  }
  // the order (A-Z) and leftovers that YouTube puts before the list: order goes up to our bar, empty leftovers leave
  function arrumarTopoDosCanais(casa, barra) {
    let ordem = false;
    for (let e = casa.querySelector('ytd-channel-renderer'); e && e !== casa; e = e.parentElement) {
      if (!e.matches('ytd-channel-renderer')) e.classList.add('tela-c-caminho');
      for (let a = e.previousElementSibling; a; a = a.previousElementSibling) {
        if (a === barra || a.matches('ytd-channel-renderer') || a.querySelector('ytd-channel-renderer')) continue;
        const b = [...a.querySelectorAll('button, [role="button"], tp-yt-paper-button')].find((x) => x.textContent.trim() && x.getBoundingClientRect().width);
        if (b && !ordem) {
          ordem = true; a.classList.add('tela-c-ordem'); b.classList.add('tela-c-ordenar');
          const topo = Math.round(barra.querySelector('.tela-c-busca').getBoundingClientRect().top - casa.getBoundingClientRect().top) + 'px';
          if (!montagem && casa.style.getPropertyValue('--tela-c-topo') !== topo) casa.style.setProperty('--tela-c-topo', topo);
          for (let x = b.parentElement; x && x !== a; x = x.parentElement) x.classList.add('tela-c-dentro');
        } else if (!b && !a.textContent.trim() && !a.classList.contains('tela-c-ordem')) a.classList.add('tela-c-nada');
      }
    }
    barra.toggleAttribute('com-ordem', ordem);
  }
  // the card is ours (photo, name, groups, and the +); of YouTube's, only the subscribe button with the bell remains visible
  function cartaoDoCanal(c, nome, grupo) {
    let link = c.querySelector(':scope > .tela-c-cartao'), mais = c.querySelector(':scope > .tela-c-mais');
    const dele = c.querySelector('#main-link') || c.querySelector(LINK_CANAL); if (!dele) return;
    if (!link) {
      link = el('a', 'tela-c-cartao', [el('img', ''), el('span', 'tela-c-nome'), el('span', 'tela-c-sub')]); link.firstChild.alt = '';
      link.addEventListener('click', (e) => { if (e.metaKey || e.ctrlKey || e.shiftKey) return; e.preventDefault(); (c.querySelector('#main-link') || c.querySelector('#avatar-section a')).click(); });
      mais = el('button', 'tela-c-mais'); mais.type = 'button'; desenho(mais, 'M20 12h-8v8h-1v-8H3v-1h8V3h1v8h8v1z');
      mais.addEventListener('click', () => {
        const k = chavesDoCanal(c); if (k.length && !grupos.length) comecarGrupo('', c); else if (k.length) avisar({ acao: 'menu', tipo: 'grupos', caminho: k[0], outros: k, nome: link.title });
      });
      const sair = el('button', 'tela-c-inscrito', [el('span', ''), el('span', '')]); sair.type = 'button';
      sair.addEventListener('click', () => cancelarInscricao(c));
      const marca = el('span', 'tela-m-marca'); desenho(marca, 'M9 16.2 4.8 12l-1.4 1.4L9 19 21 7l-1.4-1.4z');
      c.prepend(link, mais); c.append(sair, marca);
      c.addEventListener('click', (e) => { if (!montagem) return; e.preventDefault(); e.stopImmediatePropagation(); alternarNoGrupo(c); arrumarCanais(); }, true);
    }
    const fotos = (c.data && c.data.thumbnail && c.data.thumbnail.thumbnails) || [], daPagina = c.querySelector('#avatar img');
    const foto = ((fotos[fotos.length - 1] || {}).url || (daPagina && daPagina.getAttribute('src')) || '').replace(/^\/\//, 'https://');
    const [img, n, sub] = link.children, inscritos = texto(c.querySelector('#video-count')) || texto(c.querySelector('#subscribers'));
    const por = (e, k, v) => { if (e[k] !== v) e[k] = v; };
    if (foto && img.getAttribute('src') !== foto) img.setAttribute('src', foto);
    if (link.getAttribute('href') !== dele.getAttribute('href')) link.setAttribute('href', dele.getAttribute('href') || '');
    por(link, 'title', nome); por(n, 'textContent', nome); por(sub, 'textContent', grupo || inscritos);
    sub.classList.contains('tela-c-grupos') !== !!grupo && sub.classList.toggle('tela-c-grupos', !!grupo);
    const sair = c.querySelector(':scope > .tela-c-inscrito'), cancelar = T('Cancelar inscrição') + ': ' + nome;
    por(sair.firstChild, 'textContent', T('Inscrito')); por(sair.lastChild, 'textContent', T('Cancelar'));
    if (sair.title !== cancelar) { sair.title = cancelar; sair.setAttribute('aria-label', cancelar); }
    const dica = T('Pôr num grupo') + ': ' + nome; if (mais.title !== dica) { mais.title = dica; mais.setAttribute('aria-label', dica); }
  }
  function arrumarCanais() {
    if (PAPEL !== 'aba') return;
    const casa = casaDosCanais();
    if (location.pathname !== '/feed/channels') montagem = null;
    const folha = document.getElementById('tela-estilo-canais'), media = casa ? 'all' : 'not all'; if (folha && folha.media !== media) folha.media = media;
    html.toggleAttribute('tela-canais', !!casa); html.toggleAttribute('tela-montando', !!casa && !!montagem);
    if (!casa) return;
    if (canaisNoGrupo && canaisNoGrupo !== SEM_GRUPO && !grupos.some((g) => g.nome === canaisNoGrupo)) canaisNoGrupo = '';
    const barra = barraDosCanais(casa), busca = simples(canaisBusca).trim(); let vistos = 0;
    casa.querySelectorAll('ytd-channel-renderer').forEach((c) => {
      const chaves = chavesDoCanal(c), nome = texto(c.querySelector('ytd-channel-name #text'));
      const dele = grupos.filter((g) => g.canais.some((x) => (x.chaves || [x.caminho]).some((k) => chaves.includes(k)))).map((g) => g.nome);
      const some = !!(busca && !simples(nome + ' ' + chaves.join(' ')).includes(busca)) || (montagem ? false : canaisNoGrupo === SEM_GRUPO ? dele.length > 0 : !!canaisNoGrupo && !dele.includes(canaisNoGrupo));
      if (c.classList.contains('tela-c-fora') !== some) c.classList.toggle('tela-c-fora', some);
      if (!some) vistos++;
      cartaoDoCanal(c, nome, dele.join(', '));
      const escolhido = montagem && montagem.canais.find((x) => mesmoCanal(x, chaves)); c.toggleAttribute('tela-marcado', !!escolhido);
      if (escolhido && !escolhido.foto) escolhido.foto = (c.querySelector('.tela-c-cartao img') || { getAttribute() {} }).getAttribute('src') || '';
    });
    pintarPainel(); arrumarTopoDosCanais(casa, barra);
    const carregando = !!casa.querySelector('ytd-continuation-item-renderer');
    barra.toggleAttribute('vazia', !vistos && !carregando);
  }
  if (PAPEL === 'aba') {
    const vigiar = () => {
      if (olhoCanais) { olhoCanais.disconnect(); olhoCanais = null; }
      if (location.pathname === '/feed/channels') {
        olhoCanais = new MutationObserver(() => { if (!vezCanais) vezCanais = requestAnimationFrame(() => { vezCanais = 0; arrumarCanais(); }); });
        olhoCanais.observe(document.querySelector('ytd-page-manager') || document.body || html, { childList: true, subtree: true });
      }
      arrumarCanais();
    };
    window.addEventListener('yt-navigate-finish', vigiar); document.addEventListener('DOMContentLoaded', vigiar); vigiar();
  }
  if (PAPEL === 'aba') {
    const montar = () => { if (temFaixa() || document.getElementById('tela-grupo')) desenharGrupos(); };
    window.addEventListener('yt-navigate-finish', montar); window.addEventListener('yt-page-data-updated', montar);
  }

  // places visited: feeds the Playlists, Channels, and History shortcuts (stored only on this Mac)
  let ultimaVisita = '';
  const contaNaVisita = (l) => l && !/^(RD|WL|LL|UL)/.test(l);
  function anotarVisita() {
    const q = new URLSearchParams(location.search), lista = q.get('list');
    let m = null;
    if (location.pathname === '/playlist' && contaNaVisita(lista)) m = { tipo: 'lista', lista, nome: nomeDaPagina() };
    else if (raizCanal(location.pathname)) {
      const c = raizCanal(location.pathname); m = { tipo: 'canal', caminho: c, nome: nomeDaPagina() };
      // the same channel answers by /@name and by /channel/UC...: both go along, or it would show up twice among the visited
      const b = document.querySelector('ytd-browse[page-subtype="channels"]:not([hidden])'), d = b && b.data && b.data.metadata && b.data.metadata.channelMetadataRenderer;
      const dois = d ? ['/channel/' + d.externalId, decodeURIComponent((d.vanityChannelUrl || '').replace(/^https?:\/\/[^/]+/, ''))].filter((x) => x.length > 9 || x.startsWith('/@')) : [];
      if (dois.some((x) => x.toLowerCase() === decodeURIComponent(c).toLowerCase())) m.outros = dois;
    }
    else if (location.pathname === '/watch' && PAPEL === 'player') {
      const p = player(), r = p && p.getPlayerResponse && p.getPlayerResponse(), v = r && r.videoDetails;
      if (!v || v.videoId !== q.get('v') || !p.getPlayerState || p.getPlayerState() !== 1) return;
      m = { tipo: 'video', id: v.videoId, titulo: v.title || '', canal: v.author || '' };
      if (contaNaVisita(lista)) {
        const n = document.querySelector('ytd-playlist-panel-renderer:not([hidden]) #header-description h3, ytd-playlist-panel-renderer:not([hidden]) .title');
        if (texto(n)) { m.lista = lista; m.nomeLista = texto(n); }   // delayed panel: enters on the next loop
      }
    }
    if (!m || (m.tipo !== 'video' && (!m.nome || m.nome === 'YouTube'))) return;
    const chave = JSON.stringify(m); if (chave === ultimaVisita) return;
    ultimaVisita = chave; avisar(Object.assign({ acao: 'visita' }, m));
  }
  // page title arrives shortly after the URL: only records when the page settles
  let enderecoVisto = '', desde = 0;
  setInterval(() => {
    if (location.href !== enderecoVisto) { enderecoVisto = location.href; desde = Date.now(); return; }
    if (Date.now() - desde > 2500) anotarVisita();
  }, 1500);

  // YouTube's own small player ("Continue watching" opens it by itself) never shows or plays in a tab: Unfeed has its own
  if (PAPEL === 'aba') html.setAttribute('tela-aba', '');
  // The channel's featured video and the hover preview don't start by themselves either: only with a click on them
  if (PAPEL === 'aba') {
    const SOZINHO = 'ytd-channel-video-player-renderer', quis = (e) => { if (e.isTrusted && e.target.closest) pediu = e.target.closest(SOZINHO) || pediu; };
    let pediu = null;
    window.addEventListener('pointerdown', quis, true); window.addEventListener('keydown', quis, true);
    window.addEventListener('yt-navigate-start', () => { pediu = null; });
    document.addEventListener('play', (e) => {
      if (e.target.tagName !== 'VIDEO') return;
      const canal = e.target.closest(SOZINHO);
      if (e.target.closest('ytd-miniplayer, ytd-video-preview') || (canal && canal !== pediu)) e.target.pause();
    }, true);
  }

  // page change within the tab: the old page fades slightly while the new one loads, then the new one lights up
  if (PAPEL === 'aba') {
    let soltar = null;
    const acender = () => { clearTimeout(soltar); html.removeAttribute('tela-navegando'); };
    window.addEventListener('yt-navigate-start', () => { html.setAttribute('tela-navegando', ''); clearTimeout(soltar); soltar = setTimeout(acender, 2500); });
    window.addEventListener('yt-navigate-finish', acender);
    window.addEventListener('pageshow', acender);
  }

  // ---------- player only ----------
  if (PAPEL === 'player') {
    let filaN = 0;
    window.telaFila = (n) => { filaN = n | 0; };
    window.telaTemAnterior = (sim) => { document.documentElement.toggleAttribute('tela-tem-anterior', !!sim); };
    const idAgora = () => new URLSearchParams(location.search).get('v') || '';
    // the side column has <video> too, in its previews: only the one in the player counts
    const doPlayer = (v) => { const p = player(); return v.tagName === 'VIDEO' && !!p && p.contains(v); };
    // end of video: notifies the app, which plays the next in queue before YouTube's "up next"
    document.addEventListener('ended', (e) => {
      const p = player();
      if (!doPlayer(e.target) || p.classList.contains('ad-showing')) return;
      if (filaN > 0) avisar({ acao: 'acabou', id: idAgora() });
    }, true);
    // occasionally the video page arrives without the player: reloads once instead of getting stuck
    window.telaSemPlayer = () => {
      if (location.pathname !== '/watch' || player()) return false;
      try { if (sessionStorage.getItem('telaRecarregou') === idAgora()) return false; sessionStorage.setItem('telaRecarregou', idAgora()); } catch (e) { return false; }
      location.reload(); return true;
    };
    window.addEventListener('load', () => setTimeout(window.telaSemPlayer, 5000));
    avisar({ acao: 'quantosNaFila' });   // new (or reloaded) page does not know how many there are
    window.telaAcabou = () => { const p = player(); return !!(p && p.getPlayerState && p.getPlayerState() === 0); };
    // player "next" (button, Shift+N, or media key) follows the Unfeed queue when there is something in it
    ['click', 'keydown'].forEach((tipo) => window.addEventListener(tipo, (e) => {
      if (filaN < 1 || !e.target.closest) return;
      const digitando = e.target.closest('input, textarea, [contenteditable]');
      if (tipo === 'click' ? !e.target.closest('.ytp-next-button') : (digitando || !e.shiftKey || e.code !== 'KeyN' || e.metaKey || e.ctrlKey)) return;
      e.preventDefault(); e.stopImmediatePropagation();
      avisar({ acao: 'acabou', id: idAgora() });
    }, true));
    const midia = navigator.mediaSession, porTecla = midia && midia.setActionHandler.bind(midia);
    if (porTecla) midia.setActionHandler = (nome, f) => porTecla(nome, nome === 'play' && f ? (x) => { window.telaSoltar(); f(x); } : nome === 'previoustrack' ? () => window.telaTrocarVideo(-1) : nome !== 'nexttrack' ? f : (x) => { if (filaN > 0) avisar({ acao: 'acabou', id: idAgora() }); else if (f) f(x); });
    // unplayable queue video (member-only, private, removed) does not freeze the queue: skips to the next
    let parado = 0, idParado = '';
    setInterval(() => {
      const ruim = filaN > 0 && location.pathname === '/watch' && !tocavel();
      if (!ruim || idParado !== idAgora()) { parado = 0; idParado = idAgora(); return; }
      if (++parado === 4) avisar({ acao: 'acabou', id: idAgora() });
    }, 1000);
    ['play', 'pause'].forEach((t) => document.addEventListener(t, (e) => {
      if (doPlayer(e.target)) avisar({ acao: 'tocou', tocando: t === 'play' && !segurando });
    }, true));
    window.telaEstado = () => {
      const p = player();
      if (!p || !p.getCurrentTime || location.pathname !== '/watch' || !tocavel()) return null;
      return { id: idAgora(), t: p.classList.contains('ad-showing') ? null : p.getCurrentTime(), tocando: p.getPlayerState ? p.getPlayerState() === 1 : false };
    };
    // previous video, upon opening app: stops at the first frame, muted (Swift cuts), and only plays when the user commands
    let segurando = typeof TELA_PARADO !== 'undefined' && TELA_PARADO;
    window.telaSoltar = () => { if (!segurando) return; segurando = false; avisar({ acao: 'soltou' }); };
    if (segurando) {
      const parar = (e) => {
        if (!segurando || e.target.tagName !== 'VIDEO') return;
        const p = player(); e.target.pause();
        try { if (p && p.pauseVideo) p.pauseVideo(); } catch (x) {}
      };
      ['playing', 'timeupdate'].forEach((t) => document.addEventListener(t, (e) => { if (!e.target.paused) parar(e); }, true));
      window.addEventListener('pointerdown', (e) => { if (e.isTrusted && e.target.closest && e.target.closest('#movie_player, a[href*="&t="], ytd-macro-markers-list-item-renderer')) window.telaSoltar(); }, true);
      window.addEventListener('keydown', (e) => { if (e.isTrusted && ['Space', 'KeyK', 'Enter'].includes(e.code) && !e.target.closest('input, textarea, [contenteditable]')) window.telaSoltar(); }, true);
      document.addEventListener('webkitpresentationmodechanged', window.telaSoltar, true);   // went to floating video
      let n = 0;
      const t = setInterval(() => {
        if (!segurando || ++n > 60) return clearInterval(t);
        if (n > 8 && player() && !tocavel()) { clearInterval(t); avisar({ acao: 'naoToca' }); }
      }, 250);
    }
    // video opened and loaded without starting: with a hot Mac or in power saving mode, WebKit refuses
    // play without a click (NotAllowedError). The request made by Swift counts as a click. The previous one, on app launch, does not apply here
    let querTocar = !segurando, prontoHa = 0, pedidosDeTocar = 0;
    window.telaQuerTocar = () => { querTocar = true; prontoHa = 0; pedidosDeTocar = 0; };
    document.addEventListener('playing', (e) => { if (doPlayer(e.target) && !segurando) querTocar = false; }, true);
    setInterval(() => {
      if (!querTocar || segurando || location.pathname !== '/watch') return;
      const p = player(), v = p && p.querySelector('video');
      if (!v || !v.paused || v.readyState < 3 || ![-1, 5].includes(p.getPlayerState && p.getPlayerState())) { prontoHa = 0; return; }
      if (++prontoHa >= 3) { prontoHa = 0; if (++pedidosDeTocar > 10) querTocar = false; avisar({ acao: 'tocaAqui' }); }
    }, 400);
    // chapters (or transcript) open: the list sits beside the video like a summary, and the video shrinks to fit
    const ABERTO = '#panels > [visibility="ENGAGEMENT_PANEL_VISIBILITY_EXPANDED"]';
    const verPaineis = () => {
      const tem = location.pathname === '/watch' && !!document.querySelector('ytd-watch-flexy:not([hidden]) ' + ABERTO);
      if (tem === html.hasAttribute('tela-sumario')) return;
      html.toggleAttribute('tela-sumario', tem);
      if (tem && !html.hasAttribute('tela-tela-cheia')) {
        if (innerWidth >= 1180) window.scrollTo({ top: 0, behavior: 'smooth' });
        else setTimeout(() => { const l = document.querySelector(ABERTO); if (l) l.scrollIntoView({ block: 'nearest', behavior: 'smooth' }); }, 350);
      }
      [30, 300].forEach((ms) => setTimeout(() => window.dispatchEvent(new Event('resize')), ms));
    };
    // the side column stays for a playlist or a live chat (see style.css)
    const LATERAL = 'ytd-watch-flexy:not([hidden]) #secondary :is(ytd-playlist-panel-renderer, ytd-live-chat-frame):not([hidden], [hide-chat-frame])';
    let colunaVista = null;
    const olhoLateral = new MutationObserver(() => verLateral());
    const verLateral = () => {
      const c = document.querySelector('ytd-watch-flexy:not([hidden]) #secondary');
      if (c && c !== colunaVista) { colunaVista = c; olhoLateral.disconnect(); olhoLateral.observe(c, { subtree: true, childList: true, attributes: true, attributeFilter: ['hidden', 'hide-chat-frame'] }); }
      const tem = location.pathname === '/watch' && !!document.querySelector(LATERAL);
      if (tem !== html.hasAttribute('tela-lateral')) html.toggleAttribute('tela-lateral', tem);
    };
    ['yt-navigate-finish', 'yt-page-data-updated'].forEach((e) => window.addEventListener(e, verLateral));
    setInterval(verLateral, 1000); verLateral();
    new MutationObserver(verPaineis).observe(document.documentElement, { subtree: true, attributes: true, attributeFilter: ['visibility'] });
    window.addEventListener('yt-navigate-finish', verPaineis);
    // live chat: YouTube pins it over the video in theater mode; here the video makes room for it
    setInterval(() => {
      const c = location.pathname === '/watch' && !html.hasAttribute('tela-sumario') && document.querySelector('ytd-watch-flexy:not([hidden]) ytd-live-chat-frame');
      const lado = !!c && c.getClientRects().length > 0 && getComputedStyle(c).position === 'fixed';
      if (lado === html.hasAttribute('tela-chat')) return;
      html.toggleAttribute('tela-chat', lado); window.dispatchEvent(new Event('resize'));
    }, 500);
    // "Experiencing interruptions?" ("interrupções", "interrupciones"): the notice about ad blockers. Other notices stay
    const vigiados = new WeakSet();
    const verAvisos = () => document.querySelectorAll('snackbar-container').forEach((c) => {
      if (vigiados.has(c)) return; vigiados.add(c);
      const ver = () => c.toggleAttribute('tela-aviso', bloqueando() && /interrup|interruz|unterbrech|中断|중단|中斷/i.test(c.textContent));
      new MutationObserver(ver).observe(c, { subtree: true, childList: true, characterData: true }); ver();
    });
    window.addEventListener('yt-navigate-finish', verAvisos); window.addEventListener('playing', verAvisos, true); verAvisos();
    // the chapter button opens it and, when clicked again, closes it
    window.addEventListener('click', (e) => {
      const b = e.target.closest && e.target.closest('.ytp-chapter-title'); if (!b) return;
      const x = document.querySelector(ABERTO.replace(' > [', ' > [target-id="engagement-panel-macro-markers-description-chapters"][') + ' #visibility-button button');
      if (x) { e.preventDefault(); e.stopImmediatePropagation(); x.click(); return; }
      // in fullscreen there is no room for the list: exits fullscreen and opens
      if (html.hasAttribute('tela-tela-cheia')) (document.exitFullscreen || document.webkitExitFullscreen || (() => {})).call(document);
    }, true);
    // mini: video only, occupying the entire page (which the app shrinks to the corner)
    window.telaMini = (ligar) => {
      if (ligar) html.setAttribute('tela-mini', ''); else html.removeAttribute('tela-mini');
      setTimeout(() => window.dispatchEvent(new Event('resize')), 30);
      setTimeout(() => window.dispatchEvent(new Event('resize')), 300);
    };
    // floating video (Picture in Picture), on top of other apps
    const video = () => document.querySelector('#movie_player video') || document.querySelector('video');
    const modoPiP = () => { const v = video(); return v && v.webkitPresentationMode; };
    window.telaPiP = () => {
      const v = video(); if (!v || !v.webkitSetPresentationMode) return 'sem';
      const ir = modoPiP() === 'picture-in-picture' ? 'inline' : 'picture-in-picture';
      try { v.webkitSetPresentationMode(ir); } catch (e) { return 'erro:' + e; }
      return ir;
    };
    window.telaPiPSeTocando = () => {
      const p = player();
      if (!p || !p.getPlayerState || p.getPlayerState() !== 1 || modoPiP() === 'picture-in-picture') return false;
      return window.telaPiP();
    };
    window.telaSairPiP = () => { const v = video(); if (v && modoPiP() === 'picture-in-picture') v.webkitSetPresentationMode('inline'); };
    // window X: the playing video pauses along with closing. Already paused = back button, does not close.
    // Reached the end, or YouTube swapped the video for an ad: the small window disappears on its own, nobody pressed anything.
    let pausouEm = 0, trocouEm = 0;
    document.addEventListener('emptied', (e) => { if (doPlayer(e.target)) trocouEm = Date.now(); }, true);
    const noFim = (v) => v.ended || (v.duration > 0 && v.currentTime >= v.duration - 0.8) || Date.now() - trocouEm < 1500;
    document.addEventListener('pause', (e) => { if (doPlayer(e.target)) pausouEm = Date.now(); }, true);
    document.addEventListener('webkitpresentationmodechanged', (e) => {
      if (e.target.tagName !== 'VIDEO') return;
      const v = e.target, saiu = Date.now();
      const fimAntes = noFim(v), tocavaAntes = !v.paused || saiu - pausouEm < 400;
      setTimeout(() => {
        const ativo = v.webkitPresentationMode === 'picture-in-picture';
        const fim = !ativo && (fimAntes || noFim(v));
        const fechar = !ativo && !fim && tocavaAntes && v.paused && pausouEm >= saiu - 400;
        avisar({ acao: 'pip', ativo, pausado: v.paused, fechar, fim });
      }, 300);
    }, true);
    // right click on the video: streamlined Unfeed menu instead of the YouTube menu
    document.addEventListener('contextmenu', (e) => {
      if (!e.target.closest || !e.target.closest('#movie_player')) return;
      e.preventDefault(); e.stopImmediatePropagation();
      const p = player(), id = idAgora(); if (!p || !id) return;
      // the menu waits a moment: if a second click comes, it is a double click and turns into a floating video
      if (esperaMenu) { clearTimeout(esperaMenu); esperaMenu = null; window.telaPiP(); return; }
      esperaMenu = setTimeout(() => { esperaMenu = null; pedirMenu(p, id); }, 280);
    }, true);
    let esperaMenu = null;
    const pedirMenu = (p, id) => {
      const d = (p.getPlayerResponse && p.getPlayerResponse() || {}).videoDetails || {};
      avisar({ acao: 'menu', tipo: 'player', id, loop: emLoop(), legenda: temLegendaLigada(), podeLegenda: legendasDoVideo().length > 0,
        canalId: d.videoId === id ? d.channelId || '' : '', canal: d.author || '', vel: velocidadeAtual(), qual: p.getPlaybackQuality ? p.getPlaybackQuality() : '' });
    };
    const legendasDoVideo = () => { const p = player(), r = p && p.getPlayerResponse && p.getPlayerResponse(); return (r && r.captions && r.captions.playerCaptionsTracklistRenderer && r.captions.playerCaptionsTracklistRenderer.captionTracks) || []; };
    const temLegendaLigada = () => { try { const t = player().getOption('captions', 'track'); return !!(t && t.languageCode); } catch (e) { return false; } };
    window.telaLegenda = () => {
      const p = player(); if (!p) return false;
      if (temLegendaLigada()) { vezLegenda++; p.setOption('captions', 'track', {}); mexeuNaLegenda = idAgora(); return false; }
      mexeuNaLegenda = idAgora();
      return ligarLegenda(p, prefs.leg || T('pt'));
    };
    // repeat: applies only to the currently playing video
    let loopDe = '';
    const emLoop = () => !!loopDe && loopDe === idAgora();
    // the ad uses the same video element: it must never enter repeat mode
    const porLoop = () => {
      const p = player(), v = video(), lig = emLoop(), anuncio = !!p && p.classList.contains('ad-showing');
      if (p && p.setLoopVideo && !anuncio) p.setLoopVideo(lig);
      if (v && v.loop !== (lig && !anuncio)) v.loop = lig && !anuncio;
    };
    setInterval(() => { if (loopDe) porLoop(); }, 500);
    window.telaLoop = () => { loopDe = emLoop() ? '' : idAgora(); porLoop(); return emLoop(); };
    window.addEventListener('yt-navigate-finish', () => { if (loopDe && !emLoop()) { loopDe = ''; porLoop(); } });
    // sponsorship: the app brings the community-marked segments; entered one, skips and lets you go back
    let trechos = [], trechosDe = '', pedidoDe = '', deixados = new Set();
    window.telaTrechos = (id, l) => { if (id !== idAgora()) return; trechos = l || []; trechosDe = id; deixados = new Set(); };
    const pedirTrechos = () => { const id = idAgora(); if (id && id !== pedidoDe && location.pathname === '/watch') { pedidoDe = id; avisar({ acao: 'trechos', id }); } };
    window.addEventListener('yt-navigate-finish', pedirTrechos); document.addEventListener('DOMContentLoaded', pedirTrechos);
    // passed 90%: counts as watched
    let vistoAgora = '';
    document.addEventListener('timeupdate', (e) => {
      const p = player(), v = e.target, id = idAgora();
      if (!id || id === vistoAgora || v.tagName !== 'VIDEO' || !p || !p.contains(v) || p.classList.contains('ad-showing') || !(v.duration > 0 && v.duration < 1e5) || v.currentTime < v.duration * 0.9) return;
      const d = p.getVideoData && p.getVideoData(); if (d && d.video_id !== id) return;   // the address already changed, the old video is still ending
      vistoAgora = id; avisar({ acao: 'visto', id });
    }, true);
    document.addEventListener('timeupdate', (e) => {
      if (!trechos.length || trechosDe !== idAgora() || e.target.tagName !== 'VIDEO') return;
      const p = player(), v = e.target;
      if (!p || !p.contains(v) || v.paused || p.classList.contains('ad-showing')) return;
      const s = trechos.find(([a, b, dur], i) => !deixados.has(i) && v.currentTime >= a && v.currentTime < Math.min(a + 2.5, b - 0.3) && (!dur || Math.abs(dur - v.duration) < 3));
      if (!s) return;   // who skips alone to the middle of the segment wants to watch: only skips who arrives from the beginning
      p.seekTo(Math.min(s[1], v.duration - 0.2), true);
      window.telaAviso(T('Patrocínio pulado'), T('Voltar'), () => { if (trechosDe !== idAgora()) return; deixados.add(trechos.indexOf(s)); p.seekTo(s[0], true); });   // another video by now: nothing to go back to
    }, true);
    // screenshot of the frame on screen, at the original video size
    window.telaFoto = () => {
      const v = video(); if (!v || !v.videoWidth) return '';
      try { const c = document.createElement('canvas'); c.width = v.videoWidth; c.height = v.videoHeight; c.getContext('2d').drawImage(v, 0, 0); return c.toDataURL('image/png'); } catch (e) { return ''; }
    };
    // double left click: full screen (YouTube's own). Right click: floating video, handled on right click.

    // what the user chose in Settings: dubbing language, subtitle language ('' = do not change) and quality
    const prefs = Object.assign({ dub: 'pt', leg: 'pt', qual: 'hd1080' }, typeof TELA_PREFS === 'object' ? TELA_PREFS : {});
    let ptFeito = '', mexeuNaLegenda = '';
    // what the user asked to remember for this channel takes precedence over Settings
    let memoria = (typeof TELA_MEMORIA === 'object' && TELA_MEMORIA) || {}, velFeita = '', velAlvo = 0, velConferir = 0;
    // did the speed in use come from memory? (YouTube stores speed in the session, so this does too)
    const veioDaMemoria = (s) => { try { if (s === undefined) return !!sessionStorage.getItem('telaVel'); if (s) sessionStorage.setItem('telaVel', '1'); else sessionStorage.removeItem('telaVel'); } catch (e) {} };
    const doCanal = () => { const p = player(), d = p && p.getPlayerResponse && (p.getPlayerResponse() || {}).videoDetails; return (d && d.videoId === idAgora() && memoria[d.channelId]) || {}; };
    window.telaVelMexeu = () => { velConferir = 0; };
    window.addEventListener('keydown', (e) => { if (e.isTrusted && (e.key === '>' || e.key === '<')) velConferir = 0; }, true);
    window.addEventListener('pointerdown', (e) => { if (e.isTrusted && e.target.closest && e.target.closest('.ytp-settings-menu')) velConferir = 0; }, true);    // the user changed the speed: hers takes precedence
    window.telaMemoria = (m) => { memoria = m || {}; if (doCanal().vel) veioDaMemoria(true); };
    setInterval(() => {   // speed: sets the channel's; leaving it, goes back to 1x
      const id = idAgora(), p = player();
      if (!id || !p || !p.getPlayerResponse || p.classList.contains('ad-showing')) return;
      if (velFeita === id) {   // YouTube sometimes resets the old speed right after: retries for 3 s
        if (velConferir > 0) { velConferir--; if (velAlvo && velocidadeAtual() !== velAlvo) porVelocidade(velAlvo); }
        return;
      }
      const d = (p.getPlayerResponse() || {}).videoDetails, v = video();
      if (!d || d.videoId !== id || !v || v.readyState < 2) return;
      velFeita = id; velAlvo = 0; velConferir = 10;
      const vel = doCanal().vel;
      if (vel) { velAlvo = vel; veioDaMemoria(true); } else if (veioDaMemoria()) { velAlvo = 1; veioDaMemoria(false); }
      if (velAlvo) porVelocidade(velAlvo);
    }, 300);
    window.telaPrefs = (n) => {
      const antes = Object.assign({}, prefs); Object.assign(prefs, n);
      if (antes.dub !== prefs.dub || antes.leg !== prefs.leg) { ptFeito = ''; mexeuNaLegenda = ''; comecarPT(); }
      if (antes.qual !== prefs.qual) { preferirQualidade(prefs.qual); qualFeita = ''; comecarQualidade(); }
    };
    function trilha(id) {
      try {
        let s = (id || '').split(';')[1]; if (!s) return {};
        s = s.replace(/-/g, '+').replace(/_/g, '/'); while (s.length % 4) s += '=';
        const t = atob(s).replace(/[^\x20-\x7e]/g, '|');
        const l = t.match(/lang\|+([\w-]+)/), c = t.match(/acont\|+([a-z]+)/);
        return { lang: l && l[1], tipo: c && c[1] };
      } catch (e) { return {}; }
    }
    const mesmaLingua = (a, b) => !!a && !!b && a.slice(0, 2).toLowerCase() === b.slice(0, 2).toLowerCase();
    // Chinese comes in two scripts, and a caption in one does not serve who reads the other: Simplified or Traditional
    const tradicional = (l) => /hant|-(tw|hk|mo)/i.test(l);
    const mesmaEscrita = (a, b) => !/^zh/i.test(b) || tradicional(a) === tradicional(b);
    // subtitle that YouTube turns on by itself (or leftover from the previous video) is removed, and checked again for 6 s
    let legendaNossa = false;
    let vezLegenda = 0;   // each new request (turn on or off) cancels the previous one's checks
    function tirarLegenda(p, id) {
      legendaNossa = false;
      const vez = ++vezLegenda;
      const tira = () => {
        if (vez !== vezLegenda || idAgora() !== id || mexeuNaLegenda === id) return;   // the user turned it on manually: do not remove
        try { const t = p.getOption('captions', 'track'); if (t && t.languageCode) p.setOption('captions', 'track', {}); } catch (e) {}
      };
      [0, 1000, 2500, 4000, 6000].forEach((ms) => setTimeout(tira, ms));
    }
    // turns on subtitles in the requested language: human-written first, otherwise auto-translation
    function ligarLegenda(p, lingua) {
      const legendas = legendasDoVideo(); if (!legendas.length) return false;
      const iguais = legendas.filter((c) => mesmaLingua(c.languageCode, lingua) && mesmaEscrita(c.languageCode, lingua));
      const pronta = iguais.find((c) => c.kind !== 'asr') || iguais[0];
      const asr = legendas.find((c) => c.kind === 'asr');
      const base = pronta || (asr && legendas.find((c) => c.languageCode === asr.languageCode && c.kind !== 'asr')) || asr || legendas[0];
      const pedido = { languageCode: base.languageCode, kind: base.kind || '' };
      if (!pronta) pedido.translationLanguage = { languageCode: lingua, languageName: lingua };
      const vez = ++vezLegenda, id = idAgora();
      const naLingua = () => { try { const t = p.getOption('captions', 'track'), tr = t && t.translationLanguage && t.translationLanguage.languageCode; return !!t && (tr ? mesmaLingua(tr, lingua) && mesmaEscrita(tr, lingua) : !!t.languageCode && (!!pronta && mesmaLingua(t.languageCode, lingua) && mesmaEscrita(t.languageCode, lingua))); } catch (e) { return false; } };
      const por = () => {   // the subtitle module is sometimes still loading and forgets the request: checks and repeats
        if (vez !== vezLegenda || idAgora() !== id || naLingua()) return;
        try { if (p.loadModule) p.loadModule('captions'); p.setOption('captions', 'track', pedido); } catch (e) {}
      };
      try { if (p.loadModule) p.loadModule('captions'); p.setOption('captions', 'track', pedido); } catch (e) { return false; }
      [700, 1800, 3500, 6000].forEach((ms) => setTimeout(por, ms));
      return true;
    }
    function ajustarPT() {
      if (location.pathname !== '/watch') return true;
      const id = idAgora();
      if (!id || ptFeito === id) return true;
      const p = player();
      if (!p || !p.getPlayerResponse || p.classList.contains('ad-showing')) return false;
      const r = p.getPlayerResponse();
      if (!r || !r.videoDetails || r.videoDetails.videoId !== id) return false;
      const audios = ((p.getAvailableAudioTracks && p.getAvailableAudioTracks()) || []).map((t) => Object.assign({ t }, trilha(t.id)));
      const legendas = legendasDoVideo(), tocando = trilha(((p.getAudioTrack && p.getAudioTrack()) || {}).id).lang;
      const faixaOriginal = audios.find((a) => a.tipo === 'original');
      let original = (faixaOriginal || {}).lang;
      if (!original) { const asr = legendas.find((c) => c.kind === 'asr'); original = asr && asr.languageCode; }
      ptFeito = id;
      // audio: the chosen dubbing, if the video is in another language. If the user already understands the original, it stays original.
      const entende = mesmaLingua(original, prefs.dub) || mesmaLingua(original, prefs.leg);
      const dub = !entende && prefs.dub && audios.find((a) => a.tipo === 'dubbed' && mesmaLingua(a.lang, prefs.dub));
      const alvo = dub || faixaOriginal;
      if (alvo && !mesmaLingua(tocando, alvo.lang)) p.setAudioTrack(alvo.t);
      const leg = doCanal().leg;   // remembered subtitle for this channel: always turns on or off
      if (leg === false) { tirarLegenda(p, id); return true; }
      if (leg === true) { if (legendas.length && !ligarLegenda(p, prefs.leg || T('pt'))) { ptFeito = ''; return false; } legendaNossa = true; return true; }
      // subtitle: only when what is heard is not the user's language
      if (!prefs.leg || !original || entende || dub) {
        if (legendaNossa || !prefs.leg || dub) tirarLegenda(p, id);
        return true;
      }
      if (!legendas.length) return true;
      if (!ligarLegenda(p, prefs.leg)) { ptFeito = ''; return false; }
      legendaNossa = true;
      return true;
    }
    // tries for up to 2 minutes (ad at the beginning holds the switch until it ends)
    let relogioPT = null;
    function comecarPT() {
      clearInterval(relogioPT);
      let n = 0;
      relogioPT = setInterval(() => { if (ajustarPT() || ++n > 240) clearInterval(relogioPT); }, 500);
    }
    // what the user changed in subtitles manually applies only to this video visit
    window.addEventListener('yt-navigate-finish', () => { mexeuNaLegenda = ''; comecarPT(); });
    document.addEventListener('DOMContentLoaded', comecarPT);

    // quality: the one chosen in Settings (or the highest the video has, if it does not reach it)
    const ORDEM = ['hd2160', 'hd1440', 'hd1080', 'hd720', 'large', 'medium', 'small', 'tiny'];
    let qualFeita = '';
    // YouTube reads this preference before the first second of video: it starts in the right quality.
    // Asking for it after the start made the video stop and load again, 1 to 2 s lost on every video
    const ALTURA = { hd2160: 2160, hd1440: 1440, hd1080: 1080, hd720: 720, large: 480, medium: 360, small: 240, tiny: 144 };
    function preferirQualidade(q) {
      try {
        const n = ALTURA[q], agora = Date.now();
        if (!n) { localStorage.removeItem('yt-player-quality'); return; }
        localStorage.setItem('yt-player-quality', JSON.stringify({ data: JSON.stringify({ quality: n, previousQuality: n }), expiration: agora + 31536e6, creation: agora }));
      } catch (e) {}
    }
    preferirQualidade(prefs.qual);
    function ajustarQualidade() {
      const id = idAgora();
      if (!id || qualFeita === id || location.pathname !== '/watch') return true;
      const p = player();
      if (!p || !p.getAvailableQualityLevels || p.classList.contains('ad-showing')) return false;
      const r = p.getPlayerResponse && p.getPlayerResponse();
      if (!r || !r.videoDetails || r.videoDetails.videoId !== id) return false;
      const niveis = p.getAvailableQualityLevels() || [];
      if (!niveis.length) return false;
      const quer = doCanal().qual || prefs.qual, teto = ORDEM.indexOf(quer);
      const alvo = quer === 'auto' ? 'auto' : ORDEM.slice(Math.max(0, teto)).find((q) => niveis.includes(q)) || niveis.filter((q) => q !== 'auto').pop() || niveis[0];
      if (alvo === 'auto') {   // lets go of what was fixed before: YouTube keeps the range for the next videos too
        if (qualPresa) { try { p.setPlaybackQualityRange('auto', 'auto'); if (p.setPlaybackQuality) p.setPlaybackQuality('auto'); } catch (e) { return false; } qualPresa = false; }
        qualFeita = id; return true;
      }
      // already there: nothing to ask. Not there yet: gives it 4 s of playing to climb on its own
      if (p.getPlaybackQuality && p.getPlaybackQuality() === alvo) { qualFeita = id; return true; }
      const v = p.querySelector('video');
      if (v && !v.paused && v.currentTime - (qualDe.id === id ? qualDe.t : (qualDe = { id, t: v.currentTime }).t) < 4) return false;
      if (v && v.paused && v.readyState < 3) return false;
      try { p.setPlaybackQualityRange(alvo, alvo); if (p.setPlaybackQuality) p.setPlaybackQuality(alvo); qualPresa = true; } catch (e) { return false; }
      qualFeita = id;
      return true;
    }
    let relogioQual = null, qualDe = {}, qualPresa = false;
    function comecarQualidade() {
      clearInterval(relogioQual);
      let n = 0;
      relogioQual = setInterval(() => { if (ajustarQualidade() || ++n > 240) clearInterval(relogioQual); }, 500);
    }
    window.addEventListener('yt-navigate-finish', comecarQualidade);
    document.addEventListener('DOMContentLoaded', comecarQualidade);
    window.telaQualidade = () => { const p = player(); return p && p.getPlaybackQuality ? p.getPlaybackQuality() : null; };
  }

  // ---------- cleaner video page ----------
  // removes Hype, hype points and "Thanks" from the three-dot menu ("Join" is removed via style)
  const somePorTexto = (sel, re) => document.querySelectorAll(sel).forEach((e) => {
    const b = e.querySelector('button[aria-label]'), t = ((e.getAttribute('aria-label') || (b && b.getAttribute('aria-label')) || '') + ' ' + (e.textContent || '')).trim();
    // YouTube reuses menu items for other options: removes the flag when the text changes
    e.classList.toggle('tela-some', re.test(t));
  });
  // the Ask button (AI chat) by what it opens, so it goes away in any language, even as an icon without text
  function rotulosDoPerguntar() {
    const m = document.querySelector('ytd-watch-metadata #actions ytd-menu-renderer'), d = m && (m.data || (m.__data && m.__data.data)), l = [];
    if (!d) return l;
    if (m.__telaDados === d) return m.__telaRotulos;
    const ver = (o) => {
      if (!o || typeof o !== 'object') return;
      const b = o.buttonViewModel || o.buttonRenderer;
      if (b && /youchat|you_chat|"[A-Z_]*SPARK[A-Z_]*"/i.test(JSON.stringify(b))) l.push(b.accessibilityText || (b.accessibility && b.accessibility.label) || b.title);
      Object.values(o).forEach(ver);
    };
    try { ver([d.topLevelButtons, d.flexibleItems]); } catch (e) { /* YouTube changed the data: the names below still work */ }
    m.__telaDados = d; m.__telaRotulos = l.filter((x) => typeof x === 'string' && x);
    return m.__telaRotulos;
  }
  function limpar() {
    if (document.hidden) return;
    // the Shorts filter above the search: the new chip has no title for the style to find
    if (location.pathname === '/results') return somePorTexto('ytd-search yt-chip-cloud-chip-renderer', /^(\s*(Shorts|ショート))+\s*$/);
    if (location.pathname !== '/watch') return;
    const daIA = rotulosDoPerguntar().map((x) => x.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')).join('|');
    somePorTexto('ytd-watch-metadata #actions button-view-model, ytd-watch-metadata #actions ytd-button-renderer, ytd-watch-metadata #actions yt-button-view-model', new RegExp('^\\s*(?:(?:hype|pergunt\\w*|fa[çc]a (?:uma )?pergunta\\w*|ask|pregunt\\w*|gemini|frage\\w*|poser (?:une )?question\\w*|(?:fai|fare) (?:una )?domand\\w*|chiedi)\\b|質問する|질문하기|ハイプ|提问|提問' + (daIA ? '|(?:' + daIA + ')' : '') + ')', 'i'));
    somePorTexto('ytd-watch-metadata #info span, ytd-watch-metadata #info-container span, ytd-watch-metadata #info a', /pontos de hype|hype points|puntos de hype/i);
    somePorTexto('ytd-menu-service-item-renderer, tp-yt-paper-item, yt-list-item-view-model', /^\s*(?:(valeu|super thanks|thanks|gracias|merci|grazie)\b|超级感谢|超級感謝)/i);
    inscricaoSimples();
  }
  // subscription: YouTube changes the button to a bell with arrow (notifications) after subscribing.
  // Here it stays just "Subscribed"; clicking unsubscribes directly, and brings back normal "Subscribe".
  function inscritoNoCanal(r) {
    const d = r.data || (r.__data && r.__data.data) || {};
    if (typeof d.subscribed === 'boolean') return d.subscribed;
    // two-channel video does not say if the user follows: only counts as subscribed if YouTube is not offering "Subscribe"
    const oferece = [...r.querySelectorAll('button')].some((b) => /^\s*(inscrever-se|subscribe|suscrib\S*|abonnieren|s['’]abonner|iscriviti|チャンネル登録|구독|订阅|訂閱)\s*$/i.test(b.textContent || ''));
    return !oferece && !!r.querySelector('ytd-subscription-notification-toggle-button-renderer-next:not([hidden])');
  }
  function inscricaoSimples() {
    const r = document.querySelector('ytd-watch-metadata ytd-subscribe-button-renderer');
    if (!r) return;
    const nativo = r.querySelector('ytd-subscription-notification-toggle-button-renderer-next, #notification-preference-button');
    let meu = r.parentElement && r.parentElement.querySelector(':scope > .tela-inscrito');
    if (!inscritoNoCanal(r) || !nativo) {
      r.classList.remove('tela-inscrito-escondido');
      if (meu) meu.remove();
      return;
    }
    r.classList.add('tela-inscrito-escondido');
    if (meu) return;
    meu = el('button', 'tela-inscrito', [T('Inscrito')], T('Cancelar a inscrição'));
    meu.addEventListener('click', async (e) => {
      e.preventDefault(); e.stopImmediatePropagation();
      const sino = r.isConnected && r.querySelector('ytd-subscription-notification-toggle-button-renderer-next, #notification-preference-button');
      if (!sino) return;
      const botao = sino.querySelector('button') || sino;
      botao.click();
      const achar = (sel, re) => [...document.querySelectorAll(sel)].find((x) => x.offsetParent !== null && re.test(x.textContent || ''));
      const esperar = (f) => new Promise((ok) => { let n = 0; const t = setInterval(() => { const v = f(); if (v || ++n > 30) { clearInterval(t); ok(v); } }, 100); });
      const sair = await esperar(() => achar('ytd-menu-service-item-renderer, tp-yt-paper-item, yt-list-item-view-model', /cancelar (a )?inscri|unsubscribe|(cancelar|anular) (la )?suscri|deabonnieren|abo beenden|désabonner|annulla (l')?iscrizione|disiscriviti|登録(を)?解除|구독 ?취소|取消订阅|取消訂閱/i));
      if (!sair) return;
      sair.click();
      const ok = await esperar(() => [...document.querySelectorAll('yt-confirm-dialog-renderer #confirm-button button, yt-confirm-dialog-renderer #confirm-button')].find((x) => x.offsetParent !== null));
      if (ok) ok.click();
      setTimeout(limpar, 600);
    }, true);
    r.after(meu);
  }
  let relogioLimpar = null;
  function ligarLimpeza() {
    clearInterval(relogioLimpar);
    const busca = location.pathname === '/results';
    if (!busca && location.pathname !== '/watch') return;
    limpar();
    relogioLimpar = setInterval(limpar, busca ? 300 : 1200);
  }
  window.addEventListener('yt-navigate-finish', ligarLimpeza);
  document.addEventListener('DOMContentLoaded', ligarLimpeza);
  // the three-dot menu is built upon opening: cleans up right after the click
  document.addEventListener('click', () => setTimeout(limpar, 120), true);

  // ---------- player controls ----------
  // after play: back 10 s, forward 10 s and speed (− 1x +), without needing to open the gear
  function botaoCtl(classe, nome, dica, acao) {
    const b = el('button', 'ytp-button tela-ctl ' + classe, [icone(nome)], dica);
    b.setAttribute('aria-label', dica);
    b.addEventListener('click', (e) => { e.preventDefault(); e.stopPropagation(); acao(); }, true);
    return b;
  }
  const videoDoPlayer = () => { const p = player(); return p && p.querySelector('video'); };
  function pular(seg) {
    const p = player(), v = videoDoPlayer();
    if (!p || !v || p.classList.contains('ad-showing')) return;
    const alvo = Math.max(0, Math.min((v.duration || 1e9) - 0.5, v.currentTime + seg));
    if (p.seekTo) p.seekTo(alvo, true); else v.currentTime = alvo;
  }
  function velocidadeAtual() {
    const p = player(), v = videoDoPlayer();
    return (p && p.getPlaybackRate && p.getPlaybackRate()) || (v && v.playbackRate) || 1;
  }
  function mudarVelocidade(passo) {
    const p = player(), v = videoDoPlayer();
    if (!p || !v) return;
    const lista = (p.getAvailablePlaybackRates && p.getAvailablePlaybackRates()) || [];
    const teto = Math.max(2, ...lista);
    let alvo = passo === 0 ? 1 : Math.round((velocidadeAtual() + passo) * 100) / 100;
    alvo = Math.min(teto, Math.max(0.25, alvo));
    window.telaVelMexeu && window.telaVelMexeu();
    porVelocidade(alvo);
  }
  function porVelocidade(r) {
    const p = player(), v = videoDoPlayer(); if (!p || !v) return;
    const lista = (p.getAvailablePlaybackRates && p.getAvailablePlaybackRates()) || [];
    if (p.setPlaybackRate && lista.includes(r)) p.setPlaybackRate(r); else v.playbackRate = r;
    mostrarVelocidade();
  }
  const textoVelocidade = (r) => String(Math.round(r * 100) / 100).replace('.', T(',')) + 'x';
  function mostrarVelocidade() {
    document.querySelectorAll('.tela-vel-valor').forEach((e) => { const t = textoVelocidade(velocidadeAtual()); if (e.textContent !== t) e.textContent = t; });
  }
  // previous / next video: a YouTube playlist follows its own order, the rest is decided by Swift (history, then the queue)
  const naLista = () => /[?&]list=/.test(location.search);
  window.telaTrocarVideo = (passo) => {
    const p = player(); if (!p) return;
    if (naLista() && passo < 0 && p.getPlaylistIndex && p.getPlaylistIndex() > 0) { p.previousVideo(); return; }
    avisar({ acao: passo < 0 ? 'videoanterior' : 'proximovideo' });
  };
  // chapters: read from the page data, which changes along with the video
  let capsDe = null, caps = [];
  function capitulos() {
    const f = document.querySelector('ytd-watch-flexy'), d = f && f.data && f.data.playerOverlays;
    if (d === capsDe) return caps;
    capsDe = d; caps = [];
    const ver = (x, n) => {
      if (!x || typeof x !== 'object' || n > 16) return;
      if (x.chapterRenderer) caps.push(x.chapterRenderer.timeRangeStartMillis / 1000);
      else for (const k in x) ver(x[k], n + 1);
    };
    ver(d, 0); caps = [...new Set(caps)].filter((s) => s >= 0).sort((a, b) => a - b);
    return caps;
  }
  window.telaTrocarCapitulo = (passo) => {
    const p = player(), v = videoDoPlayer(), c = capitulos();
    if (!p || !v || c.length < 2 || p.classList.contains('ad-showing')) return false;
    const t = v.currentTime;
    // back: start of this chapter, or the one before when it has just started
    const alvo = passo > 0 ? c.find((s) => s > t + 0.3) : [...c].reverse().find((s) => s < t - 3) || 0;
    if (alvo === undefined) return false;
    window.telaSoltar && window.telaSoltar();
    p.seekTo(alvo, true); return true;
  };
  function montarControles() {
    if (document.hidden || location.pathname !== '/watch') return;
    if (window.telaTeatro) window.telaTeatro();
    const p = player();
    if (!p) return;
    const esquerda = p.querySelector('.ytp-left-controls');
    const tempo = esquerda && esquerda.querySelector('.ytp-time-display');
    if (!tempo) return;
    const comCap = capitulos().length > 1, apertado = p.clientWidth < (comCap ? 1030 : 760);   // measures before changing anything
    p.classList.toggle('tela-com-capitulos', comCap);
    p.classList.toggle('tela-apertado', apertado);
    document.documentElement.toggleAttribute('tela-em-lista', /[?&]list=/.test(location.search));
    if (esquerda.querySelector('.tela-ctl')) { mostrarVelocidade(); return; }
    const valor = el('button', 'ytp-button tela-ctl tela-vel-valor', [textoVelocidade(velocidadeAtual())], T('Velocidade normal (1x)'));
    valor.addEventListener('click', (e) => { e.preventDefault(); e.stopPropagation(); mudarVelocidade(0); }, true);
    const grupo = [
      botaoCtl('tela-pular', 'voltar', T('Voltar 10 segundos'), () => pular(-10)),
      botaoCtl('tela-pular', 'avancar', T('Avançar 10 segundos'), () => pular(10)),
      botaoCtl('tela-vel', 'menos', T('Mais devagar (−0,25)'), () => mudarVelocidade(-0.25)),
      valor,
      botaoCtl('tela-vel', 'mais', T('Mais rápido (+0,25)'), () => mudarVelocidade(0.25)),
    ];
    const pilula = el('div', 'tela-ctl-grupo', grupo);
    const tocar = esquerda.querySelector('.ytp-play-button');
    if (tocar) {
      tocar.before(botaoCtl('tela-troca tela-antes', 'videoAntes', T('Vídeo anterior'), () => window.telaTrocarVideo(-1)));
      tocar.after(botaoCtl('tela-troca', 'videoDepois', T('Próximo vídeo'), () => window.telaTrocarVideo(1)));
    }
    tempo.after(pilula, el('div', 'tela-ctl-grupo tela-ctl-cap', [
      botaoCtl('tela-cap', 'capAntes', T('Capítulo anterior'), () => window.telaTrocarCapitulo(-1)),
      botaoCtl('tela-cap', 'capDepois', T('Próximo capítulo'), () => window.telaTrocarCapitulo(1)),
    ]));
    const v = videoDoPlayer();
    if (v && !v.__telaVel) { v.__telaVel = true; v.addEventListener('ratechange', mostrarVelocidade); }
  }
  setInterval(montarControles, 1000);
  window.addEventListener('yt-navigate-finish', () => setTimeout(montarControles, 300));
})();
