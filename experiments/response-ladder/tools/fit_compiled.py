#!/usr/bin/env python3
"""Exact finite v1 grammar audit. Local lesson costs are not game regret."""
import argparse
from collections import Counter, defaultdict
from fractions import Fraction
import hashlib
from itertools import permutations
import json
import math
from pathlib import Path
import time


def digest(path):
    return hashlib.sha256(Path(path).read_bytes()).hexdigest()


def atomic(path, value):
    tmp = path.with_suffix(path.suffix + '.tmp')
    tmp.write_text(json.dumps(value, sort_keys=True, indent=2) + '\n')
    tmp.replace(path)


def read_rows(directory):
    rows, statuses, sources = [], Counter(), {}
    identities, seen, splits = set(), set(), defaultdict(set)
    for path in sorted((directory / 'lessons').glob('*.json')):
        item = json.loads(path.read_text())
        response = item.get('response', item)
        status = response.get('status', 'missing-status')
        if item.get('status', status) != status:
            raise ValueError('outer and nested lesson status disagree')
        if item['id'] in seen or item['split'] not in ('train', 'development'):
            raise ValueError('duplicate lesson or unknown split')
        seen.add(item['id'])
        splits[str(item['group'])].add(item['split'])
        statuses[status] += 1
        sources[str(path.relative_to(directory))] = digest(path)
        if status != 'complete':
            continue
        if response.get('schema') != 'compiled-teacher-v1' or response.get('target') != 'compatible-root-reset-v1':
            raise ValueError('unrecognized teacher contract')
        identities.add((response['revision'], response['field_revision']))
        if any(response['request'].get(k) != v for k, v in item['request'].items()):
            raise ValueError('teacher response belongs to a different request')
        values = response['action_counts']
        if isinstance(values, dict):
            values = [(int(a), n) for a, n in values.items()]
        if any(type(a) is not int or type(n) is not int or not 0 <= a < 28 for a, n in values):
            raise ValueError('action/count must be exact bounded integers')
        counts = dict(values)
        if len(counts) != len(values):
            raise ValueError('duplicate root action')
        mass = response['mass']
        actions = response['clause_actions']
        if type(mass) is not int or mass <= 0 or not counts or len(actions) != 14:
            raise ValueError('invalid complete lesson ' + str(path))
        if any(n < 0 or n > mass for n in counts.values()):
            raise ValueError('invalid sampled count')
        if any(a is not None and a not in counts for a in actions):
            raise ValueError('illegal clause answer')
        best = max(counts.values())
        if response['denominator'] != mass or response['bundle']['mass'] != mass or response['maxcount'] != best:
            raise ValueError('inconsistent exact lesson mass or maximum')
        if response['canonical_action'] != min(a for a, n in counts.items() if n == best):
            raise ValueError('noncanonical teacher best action')
        expected_costs = [{'action': a, 'numerator': best - counts[a], 'denominator': mass} for a in sorted(counts)]
        if sorted(response['costs'], key=lambda cost: cost['action']) != expected_costs:
            raise ValueError('teacher costs disagree with action values')
        rows.append(dict(id=item['id'], group=str(item['group']), split=item['split'],
                         mass=mass, costs={a: best - n for a, n in counts.items()},
                         actions=tuple(actions), fallback=min(counts),
                         request=item['request']))
    if not rows:
        raise ValueError('no complete lessons')
    if len(identities) != 1:
        raise ValueError('mixed teacher targets or compiled fields')
    if any(len(s) != 1 for s in splits.values()):
        raise ValueError('source group crossed splits')
    return rows, statuses, sources


def weights(rows):
    sizes = Counter(r['group'] for r in rows)
    if not sizes:
        return [], 1
    denominator = math.lcm(*(r['mass'] * sizes[r['group']] for r in rows))
    weighted = [(r, denominator // (r['mass'] * sizes[r['group']])) for r in rows]
    return weighted, denominator * len(sizes)


def choose(row, clauses):
    for c in clauses:
        action = row['actions'][c]
        if action is not None:
            return action
    return row['fallback']


def score(weighted, clauses):
    return sum(w * row['costs'][choose(row, clauses)] for row, w in weighted)


def rational(n, d):
    f = Fraction(n, d)
    return {'numerator': f.numerator, 'denominator': f.denominator,
            'decimal': float(f)}


def signature_audit(rows):
    weighted, denominator = weights(rows)
    groups = defaultdict(list)
    for row, weight in weighted:
        groups[row['actions'] + (row['fallback'],)].append((row, weight))
    loss, positive, witnesses = 0, 0, []
    for signature, members in groups.items():
        choices = sorted({a for a in signature if a is not None})
        costs = {a: sum(w * row['costs'][a] for row, w in members) for a in choices}
        best = min(costs.values())
        loss += best
        positive += best > 0
        if best and len(witnesses) < 20:
            witnesses.append({'ids': [r['id'] for r, _ in members],
                              'actions': list(signature),
                              'lower': rational(best, denominator)})
    return {'signature_groups': len(groups), 'positive_groups': positive,
            'optimistic_empirical_loss_lower': rational(loss, denominator),
            'witnesses': witnesses,
            'scope': 'Finite local costs, independently selectable action per signature; not game regret.'}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('campaign', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    started = time.monotonic()
    rows, statuses, sources = read_rows(args.campaign)
    train = [r for r in rows if r['split'] == 'train']
    dev = [r for r in rows if r['split'] == 'development']
    if not train or not dev:
        raise ValueError('both training and development complete labels are required')
    tw, td = weights(train)
    dw, dd = weights(dev)
    candidates = []
    for length in range(4):
        for clauses in permutations(range(14), length):
            candidates.append((score(tw, clauses), length, clauses))
    assert len(candidates) == 2381
    candidates.sort()
    # Model selection uses training only. Development is a diagnostic here;
    # eventual promotion must use saved-program complete-policy evaluation.
    best = candidates[0]
    by_length = [min(c for c in candidates if c[1] == length) for length in range(4)]
    selected = list(dict.fromkeys([c[2] for c in candidates[:8]] + [c[2] for c in by_length]))
    args.output.mkdir(parents=True, exist_ok=False)
    actor = {'schema': 'scheme-relational-actor-v1', 'clauses': list(best[2])}
    atomic(args.output / 'actor.json', actor)
    def report(clauses):
        return {'clauses': list(clauses), 'train_local_cost': rational(score(tw, clauses), td),
                'development_local_cost': rational(score(dw, clauses), dd)}
    result = {'schema': 'compiled-v1-exhaustive-audit-v1', 'programs': len(candidates),
              'source_statuses': dict(statuses), 'source_lesson_hashes': sources,
              'campaign_authority_hashes': {name: digest(args.campaign / name) for name in ['manifest.json', 'requests.jsonl', 'teacher-config.json']},
              'fitter_sha256': digest(__file__), 'rows': {'train': len(train), 'development': len(dev)},
              'groups': {name: len({r['group'] for r in rs}) for name, rs in [('train', train), ('development', dev)]},
              'consequential_rows': {name: sum(max(r['costs'].values()) > 0 for r in rs) for name, rs in [('train', train), ('development', dev)]},
              'selected': report(best[2]), 'empty_control': report(()),
              'candidates': [report(c) for c in selected],
              'train_signature_audit': signature_audit(train),
              'development_signature_audit': signature_audit(dev),
              'elapsed_seconds': time.monotonic() - started,
              'selection': 'Exact minimum training local cost, then fewer clauses, then canonical order; development never selects.',
              'scope': 'Calibration of finite local teacher costs; no full-policy or H2H claim. Incomplete labels are reported as censored.'}
    atomic(args.output / 'audit.json', result)
    print(json.dumps({k: result[k] for k in ['programs', 'rows', 'groups', 'consequential_rows', 'selected', 'empty_control', 'elapsed_seconds']}, indent=2))


if __name__ == '__main__':
    main()
