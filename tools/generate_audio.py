import asyncio
import json
import os
import edge_tts

VOICE = "en-US-AriaNeural"  # Clear, pleasant, native US English neural voice
WORDS_FILE = "assets/words.json"
OUTPUT_DIR = "assets/audio"

async def generate_word(semaphore, word, output_path):
    async with semaphore:
        if os.path.exists(output_path) and os.path.getsize(output_path) > 1000:
            return  # Already generated
        try:
            communicate = edge_tts.Communicate(word, VOICE)
            await communicate.save(output_path)
            print(f"Generated: {word}")
        except Exception as e:
            print(f"Error generating {word}: {e}")

async def main():
    os.makedirs(OUTPUT_DIR, exist_ok=True)
    with open(WORDS_FILE, "r", encoding="utf-8") as f:
        data = json.load(f)

    words = sorted(list(set(x["word"].strip().lower() for x in data)))
    print(f"Starting audio generation for {len(words)} words...")

    semaphore = asyncio.Semaphore(12)  # 12 concurrent requests
    tasks = []
    for word in words:
        filename = f"{word}.mp3"
        out_path = os.path.join(OUTPUT_DIR, filename)
        tasks.append(generate_word(semaphore, word, out_path))

    await asyncio.gather(*tasks)
    print("All audio files generated successfully!")

if __name__ == "__main__":
    asyncio.run(main())
