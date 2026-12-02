# Sloth: sits upright and hugs a short branch. Traits: 1 long arms wrapped round the branch, three long curved claws fanning from each hand across the bark; 2 a pale face with dark stripes slanting down from sleepy half-closed eyes, a dark nose and a small smile; 3 the branch, held below the face, with one leafy twig; green moss on the back of the shaggy fur.
import os, sys, math
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Sloth', move='crawl', rarity='Common', title='Sloth', note='')
A.tones('F', 'a89074').tones('M', '8fb86a').tones('B', '6b4226').pal(FA='f2e6d0', LD='d8c6a6', ST='5a4636', CL='f4eedc', IR='6b4a2e')
A.smooth('ST', 'LD')
A.body(0.1, 1.9)

# ---- round sitting body; short legs raised against the branch, soles forward
A.loaf(-1.3, 1.5, 1.5, 0.0, 3.3, 'F', front=0, side=0)
A.bone_lr('leg.%', (1.1, -1.0, 0.5), (1.1, -2.2, 0.8))
A.limbs((1.1, -0.9, 0.48), (1.1, -2.2, 0.8), 0.8, 0.8, 'F1', 'leg.%')
A.s(-2.45, -2.05, 0.72, 1.48, 0.4, 1.2, 'F3', 'leg.%')                     # feet, kept behind the hands so the legs can swing

# ---- the branch: a short upright log hugged to the chest, its top below the chin, one twig with a leaf
A.b(-2.6, -1.25, -0.75, 0.75, 0.0, 3.1, 'B1')
A.b(-2.45, -1.4, -0.6, 0.6, 3.1, 3.2, 'B2')
A.limb((-0.65, -1.95, 2.45), (-1.45, -1.95, 2.95), 0.3, 0.3, 'B1')
A.b(-2.3, -1.6, -2.3, -1.3, 2.82, 3.1, 'M1')                               # a leaf that shows past the shoulder
A.b(-2.15, -1.75, -2.95, -2.2, 2.95, 3.2, 'M2')

# ---- long arms: along the body's sides and in round the branch, the left hand high, the right hand low
A.bone_lr('arm.%', (1.85, -0.2, 2.6), (1.85, -1.6, 2.3))
def arm(sx, z0, bone):
    """upper arm from the shoulder, the forearm turning in to the branch, and three long claws fanning across the bark,
    each one bending down toward its tip"""
    A.limb((1.82 * sx, -0.1, 2.65), (1.82 * sx, -2.85, z0 + 0.45), 0.72, 0.8, 'F3', bone)
    A.b(-3.25, -2.5, 0.7 * sx, 2.2 * sx, z0, z0 + 0.9, 'F3', bone)
    A.b(-3.15, -2.6, 1.8 * sx, 2.25 * sx, z0 - 0.3, z0 + 0.05, 'F4', bone)          # shaggy fringe under the elbow
    for zs, d1, d2 in ((0.7, -10, 2), (0.45, 4, 16), (0.2, 18, 32)):               # top, middle, bottom claw: droop of each half, degrees
        x, z = 0.75, z0 + zs
        for L, d, t in ((0.47, d1, 0.26), (0.42, d2, 0.2)):
            c, s = math.cos(math.radians(d)), math.sin(math.radians(d))
            A.rb(((x - L / 2 * c) * sx, -2.72, z - L / 2 * s), (L + 0.06, 0.34, t), 'CL', bone, rot=(0, -sx * d, 0))
            x, z = x - L * c, z - L * s
arm(1, 2.15, 'arm.L')
arm(-1, 1.15, 'arm.R')

# ---- big sleepy head: pale face plate, dark stripes slanting down from the eyes, half-closed lids, a small smile
FY = -2.3                                                                   # the front of the face plate
A.bone('head', (0, -0.3, 3.2), (0, -0.3, 4.7))
A.b(-1.2, 0.4, -1.1, 1.1, 2.9, 3.7, 'F1', 'head')                          # neck
A.loaf(-2.2, 0.6, 1.8, 3.3, 5.8, 'F', bone='head', front=0, side=0, cap2=0.25)
A.b(FY, -1.45, -1.87, 1.87, 3.7, 5.25, 'FA', 'head')                       # the pale face wraps round the front of the head
A.b(FY - 0.1, -1.35, -1.93, 1.93, 5.2, 5.55, 'F3', 'head')                 # shaggy fringe over it
A.eyes(FY, 0.4, 4.4, w=0.72, h=0.78, blush=None, iris='IR')
A.s(FY - 0.17, FY, 0.35, 1.17, 4.83, 5.22, 'LD', 'head')                   # heavy eyelids
A.rbs((1.485, FY - 0.02, 4.315), (1.09, 0.06, 0.42), 'ST', 'head', rot=(0, 45, 0))   # stripes slanting down and out from the eyes ...
A.rbs((1.89, -1.95, 3.925), (0.06, 0.78, 0.4), 'ST', 'head', rot=(-12, 0, 0))            # ... and on round the cheeks
A.b(FY - 0.32, FY + 0.05, -0.55, 0.55, 3.72, 4.38, 'FA', 'head')           # muzzle
A.b(FY - 0.42, FY - 0.3, -0.28, 0.28, 4.08, 4.38, 'NS', 'head')
A.b(FY - 0.38, FY - 0.32, -0.36, 0.36, 3.86, 3.96, 'DK', 'head')           # smile
A.s(FY - 0.38, FY - 0.32, 0.36, 0.5, 3.93, 4.06, 'DK', 'head')

# ---- moss on the back and the back of the head
A.b(1.42, 1.88, -0.2, 1.2, 1.9, 2.95, 'M1')
A.b(0.5, 1.58, 1.0, 1.58, 2.5, 3.08, 'M2')
A.b(0.2, 1.1, -1.58, -1.0, 1.2, 1.9, 'M1')
A.b(0.85, 0.98, -0.9, 0.2, 4.55, 5.15, 'M1', 'head')
globals().update(A.module())
