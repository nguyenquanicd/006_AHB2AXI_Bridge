"""Independent transaction predictor for VLSIT-AHB2AXI-SPEC v0.2 §§6.3 and 10.

The model consumes planned transfers and endpoint response schedules. It has no
visibility of simulator state, DUT source, DUT outputs or testbench counters.
"""
from dataclasses import dataclass

FIXED_LENGTH = {2: 4, 3: 4, 4: 8, 5: 8, 6: 16, 7: 16}
HPROT_TYPES = {0, 1, 2, 6, 7, 14, 15}
INCR, WRAP = 1, 2


@dataclass(frozen=True)
class Beat:
    address: int
    data: int = 0
    strobe: int = 15
    size: int = 2
    hprot: int = 3
    nonsecure: int = 0
    locked: int = 0


@dataclass(frozen=True)
class Group:
    beats: tuple
    write: bool
    burst: int = 0
    termination: str = ""
    responses: tuple = ()
    response_delay: int = 1
    ready_delay: int = 0


@dataclass(frozen=True)
class Prediction:
    ahb: tuple
    aw: tuple
    w: tuple
    ar: tuple


def legal(beat):
    return (0 <= beat.size <= 2 and beat.address % (1 << beat.size) == 0
            and (beat.hprot >> 2) in HPROT_TYPES and not beat.locked)


def attrs(beat, write):
    h = beat.hprot
    prot = ((h >> 1) & 1) | (beat.nonsecure << 1) | (((h & 1) ^ 1) << 2)
    cache = (h >> 2) & 3
    if h & 16:
        allocation = 3 if write else 2
        cache |= 1 << (allocation if h & 32 else 5 - allocation)
    return prot, cache


def is_buffered(group):
    return (group.write and group.burst in FIXED_LENGTH
            and (group.beats[0].hprot >> 2) in {7, 15}
            and legal(group.beats[0]))


def partition(group, accepted):
    """Return ordered (first index, end index, AXI burst) write transactions."""
    if not accepted:
        return []
    first = group.beats[0]
    fields = (first.size, attrs(first, True))
    uniform = all((b.size, attrs(b, True)) == fields for b in accepted)
    if not (is_buffered(group) and uniform and len(accepted) == FIXED_LENGTH[group.burst]):
        return [(i, i + 1, INCR) for i in range(len(accepted))]
    if group.burst in {2, 4, 6}:
        return [(0, len(accepted), WRAP)]
    splits = [0]
    for i in range(1, len(accepted)):
        if accepted[i - 1].address >> 12 != accepted[i].address >> 12:
            splits.append(i)
    splits.append(len(accepted))
    return [(start, end, INCR) for start, end in zip(splits, splits[1:])]


def read_data(address):
    """Deterministic target memory function, independent of the RTL."""
    return ((address * 0x01010101) ^ 0x84A2135F) & 0xFFFFFFFF


def statuses(group, count):
    values = group.responses or (0,) * count
    if len(values) != count or any(value not in range(4) for value in values):
        raise ValueError("endpoint status schedule does not match transaction count")
    return values


def predict(groups, rd_count, wr_count):
    if rd_count not in range(1, 9) or wr_count not in range(1, 9):
        raise ValueError("ID count outside 1..8")
    ahb, aw, w, ar = [], [], [], []
    rd_id = wr_id = 0
    for group_index, group in enumerate(groups):
        valid = [beat for beat in group.beats if legal(beat)]
        if group.write and is_buffered(group) and valid != list(group.beats[:len(valid)]):
            raise ValueError("buffered rejection must terminate the scenario prefix")
        errors, data = {}, {}
        if group.write:
            segments = partition(group, valid)
            responses = statuses(group, len(segments))
            for (start, end, kind), code in zip(segments, responses):
                beat = valid[start]
                prot, cache = attrs(beat, True)
                aw.append((beat.address, end - start - 1, beat.size, kind, wr_id,
                           prot, cache, code, group.ready_delay, group.response_delay))
                for index in range(start, end):
                    b = valid[index]
                    w.append((b.data, b.strobe, int(index == end - 1)))
                errors[end - 1] = code != 0
                wr_id = (wr_id + 1) % wr_count
            if is_buffered(group) and valid:
                errors = {len(valid) - 1: any(responses)}
        else:
            codes = iter(statuses(group, len(valid)))
            for i, beat in enumerate(group.beats):
                if legal(beat):
                    code = next(codes)
                    prot, cache = attrs(beat, False)
                    data[i] = read_data(beat.address)
                    ar.append((beat.address, 0, beat.size, INCR, rd_id, prot, cache,
                               code, group.ready_delay, group.response_delay, data[i]))
                    errors[i] = code != 0
                    rd_id = (rd_id + 1) % rd_count
        for i, beat in enumerate(group.beats):
            allowed = legal(beat)
            hresp = int(not allowed or errors.get(i, False))
            pulse = int(group.termination == "preempt" and i == len(group.beats) - 1)
            ahb.append((group_index, 2 if i == 0 else 3, int(group.write),
                        beat.address, beat.size, group.burst, beat.hprot, beat.nonsecure,
                        beat.locked, beat.data, beat.strobe, pulse, hresp, data.get(i, 0)))
    return Prediction(tuple(ahb), tuple(aw), tuple(w), tuple(ar))
