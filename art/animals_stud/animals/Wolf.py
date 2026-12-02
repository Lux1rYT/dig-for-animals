# Wolf: Traits: 1 pointed ears and a long muzzle, the head thrown back in a howl with the mouth open; 2 a thick stepped neck ruff with a pale front, a bushy dark-tipped tail hanging low and straight; 3 a grey coat with a darker saddle from the nape to the rump, a pale mask, chest, belly and paws, yellow eyes. Longer legs than the Fox and the Shiba.
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('Wolf', move='trot', rarity='Uncommon', title='Wolf', note='')
A.tones('F', '8a93a8').tones('S', '5a6278').tones('C', 'f2f4f8').pal(IR='ffd23a')
A.body(0.0, 3.3)
HEAD_TILT = -25                                                            # the howl: the whole head group thrown back
JAW_TILT = 16                                                              # and the mouth open

# ---- long legs with pale paws
A.legs('leg.%', 0.9, -1.3, 2.7, w=0.85, d=0.9, key='F1', paw='C1', paw_h=0.45, toes=3)
A.legs('hind.%', 0.9, 1.55, 2.7, w=0.85, d=0.9, key='F1', paw='C1', paw_h=0.45, toes=3)

# ---- lean body: pale belly climbing the flanks, grey sides, a darker saddle over the back
A.loaf(-2.0, 2.1, 1.45, 2.3, 4.5, 'F', front=0, side=0, belly=0)
A.b(-1.75, 1.85, -1.51, 1.51, 2.22, 2.85, 'C1')                            # belly
A.b(-1.0, 1.72, -1.52, 1.52, 3.55, 4.26, 'S1')                             # saddle: down the upper flanks ...
A.b(-1.0, 1.7, -1.07, 1.07, 4.2, 4.58, 'S1')                               # ... and over the back
A.s(0.95, 2.05, 1.45, 1.75, 2.6, 3.6, 'F3', 'hind.%')                      # haunch
A.b(-2.3, -2.0, -1.0, 1.0, 2.6, 4.0, 'C1')                                 # pale chest
A.b(-2.5, -2.3, -0.6, 0.6, 2.9, 3.8, 'C2')

# ---- neck: a thick ruff in two steps, pale in front, the saddle running up the nape
N0, N1 = (0, -1.6, 3.9), (0, -2.5, 5.2)
A.bone('neck1', N0, N1)
A.b(-2.7, -1.0, -1.5, 1.5, 3.4, 4.75, 'F3', 'neck1')
A.b(-3.05, -1.65, -1.3, 1.3, 4.6, 5.3, 'F3', 'neck1')
A.b(-2.86, -2.65, -1.0, 1.0, 3.5, 4.65, 'C1', 'neck1')
A.b(-3.21, -3.0, -0.8, 0.8, 4.55, 5.25, 'C1', 'neck1')
A.b(-2.3, -1.0, -0.9, 0.9, 4.75, 4.86, 'S1', 'neck1')
A.s(-2.45, -1.25, 1.5, 1.8, 3.55, 4.55, 'F3', 'neck1')                     # the ruff's side tufts, stepping down
A.s(-2.25, -1.5, 1.45, 1.72, 3.15, 3.6, 'F3', 'neck1')

# ---- head, thrown back: long muzzle, pale mask and cheek ruff, yellow eyes, pointed dark-tipped ears
HP = N1
FY = -4.9                                                                   # the face plane before the tilt
A.bone('head', HP, (HP[0], HP[1], HP[2] + 1.5), 'neck1')
A.tilt(HP, HEAD_TILT)
A.loaf(FY, -2.3, 1.6, 4.7, 7.0, 'F', bone='head', front=0, side=0, belly_key='C1')
A.s(-4.7, -3.2, 1.6, 1.88, 4.75, 5.8, 'C1', 'head')                        # cheek ruff, stepping down and out
A.s(-4.45, -3.5, 1.88, 2.1, 4.72, 5.25, 'C3', 'head')
A.s(FY - 0.06, FY + 0.02, 0.42, 1.55, 5.0, 6.25, 'C1', 'head')             # pale mask under and round the eyes
A.b(-6.1, FY + 0.05, -0.8, 0.8, 4.95, 5.95, 'C1', 'head')                  # muzzle ...
A.b(-6.05, FY + 0.05, -0.52, 0.52, 5.95, 6.17, 'F1', 'head')               # ... with a grey bridge
A.b(-7.0, -6.05, -0.58, 0.58, 5.05, 5.8, 'C1', 'head')
A.b(-6.9, -6.0, -0.4, 0.4, 5.8, 5.97, 'F1', 'head')
A.b(-7.16, -6.95, -0.32, 0.32, 5.45, 5.85, 'NS', 'head')                   # nose
A.b(-6.95, -6.15, -0.42, 0.42, 4.99, 5.05, 'MO', 'head')                   # roof of the mouth
A.eyes(FY - 0.06, 0.45, 5.75, w=0.85, h=0.9, bw=0.2)
JP = (0, FY - 0.05, 5.0)
A.bone('jaw', A.tp(JP), A.tp((0, -6.85, 4.9)), 'head')
A.tilt(JP, JAW_TILT)
A.b(-6.85, FY - 0.05, -0.5, 0.5, 4.7, 5.0, 'C3', 'jaw')                    # lower jaw
A.b(-6.75, -5.1, -0.38, 0.38, 5.0, 5.06, 'MO', 'jaw')
A.untilt()
A.bone_lr('ear.%', A.tp((1.05, -3.2, 6.65)), A.tp((1.05, -3.2, 8.45)), 'head')
A.ears_tri(0.55, 1.55, -3.5, -2.9, 6.65, 1.8, key='F1', inner='C1', tip='S1', steps=4)
A.untilt()

# ---- bushy tail hanging low and straight, dark at the tip
T = [(0, 2.2, 3.8), (0, 2.75, 2.95), (0, 3.3, 2.0), (0, 3.65, 1.25)]
A.chain('tail', T)
A.limb(T[0], T[1], 0.95, 0.95, 'F1', 'tail1', extend=0.5)
A.limb(T[1], T[2], 1.4, 1.35, 'F1', 'tail2', extend=0.35)
A.limb(T[2], T[3], 1.05, 1.05, 'S1', 'tail3', extend=0.25)
A.limb(T[3], (0, 3.85, 0.85), 0.65, 0.65, 'S3', 'tail3', extend=0.1)
globals().update(A.module())
