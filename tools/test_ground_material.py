import unittest
import numpy as np
from ground_material import grass_tone

class GroundMaterialTests(unittest.TestCase):
    def test_midpoint_and_bounds(self):
        np.testing.assert_allclose(grass_tone(np.array([0, .45, .68, .91, 1.])), [0,0,.5,1,1], atol=1e-12)
    def test_monotonic_and_retains_detail(self):
        out = grass_tone(np.linspace(.58, .76, 19))
        self.assertTrue(np.all(np.diff(out)>0))
        self.assertGreater(np.ptp(out), .3)
        self.assertLess(np.ptp(out), .5)
    def test_crop_and_region_invariance(self):
        a = np.linspace(.3,.95,80).reshape(8,10)
        np.testing.assert_array_equal(grass_tone(a)[2:5,1:8],grass_tone(a[2:5,1:8]))
    def test_constant_does_not_acquire_noise(self):
        a = np.full((40,40),.68)
        np.testing.assert_allclose(grass_tone(a),.5)
    def test_same_color_same_output(self):
        a=np.array([[.62,.72,.62],[.72,.62,.72]])
        out=grass_tone(a)
        self.assertEqual(out[0,0],out[1,1])
        self.assertEqual(out[0,1],out[1,2])
    def test_small_variations_not_stretched_to_extremes(self):
        a=np.array([.61769804,.75335294])
        out=grass_tone(a)
        self.assertLess(np.ptp(out),.35)
        self.assertTrue(np.all((out>0)&(out<1)))

if __name__=='__main__': unittest.main(verbosity=2)
