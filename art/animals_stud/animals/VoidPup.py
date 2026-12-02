# Void Pup (imaginary, space): Traits: 1 a near-black indigo puppy with a few big glowing star specks on its coat and a glowing star on its forehead; 2 a tail held high that ends in a glowing star, floppy ears with paler tips, bright white eyes; 3 a collar of pale-blue star blocks round its neck; paler paws, muzzle, chest and belly.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('VoidPup', move='trot', rarity='Epic', title='Void Pup', note='A puppy made of deep space')
A.tones('F', '2a2452').tones('P', '4a3f8a').pal(NS='15122c', CB='8fd6ff').glows(ST='fff0a0')   # Epic: one glow hue, for every star
A.smooth('CB')
A.body(0.0, 2.3)


def star(face, a, b, c, big=True, bone='body'):
    """a glowing star speck lying on a face: a four-point sparkle 1 stud across (big: two thin arms and a fat middle) or a square.
    face 'x': on a side face at x = a (its sign says which side), centre (y, z) = (b, c); 'z': on a top face at z = c, centre (x, y) = (a, b);
    'y-' / 'y+': on a face at y = b that looks to the front / to the back, centre (x, z) = (a, c)"""
    for hu, hv in (((0.5, 0.1), (0.1, 0.5), (0.22, 0.22)) if big else ((0.18, 0.18),)):
        if face == 'x':
            x0, x1 = sorted((a, a + (0.06 if a > 0 else -0.06)))
            A.b(b - hu, b + hu, x0, x1, c - hv, c + hv, 'ST', bone)
        elif face == 'z':
            A.b(b - hv, b + hv, a - hu, a + hu, c, c + 0.06, 'ST', bone)
        else:
            A.b(*((b - 0.07, b) if face == 'y-' else (b, b + 0.06)), a - hu, a + hu, c - hv, c + hv, 'ST', bone)


# ---- legs and body ----
A.legs('leg.%', 0.85, -1.05, 1.8, w=0.9, d=0.9, key='F1', paw='P1', toes=2)
A.legs('hind.%', 0.85, 1.15, 1.8, w=0.9, d=0.9, key='F1', paw='P1', toes=2)
A.loaf(-1.6, 1.6, 1.45, 1.4, 3.4, 'F', front=0, side=0, belly_key='P1')
A.b(-1.3, 1.3, -1.52, 1.52, 1.55, 2.05, 'P1')                              # the pale belly climbs the flanks
A.b(-1.9, -1.6, -1.0, 1.0, 1.8, 3.1, 'P1')                                 # chest
A.s(0.7, 1.7, 1.45, 1.75, 1.8, 2.95, 'F3', 'hind.%')                       # haunches
star('x', 1.45, 0.0, 2.58)                                                 # star specks on the coat: flanks ...
star('x', -1.45, -0.1, 2.58)
star('x', -1.75, 1.2, 2.4, bone='hind.R')                                  # ... haunches ...
star('x', 1.75, 1.25, 2.5, big=False, bone='hind.L')
star('z', -0.35, 0.4, 3.4)                                                 # ... and back
star('z', 0.55, -0.15, 3.4, big=False)
# ---- head ----
A.bone('head', (0, -1.5, 3.4), (0, -1.5, 4.9))
A.b(-2.1, -1.4, -1.05, 1.05, 2.8, 3.8, 'F1', 'head')                       # neck
A.loaf(-3.9, -1.5, 1.95, 3.3, 6.0, 'F', bone='head', front=0, side=0, belly_key='P1')
A.b(-4.5, -3.9, -0.85, 0.85, 3.4, 4.05, 'P1', 'head')                      # muzzle
A.b(-4.62, -4.5, -0.3, 0.3, 3.78, 4.05, 'NS', 'head')
A.b(-4.56, -4.5, -0.45, 0.45, 3.62, 3.72, 'DK', 'head')                    # smile
A.b(-4.62, -4.5, -0.2, 0.2, 3.3, 3.62, 'BL', 'head')                       # tongue (the blush pink: a face mark, so no studs and mutations keep it)
A.eyes(-3.9, 0.45, 4.1, w=0.95, h=0.9, style='white', blush=None)          # white eyes: they read on the dark face
A.s(-3.95, -3.9, 1.42, 1.88, 3.7, 4.03, 'BL', 'head')                      # blush
star('y-', 0.0, -3.9, 5.2, bone='head')                                     # forehead star: its lower ray runs down between the eyes
star('z', -0.6, -2.7, 6.0, bone='head')                                    # star specks on the top and the back of the head
star('z', 0.55, -2.35, 6.0, big=False, bone='head')
star('y+', 0.7, -1.2, 4.9, big=False, bone='head')
A.bone_lr('ear.%', (1.9, -2.85, 5.55), (2.35, -2.85, 3.6), 'head')
A.rbs((2.17, -2.85, 4.59), (0.5, 1.3, 2.1), 'F1', 'ear.%', rot=(0, -12, 0))    # floppy ears: they hang from the top corners of the head and flare out a little ...
A.rbs((2.31, -2.85, 3.91), (0.6, 1.4, 0.75), 'P1', 'ear.%', rot=(0, -12, 0))   # ... with paler tips
# ---- collar: a ring of pale-blue star blocks round the neck, low on the chest and high on the nape ----
A.rb((0, -2.1, 2.5), (0.75, 0.5, 0.75), 'CB', rot=(0, 45, 0))              # the big one in front, a diamond
A.s(-2.3, -1.85, 0.62, 1.07, 2.6, 3.05, 'CB')
A.rbs((1.5, -1.3, 2.95), (0.5, 0.7, 0.7), 'CB', rot=(45, 0, 0))            # diamonds on the shoulders
A.s(-1.2, -0.75, 0.75, 1.2, 3.25, 3.7, 'CB')
A.rb((0, -0.95, 3.6), (0.7, 0.7, 0.5), 'CB', rot=(0, 0, 45))               # nape
# ---- tail: held high, wagged to the left, a star on its tip ----
A.chain('tail', [(0, 1.6, 2.9), (0.3, 2.15, 4.2), (0.8, 2.4, 5.2)])
A.limb((0, 1.5, 2.8), (0.3, 2.15, 4.25), 0.7, 0.7, 'F1', 'tail1')
A.limb((0.3, 2.1, 4.1), (0.8, 2.4, 5.3), 0.55, 0.55, 'P1', 'tail2')
A.b(2.15, 2.75, 0.55, 1.15, 5.25, 5.85, 'ST', 'tail2')                     # the star: a fat middle and three crossed arms, so it is a star from every side
A.b(2.3, 2.6, 0.05, 1.65, 5.4, 5.7, 'ST', 'tail2')
A.b(2.3, 2.6, 0.7, 1.0, 4.75, 6.35, 'ST', 'tail2')
A.b(1.65, 3.25, 0.7, 1.0, 5.4, 5.7, 'ST', 'tail2')
globals().update(A.module())
