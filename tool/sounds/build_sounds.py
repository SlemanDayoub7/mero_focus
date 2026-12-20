"""Build the bundled ambience loops.

Sources are CC0 / public-domain / CC BY(-SA) recordings from Wikimedia Commons.
Each is decoded, high-passed, loudness-normalised, folded into a seamless loop
and re-encoded to MP3 (the most compatible format for Android MediaPlayer).

Run from the repo root:  python tool/sounds/build_sounds.py
"""

from __future__ import annotations

import io
import json
import math
import os
import sys
import time
import urllib.parse
import urllib.request
from pathlib import Path

import av
import numpy as np
from scipy import signal

ROOT = Path(__file__).resolve().parents[2]
OUT_DIR = ROOT / "assets" / "sounds"
CACHE = Path(os.environ.get("TEMP", "/tmp")) / "mero_sounds"
RATE = 44100
UA = {"User-Agent": "MeroFocus/1.0 (ambience asset build; dev contact)"}

SOURCES = [
    {
        "id": "rain",
        "title": "Calm rain",
        "page": "https://commons.wikimedia.org/wiki/File:Calm_rain.wav",
        "url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/c/cf/Calm_rain.wav/Calm_rain.wav.mp3",
        "artist": "Zuvji",
        "license": "CC BY-SA 4.0",
        "license_url": "https://creativecommons.org/licenses/by-sa/4.0",
        "start": 12.0,
        "seconds": 240.0,
    },
    {
        "id": "sea",
        "title": "Lake Okeechobee Surf in April 2016",
        "page": "https://commons.wikimedia.org/wiki/File:Lake_Okeechobee_Surf_in_April_2016.ogg",
        "url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/b/b0/Lake_Okeechobee_Surf_in_April_2016.ogg/Lake_Okeechobee_Surf_in_April_2016.ogg.mp3",
        "artist": "Andrew Migneault",
        "license": "CC BY-SA 4.0",
        "license_url": "https://creativecommons.org/licenses/by-sa/4.0",
        "start": 8.0,
        "seconds": 240.0,
    },
    {
        "id": "forest",
        "title": "Forest lawn creek",
        "page": "https://commons.wikimedia.org/wiki/File:Forest_lawn_creek.ogg",
        "url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/9/9e/Forest_lawn_creek.ogg/Forest_lawn_creek.ogg.mp3",
        "artist": "Dsw4",
        "license": "Public domain",
        "license_url": "",
        "start": 6.0,
        "seconds": 240.0,
    },
    {
        "id": "birds",
        "title": "Birds chirping in a garden",
        "page": "https://commons.wikimedia.org/wiki/File:Birds_chirping_in_a_garden.ogg",
        "url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/2/2f/Birds_chirping_in_a_garden.ogg/Birds_chirping_in_a_garden.ogg.mp3",
        "artist": "Akum20",
        "license": "CC0 1.0",
        "license_url": "https://creativecommons.org/publicdomain/zero/1.0/",
        "start": 4.0,
        "seconds": 195.0,
    },
    {
        "id": "cafe",
        "title": "Cafe ambiance",
        "page": "https://commons.wikimedia.org/wiki/File:Cafe_ambiance.ogg",
        "url": "https://upload.wikimedia.org/wikipedia/commons/transcoded/5/54/Cafe_ambiance.ogg/Cafe_ambiance.ogg.mp3",
        "artist": "Marble Toast",
        "license": "CC0 1.0",
        "license_url": "https://creativecommons.org/publicdomain/zero/1.0/",
        "start": 40.0,
        "seconds": 300.0,
    },
]

SYNTH = [
    # id, exponent of the power spectrum, seconds
    ("white_noise", 0.0, 150.0),
    ("pink_noise", 1.0, 150.0),
    ("brown_noise", 2.0, 150.0),
]


def download(url: str, dest: Path) -> Path:
    if dest.exists() and dest.stat().st_size > 10_000:
        return dest
    dest.parent.mkdir(parents=True, exist_ok=True)
    part = dest.with_suffix(dest.suffix + ".part")
    for attempt in range(4):
        try:
            req = urllib.request.Request(url, headers=UA)
            with urllib.request.urlopen(req, timeout=180) as src, part.open("wb") as out:
                while True:
                    chunk = src.read(1 << 20)
                    if not chunk:
                        break
                    out.write(chunk)
            part.replace(dest)
            return dest
        except Exception as error:  # noqa: BLE001 - retry transient CDN failures
            print(f"   download attempt {attempt + 1} failed: {error}", flush=True)
            time.sleep(3)
    raise RuntimeError(f"could not download {url}")


def decode(path: Path, max_seconds: float | None = None) -> np.ndarray:
    chunks: list[np.ndarray] = []
    wanted = int(max_seconds * RATE) if max_seconds else None
    collected = 0
    with av.open(str(path)) as container:
        stream = container.streams.audio[0]
        resampler = av.AudioResampler(format="fltp", layout="stereo", rate=RATE)
        for frame in container.decode(stream):
            for out in resampler.resample(frame):
                block = out.to_ndarray().astype(np.float32)
                chunks.append(block)
                collected += block.shape[1]
            if wanted and collected >= wanted:
                break
        if not wanted or collected < wanted:
            for out in resampler.resample(None):
                chunks.append(out.to_ndarray().astype(np.float32))
    if not chunks:
        raise RuntimeError(f"no audio in {path}")
    return np.concatenate(chunks, axis=1)


def high_pass(x: np.ndarray) -> np.ndarray:
    sos = signal.butter(2, 32, btype="highpass", fs=RATE, output="sos")
    return signal.sosfilt(sos, x, axis=1).astype(np.float32)


def fold_loop(x: np.ndarray, seconds: float, fade: float = 1.6) -> np.ndarray:
    n = int(seconds * RATE)
    f = int(fade * RATE)
    if x.shape[1] < n + f:
        n = max(int(1.0 * RATE), x.shape[1] - f)
    head = x[:, :n].copy()
    tail = x[:, n : n + f]
    if tail.shape[1] == f and f > 1:
        # Equal-power fold: the continuation after the loop point fades in
        # under the opening, so the loop has no click and no level dip.
        t = np.linspace(0.0, math.pi / 2, f, dtype=np.float32)
        fade_in = np.sin(t)[None, :]
        fade_out = np.cos(t)[None, :]
        head[:, :f] = head[:, :f] * fade_in + tail * fade_out
    return head


def normalise(x: np.ndarray, target_rms: float = 0.055) -> np.ndarray:
    """Even out the level, then gently squeeze peaks so nothing clips.

    Field recordings (rain drops, bird calls) have a very high crest factor.
    Without the compressor the rain track ends up ~6 dB quieter than the cafe
    simply because a few drops peak. Two short passes keep every ambience at
    the same perceived level without audible pumping.
    """
    from scipy.ndimage import uniform_filter1d

    x = x - x.mean(axis=1, keepdims=True)
    rms = math.sqrt(float(np.mean(x.astype(np.float64) ** 2)) + 1e-12)
    x = x * (target_rms / rms)

    win = max(8, int(0.02 * RATE))
    env = np.sqrt(uniform_filter1d(x * x, win, axis=1) + 1e-12)
    threshold = target_rms * 1.9
    gain = np.ones_like(env)
    over = env > threshold
    gain[over] = (threshold + (env[over] - threshold) / 3.5) / env[over]
    gain = uniform_filter1d(gain, win * 5, axis=1)
    x = x * gain

    # Soft knee: squash the rare drop/call instead of turning the whole track
    # down for it, then bring the level back to the target.
    x = 0.8 * np.tanh(x / 0.8)
    rms = math.sqrt(float(np.mean(x.astype(np.float64) ** 2)) + 1e-12)
    x = x * (target_rms / rms)

    peak = float(np.max(np.abs(x)))
    if peak > 0.98:
        x = x * (0.98 / peak)
    return np.clip(x, -1.0, 1.0).astype(np.float32)


def encode_mp3(x: np.ndarray, dest: Path) -> None:
    # Ambience has no stereo image worth spending megabytes on: fold the mix
    # to mono and encode at 64 kbps, roughly a quarter of the old 128 kbps
    # stereo footprint, while staying a plain MP3 for Android MediaPlayer.
    if x.ndim == 2 and x.shape[0] > 1:
        x = x.mean(axis=0, keepdims=True)
    layout = "mono"
    bit_rate = 64_000
    dest.parent.mkdir(parents=True, exist_ok=True)
    with av.open(str(dest), mode="w", format="mp3") as container:
        stream = container.add_stream("libmp3lame", rate=RATE)
        stream.layout = layout
        stream.bit_rate = bit_rate
        block = 1152  # libmp3lame's fixed frame size
        for start in range(0, x.shape[1], block):
            part = x[:, start : start + block]
            if part.shape[1] < 64:
                continue
            frame = av.AudioFrame.from_ndarray(
                np.ascontiguousarray(part), format="fltp", layout=layout
            )
            frame.sample_rate = RATE
            for packet in stream.encode(frame):
                container.mux(packet)
        for packet in stream.encode(None):
            container.mux(packet)


def synth(kind: str, exponent: float, seconds: float) -> np.ndarray:
    """Periodic noise: built in the frequency domain so the loop is exact."""
    n = int(seconds * RATE)
    rng = np.random.default_rng(20260101 + int(exponent * 100))
    freqs = np.fft.rfftfreq(n, 1.0 / RATE)
    freqs[0] = 1.0
    # 1/f**exponent, with a 28 Hz high-pass and a soft 16 kHz shelf so the
    # noise never turns into inaudible rumble or harsh hiss.
    mag = 1.0 / np.power(freqs, exponent / 2.0)
    mag *= freqs / np.sqrt(freqs**2 + 28.0**2)
    mag /= np.sqrt(1.0 + (freqs / 16000.0) ** 4)
    out = []
    for _ in range(2):
        phase = rng.uniform(0.0, 2.0 * math.pi, len(freqs))
        spec = mag * np.exp(1j * phase)
        spec[0] = 0.0
        out.append(np.fft.irfft(spec, n=n).astype(np.float32))
    return np.stack(out)


def probe(path: Path) -> str:
    with av.open(str(path)) as c:
        s = c.streams.audio[0]
        dur = float(s.duration * s.time_base) if s.duration else 0.0
        return f"{path.name:20s} {dur:6.1f}s {s.codec_context.name:10s} {path.stat().st_size/1e6:5.2f} MB"


def credits(entries: list[dict]) -> str:
    lines = [
        "# Ambient sound credits",
        "",
        "Bundled focus ambience. Files were trimmed, high-pass filtered, loudness",
        "normalised and folded into seamless loops; everything else is unchanged.",
        "Synthesised noise tracks are original works released with the app.",
        "",
        "| Sound | Source | Author | License |",
        "| --- | --- | --- | --- |",
    ]
    for e in entries:
        lines.append(
            f"| {e['file']} | [{e['title']}]({e['page']}) | {e['artist']} | {e['license']} |"
        )
    lines += [
        "",
        "CC BY-SA 4.0 recordings remain available under the same license at the",
        "source pages above. CC0 and public-domain recordings carry no conditions.",
        "",
        "The end-of-session chime (`timer_end.wav`) is part of the app.",
        "",
    ]
    return "\n".join(lines)


def main() -> int:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    CACHE.mkdir(parents=True, exist_ok=True)
    entries: list[dict] = []

    for s in SOURCES:
        src = CACHE / f"{s['id']}.mp3"
        print(f"• {s['id']}: downloading…", flush=True)
        download(s["url"], src)
        start = int(s["start"] * RATE)
        x = decode(src, max_seconds=s["start"] + s["seconds"] + 4.0)
        x = x[:, start:]
        x = high_pass(x)
        x = fold_loop(x, s["seconds"])
        # Ambience is bundled in mono; fold before normalising so the level
        # targets the mono track directly instead of losing 3 dB on downmix.
        x = x.mean(axis=0, keepdims=True)
        x = normalise(x)
        dest = OUT_DIR / f"{s['id']}.mp3"
        encode_mp3(x, dest)
        entries.append(
            {
                "file": dest.name,
                "title": s["title"],
                "page": s["page"],
                "artist": s["artist"],
                "license": s["license"],
            }
        )
        print("   ", probe(dest), flush=True)
        time.sleep(1)

    for sid, exponent, seconds in SYNTH:
        print(f"• {sid}: synthesising…", flush=True)
        x = synth(sid, exponent, seconds)
        x = x.mean(axis=0, keepdims=True)
        x = normalise(x, 0.05)
        dest = OUT_DIR / f"{sid}.mp3"
        encode_mp3(x, dest)
        print("   ", probe(dest), flush=True)

    (OUT_DIR / "CREDITS.md").write_text(credits(entries), encoding="utf-8")
    print("\nWrote", OUT_DIR / "CREDITS.md")
    return 0


if __name__ == "__main__":
    sys.exit(main())
