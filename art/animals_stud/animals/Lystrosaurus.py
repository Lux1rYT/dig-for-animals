# Lystrosaurus: the tusked burrower (a distant cousin of mammals, not a dinosaur). Traits: two ivory tusks pointing down beside a dark horny beak, on a big short deep head (wider than the body) with a pale peach muzzle and eyes high on the head, raised a little; a short round barrel body, fuller at the belly, with strong shoulders on short sprawling legs, broad peach paws with dark digging claws; a stubby tail; hairless rose hide with pale peach patches and a darker rose-brown back stripe; a little dirt pile by its front paw.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Lystrosaurus', move='crawl', rarity='Rare', title='Lystrosaurus',
           note='Early Triassic, about 252 to 247 million years ago; a tusked burrower, not a dinosaur but a distant cousin of mammals')
A.tones('L', 'e88078').tones('B', 'f2c8a0').tones('K', '3a3a40').tones('D', '6b5038')
A.pal(BS='b4524a', BT='f2c8a0', TG='f4e9cc', CL='45414c', IR='c9772a')
A.smooth('BS', 'BT')
A.body(0.4, 1.9)

# ---- round barrel body: stepped in at the top and bottom corners and toward both ends, fullest low down ----
for y0, y1, hw, z0, z1, k in ((-0.7, 1.85, 1.05, 0.58, 0.82, 'B3'),        # underside
                              (-1.25, 2.3, 1.6, 0.82, 1.2, 'B1'),          # pale belly, full and low
                              (-1.6, 2.6, 1.9, 1.2, 2.35, 'L1'),           # widest band
                              (-1.4, 2.4, 1.55, 2.35, 2.8, 'L1'),          # upper flank
                              (-1.05, 2.0, 1.1, 2.8, 3.1, 'L2'),           # back
                              (-0.5, 1.55, 0.6, 3.1, 3.3, 'L2')):          # crown of the back
    A.b(y0, y1, -hw, hw, z0, z1, k)
A.b(2.6, 2.85, -1.3, 1.3, 1.45, 2.15, 'L1')                                 # round rump
A.b(-0.5, 1.55, -0.32, 0.32, 3.3, 3.38, 'BS')                              # darker back stripe
A.b(-0.95, -0.5, -0.32, 0.32, 3.1, 3.18, 'BS')
A.b(1.55, 1.95, -0.32, 0.32, 3.1, 3.18, 'BS')
A.b(-0.25, 0.6, 1.9, 1.96, 1.45, 2.1, 'BT')                                # pale patches, uneven
A.b(-0.1, 0.7, -1.96, -1.9, 1.6, 2.25, 'BT')
A.b(0.6, 1.5, 0.64, 1.06, 3.1, 3.16, 'BT')
A.b(-0.7, 0.2, -1.06, -0.64, 3.1, 3.16, 'BT')

# ---- head: big, short, deep and blunt, raised a little; eyes high; pale muzzle; horny beak; two tusks ----
A.bone('head', (0, -1.8, 2.0), (0, -1.8, 3.6))
A.b(-2.0, -1.2, -1.4, 1.4, 1.1, 2.9, 'L1', 'head')                         # neck box, sunk in the body
A.tilt((0, -1.8, 1.5), -8)
A.b(-4.4, -1.6, -2.0, 2.0, 1.15, 3.65, 'L1', 'head')                      # skull
A.b(-4.2, -1.8, -1.6, 1.6, 3.65, 3.92, 'L2', 'head')
A.b(-4.2, -1.8, -0.32, 0.32, 3.92, 4.0, 'BS', 'head')                      # the stripe starts on the head
A.b(-3.3, -2.6, 0.6, 1.25, 3.92, 3.98, 'BT', 'head')                       # a patch on the brow
A.s(-4.1, -2.0, 2.0, 2.25, 1.35, 3.2, 'L3', 'head')                        # cheeks
A.b(-4.3, -1.9, -1.55, 1.55, 0.8, 1.15, 'L3', 'head')                      # chin
A.b(-4.9, -4.4, -1.15, 1.15, 0.95, 2.3, 'B1', 'head')                      # pale peach muzzle, turned down
A.b(-4.8, -4.4, -0.85, 0.85, 2.3, 2.45, 'B2', 'head')
A.s(-4.95, -4.9, 0.25, 0.52, 1.85, 2.1, 'NS', 'head')                      # nostrils
A.b(-5.15, -4.65, -0.85, 0.85, 0.8, 1.45, 'K1', 'head')                    # horny beak, hooked
A.b(-5.27, -5.0, -0.52, 0.52, 0.58, 1.1, 'K1', 'head')
A.b(-4.95, -4.5, -0.68, 0.68, 0.46, 0.8, 'K3', 'head')
A.s(-4.98, -4.44, 0.93, 1.47, 0.62, 1.45, 'TG', 'head')                    # tusks, pointing down
A.s(-4.88, -4.54, 1.03, 1.37, 0.02, 0.62, 'TG', 'head')
A.eyes(-4.4, 0.5, 2.45, w=1.05, h=1.05, iris='IR', bw=0.25)                # eyes high on the head, one eye apart
A.untilt()

# ---- legs: strong shoulders, short sprawling legs; broad peach paws, dark digging claws ----
A.bone_lr('leg.%', (1.6, -0.85, 1.6), (2.2, -0.9, 0.0))
A.s(-1.4, -0.3, 1.6, 2.3, 1.1, 2.3, 'L1', 'leg.%')                         # shoulder, standing out of the barrel
A.s(-1.35, -0.35, 1.8, 2.45, 0.72, 1.45, 'L3', 'leg.%')                    # upper arm, out to the side
A.s(-1.3, -0.4, 1.95, 2.55, 0.36, 0.85, 'L3', 'leg.%')
A.s(-1.9, -0.25, 1.7, 2.6, 0.0, 0.38, 'B1', 'leg.%')                       # broad paw
for cx in (1.85, 2.15, 2.45):
    A.s(-2.4, -1.9, cx - 0.13, cx + 0.13, 0.0, 0.34, 'CL', 'leg.%')
A.b(-1.25, -0.65, -2.36, -2.3, 1.5, 2.0, 'BT', 'leg.R')                    # a patch on one shoulder
A.bone_lr('hind.%', (1.4, 1.6, 1.5), (1.6, 1.6, 0.0))
A.s(0.85, 2.35, 1.45, 2.25, 0.5, 2.1, 'L1', 'hind.%')                      # haunch
A.s(0.55, 2.3, 1.25, 2.25, 0.0, 0.5, 'B1', 'hind.%')
for cx in (1.5, 2.0):
    A.s(0.1, 0.55, cx - 0.13, cx + 0.13, 0.0, 0.3, 'CL', 'hind.%')
A.b(1.3, 1.9, 2.25, 2.31, 1.2, 1.7, 'BT', 'hind.L')                        # and one on a haunch

# ---- stubby tail ----
A.bone('tail1', (0, 2.7, 1.9), (0, 3.7, 1.6))
A.b(2.6, 3.4, -0.45, 0.45, 1.3, 2.05, 'L1', 'tail1')
A.b(3.4, 3.75, -0.3, 0.3, 1.4, 1.9, 'L3', 'tail1')

# ---- a little dirt pile and a clod in front of the right front paw ----
A.b(-3.9, -2.4, -2.7, -1.6, 0.0, 0.35, 'D1', 'root')
A.b(-3.65, -2.65, -2.5, -1.8, 0.35, 0.62, 'D1', 'root')
A.b(-3.4, -2.9, -2.35, -1.95, 0.62, 0.82, 'D2', 'root')
A.b(-4.2, -3.9, -2.4, -2.1, 0.0, 0.26, 'D3', 'root')                       # a clod
globals().update(A.module())
