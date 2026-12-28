# -*- coding: utf-8 -*-
import json, math
quran = json.load(open('/workspace/sakinah/Sakinah/Resources/quran.json', encoding='utf-8'))
EAST = '٠١٢٣٤٥٦٧٨٩'
def ar(n): return ''.join(EAST[int(c)] if c.isdigit() else c for c in str(n))
page = quran['pages'][181]
basmala = quran['pages'][0]['ayahs'][0]['t']
surah8 = [s for s in quran['surahs'] if s['n'] == 8][0]

def body_html(page):
    out = []
    for ay in page['ayahs']:
        if ay['a'] == 1:
            su = [s for s in quran['surahs'] if s['n'] == ay['s']][0]
            out.append('<div class="surah">سورة %s</div>' % su['name'])
            if su['basmala']:
                out.append('<div class="basmala">%s</div>' % basmala)
        out.append('%s <span class="mark">۝%s</span>' % (ay['t'], ar(ay['a'])))
    return '\n'.join(out)

CSS = '''
@font-face { font-family:'Plex'; src:url('../Sakinah/Resources/IBMPlexSansArabic-Regular.ttf'); font-weight:400; }
@font-face { font-family:'Plex'; src:url('../Sakinah/Resources/IBMPlexSansArabic-Medium.ttf'); font-weight:500; }
@font-face { font-family:'Plex'; src:url('../Sakinah/Resources/IBMPlexSansArabic-SemiBold.ttf'); font-weight:600; }
@font-face { font-family:'Plex'; src:url('../Sakinah/Resources/IBMPlexSansArabic-Bold.ttf'); font-weight:700; }
@font-face { font-family:'AmiriQ'; src:url('../Sakinah/Resources/AmiriQuran.ttf'); }
* { margin:0; padding:0; box-sizing:border-box; }
body { font-family:'Plex',sans-serif; direction:rtl; }
.screen { position:relative; width:390px; height:844px; overflow:hidden; background:#FBF6E7; color:#14201B; }
.hdr { padding:44px 12px 0 12px; }
.row { display:flex; align-items:center; gap:10px; }
.gold { color:#A8802C; }
.rule { height:1px; background:rgba(168,128,44,.22); margin:6px 12px 0 12px; }
.meta { display:flex; justify-content:space-between; padding:3px 14px 0 14px; font-size:9px; color:#8A948C; }
.text { padding:8px 14px 0 14px; font-family:'AmiriQ'; font-size:%FS%px; line-height:2.02; text-align:justify; }
.surah { text-align:center; font-family:'Plex'; font-size:12px; font-weight:600; color:#A8802C; margin:4px 0 4px 0; }
.basmala { text-align:center; color:#A8802C; margin-bottom:4px; }
.mark { color:#A8802C; }
.tabbar { position:absolute; bottom:0; left:0; right:0; height:76px; display:flex; align-items:flex-start; padding-top:10px;
  background:rgba(251,246,234,.62); backdrop-filter:blur(26px) saturate(180%); border-top:1px solid rgba(255,255,255,.55); }
.tabbar div { flex:1; text-align:center; font-size:10px; color:#8A948C; }
.tabbar div.on { color:#A8802C; font-weight:600; }
.tabbar span { display:block; font-size:17px; margin-bottom:3px; }
'''

def reading_screen(fs=20):
    return '''
<div class="screen">
  <div class="hdr">
    <div class="row">
      <div class="gold" style="font-size:13px">▦</div>
      <div style="font-size:14px;font-weight:600">سورة الأنفال</div>
      <div style="flex:1"></div>
      <div class="gold" style="font-size:11px;font-weight:500">الجزء ١٠</div>
      <div class="gold" style="font-size:13px">⋯</div>
      <div class="gold" style="font-size:14px">⚑</div>
    </div>
    <div class="rule"></div>
    <div class="meta"><div>الحزب ١٩ · صفحة ١٨٢</div><div>١٨٢ / ٦٠٤</div></div>
  </div>
  <div class="text">__BODY__</div>
  <div class="tabbar">
    <div><span>⌂</span>الرئيسية</div><div class="on"><span>▭</span>المصحف</div><div><span>✦</span>الأذكار</div><div><span>➤</span>القبلة</div><div><span>◎</span>المسبحة</div>
  </div>
</div>'''.replace('__BODY__', body_html(page))

def mushaf_screen():
    return '''
<div class="screen">
  <div class="hdr" style="padding-top:40px">
    <div class="row">
      <div class="gold" style="font-size:13px">▦</div>
      <div style="flex:1"></div>
      <div class="gold" style="font-size:13px">⋯</div>
      <div class="gold" style="font-size:14px">⚑</div>
    </div>
    <div style="display:flex;align-items:center;justify-content:center;gap:8px;margin-top:4px">
      <div style="width:34px;height:1px;background:rgba(168,128,44,.45)"></div>
      <div style="font-size:12px;font-weight:600;color:#A8802C">سورة الأنفال</div>
      <div style="width:34px;height:1px;background:rgba(168,128,44,.45)"></div>
    </div>
    <div style="text-align:center;font-size:9px;color:#8A948C;margin-top:3px">الجزء ١٠</div>
    <div class="rule"></div>
  </div>
  <div style="position:absolute;top:150px;bottom:170px;left:0;right:0;overflow:hidden;display:flex;align-items:center">
    <img src="page182.webp" style="width:110%;margin-left:-5%">
  </div>
  <div style="position:absolute;bottom:76px;left:0;right:0">
    <div class="rule"></div>
    <div style="display:flex;align-items:center;justify-content:center;gap:8px;margin-top:6px">
      <div style="width:34px;height:1px;background:rgba(168,128,44,.45)"></div>
      <div style="font-size:12px;font-weight:600;color:#A8802C">الحزب ١٩</div>
      <div style="width:34px;height:1px;background:rgba(168,128,44,.45)"></div>
    </div>
    <div style="text-align:center;font-size:9px;color:#8A948C;margin-top:3px">صفحة ١٨٢ من ٦٠٤</div>
  </div>
  <div class="tabbar">
    <div><span>⌂</span>الرئيسية</div><div class="on"><span>▭</span>المصحف</div><div><span>✦</span>الأذكار</div><div><span>➤</span>القبلة</div><div><span>◎</span>المسبحة</div>
  </div>
</div>'''

def html_page(title, inner, width=390, height=844, bg='#FBF6E7', label=None):
    lab = '<div style="text-align:center;color:#D4AF5F;font-size:13px;font-weight:600;margin-bottom:10px">%s</div>' % label if label else ''
    return ('<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>%s</style></head>'
            '<body style="width:%dpx;height:%dpx;background:%s">%s%s</body></html>') % (CSS.replace('%FS%', '20'), width, height, bg, lab, inner)

open('mode_reading.html', 'w', encoding='utf-8').write(html_page('reading', reading_screen(20)))
open('mode_mushaf.html', 'w', encoding='utf-8').write(html_page('mushaf', mushaf_screen()))

both = ('<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>%s</style></head>'
        '<body style="width:840px;height:930px;background:#0B1512;display:flex;gap:24px;padding:22px;justify-content:center">'
        '<div><div style="text-align:center;color:#D4AF5F;font-size:13px;font-weight:600;margin-bottom:10px">وضع المصحف</div>'
        '<div style="width:390px;height:844px;overflow:hidden;border-radius:26px;box-shadow:0 18px 50px rgba(0,0,0,.5)">%s</div></div>'
        '<div><div style="text-align:center;color:#D4AF5F;font-size:13px;font-weight:600;margin-bottom:10px">وضع القراءة</div>'
        '<div style="width:390px;height:844px;overflow:hidden;border-radius:26px;box-shadow:0 18px 50px rgba(0,0,0,.5)">%s</div></div>'
        '</body></html>') % (CSS.replace('%FS%', '20'), mushaf_screen(), reading_screen(20))
open('modes.html', 'w', encoding='utf-8').write(both)
print('written')
