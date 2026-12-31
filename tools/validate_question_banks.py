"""Check chapter structure, answer indices and variant counts."""
import json
from pathlib import Path

root = Path(__file__).resolve().parents[1] / 'assets' / 'grade3_math'
total = 0
for path in sorted(root.glob('chapter_*.json')):
    pack = json.loads(path.read_text())
    ids = set()
    for question in pack['questions']:
        assert question['id'] not in ids, (path, question['id'])
        ids.add(question['id'])
        variants = [question, *question.get('alternates', [])]
        assert len(variants) == 6, (path, question['id'], 'variant count')
        for variant in variants:
            choices = variant['choices']
            assert len(choices) == len(set(choices)), (path, question['id'], choices)
            assert 0 <= variant['answer'] < len(choices), (path, question['id'], 'answer')
    interactive = pack.get('practiceItems', [])
    for item in interactive:
        assert len(item['variants']) == 6, (path, item['type'])
    count = len(pack['questions']) + len(interactive)
    assert count == 15, (path, count)
    total += count
    print(f'{path.name}: {count} core items')
print(f'{total} core items, {total * 5} alternatives')
