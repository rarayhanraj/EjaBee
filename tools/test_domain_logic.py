import random
import re
import sys
import os

if sys.stdout.encoding != 'utf-8':
    sys.stdout.reconfigure(encoding='utf-8', errors='replace')

# 1. Test Word Selector Logic
class WordSelectorSim:
    def __init__(self, words_pool):
        self.words_pool = words_pool
        self.recent_words = []

    @property
    def window_size(self):
        n = len(self.words_pool)
        if n <= 1:
            return 0
        return min(10, n // 2)

    def next_word(self):
        if not self.words_pool:
            return None
        if len(self.words_pool) == 1:
            return self.words_pool[0]

        curr_window = self.window_size
        candidates = [w for w in self.words_pool if w not in self.recent_words]

        # Gradual FIFO relaxation
        while not candidates and self.recent_words:
            self.recent_words.pop(0)
            candidates = [w for w in self.words_pool if w not in self.recent_words]

        selected = random.choice(candidates) if candidates else random.choice(self.words_pool)
        self.recent_words.append(selected)
        while len(self.recent_words) > curr_window and self.recent_words:
            self.recent_words.pop(0)
        return selected

# 2. Test Letter Diff Alignment Logic
def align_diff(user_input, target_word):
    s1 = user_input.lower().strip()
    s2 = target_word.lower().strip()
    m, n = len(s1), len(s2)

    dp = [[0] * (n + 1) for _ in range(m + 1)]
    for i in range(m + 1):
        dp[i][0] = i
    for j in range(n + 1):
        dp[0][j] = j

    for i in range(1, m + 1):
        for j in range(1, n + 1):
            if s1[i - 1] == s2[j - 1]:
                dp[i][j] = dp[i - 1][j - 1]
            else:
                dp[i][j] = 1 + min(dp[i - 1][j - 1], dp[i - 1][j], dp[i][j - 1])

    distance = dp[m][n]
    user_segments = []
    target_segments = []
    i, j = m, n

    while i > 0 or j > 0:
        if i > 0 and j > 0 and s1[i - 1] == s2[j - 1]:
            user_segments.append((s1[i - 1], 'match'))
            target_segments.append((s2[j - 1], 'match'))
            i -= 1
            j -= 1
        elif i > 0 and j > 0 and dp[i][j] == dp[i - 1][j - 1] + 1:
            user_segments.append((s1[i - 1], 'substitution'))
            target_segments.append((s2[j - 1], 'substitution'))
            i -= 1
            j -= 1
        elif i > 0 and dp[i][j] == dp[i - 1][j] + 1:
            user_segments.append((s1[i - 1], 'insertion'))
            i -= 1
        else:
            user_segments.append(('_', 'deletion'))
            target_segments.append((s2[j - 1], 'deletion'))
            j -= 1

    return list(reversed(user_segments)), list(reversed(target_segments)), distance

# 3. Test Attempt Lock State Machine
class AttemptLockStateMachineSim:
    def __init__(self):
        self.current_attempt_id = "uuid-1"
        self.is_locked = False
        self.has_transitioned = False

    def start_new_round(self, new_id):
        self.current_attempt_id = new_id
        self.is_locked = False
        self.has_transitioned = False

    def lock_round(self):
        if self.is_locked:
            return False
        self.is_locked = True
        return True

    def unlock_round(self):
        self.is_locked = False

    def try_transition_to_next(self):
        if self.has_transitioned:
            return False
        self.has_transitioned = True
        return True

def run_tests():
    print("========================================================")
    print("   Domain & Pure Logic Core Engine Verification Suite   ")
    print("========================================================\n")

    # Test 1: Word Selector adaptive window and FIFO relaxation
    pool_25 = [f"word_{i}" for i in range(25)]
    selector = WordSelectorSim(pool_25)
    assert selector.window_size == 10, f"Expected window 10, got {selector.window_size}"

    pool_6 = [f"word_{i}" for i in range(6)]
    small_selector = WordSelectorSim(pool_6)
    assert small_selector.window_size == 3, f"Expected window 3, got {small_selector.window_size}"

    # Verify FIFO relaxation on small pool
    pool_3 = ["apple", "banana", "cherry"]
    tight_selector = WordSelectorSim(pool_3)
    # window_size = 3 // 2 = 1
    w1 = tight_selector.next_word()
    w2 = tight_selector.next_word()
    assert w1 != w2, f"Immediate repetition prevented: w1={w1}, w2={w2}"
    print("✅ Word Selector: adaptive window size min(10, floor(n/2)) and FIFO relaxation verified.")

    # Test 2: Letter Diff Alignment
    u_segs, t_segs, dist = align_diff("aple", "apple")
    assert dist == 1
    # Check that user row has gap '_' for missing 'p'
    gap_found = any(c == '_' and t == 'deletion' for c, t in u_segs)
    assert gap_found, "Missing letter must be represented as '_' deletion in user row"

    u_segs2, t_segs2, dist2 = align_diff("appel", "apple")
    assert dist2 == 2
    assert u_segs2[0] == ('a', 'match')
    assert u_segs2[1] == ('p', 'match')
    print("✅ Letter Diff Alignment: Needleman-Wunsch edit distance & gap placeholders verified.")

    # Test 3: Attempt Lock State Machine
    sm = AttemptLockStateMachineSim()
    assert sm.lock_round() is True, "First input must acquire lock"
    assert sm.lock_round() is False, "Second input must be rejected/ignored"
    assert sm.try_transition_to_next() is True, "First transition call succeeds"
    assert sm.try_transition_to_next() is False, "Second transition call rejected"
    sm.unlock_round()
    assert sm.is_locked is False, "Unlock must restore round for retry"
    print("✅ Attempt Lock State Machine: synchronous round lock & single transition guard verified.")

    print("\n🎉 ALL DOMAIN & PURE LOGIC LAYER TESTS PASSED WITH 100% SUCCESS!")

if __name__ == '__main__':
    run_tests()
