# -*- coding: utf-8 -*-
"""Build app data: quran.json (Tanzil text + Madani page map) and adhkar.json (Hisn al-Muslim morning/evening)."""
import json, re, sys, os, datetime

SRC = '/tmp/src'
OUT = '/workspace/sakinah/Sakinah/Resources'

# ---------- Quran text: Tanzil Uthmani (marks on) ----------
tanz = {}
order = []
for line in open(os.path.join(SRC, 'tanzil_marks.txt'), encoding='utf-8'):
    line = line.rstrip('\n')
    if not line.strip() or line.startswith('#'):
        continue
    p = line.split('|', 2)
    if len(p) != 3:
        continue
    s, a, t = int(p[0]), int(p[1]), p[2].strip()
    tanz[(s, a)] = t
    order.append((s, a))

assert len(tanz) == 6236, len(tanz)

# ---------- surah metadata: Tanzil quran-data.xml ----------
import xml.etree.ElementTree as ET
tree = ET.parse(os.path.join(SRC, 'quran-data.xml'))
surahs = []
for sura in tree.getroot().find('suras'):
    surahs.append({
        'n': int(sura.get('index')),
        'name': sura.get('name'),
        'tname': sura.get('tname'),
        'ename': sura.get('ename'),
        'type': sura.get('type'),
        'ayahs': int(sura.get('ayas')),
    })
assert len(surahs) == 114

# ---------- page map: api.alquran.cloud (Madani mushaf pagination) ----------
aq = json.load(open(os.path.join(SRC, 'aq_full.json'), encoding='utf-8'))['data']
pagemap = {}
for s in aq['surahs']:
    for a in s['ayahs']:
        pagemap[(s['number'], a['numberInSurah'])] = (a['page'], a['juz'], a['hizbQuarter'])
assert len(pagemap) == 6236

# sanity: surah ayah counts agree between the two sources
for su in surahs:
    got = sum(1 for k in tanz if k[0] == su['n'])
    assert got == su['ayahs'], (su['n'], got, su['ayahs'])

# ---------- strip basmala prefix from first ayah of each surah (except 1 and 9) ----------
# the basmala string is taken from the data itself (1:1), never retyped
BASMALA = tanz[(1, 1)].strip()
MARK = set(range(0x064B, 0x0653)) | {0x0670, 0x06D6, 0x06D7, 0x06D8, 0x06D9, 0x06DA, 0x06DB,
                                     0x06DC, 0x06DF, 0x06E0, 0x06E1, 0x06E2, 0x06E3, 0x06E4,
                                     0x06E7, 0x06E8, 0x06EA, 0x06EB, 0x06EC, 0x06ED, 0x0640}


def norm_with_map(text):
    out, idx = [], []
    for i, ch in enumerate(text):
        if ord(ch) in MARK:
            continue
        out.append(ch)
        idx.append(i)
    return ''.join(out), idx


NORM_B, _ = norm_with_map(BASMALA)
stripped = 0
for su in surahs:
    n = su['n']
    if n == 1 or n == 9:
        su['basmala'] = False
        continue
    key = (n, 1)
    t = tanz[key]
    nt, idxmap = norm_with_map(t)
    if nt.startswith(NORM_B):
        cut = idxmap[len(NORM_B) - 1] + 1
        while cut < len(t) and ord(t[cut]) in MARK:  # trailing marks of the basmala
            cut += 1
        tanz[key] = t[cut:].strip()
        su['basmala'] = True
        stripped += 1
    else:
        su['basmala'] = False
print('basmala stripped from', stripped, 'surahs (expected 112)')

# ---------- pages ----------
pages = {}
for (s, a) in order:
    page, juz, hizbQuarter = pagemap[(s, a)]
    hizb = (hizbQuarter + 3) // 4
    pages.setdefault(page, {'n': page, 'juz': juz, 'h': hizb, 'ayahs': []})
    pages[page]['ayahs'].append({'s': s, 'a': a, 't': tanz[(s, a)]})
assert len(pages) == 604, len(pages)

# surah start pages
start_page = {}
for (s, a) in order:
    if a == 1:
        start_page[s] = pagemap[(s, a)][0]
for su in surahs:
    su['page'] = start_page[su['n']]

# surahs that begin on each page (for the reader's header band)
for p in pages.values():
    seen = []
    for ay in p['ayahs']:
        if ay['a'] == 1:
            seen.append(ay['s'])
    p['surahs'] = seen

meta = {
    'text': 'Tanzil.net — Uthmani text with pause marks (quranType=uthmani, marks=true, sajdah=true, rub=true)',
    'textUrl': 'https://tanzil.net/download/',
    'pageMap': 'api.alquran.cloud v1 /quran/quran-uthmani — Madani mushaf pagination (604 pages)',
    'pageMapUrl': 'https://alquran.cloud/api',
    'ayahCount': 6236,
    'pageCount': 604,
    'generated': datetime.date.today().isoformat(),
}

quran = {
    'meta': meta,
    'surahs': [{'n': s['n'], 'name': s['name'], 'tname': s['tname'], 'ename': s['ename'],
                'type': s['type'], 'ayahs': s['ayahs'], 'page': s['page'], 'basmala': s['basmala']} for s in surahs],
    'pages': [pages[i] for i in sorted(pages)],
}
with open(os.path.join(OUT, 'quran.json'), 'w', encoding='utf-8') as f:
    json.dump(quran, f, ensure_ascii=False, separators=(',', ':'))
print('quran.json bytes', os.path.getsize(os.path.join(OUT, 'quran.json')))

# ---------- adhkar: azkar-db (Hisn al-Muslim morning/evening, with counts + refs) ----------
db = json.load(open(os.path.join(SRC, 'azkar.json'), encoding='utf-8'))
cols = [c['name'] for c in db['columns']]
rows = [dict(zip(cols, r)) for r in db['rows']]

REF_MAP = {
    'مسلم': 'رواه مسلم',
    'البخاري': 'رواه البخاري',
    'أبو داود': 'رواه أبو داود',
    'الترمذي': 'رواه الترمذي',
    'أحمد': 'رواه أحمد',
    'ابن ماجة': 'رواه ابن ماجه',
    'أبن السني': 'رواه ابن السني في عمل اليوم والليلة',
    'ابن السني': 'رواه ابن السني في عمل اليوم والليلة',
    'الطبراني': 'رواه الطبراني',
    'آية الكرسى - سورة البقرة 255': 'البقرة: ٢٥٥',
    'سورة الإخلاص': 'سورة الإخلاص',
    'سورة الفلق': 'سورة الفلق',
    'سورة الناس': 'سورة الناس',
    'سورة البقرة 285 - 286': 'البقرة: ٢٨٥–٢٨٦',
}

FIXUPS = [
    ('وَأَنَّ ُ مُحَمّـداً', 'وَأَنَّ مُحَمَّداً'),
    ('أبن السني', 'ابن السني'),
    (' وَأَنَّ ُ ', ' وَأَنَّ '),
]

NOTE_HASBI = ('أخرجه أبو داود (٥٠٨١) وابن السني في عمل اليوم والليلة (٧١). '
              'اختلف أهل العلم في ثبوته: ضعّفه الألباني (السلسلة الضعيفة ٥٢٨٦) وابن باز، '
              'وقال الأرناؤوط: رجاله ثقات وهو موقوف وفي متنه زيادة منكرة. '
              'من أتى به احتسابًا فلا حرج، ومن تركه احتياطًا فله ذلك.')
NOTE_SALAT = ('خرّجه الطبراني بإسنادين، أحدهما جيد — كما في حصن المسلم.')


def clean(text):
    t = text.replace('\r\n', '\n')
    for a, b in FIXUPS:
        t = t.replace(a, b)
    t = re.sub(r'[ \t]+\n', '\n', t)
    t = re.sub(r'\n{3,}', '\n\n', t)
    return t.strip()


def build(cat_name, ident, title, subtitle, accent):
    items = []
    i = 0
    for r in rows:
        if r['category'] != cat_name:
            continue
        i += 1
        text = clean(r['zekr'])
        ref = (r['reference'] or '').strip()
        ref = REF_MAP.get(ref, ('رواه ' + ref) if ref and not ref.startswith(('رواه', 'سورة', 'البقرة')) else ref)
        note = None
        if 'حَسْبِـيَ اللّهُ' in text or 'حسبي الله' in text:
            note = NOTE_HASBI
        if 'اللَّهُمَّ صَلِّ وَسَلِّمْ وَبَارِكْ' in text:
            note = NOTE_SALAT
        items.append({'id': '%s-%d' % (ident, i), 'text': text, 'count': int(r['count'] or 1),
                      'reference': ref, 'note': note})
    print(cat_name, len(items), 'items')
    return {'id': ident, 'title': title, 'subtitle': subtitle, 'accent': accent, 'items': items}


adhkar = {'meta': {'book': 'حصن المسلم من أذكار الكتاب والسنة — سعيد بن علي بن وهف القحطاني',
                   'dataSource': 'azkar-db (osamayy) — أذكار الصباح والمساء',
                   'generated': datetime.date.today().isoformat()},
          'categories': [
              build('أذكار الصباح', 'morning', 'أذكار الصباح', 'من حصن المسلم', 'dawn'),
              build('أذكار المساء', 'evening', 'أذكار المساء', 'من حصن المسلم', 'dusk'),
          ]}
with open(os.path.join(OUT, 'adhkar.json'), 'w', encoding='utf-8') as f:
    json.dump(adhkar, f, ensure_ascii=False, indent=1)
print('adhkar.json bytes', os.path.getsize(os.path.join(OUT, 'adhkar.json')))

# ---------- verification summary ----------
total = sum(len(c['items']) for c in adhkar['categories'])
print('total adhkar items', total)
print('sample morning item 1:', adhkar['categories'][0]['items'][0]['text'][:80])
print('page 2 first ayah:', quran['pages'][1]['ayahs'][0])
print('page 604 ayah count:', len(quran['pages'][603]['ayahs']))
