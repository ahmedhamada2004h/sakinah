# -*- coding: utf-8 -*-
"""Parse and sanity-check the generated project.pbxproj without Xcode."""
import os, re, sys, json

ROOT = '/workspace/sakinah'
PATH = os.path.join(ROOT, 'Sakinah.xcodeproj', 'project.pbxproj')

def tokenize(text):
    i, n = 0, len(text)
    tokens = []
    while i < n:
        c = text[i]
        if c in ' \t\r\n':
            i += 1
            continue
        if c == '/' and i + 1 < n and text[i+1] == '*':
            j = text.find('*/', i + 2)
            if j < 0:
                raise SyntaxError('unterminated block comment')
            i = j + 2
            continue
        if c == '/' and i + 1 < n and text[i+1] == '/':
            j = text.find('\n', i)
            i = n if j < 0 else j + 1
            continue
        if c in '{}()=;,':
            tokens.append((c, c))
            i += 1
            continue
        if c == '"':
            i += 1
            buf = []
            while i < n:
                ch = text[i]
                if ch == '\\':
                    nxt = text[i+1]
                    buf.append({'n': '\n', 't': '\t', '"': '"', '\\': '\\'}.get(nxt, nxt))
                    i += 2
                    continue
                if ch == '"':
                    i += 1
                    break
                buf.append(ch)
                i += 1
            tokens.append(('str', ''.join(buf)))
            continue
        j = i
        while j < n and text[j] not in ' \t\r\n{}()=;,"':
            if text[j] == '/' and j + 1 < n and text[j+1] in '*/':
                break
            j += 1
        tokens.append(('str', text[i:j]))
        i = j
    return tokens

class Parser:
    def __init__(self, tokens):
        self.t = tokens
        self.i = 0

    def peek(self):
        return self.t[self.i][0] if self.i < len(self.t) else None

    def next(self):
        tok = self.t[self.i]
        self.i += 1
        return tok

    def parse_value(self):
        kind, val = self.peek() and self.next()
        if kind == '{':
            return self.parse_dict_body()
        if kind == '(':
            return self.parse_array_body()
        if kind == 'str':
            return val
        raise SyntaxError('unexpected token %r' % (kind,))

    def parse_dict_body(self):
        d = {}
        while True:
            kind, val = self.next()
            if kind == '}':
                return d
            if kind != 'str':
                raise SyntaxError('expected key, got %r' % (kind,))
            key = val
            k2, v2 = self.next()
            if k2 != '=':
                raise SyntaxError('expected = after %s, got %r' % (key, k2))
            d[key] = self.parse_value()
            k3, _ = self.next()
            if k3 != ';':
                raise SyntaxError('expected ; after %s, got %r' % (key, k3))

    def parse_array_body(self):
        a = []
        while True:
            kind, val = self.next()
            if kind == ')':
                return a
            self.i -= 1
            a.append(self.parse_value())
            k, _ = self.next()
            if k not in (',', ')'):
                raise SyntaxError('expected , or ) got %r' % (k,))
            if k == ')':
                return a

def main():
    text = open(PATH, encoding='utf-8').read()
    tokens = tokenize(text)
    root = Parser(tokens).parse_value()
    objects = root['objects']
    problems = []
    uuids = set(objects.keys())
    hex24 = re.compile(r'^[0-9A-F]{24}$')

    def check_ref(value, where):
        if isinstance(value, str) and hex24.match(value) and value not in uuids:
            problems.append('%s -> missing object %s' % (where, value))

    for oid, obj in objects.items():
        if not hex24.match(oid):
            problems.append('bad object id %r' % oid)
        isa = obj.get('isa')
        for key, val in obj.items():
            if isinstance(val, str):
                check_ref(val, '%s.%s' % (oid, key))
            elif isinstance(val, list):
                for item in val:
                    check_ref(item, '%s.%s[]' % (oid, key))

    project = objects[root['rootObject']]
    if project.get('isa') != 'PBXProject':
        problems.append('rootObject is not a PBXProject')

    target_id = project['targets'][0]
    target = objects[target_id]
    if target.get('isa') != 'PBXNativeTarget':
        problems.append('target is not PBXNativeTarget')

    sources_phase = objects[target['buildPhases'][0]]
    resources_phase = objects[target['buildPhases'][2]]
    if sources_phase.get('isa') != 'PBXSourcesBuildPhase':
        problems.append('first build phase is not Sources')
    if resources_phase.get('isa') != 'PBXResourcesBuildPhase':
        problems.append('third build phase is not Resources')

    def phase_paths(phase):
        out = []
        for bid in phase.get('files', []):
            bf = objects[bid]
            ref = objects[bf['fileRef']]
            out.append(ref.get('path'))
        return out

    swift_on_disk = []
    for dirpath, _, filenames in os.walk(os.path.join(ROOT, 'Sakinah')):
        for f in filenames:
            if f.endswith('.swift'):
                swift_on_disk.append(f)
    in_sources = phase_paths(sources_phase)
    missing = [f for f in swift_on_disk if f not in in_sources]
    extra = [f for f in in_sources if f not in swift_on_disk]
    if missing:
        problems.append('swift files not in Sources phase: %s' % missing)
    if extra:
        problems.append('Sources phase lists files not on disk: %s' % extra)

    res_on_disk = sorted(os.listdir(os.path.join(ROOT, 'Sakinah', 'Resources')))
    in_res = phase_paths(resources_phase)
    for f in res_on_disk:
        if f not in in_res:
            problems.append('resource not in Resources phase: %s' % f)
    if 'Assets.xcassets' not in in_res:
        problems.append('Assets.xcassets not in Resources phase')

    # every fileRef path should exist on disk (relative to its group)
    def walk_group(gid, prefix, seen):
        if gid in seen:
            return
        seen.add(gid)
        group = objects[gid]
        base = group.get('path', '')
        new_prefix = os.path.join(prefix, base) if base else prefix
        for child in group.get('children', []):
            obj = objects[child]
            if obj.get('isa') == 'PBXGroup':
                walk_group(child, new_prefix, seen)
            elif obj.get('isa') == 'PBXFileReference':
                path = obj.get('path')
                if path and obj.get('sourceTree') == '<group>':
                    full = os.path.join(ROOT, new_prefix, path)
                    if not os.path.exists(full):
                        problems.append('file missing on disk: %s' % full)

    walk_group(project['mainGroup'], '', set())

    # build settings sanity
    target_cfg_list = objects[target['buildConfigurationList']]
    for cid in target_cfg_list['buildConfigurations']:
        cfg = objects[cid]['buildSettings']
        for key in ('PRODUCT_BUNDLE_IDENTIFIER', 'INFOPLIST_FILE', 'SWIFT_VERSION',
                    'IPHONEOS_DEPLOYMENT_TARGET', 'ASSETCATALOG_COMPILER_APPICON_NAME'):
            if key not in cfg and key != 'IPHONEOS_DEPLOYMENT_TARGET':
                problems.append('missing build setting %s in %s' % (key, cid))

    print('objects:', len(objects))
    print('sources in phase:', len(in_sources), '| swift on disk:', len(swift_on_disk))
    print('resources in phase:', len(in_res))
    print('problems:', len(problems))
    for p in problems:
        print('  -', p)
    return 1 if problems else 0

if __name__ == '__main__':
    sys.exit(main())
