#!/usr/bin/env python3
"""mars.py — eigen muziek voor FIRETEAM als MIDI-bestanden (daarna omzetten met muziek.py, zie bouw.sh).

  muziek/mars.mid    titelscherm: een mars in d-klein, 16 maten, 128 bpm
  muziek/hymne.mid   intro: een langzame hymne in d-klein, 16 maten, 96 bpm
Elk bestand heeft vier sporen: 0 tempo, 1 melodie (kanaal 1), 2 bas (kanaal 2), 3 drums (kanaal 10).
"""
import os, struct

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, 'muziek', 'mars.mid')
PPQ = 96
BPM = 128

NOTE = {'C': 0, 'C#': 1, 'D': 2, 'D#': 3, 'E': 4, 'F': 5, 'F#': 6, 'G': 7, 'G#': 8, 'A': 9, 'Bb': 10, 'B': 11}
LEN = {'e': PPQ // 2, 'q': PPQ, 'h': PPQ * 2, 'h.': PPQ * 3, 's': PPQ // 4}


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


MELODIE = [
    # A
    'D4:q A4:q A4:e G4:e F4:q', 'E4:e F4:e G4:q A4:h', 'D5:q C5:e A4:e Bb4:q A4:q', 'G4:e F4:e E4:q D4:h',
    'F4:q A4:q C5:q A4:q', 'Bb4:e A4:e G4:q F4:h', 'E4:q G4:e F4:e E4:q C4:q', 'D4:h. r:q',
    # B
    'A4:e A4:e D5:q D5:e E5:e F5:q', 'E5:e D5:e C5:q A4:h', 'Bb4:e Bb4:e D5:q C5:e Bb4:e A4:q', 'G4:q A4:q E4:h',
    'F4:e G4:e A4:q D5:q A4:q', 'Bb4:q G4:q C5:q A4:q', 'F4:e E4:e D4:q E4:q C#4:q', 'D4:h. r:q',
]
# akkoord per maat: (grondtoon, kwint) voor de bas, octaaf 1-2
AKKOORD = {'Dm': ('D2', 'A2'), 'C': ('C2', 'G2'), 'Bb': ('Bb1', 'F2'), 'A': ('A1', 'E2'), 'F': ('F1', 'C2'),
           'Gm': ('G1', 'D2'), 'Am': ('A1', 'E2')}
BAS = ['Dm', 'C', 'Bb', 'A', 'F', 'Bb', 'C', 'Dm',
       'Dm', 'Am', 'Bb', 'A', 'Dm', 'Gm', 'A', 'Dm']

KICK, SNARE, HIHAT, CRASH, TOM = 36, 38, 42, 49, 45

HYMNE = [
    'D4:h A4:h', 'G4:q F4:q E4:h', 'F4:q G4:q A4:q D5:q', 'C5:h. r:q',
    'Bb4:h A4:q G4:q', 'A4:q F4:q D4:h', 'E4:q F4:q G4:q E4:q', 'D4:h. r:q',
    'A4:h D5:h', 'C5:q Bb4:q A4:h', 'Bb4:q C5:q D5:q F5:q', 'E5:h. r:q',
    'D5:h C5:q Bb4:q', 'A4:q G4:q F4:q A4:q', 'G4:q E4:q C#4:q E4:q', 'D4:h. r:q',
]
HYMNE_BAS = ['D2:h A1:h', 'C2:h A1:h', 'F1:h D2:h', 'C2:h C2:h', 'Bb1:h G1:h', 'F1:h D2:h', 'A1:h A1:h',
             'D2:h D2:h', 'F1:h D2:h', 'F1:h F1:h', 'Bb1:h Bb1:h', 'A1:h A1:h', 'Bb1:h G1:h', 'D2:h F1:h',
             'A1:h A1:h', 'D2:h D2:h']


def hymne_drums():
    """langzaam: kick op 1, snare op 3, hihat op elke tel, tom op 4 om de maat, roffel aan het eind van elke 4 maten"""
    ev = []
    for bar in range(16):
        t0 = bar * 4 * PPQ
        if bar % 8 == 0:
            ev.append((t0, CRASH))
        ev.append((t0, KICK))
        ev.append((t0 + 2 * PPQ, SNARE))
        for beat in range(4):
            ev.append((t0 + beat * PPQ, HIHAT))
        if bar % 4 == 3:
            for k in range(4):
                ev.append((t0 + 3 * PPQ + k * PPQ // 4, SNARE))
        elif bar % 2 == 1:
            ev.append((t0 + 3 * PPQ, TOM))
    return sorted(ev)


def bas_track():
    out = []
    for i, ak in enumerate(BAS):
        root, fifth = AKKOORD[ak]
        if i in (7, 15):                       # slotmaat: grondtoon, dan stil
            out += seq(f'{root}:h r:h')
        else:
            out += seq(f'{root}:e {root}:e {fifth}:q {root}:e {root}:e {fifth}:q')
    return out


def drum_events():
    """[(tick, noot)] — mars: kick op 1 en 3, snare op 2 en 4, hihat op de achtsten, roffel aan het eind"""
    ev = []
    for bar in range(16):
        t0 = bar * 4 * PPQ
        if bar in (0, 8):
            ev.append((t0, CRASH))
        for beat in range(4):
            t = t0 + beat * PPQ
            if beat in (0, 2):
                ev.append((t, KICK))
            if beat in (1, 3) and not (bar in (7, 15) and beat == 3):
                ev.append((t, SNARE))
            ev.append((t, HIHAT))
            ev.append((t + PPQ // 2, HIHAT))
        if bar in (7, 15):                      # roffel op tel 4
            for k in range(4):
                ev.append((t0 + 3 * PPQ + k * PPQ // 4, SNARE))
    return sorted(ev)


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


def notes_to_events(notes, ch, prog, name):
    ev = [(0, b'\xff\x03' + vlq(len(name)) + name.encode()), (0, bytes([0xc0 | ch, prog]))]
    t = 0
    for n, l in notes:
        if n is not None:
            ev.append((t, bytes([0x90 | ch, n, 100])))
            ev.append((t + l - 4, bytes([0x80 | ch, n, 0])))
        t += l
    return ev


def bars(lines):
    out = []
    for bar in lines:
        s = seq(bar)
        assert sum(l for _, l in s) == 4 * PPQ, bar
        out += s
    return out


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
    write(OUT, BPM, bars(MELODIE), bas_track(), drum_events())
    write(os.path.join(os.path.dirname(OUT), 'hymne.mid'), 96, bars(HYMNE), bars(HYMNE_BAS), hymne_drums())


if __name__ == '__main__':
    main()
