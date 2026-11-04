import csv

def test_cefr():
    cefr_map = {}
    with open('tools/cache/cefrj-vocabulary-profile-1.5.csv', 'r', encoding='utf-8') as f:
        r = csv.DictReader(f)
        for row in r:
            w = row['headword'].strip().lower()
            if w not in cefr_map:
                cefr_map[w] = row['CEFR']

    with open('tools/cache/octanove-vocabulary-profile-c1c2-1.0.csv', 'r', encoding='utf-8') as f:
        r = csv.DictReader(f)
        for row in r:
            w = row['headword'].strip().lower()
            if w not in cefr_map:
                cefr_map[w] = row['CEFR']

    test_words = ['apple', 'bottle', 'family', 'accident', 'challenge', 'freedom', 'catalyst', 'diligent', 'resilient', 'ubiquitous']
    for tw in test_words:
        print(f"{tw}: {cefr_map.get(tw, 'NOT FOUND')}")

if __name__ == '__main__':
    test_cefr()
