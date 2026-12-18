#!/usr/bin/env python3
"""Download the on-device YAMNet audio classifier (Google, Apache-2.0) and its
521 labels into app/assets/models/. Free; ~4 MB. Safe to run repeatedly."""
import sys
import urllib.request
import zipfile
from pathlib import Path

URL = ("https://storage.googleapis.com/download.tensorflow.org/models/tflite/"
       "task_library/audio_classification/android/lite-model_yamnet_classification_tflite_1.tflite")
OUT = Path(__file__).resolve().parent.parent / "app/assets/models"
MODEL = OUT / "yamnet.tflite"
LABELS = OUT / "yamnet_labels.txt"


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    if not MODEL.exists() or MODEL.stat().st_size < 1_000_000:
        print("downloading", URL)
        urllib.request.urlretrieve(URL, MODEL)
    # TFLite "with metadata" files are also zip archives holding the label list.
    with zipfile.ZipFile(MODEL) as z:
        names = [n for n in z.namelist() if n.endswith(".txt")]
        if not names:
            print("no label file inside model", file=sys.stderr)
            return 1
        labels = z.read(names[0]).decode("utf-8").strip().splitlines()
    if len(labels) != 521:
        print(f"unexpected label count {len(labels)}", file=sys.stderr)
        return 1
    LABELS.write_text("\n".join(labels) + "\n", encoding="utf-8")
    print(f"ok: {MODEL.name} ({MODEL.stat().st_size // 1024} KB), {len(labels)} labels")
    return 0


if __name__ == "__main__":
    sys.exit(main())
