"""A test copy of the packaged app, and the means to talk to it. Used by check-package.py and check-youtube.py.
The copy has its own identifier, so it never touches the data of an installed Unfeed. It runs muted and almost invisible."""
import os, plistlib, subprocess, sys, tempfile, time


class Copy:
    def __init__(self, package, *arguments):
        work = tempfile.mkdtemp(); self.folder = work + '/d'; os.mkdir(self.folder); self.log = work + '/log'
        subprocess.run(['ditto', '-x', '-k', package, work], check=True)
        app = work + '/Unfeed.app'; card = app + '/Contents/Info.plist'
        info = plistlib.load(open(card, 'rb')); self.version = info['CFBundleShortVersionString']
        subprocess.run(['codesign', '--verify', '--deep', '--strict', app], check=True)
        info['CFBundleIdentifier'] = 'app.unfeed.teste'; plistlib.dump(info, open(card, 'wb'))
        subprocess.run(['codesign', '--force', '--deep', '--sign', '-', '-i', 'app.unfeed.teste', app], check=True, capture_output=True)
        subprocess.run(['defaults', 'delete', 'app.unfeed.teste'], capture_output=True)   # every run starts as a new install
        self.process = subprocess.Popen([app + '/Contents/MacOS/Unfeed', *arguments], env={**os.environ, 'YT_DEPURAR': self.folder},
                                        stdout=subprocess.DEVNULL, stderr=open(self.log, 'w'))
        time.sleep(5)

    def ask(self, file, text, answer, limit=20):
        r = f'{self.folder}/{answer}'
        if os.path.exists(r): os.remove(r)
        open(self.folder + '/.x', 'w').write(text); os.rename(self.folder + '/.x', f'{self.folder}/{file}')
        end = time.time() + limit
        while time.time() < end:
            if os.path.exists(r) and os.path.getsize(r): time.sleep(.2); return open(r).read().strip()
            time.sleep(.2)
        return ''

    def js(self, code): return self.ask('comando.js', code, 'resultado.txt')        # in the page in view
    def menu(self, command): return self.ask('menu.txt', command, 'menu-resposta.txt')

    def wait(self, what, test, limit, step=2):
        end = time.time() + limit
        while time.time() < end:
            if self.process.poll() is not None: sys.exit(f'the app closed by itself while waiting for: {what}')
            if test(): return True
            time.sleep(step)
        return False

    def must(self, what, test, limit):
        if not self.wait(what, test, limit): sys.exit(f'took too long: {what}')

    def on_youtube(self): return self.js("String(location.hostname==='www.youtube.com'&&document.readyState==='complete')") == 'true'

    def blocks(self):
        """uBlock leaves a trap on the data of the video, to take the ads out before the player reads it."""
        return self.js("(()=>{const d=Object.getOwnPropertyDescriptor(window,'ytInitialPlayerResponse');return String(!!(d&&(d.get||d.set)))})()")

    def close(self):
        self.process.terminate(); print(open(self.log).read()[-1500:])
