"""Read the film's capture records (film tool, Claude). Every frame is a MOVIE frame of the take
(Movie Maker at --fixed-fps 60: frame00000000.png = movie frame 0), read from the driver's own logs of that
capture in evidence/runs/capture/<take>/, never typed in by hand."""
import re
from pathlib import Path

REEL = Path(__file__).resolve().parents[1]
CAP = REEL / 'evidence/runs/capture'


def events(take):
    out = []
    for ln in (CAP / take / 'events.txt').read_text().splitlines():
        m = re.match(r'EVENT tick (\d+) frame (\d+) fight_f (-?\d+): (.*)', ln)
        if m:
            out.append((int(m[2]), int(m[3]), m[4]))
    return out


def ev(take, pattern, nth=0):
    """Movie frame of the nth event of `take` whose text matches `pattern`."""
    hits = [e for e in events(take) if re.search(pattern, e[2])]
    assert len(hits) > nth, (take, pattern, nth)
    return hits[nth][0]


def tick_frame(take, f, rnd=1):
    """Movie frame of FIGHT tick f (row logged at the end of that tick) in round rnd."""
    for ln in (CAP / take / 'ticks.txt').read_text().splitlines():
        m = re.match(r'F (\d+) tick \d+ frame (\d+) round (\d+)', ln)
        if m and int(m[1]) == f and int(m[3]) == rnd:
            return int(m[2])
    raise KeyError((take, f, rnd))


def first_tick(take, needle, rnd=1):
    """FIGHT tick of the first row of round rnd containing `needle`."""
    for ln in (CAP / take / 'ticks.txt').read_text().splitlines():
        m = re.match(r'F (\d+) tick \d+ frame \d+ round (\d+)', ln)
        if m and int(m[2]) == rnd and needle in ln:
            return int(m[1])
    raise KeyError((take, needle, rnd))


def n_frames(take):
    return int(re.search(r'png frames (\d+)', (CAP / take / 'encode.txt').read_text())[1])
