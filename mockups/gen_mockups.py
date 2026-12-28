# -*- coding: utf-8 -*-
import math
# -*- coding: utf-8 -*-
import json, os

ROOT = '/workspace/sakinah'
OUT = os.path.join(ROOT, 'mockups')
quran = json.load(open(os.path.join(ROOT, 'Sakinah/Resources/quran.json'), encoding='utf-8'))
adhkar = json.load(open(os.path.join(ROOT, 'Sakinah/Resources/adhkar.json'), encoding='utf-8'))

EAST = '٠١٢٣٤٥٦٧٨٩'
def ar(n):
    return ''.join(EAST[int(c)] if c.isdigit() else c for c in str(n))

page = quran['pages'][181]  # page 182 (الأنفال), the page he sent
basmala = quran['pages'][0]['ayahs'][0]['t']

def page_html(page):
    out = []
    for ay in page['ayahs']:
        if ay['a'] == 1:
            surah = [s for s in quran['surahs'] if s['n'] == ay['s']][0]
            out.append('<div class="surah">سورة %s</div>' % surah['name'])
            if surah['basmala']:
                out.append('<div class="basmala">%s</div>' % basmala)
        out.append('%s <span class="mark">۝%s</span>' % (ay['t'], ar(ay['a'])))
    return '\n'.join(out)

CSS_COMMON = '''
@font-face { font-family: 'Plex'; src: url('../Sakinah/Resources/IBMPlexSansArabic-Regular.ttf'); font-weight: 400; }
@font-face { font-family: 'Plex'; src: url('../Sakinah/Resources/IBMPlexSansArabic-Medium.ttf'); font-weight: 500; }
@font-face { font-family: 'Plex'; src: url('../Sakinah/Resources/IBMPlexSansArabic-SemiBold.ttf'); font-weight: 600; }
@font-face { font-family: 'Plex'; src: url('../Sakinah/Resources/IBMPlexSansArabic-Bold.ttf'); font-weight: 700; }
@font-face { font-family: 'AmiriQ'; src: url('../Sakinah/Resources/AmiriQuran.ttf'); }
* { margin: 0; padding: 0; box-sizing: border-box; }
html, body { width: 390px; height: 844px; overflow: hidden; direction: rtl; }
body { font-family: 'Plex', sans-serif; -webkit-font-smoothing: antialiased; }
.screen { width: 390px; height: 844px; position: relative; overflow: hidden; }
.dark { background: linear-gradient(180deg, #0A1310 0%, #050A08 100%); color: #F4EFE3; }
.dark .pool1 { position: absolute; width: 320px; height: 320px; border-radius: 50%; background: #D4AF5F; opacity: .10; filter: blur(90px); left: -140px; top: -60px; }
.dark .pool2 { position: absolute; width: 360px; height: 360px; border-radius: 50%; background: #2E7A5E; opacity: .16; filter: blur(110px); right: -150px; bottom: -40px; }
.content { position: relative; padding: 48px 18px 0 18px; }
.surah { text-align: center; font-family: 'Plex'; font-size: 13px; font-weight: 600; color: #A8802C; margin: 6px 0 4px 0; }
.basmala { text-align: center; color: #A8802C; margin-bottom: 6px; }
.card { background: rgba(255,255,255,.075); backdrop-filter: blur(26px) saturate(170%); -webkit-backdrop-filter: blur(26px) saturate(170%); border: 1px solid rgba(255,255,255,.16); border-radius: 22px; padding: 18px; box-shadow: inset 0 1px 0 rgba(255,255,255,.30), inset 0 -1px 0 rgba(255,255,255,.06), 0 14px 34px rgba(0,0,0,.42); }
.glassbar { background: rgba(255,255,255,.07); backdrop-filter: blur(30px) saturate(180%); -webkit-backdrop-filter: blur(30px) saturate(180%); border-top: 1px solid rgba(255,255,255,.18); }
.chip { background: rgba(255,255,255,.10); backdrop-filter: blur(18px); -webkit-backdrop-filter: blur(18px); border: 1px solid rgba(255,255,255,.20); box-shadow: inset 0 1px 0 rgba(255,255,255,.25); }
.muted { color: #AAB4AD; } .faint { color: #6E7A72; } .gold { color: #D4AF5F; }
.goldgrad { background: linear-gradient(135deg, #EDDCA4, #D4AF5F 45%, #A8863C); }
.row { display: flex; align-items: center; }
.between { justify-content: space-between; }
.tabbar { position: absolute; bottom: 0; left: 0; right: 0; height: 76px; background: rgba(11,21,18,.72); backdrop-filter: blur(28px) saturate(170%); -webkit-backdrop-filter: blur(28px) saturate(170%); border-top: 1px solid #22322B; display: flex; align-items: flex-start; padding-top: 10px; }
.tabbar div { flex: 1; text-align: center; font-size: 10px; color: #6E7A72; }
.tabbar div.on { color: #D4AF5F; font-weight: 600; }
.tabbar span { display: block; font-size: 17px; margin-bottom: 3px; }
'''

HOME = '''
<div class="screen dark">
  <div class="pool1"></div><div class="pool2"></div>
  <div class="content">
    <div class="row between" style="align-items:flex-start">
      <div>
        <div class="muted" style="font-size:13px">صباح الخير</div>
        <div style="font-size:18px;font-weight:600;margin-top:5px">١٩ رجب ١٤٤٨ هـ</div>
        <div class="faint" style="font-size:12px;margin-top:3px">الاثنين ٢٨ ديسمبر</div>
      </div>
      <div class="row" style="gap:8px">
        <div class="chip" style="width:36px;height:36px;border-radius:50%;display:flex;align-items:center;justify-content:center;color:#D4AF5F;font-size:15px">⚙</div>
        <div class="chip" style="color:#D4AF5F;border-radius:20px;padding:7px 10px;font-size:10px">◉ الجيزة، مصر</div>
      </div>
    </div>
    <div class="card" style="margin-top:14px;display:flex;gap:16px;align-items:center">
      <div style="position:relative;width:98px;height:98px;flex:0 0 98px">
        <svg width="98" height="98" viewBox="0 0 98 98">
          <circle cx="49" cy="49" r="44" fill="none" stroke="rgba(212,175,95,.15)" stroke-width="9"/>
          <circle cx="49" cy="49" r="44" fill="none" stroke="#D4AF5F" stroke-width="9" stroke-linecap="round"
                  stroke-dasharray="276" stroke-dashoffset="150" transform="rotate(-90 49 49)"/>
        </svg>
        <div style="position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center">
          <div style="font-size:14px;font-weight:600">٢ س ٤١ د</div>
          <div class="muted" style="font-size:10px;margin-top:2px">متبقٍ</div>
        </div>
      </div>
      <div>
        <div class="muted" style="font-size:12px">الصلاة القادمة</div>
        <div style="font-size:26px;font-weight:700;margin-top:4px">العصر</div>
        <div class="gold row" style="gap:6px;margin-top:5px;font-size:15px;font-weight:600">◷ ٢:٤٥ <span style="font-size:12px;font-weight:400">م</span></div>
      </div>
    </div>
    <div class="card" style="margin-top:10px;display:flex;padding:8px">
      %PRAYERS%
    </div>
    <div class="card" style="margin-top:10px;display:flex;align-items:center;gap:14px">
      <div style="width:46px;height:46px;border-radius:14px;background:rgba(212,175,95,.12);display:flex;align-items:center;justify-content:center;color:#D4AF5F;font-size:18px">▤</div>
      <div style="flex:1">
        <div class="muted" style="font-size:12px">متابعة القراءة</div>
        <div style="font-size:16px;font-weight:600;margin-top:3px">سورة البقرة</div>
        <div class="faint" style="font-size:11px;margin-top:2px">صفحة ٢</div>
      </div>
      <div class="gold">›</div>
    </div>
    <div class="card" style="margin-top:10px;padding:14px">
      <div class="row between"><div style="font-size:18px;font-weight:600">آية اليوم</div><div class="gold" style="font-size:13px;font-weight:500">البقرة · ٢</div></div>
      <div style="font-family:'AmiriQ';font-size:22px;line-height:1.85;margin-top:8px">ذَٰلِكَ ٱلْكِتَٰبُ لَا رَيْبَ ۛ فِيهِ ۛ هُدًى لِّلْمُتَّقِينَ</div>
    </div>
    <div style="display:flex;gap:10px;margin-top:10px">
      %TILE1%
      %TILE2%
    </div>
    <div style="display:flex;gap:10px;margin-top:10px">
      %TILE3%
      %TILE4%
    </div>
  </div>
  <div class="tabbar"><div class="on"><span>⌂</span>الرئيسية</div><div><span>▭</span>المصحف</div><div><span>✦</span>الأذكار</div><div><span>➤</span>القبلة</div><div><span>◎</span>المسبحة</div></div>
</div>
'''

def prayer_cell(name, time, on=False):
    bg = 'background:rgba(212,175,95,.12);border-radius:14px;' if on else ''
    c1 = 'color:#D4AF5F' if on else 'color:#AAB4AD'
    c2 = 'color:#F4EFE3' if on else 'color:#AAB4AD'
    return ('<div style="flex:1;text-align:center;padding:10px 0;%s">'
            '<div style="font-size:12px;font-weight:500;%s">%s</div>'
            '<div style="font-size:14px;font-weight:600;margin-top:5px;%s">%s</div></div>') % (bg, c1, name, c2, time)

def tile(title, icon):
    return ('<div class="card" style="flex:1;padding:14px">'
            '<div style="color:#D4AF5F;font-size:18px">%s</div>'
            '<div style="font-size:14px;font-weight:600;margin-top:10px">%s</div></div>') % (icon, title)

home = (HOME
        .replace('%PRAYERS%', ''.join([
            prayer_cell('الفجر', '٥:١٧'), prayer_cell('الظهر', '١١:٥٧'),
            prayer_cell('العصر', '٢:٤٥', True), prayer_cell('المغرب', '٥:٠٤'),
            prayer_cell('العشاء', '٦:٢٧')]))
        .replace('%TILE1%', tile('أذكار الصباح', '☀'))
        .replace('%TILE2%', tile('أذكار المساء', '☾'))
        .replace('%TILE3%', tile('القبلة', '➤'))
        .replace('%TILE4%', tile('المسبحة', '◎')))

QURAN = """
<div class="screen" style="background:#FBF6E7;color:#2A2118">
  <div style="position:absolute;inset:4px 6px;border:1px solid rgba(168,128,44,.18);border-radius:2px;pointer-events:none"></div>
  <div style="position:relative;padding:44px 0 78px 0;height:844px;display:flex;flex-direction:column">
    <div class="row" style="padding:0 16px 6px 16px;gap:10px">
      <div style="color:#A8802C;font-size:13px">▦</div>
      <div style="font-size:15px;font-weight:600">سورة %SURAH%</div>
      <div style="flex:1"></div>
      <div style="color:#A8802C;font-size:12px;font-weight:500">الجزء %JUZ%</div>
      <div style="color:#A8802C;font-size:13px">⋯</div>
      <div style="color:#A8802C;font-size:14px">⚑</div>
    </div>
    <div style="height:1px;background:rgba(168,128,44,.28);margin:0 12px"></div>
    <div style="flex:1;overflow:hidden;padding:10px 14px 0 14px">
      <div style="font-family:'AmiriQ';font-size:%SIZE%px;line-height:2.02;text-align:justify;direction:rtl;color:#2A2118">
        %PAGE%
      </div>
    </div>
    <div class="row" style="padding:6px 14px 14px 14px;gap:10px">
      <div style="color:#A8802C;font-size:12px;font-weight:700">‹</div>
      <div style="color:#A8802C;border:1px solid rgba(168,128,44,.35);border-radius:20px;padding:4px 10px;font-size:10px;font-weight:500">◈ الحزب %HIZB%</div>
      <div style="flex:1"></div>
      <div style="color:#A8802C;font-size:11px;font-weight:600">%PAGENUM%</div>
      <div style="flex:1"></div>
      <div style="color:#8A948C;font-size:9px">%PAGENUM% / ٦٠٤</div>
      <div style="color:#A8802C;font-size:12px;font-weight:700">›</div>
    </div>
  </div>
  <div class="tabbar" style="background:#FBF6EA;border-top:1px solid #E4DAC3">
    <div><span>⌂</span>الرئيسية</div><div class="on"><span>▭</span>المصحف</div><div><span>✦</span>الأذكار</div><div><span>➤</span>القبلة</div><div><span>◎</span>المسبحة</div>
  </div>
</div>
"""


READING = """
<div class="screen" style="background:#FBF6E7;color:#2A2118">
  <div style="position:absolute;inset:4px 6px;border:1px solid rgba(168,128,44,.18);border-radius:2px;pointer-events:none"></div>
  <div style="position:relative;padding:44px 0 78px 0;height:844px;display:flex;flex-direction:column">
    <div class="row" style="padding:0 16px 6px 16px;gap:10px">
      <div style="color:#A8802C;font-size:13px">▦</div>
      <div style="font-size:15px;font-weight:600">سورة %SURAH%</div>
      <div style="flex:1"></div>
      <div style="color:#A8802C;font-size:12px;font-weight:500">الجزء %JUZ%</div>
      <div style="color:#A8802C;font-size:13px">⋯</div>
      <div style="color:#A8802C;font-size:14px">⚑</div>
    </div>
    <div style="height:1px;background:rgba(168,128,44,.28);margin:0 12px"></div>
    <div style="flex:1;display:flex;align-items:center;justify-content:center;padding:4px 10px">
      <img src="page182.webp" style="width:100%;max-height:100%;object-fit:contain" alt="">
    </div>
    <div class="row" style="padding:6px 14px 14px 14px;gap:10px">
      <div style="color:#A8802C;font-size:12px;font-weight:700">‹</div>
      <div style="color:#A8802C;border:1px solid rgba(168,128,44,.35);border-radius:20px;padding:4px 10px;font-size:10px;font-weight:500">◈ الحزب %HIZB%</div>
      <div style="flex:1"></div>
      <div style="color:#A8802C;font-size:11px;font-weight:600">%PAGENUM%</div>
      <div style="flex:1"></div>
      <div style="color:#8A948C;font-size:9px">%PAGENUM% / ٦٠٤</div>
      <div style="color:#A8802C;font-size:12px;font-weight:700">›</div>
    </div>
  </div>
  <div class="tabbar glassbar">
    <div><span>⌂</span>الرئيسية</div><div class="on"><span>▭</span>المصحف</div><div><span>✦</span>الأذكار</div><div><span>➤</span>القبلة</div><div><span>◎</span>المسبحة</div>
  </div>
</div>
"""


def adhkar_card(text, ref, count, target, done, note=None):
    ring = ('<svg width="44" height="44" viewBox="0 0 44 44"><circle cx="22" cy="22" r="19" fill="none" stroke="rgba(212,175,95,.18)" stroke-width="4"/>'
            '<circle cx="22" cy="22" r="19" fill="none" stroke="#D4AF5F" stroke-width="4" stroke-linecap="round" stroke-dasharray="119" stroke-dashoffset="'
            + str(int(119 * (1 - count / target))) + '" transform="rotate(-90 22 22)"/></svg>')
    note_html = ''
    if note:
        note_html = ('<div style="margin-top:10px;padding:10px;border-radius:12px;background:rgba(212,175,95,.08);font-size:11px;color:#AAB4AD;line-height:1.7">'
                     '<span class="gold">&#9888;</span> ' + note + '</div>')
    bg = '#D4AF5F' if done else 'rgba(212,175,95,.18)'
    fg = '#08100D' if done else '#F4EFE3'
    glyph = '&#10003;' if done else '+'
    return (
        '<div class="card" style="margin-top:12px;padding:16px">'
        '<div style="font-family:\'AmiriQ\';font-size:20px;line-height:1.95">' + text + '</div>'
        + note_html +
        '<div class="row between" style="margin-top:12px">'
        '<div class="faint" style="font-size:10px">' + ref + '</div>'
        '<div class="row" style="gap:10px">'
        '<div class="gold" style="font-size:12px;font-weight:600">' + ar(count) + ' / ' + ar(target) + '</div>'
        '<div style="width:30px;height:30px;border-radius:50%;background:' + bg + ';display:flex;align-items:center;justify-content:center;color:' + fg + ';font-size:13px;font-weight:700">' + glyph + '</div>'
        '</div></div></div>')

m = adhkar['categories'][0]['items']
ADHKAR = '''
<div class="screen dark">
  <div class="pool1"></div><div class="pool2"></div>
  <div class="content">
    <div class="row between">
      <div>
        <div style="font-size:26px;font-weight:700">الأذكار</div>
        <div class="muted" style="font-size:12px;margin-top:6px">أذكار الصباح والمساء من حصن المسلم، بعدّاد لكل ذكر</div>
      </div>
    </div>
    <div class="card" style="margin-top:16px;display:flex;align-items:center;gap:16px">
      <div style="position:relative;width:64px;height:64px;flex:0 0 64px">
        <svg width="64" height="64" viewBox="0 0 64 64">
          <circle cx="32" cy="32" r="28" fill="none" stroke="rgba(212,175,95,.15)" stroke-width="6"/>
          <circle cx="32" cy="32" r="28" fill="none" stroke="#D4AF5F" stroke-width="6" stroke-linecap="round" stroke-dasharray="176" stroke-dashoffset="74" transform="rotate(-90 32 32)"/>
        </svg>
        <div style="position:absolute;inset:0;display:flex;align-items:center;justify-content:center;color:#D4AF5F;font-size:18px">☀</div>
      </div>
      <div style="flex:1">
        <div style="font-size:18px;font-weight:600">أذكار الصباح</div>
        <div class="faint" style="font-size:11px;margin-top:4px">من حصن المسلم</div>
        <div class="gold" style="font-size:11px;font-weight:500;margin-top:4px">٩ من ٣١</div>
      </div>
      <div class="gold">›</div>
    </div>
    %CARDS%
  </div>
  <div class="tabbar"><div><span>⌂</span>الرئيسية</div><div><span>▭</span>المصحف</div><div class="on"><span>✦</span>الأذكار</div><div><span>➤</span>القبلة</div><div><span>◎</span>المسبحة</div></div>
</div>
'''

cards = (adhkar_card(m[4]['text'][:180] + '…', m[4]['reference'] or 'رواه مسلم', 1, 1, True)
         + adhkar_card(m[9]['text'], 'رواه ابن السني في عمل اليوم والليلة', 3, 7, False, 'أخرجه أبو داود (٥٠٨١)؛ ضعّفه الألباني وابن باز، وقال الأرناؤوط: رجاله ثقات وفي متنه زيادة منكرة.')
         + adhkar_card(m[13]['text'], m[13]['reference'] or 'رواه أحمد', 3, 3, True))

QIBLA = """
<div class="screen dark">
  <div class="pool1"></div><div class="pool2"></div>
  <div class="content">
    <div style="text-align:center">
      <div style="font-size:26px;font-weight:700">القبلة</div>
      <div class="muted" style="font-size:12px;margin-top:6px">الجيزة، مصر</div>
    </div>
    <div style="width:310px;margin:22px auto 0 auto">%COMPASS%</div>
    <div class="card" style="margin-top:18px">
      <div class="row" style="text-align:center">
        <div style="flex:1"><div style="font-size:15px;font-weight:600">١٣٦°</div><div class="faint" style="font-size:10px;margin-top:4px">اتجاه القبلة</div></div>
        <div style="width:1px;height:34px;background:#22322B"></div>
        <div style="flex:1"><div style="font-size:15px;font-weight:600">١٢٩٠ كم</div><div class="faint" style="font-size:10px;margin-top:4px">المسافة إلى مكة</div></div>
        <div style="width:1px;height:34px;background:#22322B"></div>
        <div style="flex:1"><div style="font-size:15px;font-weight:600">١٤١°</div><div class="faint" style="font-size:10px;margin-top:4px">اتجاهك الآن</div></div>
      </div>
      <div class="muted" style="text-align:center;font-size:13px;font-weight:500;margin-top:12px">أدر الجهاز يسارًا بمقدار ٥ درجات</div>
    </div>
    <div class="card" style="margin-top:12px;padding:14px">
      <div class="gold" style="font-size:12px;font-weight:600">كيف تعمل</div>
      <div class="muted" style="font-size:11px;line-height:1.9;margin-top:6px">البوصلة تستخدم حساس الاتجاه في الجهاز مع موقعك الحالي؛ حرّك الجهاز على شكل رقم ٨ إذا ظهرت رسالة المعايرة.</div>
    </div>
  </div>
  <div class="tabbar"><div><span>⌂</span>الرئيسية</div><div><span>▭</span>المصحف</div><div><span>✦</span>الأذكار</div><div class="on"><span>➤</span>القبلة</div><div><span>◎</span>المسحة</div></div>
</div>
"""

def compass_svg(size=310):
    c = size / 2.0
    r_outer = c - 4
    parts = ['<svg width="%d" height="%d" viewBox="0 0 %d %d" xmlns="http://www.w3.org/2000/svg">' % (size, size, size, size)]
    parts.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="rgba(16,27,23,.55)" stroke="rgba(212,175,95,.30)" stroke-width="1"/>' % (c, c, r_outer))
    parts.append('<circle cx="%.1f" cy="%.1f" r="%.1f" fill="none" stroke="rgba(212,175,95,.15)" stroke-width="1"/>' % (c, c, r_outer - 14))
    for i in range(72):
        ang = math.radians(i * 5)
        major = (i % 6 == 0)
        length = 14 if major else 7
        x1 = c + (r_outer - 6) * math.sin(ang)
        y1 = c - (r_outer - 6) * math.cos(ang)
        x2 = c + (r_outer - 6 - length) * math.sin(ang)
        y2 = c - (r_outer - 6 - length) * math.cos(ang)
        parts.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="rgba(212,175,95,%s)" stroke-width="%s"/>'
                     % (x1, y1, x2, y2, '0.85' if major else '0.22', '1.6' if major else '1'))
    labels = [('ش', 0), ('ق', 90), ('ج', 180), ('غ', 270)]
    for text, deg in labels:
        ang = math.radians(deg)
        x = c + (r_outer - 34) * math.sin(ang)
        y = c - (r_outer - 34) * math.cos(ang)
        parts.append('<text x="%.1f" y="%.1f" fill="#D4AF5F" font-family="Plex" font-size="14" font-weight="600" text-anchor="middle" dominant-baseline="central">%s</text>' % (x, y, text))
    # needle pointing at the qibla bearing (136 degrees)
    parts.append('<g transform="rotate(136 %.1f %.1f)">' % (c, c))
    parts.append('<line x1="%.1f" y1="%.1f" x2="%.1f" y2="%.1f" stroke="#D4AF5F" stroke-width="5" stroke-linecap="round" opacity="0.9"/>'
                 % (c, c, c, c - (r_outer - 46)))
    parts.append('<polygon points="%.1f,%.1f %.1f,%.1f %.1f,%.1f" fill="#D4AF5F"/>'
                 % (c, c - (r_outer - 20), c - 9, c - (r_outer - 46), c + 9, c - (r_outer - 46)))
    parts.append('<text x="%.1f" y="%.1f" fill="#08100D" font-family="Plex" font-size="10" font-weight="700" text-anchor="middle" dominant-baseline="central">الكعبة</text>'
                 % (c, c - (r_outer - 33)))
    parts.append('</g>')
    parts.append('<circle cx="%.1f" cy="%.1f" r="9" fill="#050A08" stroke="#D4AF5F" stroke-width="2"/>' % (c, c))
    parts.append('</svg>')
    return ''.join(parts)

ticks = ''.join('<div style="position:absolute;left:50%%;top:50%%;width:%s;height:%s;background:rgba(212,175,95,%s);transform-origin:50%% 0;transform:translate(-50%%,0) rotate(%ddeg) translateY(-%dpx)"></div>'
                % ('1.6px' if i % 6 == 0 else '1px', '14px' if i % 6 == 0 else '7px',
                   '.85' if i % 6 == 0 else '.22', i * 5, 141)
                for i in range(72))

def write(name, body):
    html = '<!DOCTYPE html><html lang="ar" dir="rtl"><head><meta charset="utf-8"><style>%s</style></head><body>%s</body></html>' % (CSS_COMMON, body)
    path = os.path.join(OUT, name)
    open(path, 'w', encoding='utf-8').write(html)
    return path

write('home.html', home)
surah182 = [x for x in quran['surahs'] if x['n'] == 8][0]['name']
qhtml = (QURAN.replace('%PAGE%', page_html(page))
              .replace('%SURAH%', surah182)
              .replace('%JUZ%', ar(page['juz']))
              .replace('%HIZB%', ar(page['h']))
              .replace('%PAGENUM%', ar(page['n']))
              .replace('%SIZE%', '21'))
write('quran.html', qhtml)
write('reading.html', (READING.replace('%SURAH%', surah182)
                             .replace('%JUZ%', ar(page['juz']))
                             .replace('%HIZB%', ar(page['h']))
                             .replace('%PAGENUM%', ar(page['n']))))
write('adhkar.html', ADHKAR.replace('%CARDS%', cards))
write('qibla.html', QIBLA.replace('%COMPASS%', compass_svg()))
print('mockups written')
