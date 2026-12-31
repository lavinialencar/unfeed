#!/usr/bin/env python3
"""Opens a test copy of the packaged app and checks that the ad blocker really blocks.
   python3 scripts/check-package.py dist/Unfeed-1.7.0.zip"""
import os, sys, time
from testcopy import Copy

start = time.time()
# the Mac in Portuguese: uBlock then turns on an extra list, which once stopped it halfway (see Sources/AdBlock.swift)
c = Copy(sys.argv[1], '-idioma', 'en', '-AppleLanguages', '(pt-BR)')
try:
    assert c.version in os.path.basename(sys.argv[1]), 'the version of the app is not the one in the file name'
    c.must('YouTube', c.on_youtube, 120)
    c.must('ad blocker', lambda: c.menu('bloqueio ver') == 'true true', 120)
    # a new install: uBlock compiles its rules first, and the app loads the page again by itself when it is ready
    c.must('ads removed from the videos on a new install', lambda: c.blocks() == 'true', 420)
    print(f'blocker on: working {time.time() - start:.0f} s after opening', flush=True)
    # with the blocker off the same check has to fail, or it proves nothing
    c.menu('bloqueio nao'); time.sleep(4); c.must('YouTube', c.on_youtube, 90)
    c.must('ads kept with the blocker off', lambda: c.blocks() == 'false', 60)
    print('blocker off: the check tells the difference', flush=True)
finally:
    c.close()
