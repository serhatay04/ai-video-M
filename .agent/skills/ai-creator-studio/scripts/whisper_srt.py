#!/usr/bin/env python3
"""Generate timestamped .srt subtitles from audio/video files using faster-whisper."""

from __future__ import annotations

import argparse
from pathlib import Path
import sys


def format_srt_timestamp(seconds: float) -> str:
    ms_total = max(0, int(round(seconds * 1000)))
    hours, rem = divmod(ms_total, 3_600_000)
    minutes, rem = divmod(rem, 60_000)
    secs, ms = divmod(rem, 1_000)
    return f"{hours:02d}:{minutes:02d}:{secs:02d},{ms:03d}"


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Extract timestamped .srt subtitles locally with faster-whisper."
    )
    parser.add_argument("input", help="Input audio or video file (.mp4, .mp3, .wav, .m4a, ...)")
    parser.add_argument("-o", "--output", help="Output .srt path (defaults to <input>.srt)")
    parser.add_argument("--model", default="base", help="Whisper model size (tiny, base, small, medium, large-v3)")
    parser.add_argument("--language", default=None, help="ISO language code (e.g. tr, en). Auto-detects if omitted.")
    parser.add_argument("--device", default="cpu", help="Compute device (cpu or cuda)")
    parser.add_argument("--compute-type", default="int8", help="Quantization type (int8 recommended on CPU)")
    args = parser.parse_args()

    src = Path(args.input).expanduser().resolve()
    if not src.exists():
        print(f"error: input file not found: {src}", file=sys.stderr)
        return 1

    out_path = Path(args.output).expanduser().resolve() if args.output else src.with_suffix(".srt")
    out_path.parent.mkdir(parents=True, exist_ok=True)

    try:
        from faster_whisper import WhisperModel
    except ImportError:
        print(
            "error: faster-whisper is not installed. Run: pip install faster-whisper",
            file=sys.stderr,
        )
        return 1

    model = WhisperModel(args.model, device=args.device, compute_type=args.compute_type)
    segments, info = model.transcribe(str(src), language=args.language, vad_filter=True)

    lines: list[str] = []
    count = 0
    for idx, seg in enumerate(segments, start=1):
        text = seg.text.strip()
        if not text:
            continue
        count += 1
        start_ts = format_srt_timestamp(seg.start)
        end_ts = format_srt_timestamp(seg.end)
        lines.append(f"{count}\n{start_ts} --> {end_ts}\n{text}\n")

    out_path.write_text("\n".join(lines), encoding="utf-8")
    print(
        f"ok: wrote {count} subtitle segments to {out_path} "
        f"(language={info.language}, prob={info.language_probability:.2f})"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
