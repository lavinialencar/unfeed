#!/usr/bin/env python3
"""Prepares a release that only brings a newer uBlock Origin Lite. Run by .github/workflows/adblock.yml.
Changes ublock.sh, Info.plist and CHANGELOG.md, writes the notes, and prints the new version of the app.
Prints nothing when there is no newer uBlock."""
import datetime, json, os, re, subprocess, sys, urllib.request

os.chdir(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
num = lambda v: [int(x) for x in v.split('.')]
atual = re.search(r'^VERSION="([0-9.]+)"', open('ublock.sh').read(), re.M)[1]

r = urllib.request.Request('https://api.github.com/repos/uBlockOrigin/uBOL-home/releases?per_page=20', headers={'User-Agent': 'Unfeed'})
if os.environ.get('GH_TOKEN'): r.add_header('Authorization', 'Bearer ' + os.environ['GH_TOKEN'])
# two days old at least: a bad release of theirs is usually replaced before that
limite = datetime.datetime.now(datetime.timezone.utc) - datetime.timedelta(days=2)
servem = [x['tag_name'] for x in json.load(urllib.request.urlopen(r, timeout=30))
          if not x['prerelease'] and not x['draft'] and re.fullmatch(r'[0-9.]+', x['tag_name'])
          and datetime.datetime.fromisoformat(x['published_at'].replace('Z', '+00:00')) <= limite]
nova = max(servem, key=num, default=atual)
if num(nova) <= num(atual): sys.exit(0)
subprocess.run(['./ublock.sh', '--update', nova], check=True, stdout=sys.stderr)

plist = 'Resources/Info.plist'; s = open(plist).read()
campo = lambda k: re.search(rf'(<key>{k}</key>\s*<string>)([0-9.]+)(</string>)', s)
a, b, c = (num(campo('CFBundleShortVersionString')[2]) + [0, 0])[:3]
versao = f'{a}.{b}.{c + 1}'
for k, v in (('CFBundleShortVersionString', versao), ('CFBundleVersion', str(int(campo('CFBundleVersion')[2]) + 1))):
    m = campo(k); s = s[:m.start(2)] + v + s[m.end(2):]
open(plist, 'w').write(s)

texto = f'The ad blocker now uses uBlock Origin Lite {nova}, with newer filters. Nothing else changed.'
s = open('CHANGELOG.md').read(); assert s.startswith('# Changelog\n')
open('CHANGELOG.md', 'w').write(s.replace('# Changelog\n', f'# Changelog\n\n## {versao}\n\n{texto}\n', 1))
os.makedirs('dist', exist_ok=True)
open('dist/notes.md', 'w').write(texto + '\n\n' + open('scripts/release-notes.md').read().replace('{ublock}', nova))
print(versao)
