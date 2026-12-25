#!/usr/bin/env python3
"""Generate script method arities from a pinned checkout of the official WIT."""
import argparse
import json
from pathlib import Path
import re

parser = argparse.ArgumentParser()
parser.add_argument('--wit', type=Path, required=True)
args = parser.parse_args()
main = (args.wit / 'main.wit').read_text(encoding='utf-8-sig')
world = main.split('world psys-world-v5 {', 1)[1].split('\n}', 1)[0]
def split_types(text):
    depth = 0
    start = 0
    parts = []
    for index, char in enumerate(text):
        if char in '<({': depth += 1
        elif char in '>)}': depth -= 1
        elif char == ',' and depth == 0:
            if text[start:index].strip(): parts.append(text[start:index].strip())
            start = index + 1
    if text[start:].strip(): parts.append(text[start:].strip())
    return parts


def type_expr(text):
    text = text.strip()
    if not text or text == '_': return None
    if '<' not in text: return text
    name, tail = text.split('<', 1)
    return {name: [type_expr(part) for part in split_types(tail.rsplit('>', 1)[0])]}


catalog = {}
schemas = {}
for package, name in re.findall(r'import astrobox:([^/;]+)/([^;]+);', world):
    if name == 'host':
        continue
    text = (args.wit / 'deps' / f'astrobox-{package}.wit').read_text()
    start = re.search(r'interface\s+' + re.escape(name) + r'\s*\{', text).end()
    depth, end = 1, start
    while depth:
        depth += (text[end] == '{') - (text[end] == '}')
        end += 1
    body = re.sub(r'//[^\n]*', '', text[start:end - 1])
    methods = {}
    for method, params in re.findall(r'([\w-]+):\s*(?:async\s+)?func\((.*?)\)', body, re.S):
        methods[method] = len(re.findall(r'[\w-]+\s*:', params))
    catalog[name] = methods
    types = {}
    for kind, typename, fields in re.findall(r'(record|variant|enum|flags)\s+([\w-]+)\s*\{([^{}]*)\}', body, re.S):
        if kind == 'record':
            types[typename] = {'record': {field.split(':', 1)[0].strip(): type_expr(field.split(':', 1)[1]) for field in split_types(fields)}}
        elif kind == 'variant':
            cases = {}
            for field in split_types(fields):
                match = re.fullmatch(r'([\w-]+)(?:\((.*)\))?', field, re.S)
                cases[match[1]] = type_expr(match[2] or '')
            types[typename] = {'variant': cases}
        else:
            types[typename] = {kind: split_types(fields)}
    signatures = {}
    for method, params, result in re.findall(r'([\w-]+):\s*(?:async\s+)?func\((.*?)\)\s*(?:->\s*([^;]+))?;', body, re.S):
        signatures[method] = {'params': [type_expr(param.split(':', 1)[1]) for param in split_types(params)], 'result': type_expr(result)}
    schemas[name] = {'types':types, 'methods':signatures}
destination = Path(__file__).resolve().parents[1] / 'assets/scripts/runtimes/host-catalog.json'
destination.write_text(json.dumps(catalog, indent=2, sort_keys=True) + '\n')
destination.with_name('host-types.json').write_text(json.dumps(schemas, indent=2, sort_keys=True) + '\n')
