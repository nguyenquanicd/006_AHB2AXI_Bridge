"""Exercise independent, hand-calculated bridge predictor expectations."""
import unittest
from bridge_reference import Beat, Group, attrs, legal, partition, predict


def beats(n, base=0x100, hprot=0x1f):
    return tuple(Beat(base + i * 4, 0x1000 + i, 15, 2, hprot) for i in range(n))


class Qualification(unittest.TestCase):
    def test_address_legality(self):
        self.assertTrue(legal(Beat(0x102, size=1)))
        self.assertFalse(legal(Beat(0x102)))
        self.assertFalse(legal(Beat(0x100, hprot=0x43)))
        self.assertFalse(legal(Beat(0x100, locked=1)))

    def test_asymmetric_attribute_bits(self):
        sample = Beat(0x104, hprot=0x3e, nonsecure=1)
        self.assertEqual(attrs(sample, True), (7, 11))
        self.assertEqual(attrs(sample, False), (7, 7))

    def test_preempt_merges_error_after_singles(self):
        result = predict([Group(beats(2), True, 3, "preempt", (3, 0))], 1, 2)
        self.assertEqual([(a[0], a[1], a[4]) for a in result.aw],
                         [(0x100, 0, 0), (0x104, 0, 1)])
        self.assertEqual([a[11:13] for a in result.ahb], [(0, 0), (1, 1)])
        self.assertEqual(result.w, ((0x1000, 15, 1), (0x1001, 15, 1)))

    def test_local_reject_drains_only_valid_prefix(self):
        result = predict([Group(beats(2)+(Beat(0x109, hprot=0x1f),), True, 3)], 1, 1)
        self.assertEqual([a[0] for a in result.aw], [0x100, 0x104])
        self.assertEqual([a[12] for a in result.ahb], [0, 0, 1])

    def test_split_and_wrap(self):
        self.assertEqual(partition(Group(beats(4, 0xff8), True, 3), beats(4, 0xff8)),
                         [(0, 2, 1), (2, 4, 1)])
        result = predict([Group(beats(4), True, 2)], 1, 1)
        self.assertEqual(result.aw[0][:5], (0x100, 3, 2, 2, 0))
        self.assertEqual([b[2] for b in result.w], [0, 0, 0, 1])

    def test_id_wrap_and_error_codes(self):
        result = predict([Group((Beat(0),), False, responses=(i,)) for i in range(4)], 3, 1)
        self.assertEqual([a[4] for a in result.ar], [0, 1, 2, 0])
        self.assertEqual([a[12:] for a in result.ahb], [(0, 0x84A2135F)]+[(1, 0x84A2135F)]*3)

    def test_rejects_inconsistent_schedule(self):
        with self.assertRaises(ValueError):
            predict([Group(beats(2), True, responses=(0,))], 1, 1)


if __name__ == "__main__":
    unittest.main(verbosity=2)
