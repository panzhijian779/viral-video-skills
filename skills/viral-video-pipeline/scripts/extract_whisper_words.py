"""Offline faster-whisper word-level timestamp extractor using FFmpeg PCM pipe."""

import argparse
import json
import subprocess
import sys
from pathlib import Path

import numpy as np
from faster_whisper import WhisperModel


def probe_duration(media_path: Path) -> float:
    out = subprocess.check_output(
        [
            "ffprobe",
            "-v",
            "error",
            "-show_entries",
            "format=duration",
            "-of",
            "default=nw=1:nk=1",
            str(media_path),
        ],
        text=True,
        encoding="utf-8",
    ).strip()
    return float(out)


def decode_audio_16k_mono(media_path: Path) -> np.ndarray:
    """Decode any video/audio file to 16kHz mono float32 PCM to bypass pyav container issues."""
    proc = subprocess.run(
        [
            "ffmpeg",
            "-v",
            "error",
            "-i",
            str(media_path),
            "-ac",
            "1",
            "-ar",
            "16000",
            "-f",
            "f32le",
            "pipe:1",
        ],
        capture_output=True,
        check=True,
    )
    return np.frombuffer(proc.stdout, dtype=np.float32)


def main() -> int:
    parser = argparse.ArgumentParser(description="Extract word-level Chinese ASR timestamps via FFmpeg PCM pipe.")
    parser.add_argument("--inputs", nargs="+", required=True, help="One or more .mp4/.wav files")
    parser.add_argument("--output", required=True, help="Output JSON file path")
    parser.add_argument("--model", default="small", help="faster-whisper model name/path (default: small)")
    parser.add_argument("--device", default="cpu", help="Inference device (cpu or cuda)")
    parser.add_argument("--compute-type", default="int8", help="CTranslate2 compute type")
    parser.add_argument("--language", default="zh", help="Target language code")
    parser.add_argument("--allow-download", action="store_true", help="Allow downloading model if not yet cached")
    args = parser.parse_args()

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    try:
        model = WhisperModel(
            args.model,
            device=args.device,
            compute_type=args.compute_type,
            local_files_only=not args.allow_download,
        )
    except Exception as exc:
        print(
            f"Failed to load Whisper model '{args.model}': {exc}\n"
            "Tip: pass --allow-download on first run on a new machine to cache the model.",
            file=sys.stderr,
        )
        return 1

    output_data: dict[str, dict] = {}
    for item in args.inputs:
        p = Path(item)
        if not p.is_file():
            raise FileNotFoundError(f"Input media not found: {p}")
        duration = probe_duration(p)
        audio = decode_audio_16k_mono(p)
        segments_iter, _ = model.transcribe(
            audio,
            language=args.language,
            word_timestamps=True,
            vad_filter=False,
        )
        segments_list = []
        full_parts = []
        for seg in segments_iter:
            txt = seg.text.strip()
            full_parts.append(txt)
            words = [
                {
                    "start": round(w.start, 3),
                    "end": round(w.end, 3),
                    "word": w.word,
                }
                for w in (seg.words or [])
            ]
            segments_list.append(
                {
                    "start": round(seg.start, 3),
                    "end": round(seg.end, 3),
                    "text": txt,
                    "words": words,
                }
            )
        output_data[p.name] = {
            "path": str(p),
            "duration": round(duration, 3),
            "full_text": "".join(full_parts),
            "segments": segments_list,
        }

    out_path = Path(args.output)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(json.dumps(output_data, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({"ok": True, "files": len(output_data), "output": str(out_path)}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
