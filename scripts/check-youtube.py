#!/usr/bin/env python3
"""Walks through YouTube in a test copy of the app, signed out, and checks that what Unfeed hides is still hidden and what it adds still works.
   python3 scripts/check-youtube.py dist/Unfeed-1.8.0.zip            what a person with everything hidden should see
   python3 scripts/check-youtube.py dist/Unfeed-1.8.0.zip --prove    shows it all on purpose: the same checks have to complain
Exit code: 0 all good, 1 something changed, 2 YouTube did not let the check run."""
import sys, time
from testcopy import Copy

prove = '--prove' in sys.argv
on = 'NO' if prove else 'YES'
c = Copy(sys.argv[1], '-idioma', 'en', '-AppleLanguages', '(en-US)', '-boasVindas', 'visto', '-comShorts', 'YES' if prove else 'NO',
         '-semComentarios', on, '-semRecomendacoes', on, '-pipAoSair', 'NO')
seen = "const seen=(q)=>[...document.querySelectorAll(q)].filter(e=>{const r=e.getBoundingClientRect();return r.width>8&&r.height>8&&getComputedStyle(e).visibility!=='hidden'});"
wrong = []

def page(code): return c.js('(()=>{' + seen + code + '})()')
def player(code):
    return c.ask('menu.txt', 'naaba player|(()=>{' + seen + code + '})()', 'naaba.txt')
def check(what, where, code, limit=25):
    """The code answers 'ok' or says what it saw."""
    last = ['']
    def good(): last[0] = where('return String(' + code + ')'); return last[0] == 'ok'
    ok = c.wait(what, good, limit, 1)
    print(('ok      ' if ok else 'CHANGED ') + what + ('' if ok else f' ({last[0] or "no answer"})'), flush=True)
    if not ok: wrong.append(what)
def go(address, ready):
    c.js(f"location.href='https://www.youtube.com{address}';1"); time.sleep(3)
    return c.wait(address, lambda: page(f'return String({ready})') == 'true', 45, 1)

none = lambda q: f"(n=>n?n+' in sight':'ok')(seen('{q}').length)"
CARDS = 'ytd-video-renderer, ytd-rich-item-renderer, yt-lockup-view-model'
try:
    if not c.wait('YouTube', c.on_youtube, 120): print('YouTube did not open'); sys.exit(2)

    # when the blocker is ready the app loads the open pages again: only start walking after that
    if not c.wait('ad blocker', lambda: c.blocks() == 'true', 420): wrong.append('ad blocker'); print('CHANGED ad blocker never got ready', flush=True)
    time.sleep(4)
    if not go('/results?search_query=nasa', f"seen('{CARDS}').length>3"): print('the search came empty'); sys.exit(2)
    time.sleep(3)
    check('search: no Shorts', page, none('a[href^="/shorts/"]'), 8)
    check('search: no ads', page, none('ytd-ad-slot-renderer, ytd-in-feed-ad-layout-renderer, #masthead-ad'), 8)
    check('search: no YouTube header or side menu', page, none('ytd-masthead, #guide, ytd-mini-guide-renderer'), 8)
    # with nothing playing the first video starts right away; the second one is the one that waits
    turn = [0]
    def add(_):
        page("const l=[...new Map(seen('ytd-video-renderer a#thumbnail, yt-lockup-view-model a').filter(a=>/watch/.test(a.href)&&!/list=/.test(a.href)).map(a=>[a.href,a])).values()],"
             f"v=l[{turn[0]}];if(v){{const r=v.getBoundingClientRect();"
             "v.dispatchEvent(new MouseEvent('contextmenu',{bubbles:true,cancelable:true,clientX:r.x+20,clientY:r.y+20}))};return 1")
        turn[0] += 1; time.sleep(1.5); pressed = c.menu('clicar Add to queue'); time.sleep(3); now = c.menu('pulo')
        return 'ok' if now.startswith('1') else f'menu: {pressed}, queue: {now}'
    check('right click on a video adds it to the queue', add, '', 45)

    if go('/results?search_query=nasa+shorts', "seen('yt-chip-cloud-chip-renderer').length>2"):
        check('search: no Shorts filter', page, "seen('yt-chip-cloud-chip-renderer').some(e=>e.innerText.trim()==='Shorts')?'filter in sight':'ok'", 8)

    if not go('/@NASA/videos', f"seen('{CARDS}').length>5"): wrong.append('channel: videos in sight'); print('CHANGED channel: videos in sight')
    else:
        check('channel: videos side by side', page, f"(n=>n>1?'ok':n+' column')(new Set(seen('{CARDS}').map(e=>Math.round(e.getBoundingClientRect().x))).size)", 10)
        check('channel: no Shorts tab', page, "seen('yt-tab-shape, [role=tab]').some(e=>e.innerText.trim()==='Shorts')?'tab in sight':'ok'", 8)

    c.js("location.href='https://www.youtube.com/watch?v=wnhvanMdx4s';1"); time.sleep(6)   # NASA, years on the air
    def wall():   # YouTube does not play videos without an account on some networks, GitHub's among them
        return player("const p=document.querySelector('#movie_player'),r=p&&p.getPlayerResponse&&p.getPlayerResponse();return String(!!r&&(r.playabilityStatus||{}).status==='LOGIN_REQUIRED')") == 'true'
    def video(): return player("return String(seen('#movie_player').length>0&&seen('ytd-watch-metadata h1').some(e=>e.innerText.trim()))") == 'true'
    c.wait('video', lambda: video() or wall(), 45, 1)
    if wall(): print('SKIPPED the video page: YouTube asks for an account on this network', flush=True)
    elif not video():
        what = player("const p=document.querySelector('#movie_player'),r=p&&p.getPlayerResponse&&p.getPlayerResponse(),s=(r&&r.playabilityStatus)||{};"
                      "return JSON.stringify([location.href.slice(0,90),!!p,seen('#movie_player').length,s.status,s.reason,document.querySelectorAll('ytd-watch-metadata h1').length,(document.body.innerText||'').replace(/\\s+/g,' ').slice(0,200)])")
        print('the video page had:', what, '| window:', c.menu('quadros')[:80])
        wrong.append('video page: player and title'); print('CHANGED video page: player and title')
    else:
        player('window.scrollTo(0,900);return 1'); time.sleep(5)
        check('video: no comments', player, none('ytd-comments, ytd-comment-thread-renderer'), 8)
        check('video: no suggestions beside it', player, none('ytd-watch-flexy #related yt-lockup-view-model, ytd-watch-flexy #related ytd-compact-video-renderer'), 8)
        check('video: no Shorts', player, none('a[href^="/shorts/"]'), 8)
        check('video: no Join, Thanks, Hype or Ask', player,
              "(t=>t.length?t.join(', ')+' in sight':'ok')(seen('ytd-watch-metadata button, ytd-watch-metadata a').map(e=>(e.innerText||'').trim()).filter(t=>/^(Join|Thanks|Hype|Ask)$/.test(t)))", 8)
        check("video: Unfeed's buttons are in the player", player, "document.querySelector('#movie_player .tela-ctl-grupo')?'ok':'missing'", 15)
        check('video: ad blocker at work', player, "(d=>d&&(d.get||d.set)?'ok':'not on this page')(Object.getOwnPropertyDescriptor(window,'ytInitialPlayerResponse'))", 90)
finally:
    c.close()

print(f'\n{len(wrong)} changed' if wrong else '\nas expected')
sys.exit(1 if wrong else 0)
