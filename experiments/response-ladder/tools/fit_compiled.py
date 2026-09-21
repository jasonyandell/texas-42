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
        feature_schema = response.get('feature_schema', 'scheme-relational-actor-v1')
        clause_count = {'scheme-relational-actor-v1': 14, 'scheme-relational-actor-v2': 16}.get(feature_schema)
        expected_schema = 'compiled-teacher-v2' if clause_count == 16 else 'compiled-teacher-v1'
        if not clause_count or response.get('schema') != expected_schema or response.get('target') != 'compatible-root-reset-v1':
            raise ValueError('unrecognized teacher contract')
        identities.add((response['revision'], response['field_revision'], feature_schema, response['request'].get('n')))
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
        if type(mass) is not int or mass <= 0 or not counts or len(actions) != clause_count:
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
                         request=item['request'], feature_schema=feature_schema))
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


def fit_programs(rows):
    train = [r for r in rows if r['split'] == 'train']
    dev = [r for r in rows if r['split'] == 'development']
    if not train or not dev:
        raise ValueError('both training and development complete labels are required')
    tw, td = weights(train)
    dw, dd = weights(dev)
    candidates = []
    clause_count = len(train[0]['actions'])
    if clause_count not in (14, 16) or any(len(r['actions']) != clause_count for r in rows):
        raise ValueError('mixed or unsupported clause vocabulary')
    for length in range(4):
        for clauses in permutations(range(clause_count), length):
            candidates.append((score(tw, clauses), length, clauses))
    assert len(candidates) == sum(math.perm(clause_count, length) for length in range(4))
    candidates.sort()
    # Model selection uses training only. Development is a diagnostic here;
    # eventual promotion must use saved-program complete-policy evaluation.
    best = candidates[0]
    by_length = [min(c for c in candidates if c[1] == length) for length in range(4)]
    selected = list(dict.fromkeys([c[2] for c in candidates[:8]] + [c[2] for c in by_length]))
    actor = {'schema': train[0]['feature_schema'], 'clauses': list(best[2])}
    def report(clauses):
        return {'clauses': list(clauses), 'train_local_cost': rational(score(tw, clauses), td),
                'development_local_cost': rational(score(dw, clauses), dd)}
    result = {'programs': len(candidates), 'feature_schema': actor['schema'],
              'rows': {'train': len(train), 'development': len(dev)},
              'groups': {name: len({r['group'] for r in rs}) for name, rs in [('train', train), ('development', dev)]},
              'consequential_rows': {name: sum(max(r['costs'].values()) > 0 for r in rs) for name, rs in [('train', train), ('development', dev)]},
              'selected': report(best[2]), 'empty_control': report(()),
              'candidates': [report(c) for c in selected],
              'train_signature_audit': signature_audit(train),
              'development_signature_audit': signature_audit(dev)}
    return actor, result


def row_role(row):
    request = row['request']
    viewer = (request['seat'] + int(request['bidder'] % 2 == 0)) % 4
    return 'declaring' if viewer % 2 else 'defending'


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('campaign', type=Path)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--roles', action='store_true', help='fit declaring and defending actors independently')
    args = parser.parse_args()
    started = time.monotonic()
    rows, statuses, sources = read_rows(args.campaign)
    if args.roles:
        actor = {'schema': 'scheme-role-actors-v1'}
        result = {'roles': {}}
        for role in ('declaring', 'defending'):
            actor[role], result['roles'][role] = fit_programs([r for r in rows if row_role(r) == role])
        result['role_mean_cost'] = {}
        for split in ('train', 'development'):
            values = [r['selected'][split + '_local_cost'] for r in result['roles'].values()]
            mean = sum((Fraction(v['numerator'], v['denominator']) for v in values), Fraction()) / 2
            result['role_mean_cost'][split] = rational(mean.numerator, mean.denominator)
    else:
        actor, result = fit_programs(rows)
    result.update({'schema': 'compiled-exhaustive-audit-v2',
              'source_statuses': dict(statuses), 'source_lesson_hashes': sources,
              'campaign_authority_hashes': {name: digest(args.campaign / name) for name in ['manifest.json', 'requests.jsonl', 'teacher-config.json']},
              'fitter_sha256': digest(__file__), 'elapsed_seconds': time.monotonic() - started,
              'selection': 'Exact minimum training local cost within each selected role partition, then fewer clauses, then canonical order; development never selects.',
              'scope': 'Calibration of finite local teacher costs; no full-policy or H2H claim. Incomplete labels are reported as censored.'}
    )
    args.output.mkdir(parents=True, exist_ok=False)
    atomic(args.output / 'actor.json', actor)
    atomic(args.output / 'audit.json', result)
    keys = ['programs', 'rows', 'groups', 'consequential_rows', 'selected', 'empty_control', 'elapsed_seconds', 'role_mean_cost']
    print(json.dumps({'actor': actor, **{k: result[k] for k in keys if k in result}}, indent=2))


if __name__ == '__main__':
    main()
