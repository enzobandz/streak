#!/usr/bin/env python3
"""Tuckaway original audio, synthesised from scratch (no samples, no third-party audio).

    python3 AudioPipeline/synth.py            # writes App/Tuckaway/Resources/Audio/*
    python3 AudioPipeline/synth.py --check    # also prints a loudness/peak report

Techniques: modal synthesis (sums of damped partials) for material impacts, filtered noise
for fabric/paper, FM electric piano + soft pads for music, convolution with a synthetic
room impulse response for space. Every file is peak-limited and checked for clipping.
"""
import json, os, subprocess, sys
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve

SR = 44100
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
OUT = os.path.join(ROOT, "App/Tuckaway/Resources/Audio")
rng = np.random.default_rng(20261128)


def t(dur):
    return np.arange(int(SR * dur)) / SR


def env_ad(n, attack=0.002, decay=0.2):
    x = np.arange(n) / SR
    a = np.clip(x / max(attack, 1e-4), 0, 1)
    return a * np.exp(-np.maximum(x - attack, 0) / decay)


def modal(freqs, amps, decays, dur, attack=0.0015, detune=0.0):
    """Sum of exponentially decaying sinusoids (struck objects)."""
    x = t(dur)
    out = np.zeros_like(x)
    for f, a, d in zip(freqs, amps, decays):
        f = f * (1 + rng.uniform(-detune, detune))
        ph = rng.uniform(0, 2 * np.pi)
        out += a * np.sin(2 * np.pi * f * x + ph) * np.exp(-x / d)
    out *= np.clip(x / attack, 0, 1)
    return out


def noise(dur):
    return rng.standard_normal(int(SR * dur))


def band(x, lo, hi, order=2):
    sos = butter(order, [lo / (SR / 2), min(hi, SR / 2 - 100) / (SR / 2)], btype="band", output="sos")
    return sosfilt(sos, x)


def lowpass(x, f, order=2):
    return sosfilt(butter(order, f / (SR / 2), btype="low", output="sos"), x)


def highpass(x, f, order=2):
    return sosfilt(butter(order, f / (SR / 2), btype="high", output="sos"), x)


def room_ir(dur=1.2, decay=0.35, stereo=False, bright=6000):
    n = int(SR * dur)
    ch = []
    for _ in range(2 if stereo else 1):
        ir = rng.standard_normal(n) * np.exp(-np.arange(n) / SR / decay)
        ir = lowpass(ir, bright)
        ir[0] = 0
        ch.append(ir / np.sqrt(np.sum(ir ** 2)))
    return np.stack(ch) if stereo else ch[0]


def reverb(x, wet=0.18, ir=None):
    ir = room_ir() if ir is None else ir
    y = fftconvolve(x, ir)[: len(x) + len(ir) // 2]
    dry = np.pad(x, (0, len(y) - len(x)))
    return dry * (1 - wet) + y * wet


def mix(*parts):
    """Sum signals of different lengths (zero-padded)."""
    n = max(len(x) for x in parts)
    out = np.zeros(n)
    for x in parts:
        out[: len(x)] += x
    return out


def fade_out(x, ms=30):
    n = min(len(x), int(SR * ms / 1000))
    x = x.copy()
    x[-n:] *= np.linspace(1, 0, n) ** 2
    return x


def normalize(x, peak_db=-6.0):
    p = np.max(np.abs(x))
    return x if p == 0 else x / p * (10 ** (peak_db / 20))


# ------------------------------------------------------------------ materials
def material_hit(material, variant=0, soft=False):
    """Pick-up / placement sounds per material family. `soft` = landing in a container."""
    v = 1 + 0.06 * variant
    if material == "glass":
        base = 1850 * v
        s = modal([base, base * 2.32, base * 4.25, base * 6.1], [1, .55, .3, .15], [.35, .22, .12, .08], .9, detune=.01)
        s += 0.15 * band(noise(.9), 4000, 12000) * env_ad(int(SR * .9), .0005, .01)
    elif material == "metal":
        base = 620 * v
        s = modal([base, base * 1.48, base * 2.73, base * 3.9, base * 5.4], [1, .7, .45, .3, .15], [.45, .35, .25, .15, .1], 1.0, detune=.008)
        s += 0.1 * band(noise(1.0), 3000, 9000) * env_ad(int(SR * 1.0), .0005, .008)
    elif material == "plastic":
        base = 900 * v
        s = modal([base, base * 1.9, base * 3.1], [1, .4, .2], [.05, .03, .02], .25)
        s += 0.4 * band(noise(.25), 1500, 6000) * env_ad(int(SR * .25), .0005, .012)
    elif material == "wood":
        base = 330 * v
        s = modal([base, base * 2.1, base * 3.6], [1, .5, .25], [.09, .05, .03], .35)
        s += 0.35 * band(noise(.35), 600, 3000) * env_ad(int(SR * .35), .0005, .01)
    elif material == "ceramic":
        base = 1250 * v
        s = modal([base, base * 2.05, base * 3.4, base * 4.9], [1, .5, .3, .12], [.18, .12, .07, .05], .6, detune=.01)
        s += 0.2 * band(noise(.6), 2500, 8000) * env_ad(int(SR * .6), .0005, .006)
    elif material == "fabric":
        n = noise(.32)
        e = env_ad(len(n), .05, .09)
        s = band(n, 300, 2500) * e
    elif material == "paper":
        n = noise(.35)
        crackle = (rng.random(len(n)) < 0.02) * rng.standard_normal(len(n)) * 3
        s = band(n * 0.4 + crackle, 1500, 8000) * env_ad(len(n), .01, .1)
    elif material == "packaging":
        n = noise(.4)
        crackle = (rng.random(len(n)) < 0.05) * rng.standard_normal(len(n)) * 2.5
        s = band(n * 0.3 + crackle, 1200, 9000) * env_ad(len(n), .005, .14)
    elif material == "rubber":
        x = t(.28)
        f = 420 * v * (1 + 0.6 * np.exp(-x / .03))
        s = np.sin(2 * np.pi * np.cumsum(f) / SR) * env_ad(len(x), .004, .07)
    else:  # soft (food, natural, wax, soap, clay)
        x = t(.3)
        s = np.sin(2 * np.pi * 180 * v * x) * env_ad(len(x), .003, .05) + 0.3 * lowpass(noise(.3), 1200) * env_ad(len(x), .002, .03)
    if soft:
        s = lowpass(s, 3500) * 0.8
        # a woody "thup" of the container receiving it
        x = t(len(s) / SR)
        s += 0.35 * np.sin(2 * np.pi * 140 * x) * env_ad(len(x), .002, .05)
    return fade_out(reverb(s, .12))


def chime(notes, dur=1.6, spacing=0.0, bright=1.0, decay=.9):
    out = np.zeros(int(SR * (dur + spacing * len(notes))))
    for i, f in enumerate(notes):
        s = modal([f, f * 2.0, f * 3.01, f * 4.2], [1, .35 * bright, .18 * bright, .08 * bright], [decay, decay * .6, decay * .4, decay * .25], dur, attack=.003)
        start = int(SR * spacing * i)
        out[start:start + len(s)] += s
    return out


def midi(n):
    return 440 * 2 ** ((n - 69) / 12)


def whoosh(dur=.35, up=True):
    n = noise(dur)
    x = np.arange(len(n)) / len(n)
    out = np.zeros_like(n)
    # sweep a band through the noise in blocks
    blocks = 24
    for b in range(blocks):
        a, z = b * len(n) // blocks, (b + 1) * len(n) // blocks
        c = 500 + (3500 if up else -0) * (b / blocks) if up else 4000 - 3200 * (b / blocks)
        out[a:z] = band(n, c * .7, c * 1.4)[a:z]
    return out * np.sin(np.pi * x) ** 1.5


def sfx():
    S = {}
    for m in ["glass", "metal", "plastic", "wood", "ceramic", "fabric", "paper", "packaging", "rubber", "soft"]:
        for v in range(2):
            S[f"pick_{m}_{v + 1}"] = material_hit(m, v)
        S[f"place_{m}"] = material_hit(m, 1, soft=True)
    S["tray_in"] = reverb(modal([520, 1040], [1, .3], [.06, .03], .25) + .2 * band(noise(.25), 800, 3000) * env_ad(int(SR * .25), .001, .02), .1)
    S["tray_out"] = reverb(mix(whoosh(.3, True) * .6, chime([midi(84)], .4) * .3), .15)
    S["container_complete"] = reverb(mix(chime([midi(72), midi(76), midi(79), midi(84)], 1.4, .07, decay=.8) * .8, .15 * band(noise(1.7), 6000, 14000) * env_ad(int(SR * 1.7), .2, .4)), .25)
    S["container_arrive"] = reverb(mix(whoosh(.35, False) * .5, np.pad(material_hit("wood", 0, soft=True), (int(SR * .25), 0))[: int(SR * .9)] * .8), .15)
    x = t(.55)
    slide = band(noise(.55), 200, 1600) * (np.sin(np.pi * np.minimum(x / .45, 1)) ** 2)
    S["drawer_open"] = reverb(mix(slide * .7, np.pad(modal([210, 470], [1, .4], [.08, .05], .3), (int(SR * .42), 0))[: int(SR * .72)] * .9), .15)
    S["cabinet_open"] = reverb(mix(modal([180, 380, 760], [1, .4, .2], [.12, .08, .05], .5) * .8, band(noise(.5), 400, 2000) * env_ad(int(SR * .5), .03, .1) * .4), .2)
    S["box_open"] = reverb(material_hit("packaging", 0) * .9, .1)
    n = noise(.5)
    S["wipe"] = reverb(band(n, 1500, 7000) * (np.abs(np.sin(2 * np.pi * 6 * t(.5))) ** 2) * env_ad(len(n), .02, .3), .12)
    S["scrub"] = reverb(band(noise(.6), 800, 5000) * (np.abs(np.sin(2 * np.pi * 9 * t(.6))) ** 3) * env_ad(int(SR * .6), .02, .35), .12)
    S["sparkle"] = reverb(chime([midi(96), midi(100), midi(103)], .7, .045, bright=.4, decay=.35) * .6, .3)
    S["win"] = reverb(mix(chime([midi(n) for n in (67, 71, 74, 79, 83, 86)], 2.2, .11, decay=1.1) * .8, chime([midi(55), midi(62)], 2.4, 0, decay=1.5) * .35), .3)
    S["lose"] = reverb(chime([midi(n) for n in (72, 67, 64)], 1.4, .16, bright=.5, decay=.7) * .55, .3)
    S["tap"] = modal([1400, 2800], [1, .2], [.02, .01], .08)
    S["coin"] = reverb(chime([midi(88), midi(95)], .6, .06, decay=.35) * .7, .15)
    S["star"] = reverb(chime([midi(84), midi(91), midi(96)], .9, .07, bright=.6, decay=.5) * .7, .25)
    S["undo"] = reverb(whoosh(.28, False) * .7, .1)
    S["hint"] = reverb(chime([midi(79), midi(86), midi(91)], 1.0, .09, bright=.3, decay=.6) * .7, .35)
    x = t(.22)
    S["refuse"] = reverb(mix(np.sin(2 * np.pi * 220 * x) * env_ad(len(x), .004, .06), .5 * np.sin(2 * np.pi * 180 * x) * env_ad(len(x), .06, .06)), .1)
    S["magnet"] = reverb(mix(whoosh(.6, True) * .5, chime([midi(76), midi(83)], .8, .25, decay=.4) * .5), .25)
    x = t(.25)
    S["extra_slot"] = reverb(np.sin(2 * np.pi * (300 + 900 * x) * x) * env_ad(len(x), .003, .08) * .8, .15)
    S["level_up"] = reverb(chime([midi(n) for n in (72, 76, 79, 84, 88)], 1.8, .08, decay=.9) * .8, .3)
    return S


# ------------------------------------------------------------------ music
def epiano(f, dur, vel=1.0):
    x = t(dur)
    idx = 2.2 * vel * np.exp(-x / .5)
    mod = np.sin(2 * np.pi * f * x) * idx
    car = np.sin(2 * np.pi * f * x + mod) + 0.15 * np.sin(2 * np.pi * 2 * f * x)
    return car * env_ad(len(x), .004, 1.4) * vel


def pad(freqs, dur):
    x = t(dur)
    out = np.zeros_like(x)
    for f in freqs:
        for d in (-0.004, 0.0, 0.004):
            out += np.sin(2 * np.pi * f * (1 + d) * x + rng.uniform(0, 6))
    out = lowpass(out, 1800)
    a = np.minimum(1, x / 1.2) * np.minimum(1, (dur - x) / 1.2)
    return out * a / (len(freqs) * 3)


def song(progression, bpm, bars_per_chord, seed, melody_scale):
    """Gentle loop: pad + electric piano chords + soft bass + sparse melody. Loops seamlessly."""
    local = np.random.default_rng(seed)
    beat = 60 / bpm
    bar = 4 * beat
    total = len(progression) * bars_per_chord * bar
    n = int(SR * total)
    L = np.zeros(n + SR * 4)
    R = np.zeros(n + SR * 4)
    for ci, chord in enumerate(progression):
        start = ci * bars_per_chord * bar
        freqs = [midi(m) for m in chord]
        p = pad(freqs, bars_per_chord * bar + 1.0) * .5
        i0 = int(SR * start)
        L[i0:i0 + len(p)] += p
        R[i0:i0 + len(p)] += p
        for b in range(bars_per_chord):
            for k, beat_i in enumerate([0, 1.5, 2.5]):
                when = start + b * bar + beat_i * beat + local.uniform(0, .02)
                for j, m in enumerate(chord[1:] if k else chord):
                    s = epiano(midi(m), 2.4, vel=.32 if k else .42)
                    i = int(SR * (when + j * .012))
                    pan = .35 + .3 * (j / max(1, len(chord) - 1))
                    L[i:i + len(s)] += s * (1 - pan)
                    R[i:i + len(s)] += s * pan
            bass = epiano(midi(chord[0] - 12), bar, vel=.5)
            bass = lowpass(bass, 400)
            i = int(SR * (start + b * bar))
            L[i:i + len(bass)] += bass * .6
            R[i:i + len(bass)] += bass * .6
        # sparse melody
        for b in range(bars_per_chord):
            if local.random() < .7:
                for _ in range(local.integers(1, 4)):
                    when = start + b * bar + local.integers(0, 8) * beat / 2
                    m = int(local.choice(melody_scale))
                    s = epiano(midi(m), 1.6, vel=.22)
                    i = int(SR * when)
                    L[i:i + len(s)] += s * .45
                    R[i:i + len(s)] += s * .55
    # wrap the tail into the start for a seamless loop
    L[:SR * 4] += L[n:n + SR * 4]
    R[:SR * 4] += R[n:n + SR * 4]
    L, R = L[:n], R[:n]
    ir = room_ir(2.4, .8, stereo=True, bright=5000)
    Lw = fftconvolve(L, ir[0])[: n + len(ir[0])]
    Rw = fftconvolve(R, ir[1])[: n + len(ir[1])]
    Lw[: len(Lw) - n] += Lw[n:]
    Rw[: len(Rw) - n] += Rw[n:]
    L = L * .7 + Lw[:n] * .3
    R = R * .7 + Rw[:n] * .3
    st = np.stack([L, R], axis=1)
    return st / np.max(np.abs(st)) * 0.5


def music():
    C = [[60, 64, 67, 71], [57, 60, 64, 67], [53, 57, 60, 64], [55, 59, 62, 65]]          # Cmaj7 Am7 Fmaj7 G7
    D = [[62, 65, 69, 72], [58, 62, 65, 69], [55, 58, 62, 65], [57, 60, 64, 67]]          # Dm7 Bbmaj7 Gm7 Am7
    E = [[53, 57, 60, 64], [55, 59, 62, 65], [52, 55, 59, 62], [57, 60, 64, 67]]          # Fmaj7 G7 Em7 Am7
    return {
        "music_morning": song(C, 72, 2, 1, [72, 74, 76, 79, 81, 84]),
        "music_afternoon": song(D, 66, 2, 2, [74, 77, 79, 81, 84, 86]),
        "music_evening": song(E, 60, 2, 3, [72, 76, 77, 79, 83, 84]),
    }


def ambience():
    dur = 30.0
    n = int(SR * dur)
    rain = band(rng.standard_normal(n), 400, 9000) * .25
    drops = np.zeros(n)
    for i in rng.integers(0, n - SR, 900):
        d = modal([rng.uniform(1800, 4200)], [1], [.012], .05)
        drops[i:i + len(d)] += d * rng.uniform(.05, .3)
    rain = rain + highpass(drops, 1200)
    fire = lowpass(rng.standard_normal(n), 600) * .3
    for i in rng.integers(0, n - SR, 260):
        c = band(rng.standard_normal(int(SR * .02)), 1500, 7000) * np.exp(-np.arange(int(SR * .02)) / SR / .004)
        fire[i:i + len(c)] += c * rng.uniform(.2, 1)
    out = {}
    for name, x in (("ambience_rain", rain), ("ambience_fireplace", fire)):
        k = SR * 2  # crossfade loop
        x[:k] = x[:k] * np.linspace(0, 1, k) + x[-k:] * np.linspace(1, 0, k)
        x = x[:-k]
        out[name] = np.stack([x, np.roll(x, 1103)], axis=1) / np.max(np.abs(x)) * .35
    return out


def write(name, data, fmt):
    os.makedirs(OUT, exist_ok=True)
    raw = os.path.join(OUT, name + ".raw.wav")
    from scipy.io import wavfile
    pcm = np.clip(data, -1, 1)
    wavfile.write(raw, SR, (pcm * 32767).astype(np.int16))
    dst = os.path.join(OUT, f"{name}.{fmt}")
    if fmt == "caf":
        cmd = ["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "pcm_s16le", "-ar", "44100", dst]
    else:
        cmd = ["ffmpeg", "-y", "-loglevel", "error", "-i", raw, "-c:a", "aac", "-b:a", "128k", dst]
    subprocess.run(cmd, check=True)
    os.remove(raw)
    return dst


def main():
    report = []
    for name, x in sfx().items():
        x = normalize(fade_out(x, 15), -6.0 if name not in ("tap", "refuse") else -10.0)
        write(name, x, "caf")
        report.append((name, "sfx", len(x) / SR, 20 * np.log10(np.max(np.abs(x))), 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)))
    for group in (music(), ambience()):
        for name, x in group.items():
            write(name, x, "m4a")
            report.append((name, "loop", len(x) / SR, 20 * np.log10(np.max(np.abs(x))), 20 * np.log10(np.sqrt(np.mean(x ** 2)) + 1e-9)))
    bad = [r for r in report if r[3] > -0.5]
    with open(os.path.join(OUT, "manifest.json"), "w") as f:
        json.dump([{"name": r[0], "type": r[1], "seconds": round(r[2], 2), "peak_dbfs": round(r[3], 1), "rms_dbfs": round(r[4], 1)} for r in report], f, indent=1)
    if "--check" in sys.argv:
        for r in report:
            print(f"{r[0]:22s} {r[1]:5s} {r[2]:6.2f}s peak {r[3]:6.1f} dBFS  rms {r[4]:6.1f} dBFS")
    print(f"{len(report)} audio files written; clipping risk: {len(bad)}")
    if bad:
        sys.exit(1)


if __name__ == "__main__":
    main()
