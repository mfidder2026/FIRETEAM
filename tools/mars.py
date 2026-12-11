#!/usr/bin/env python3
"""mars.py — eigen muziek voor FIRETEAM als MIDI-bestanden (daarna omzetten met muziek.py, zie bouw.sh).

  muziek/mars.mid     titelscherm: een snelle aanvalsmars in d-klein, 16 maten, 150 bpm. Pompende bas in zestienden
                      (grondtoon en octaaf om en om), fanfaremelodie met gepunte ritmes, marstrom met roffels.
  muziek/parade.mid   intro: een parademars in d-klein, 16 maten, 125 bpm. Een plechtige trompetmelodie, de bas op
                      de tellen en een drumkorps-patroon op de kleine trom.
Elk bestand heeft vier sporen: 0 tempo, 1 melodie (kanaal 1), 2 bas (kanaal 2), 3 drums (kanaal 10).
Alles is eigen werk: melodie, bas en drumpatronen.
"""
import os, struct

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
DIR = os.path.join(ROOT, 'muziek')
PPQ = 96

NOTE = {'C': 0, 'C#': 1, 'D': 2, 'D#': 3, 'Eb': 3, 'E': 4, 'F': 5, 'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'Bb': 10,
        'B': 11}
LEN = {'s': PPQ // 4, 'e': PPQ // 2, 'e.': PPQ * 3 // 4, 'q': PPQ, 'q.': PPQ * 3 // 2, 'h': PPQ * 2,
       'h.': PPQ * 3, 'w': PPQ * 4}
KICK, SNARE, HIHAT, CRASH, TOM = 36, 38, 42, 49, 45


def midi_note(n):
    name, octave = n[:-1], int(n[-1])
    return 12 * (octave + 1) + NOTE[name]


def seq(text):
    """'D4:q A4:e r:q' -> [(noot of None, ticks)]"""
    out = []
    for tok in text.split():
        n, l = tok.split(':')
        out.append((None if n == 'r' else midi_note(n), LEN[l]))
    return out


def bars(lines):
    out = []
    for bar in lines:
        s = seq(bar)
        assert sum(l for _, l in s) == 4 * PPQ, bar
        out += s
    return out


# ---------------------------------------------------------------- titel: aanvalsmars (150 bpm, zestiende = 5 beelden)
AANVAL = [
    # A: de fanfare
    'D4:e. D4:s A4:q A4:e. A4:s D5:q',              # Dm
    'C5:e. A4:s F4:e. A4:s D4:h',                   # Dm
    'D4:e. F4:s Bb4:q Bb4:e. C5:s D5:q',            # Bb
    'E5:e. D5:s C5:e. Bb4:s C5:h',                  # C
    'D5:e. D5:s F5:q E5:e. D5:s C5:q',              # Dm
    'A4:e. A4:s D5:e. A4:s F4:q D4:q',              # Dm
    'Bb4:e. A4:s Bb4:e. C5:s D5:q F5:q',            # Bb
    'E5:q C#5:e. B4:s A4:h',                        # A
    # B: de aanval, loopjes in zestienden
    'G4:s A4:s Bb4:s C5:s D5:e Bb4:e G4:e Bb4:e D5:q',      # Gm
    'F5:e. E5:s D5:e A4:e F4:e A4:e D5:q',                  # Dm
    'F4:s G4:s A4:s Bb4:s C5:e D5:e F5:e D5:e Bb4:q',       # Bb
    'C5:e. C5:s A4:e C5:e F5:h',                            # F
    'G5:e. F5:s E5:e D5:e Bb4:e. A4:s G4:q',                # Gm
    'A4:e. C#5:s E5:q A5:e. G5:s E5:q',                     # A
    'F5:e. E5:s D5:e. C#5:s D5:e A4:e F4:e A4:e',           # Dm
    'D4:q r:q A3:e. A3:s A3:e A3:e',                        # A: aanloop naar het begin
]
AANVAL_GROND = ['D2', 'D2', 'Bb1', 'C2', 'D2', 'D2', 'Bb1', 'A1',
                'G1', 'D2', 'Bb1', 'F1', 'G1', 'A1', 'D2', 'A1']


def aanval_bas():
    """zestienden: grondtoon en octaaf om en om; de laatste maat loopt via een A7-akkoord terug naar het begin"""
    out = []
    for i, g in enumerate(AANVAL_GROND):
        lo = midi_note(g)
        steps = [lo, lo + 12] * 8
        if i == 15:
            steps[12:] = [midi_note(n) for n in ('A2', 'C#3', 'E3', 'G3')]
        out += [(n, LEN['s']) for n in steps]
    return out


def aanval_drums():
    """marstrom: grote trom op 1 en 3, kleine trom op 2 en 4 met voorslagen; roffels aan het eind van elke 4 maten"""
    MARS = {0: KICK, 2: HIHAT, 3: SNARE, 4: SNARE, 6: HIHAT, 8: KICK, 10: HIHAT, 11: SNARE, 12: SNARE, 14: SNARE,
            15: SNARE}
    DRIJF = {0: KICK, 2: HIHAT, 4: SNARE, 6: KICK, 7: HIHAT, 8: KICK, 10: HIHAT, 12: SNARE, 14: HIHAT, 15: SNARE}
    ROFFEL = {0: KICK, 2: HIHAT, 4: SNARE, 6: HIHAT, 8: TOM, 9: TOM, 10: TOM, 11: TOM, 12: SNARE, 13: SNARE,
              14: SNARE, 15: SNARE}
    ev = []
    for bar in range(16):
        t0 = bar * 4 * PPQ
        pat = ROFFEL if bar % 4 == 3 else (MARS if bar < 8 else DRIJF)
        if bar in (0, 8):
            ev.append((t0, CRASH))
        for step, n in pat.items():
            ev.append((t0 + step * PPQ // 4, n))
    return sorted(ev)


# ---------------------------------------------------------------- intro: parademars (125 bpm, zestiende = 6 beelden)
PARADE = [
    'D4:q. D4:e A4:h',                              # Dm
    'F4:e. F4:s A4:e. F4:s D4:h',                   # Dm
    'Bb3:q. D4:e F4:q Bb4:q',                       # Bb
    'A4:e. G4:s E4:e. G4:s C5:h',                   # C
    'D5:q. C5:e A4:q F4:q',                         # Dm
    'G4:e. A4:s Bb4:e. A4:s G4:h',                  # Gm
    'E4:e. E4:s A4:e. C#5:s E5:q A4:q',             # A
    'D5:h. r:q',                                    # Dm
    'C5:q. A4:e F4:q A4:q',                         # F
    'G4:e. C5:s C5:e. C5:s C5:h',                   # C
    'D5:q. Bb4:e F4:q Bb4:q',                       # Bb
    'C#5:e. E5:s A5:h.',                            # A
    'Bb4:q. G4:e D5:q Bb4:q',                       # Gm
    'A4:e. F4:s D4:e. F4:s A4:h',                   # Dm
    'E5:e. D5:s C#5:e. B4:s A4:q E4:q',             # A
    'D4:h r:e A3:s A3:s A3:e A3:e',                 # Dm: aanloop naar het begin
]
PARADE_AKKOORD = [('D2', 'A2'), ('D2', 'A2'), ('Bb1', 'F2'), ('C2', 'G2'), ('D2', 'A2'), ('G1', 'D2'),
                  ('A1', 'E2'), ('D2', 'A2'), ('F1', 'C2'), ('C2', 'G2'), ('Bb1', 'F2'), ('A1', 'E2'),
                  ('G1', 'D2'), ('D2', 'A2'), ('A1', 'E2'), ('D2', 'A2')]


def parade_bas():
    """gepunt op de tellen: grondtoon, kwint, grondtoon, kwint"""
    out = []
    for g, k in PARADE_AKKOORD:
        out += seq(f'{g}:e. {g}:s {k}:e {k}:e {g}:q {k}:q')
    return out


def parade_drums():
    """drumkorps: kleine trom met voorslagen, grote trom op 1 en 3; om de 4 maten een roffel naar de volgende frase"""
    KORPS = {0: KICK, 2: SNARE, 3: SNARE, 4: SNARE, 6: HIHAT, 8: KICK, 10: SNARE, 11: SNARE, 12: SNARE, 14: HIHAT}
    ROFFEL = {0: KICK, 2: SNARE, 3: SNARE, 4: SNARE, 6: HIHAT, 8: SNARE, 9: SNARE, 10: SNARE, 11: SNARE,
              12: SNARE, 13: SNARE, 14: SNARE, 15: SNARE}
    ev = []
    for bar in range(16):
        t0 = bar * 4 * PPQ
        if bar in (0, 8):
            ev.append((t0, CRASH))
        for step, n in (ROFFEL if bar % 4 == 3 else KORPS).items():
            ev.append((t0 + step * PPQ // 4, n))
    return sorted(ev)


# ---------------------------------------------------------------- MIDI schrijven
def vlq(n):
    b = [n & 0x7f]
    n >>= 7
    while n:
        b.append((n & 0x7f) | 0x80)
        n >>= 7
    return bytes(reversed(b))


def track(events):
    """events: [(tick, bytes)] -> MTrk-blok"""
    data, last = b'', 0
    for t, msg in sorted(events, key=lambda e: e[0]):
        data += vlq(t - last) + msg
        last = t
    data += vlq(0) + b'\xff\x2f\x00'
    return b'MTrk' + struct.pack('>I', len(data)) + data


def notes_to_events(notes, ch, prog, name, gap=4):
    ev = [(0, b'\xff\x03' + vlq(len(name)) + name.encode()), (0, bytes([0xc0 | ch, prog]))]
    t = 0
    for n, l in notes:
        if n is not None:
            ev.append((t, bytes([0x90 | ch, n, 100])))
            ev.append((t + l - min(gap, l // 3), bytes([0x80 | ch, n, 0])))
        t += l
    return ev


def write(path, bpm, mel, bas, drums):
    assert sum(l for _, l in mel) == sum(l for _, l in bas) == 16 * 4 * PPQ
    tempo = 60_000_000 // bpm
    t0 = track([(0, b'\xff\x51\x03' + tempo.to_bytes(3, 'big')), (0, b'\xff\x58\x04\x04\x02\x18\x08')])
    t1 = track(notes_to_events(mel, 0, 56, 'MELODIE'))      # trompet
    t2 = track(notes_to_events(bas, 1, 33, 'BAS'))
    dr = [(0, b'\xff\x03\x05DRUMS')]
    for t, n in drums:
        dr.append((t, bytes([0x99, n, 100])))
        dr.append((t + PPQ // 8, bytes([0x89, n, 0])))
    t3 = track(dr)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(b'MThd' + struct.pack('>IHHH', 6, 1, 4, PPQ) + t0 + t1 + t2 + t3)
    print(f'{path}: 16 maten, {bpm} bpm, {16 * 4 * 60 / bpm:.1f} s')


def main():
    write(os.path.join(DIR, 'mars.mid'), 150, bars(AANVAL), aanval_bas(), aanval_drums())
    write(os.path.join(DIR, 'parade.mid'), 125, bars(PARADE), parade_bas(), parade_drums())


if __name__ == '__main__':
    main()
