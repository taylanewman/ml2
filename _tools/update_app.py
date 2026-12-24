#!/usr/bin/env python3
"""Refresh the ML2 team site from the latest Corner app.

    python3 _tools/update_app.py path/to/corner/index.html "short note"

Takes Corner's index.html (the same app code), applies the small ML2 changes below,
and writes index.html + build.json + VERSION.txt here. team.js (lock, sync, team list),
config.js, the icons and the sync library stay as they are. No data is in any file here.
"""
import os, re, sys, datetime
src = sys.argv[1]; note = sys.argv[2] if len(sys.argv) > 2 else ''
root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
s = open(src, encoding='utf-8').read()
def R(a, b):
    global s
    assert s.count(a) == 1, 'could not find: ' + a[:70]
    s = s.replace(a, b)
R('<title>Corner</title>', '<title>ML2</title>')
R('<meta name="apple-mobile-web-app-title" content="Corner">', '<meta name="apple-mobile-web-app-title" content="ML2">')
R('<script src="private.js"></script>', '<script src="team.js"></script>')
# sharing is switched on here (Corner hides it)
R("SH.canShare=!!(SH.me&&SH.isOwner&&!window.CORNER_BUILD);", "SH.canShare=!!(SH.me&&SH.isOwner&&(!window.CORNER_BUILD||window.CORNER_TEAM));")
R("if(!editable||!SH.me||window.CORNER_BUILD)return '';", "if(!editable||!SH.me||(window.CORNER_BUILD&&!window.CORNER_TEAM))return '';")
R("Next, share this app\\u2019s link with them from the Share menu.", "'+(window.CORNER_TEAM?'Next, send them the site link and approve them in the 🔒 menu → Team list.':'Next, share this app\\u2019s link with them from the Share menu.')+'")
# a work site: don't ask "work or personal?"
R("if(!window.CORNER_PRIVATE||!editable", "if(!window.CORNER_PRIVATE||window.CORNER_TEAM||!editable")
# no add-ons (Money) on the work site
R("var ADDONS=[{", "var ADDONS=window.CORNER_TEAM?[]:[{")
# hide the empty Add-ons and the Work/Personal sections in Settings
R("'<div class=\"sect\"><h3>Add-ons</h3>", "(ADDONS.length?'<div class=\"sect\"><h3>Add-ons</h3>")
R("join('')+'</div>'+\n      '<div class=\"sect\"><h3>What do you use this for?</h3>", "join('')+'</div>':'')+\n      (window.CORNER_TEAM?'':'<div class=\"sect\"><h3>What do you use this for?</h3>")
R("uses everyday quotes.</p></div>'+", "uses everyday quotes.</p></div>')+")
# teammates' default name
R("mn+'’s Corner'", "(window.CORNER_TEAM?'ML2 · '+mn:mn+'’s Corner')")
build_id = datetime.datetime.now(datetime.timezone.utc).strftime('%Y%m%d%H%M%S')
s = re.sub(r"window\.CORNER_BUILD='[^']*'", "window.CORNER_BUILD='%s'" % build_id, s, count=1)
open(os.path.join(root, 'index.html'), 'w', encoding='utf-8').write(s)
open(os.path.join(root, 'build.json'), 'w').write('{"build":"%s"}\n' % build_id)
with open(os.path.join(root, 'VERSION.txt'), 'a') as f: f.write('%s  %s\n' % (datetime.date.today().isoformat(), note))
print('updated index.html, build', build_id)
