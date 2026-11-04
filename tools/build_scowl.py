import glob
import re
import os

def main():
    words = set()
    pattern = re.compile(r'^[a-z]{3,}$')

    cache_dir = os.path.join('tools', 'cache')
    for path in glob.glob(os.path.join(cache_dir, '*.txt')):
        print(f"Reading {path}...")
        with open(path, 'r', encoding='utf-8', errors='ignore') as f:
            for line in f:
                line = line.strip()
                if not line or line.startswith('#'):
                    continue
                if line.endswith("'s") or line.endswith("’s"):
                    continue
                clean = line.lower()
                if pattern.match(clean):
                    words.add(clean)

    sorted_words = sorted(list(words))
    out_path = os.path.join('assets', 'wordlist_scowl.txt')
    print(f"Total unique words: {len(sorted_words)}. Writing to {out_path}...")
    with open(out_path, 'w', encoding='utf-8') as f:
        for w in sorted_words:
            f.write(w + '\n')

    print("Done!")

if __name__ == '__main__':
    main()
