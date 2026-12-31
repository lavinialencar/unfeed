#!/usr/bin/env python3
"""Opens a test copy of the packaged app and checks that the ad blocker really blocks.
   python3 scripts/check-package.py dist/Unfeed-1.7.0.zip
The copy has its own identifier, so it never touches the data of an installed Unfeed. It runs muted and almost invisible."""
import os, plistlib, subprocess, sys, tempfile, time

work = tempfile.mkdtemp(); depurar = work + '/d'; os.mkdir(depurar)
subprocess.run(['ditto', '-x', '-k', sys.argv[1], work], check=True)
app = work + '/Unfeed.app'; ficha = app + '/Contents/Info.plist'
info = plistlib.load(open(ficha, 'rb'))
assert info['CFBundleShortVersionString'] in os.path.basename(sys.argv[1]), 'the version of the app is not the one in the file name'
subprocess.run(['codesign', '--verify', '--deep', '--strict', app], check=True)
info['CFBundleIdentifier'] = 'app.unfeed.teste'; plistlib.dump(info, open(ficha, 'wb'))
subprocess.run(['codesign', '--force', '--deep', '--sign', '-', '-i', 'app.unfeed.teste', app], check=True, capture_output=True)

# the Mac in Portuguese: uBlock then turns on an extra list, which once stopped it halfway (see Sources/AdBlock.swift)
p = subprocess.Popen([app + '/Contents/MacOS/Unfeed', '-idioma', 'en', '-AppleLanguages', '(pt-BR)'], env={**os.environ, 'YT_DEPURAR': depurar},
                     stdout=subprocess.DEVNULL, stderr=open(work + '/log', 'w'))

def pede(arquivo, texto, resposta, limite=20):
    r = f'{depurar}/{resposta}'
    if os.path.exists(r): os.remove(r)
    open(depurar + '/.x', 'w').write(texto); os.rename(depurar + '/.x', f'{depurar}/{arquivo}')
    fim = time.time() + limite
    while time.time() < fim:
        if os.path.exists(r) and os.path.getsize(r): time.sleep(.2); return open(r).read().strip()
        time.sleep(.2)
    return ''
js = lambda c: pede('comando.js', c, 'resultado.txt')
menu = lambda c: pede('menu.txt', c, 'menu-resposta.txt')

def espera(oque, teste, limite):
    fim = time.time() + limite
    while time.time() < fim:
        if p.poll() is not None: sys.exit(f'the app closed by itself while waiting for: {oque}')
        if teste(): return
        time.sleep(2)
    sys.exit(f'took too long: {oque}')

def bloqueia():
    """uBlock leaves a trap on the data of the video, to take the ads out before the player reads it."""
    return js("(()=>{const d=Object.getOwnPropertyDescriptor(window,'ytInitialPlayerResponse');return String(!!(d&&(d.get||d.set)))})()")

no_youtube = lambda: js("String(location.hostname==='www.youtube.com'&&document.readyState==='complete')") == 'true'
inicio = time.time()
try:
    time.sleep(5)
    espera('YouTube', no_youtube, 120)
    espera('ad blocker', lambda: menu('bloqueio ver') == 'true true', 120)
    # a new install: uBlock compiles its rules first, and the app loads the page again by itself when it is ready
    espera('ads removed from the videos on a new install', lambda: bloqueia() == 'true', 420)
    print(f'blocker on: working {time.time() - inicio:.0f} s after opening', flush=True)
    # with the blocker off the same check has to fail, or it proves nothing
    menu('bloqueio nao'); time.sleep(4); espera('YouTube', no_youtube, 90)
    espera('ads kept with the blocker off', lambda: bloqueia() == 'false', 60)
    print('blocker off: the check tells the difference', flush=True)
finally:
    p.terminate()
    print(open(work + '/log').read()[-1500:])
