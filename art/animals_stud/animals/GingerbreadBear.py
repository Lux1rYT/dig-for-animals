# Gingerbread Bear (Christmas sample, Epic): Traits: 1 a chunky gingerbread cookie in the shape of a standing bear: a
# round head with round ears, a muzzle, stubby arms held out to the sides and short legs apart, a thick cookie (1.6 studs
# front to back) with stepped, baked edges; 2 the Epic themed layer: white icing piping (icing eyes, a smile, a ring in
# each ear, zigzag cuffs on the wrists and ankles, a bow tie) and three gumdrop buttons, red, lime and red; 3 a chocolate
# nose and pink icing cheeks. No glow. The back of the cookie is plain (the back and the top of the head stay free).
# Christmas event animal (Max approved 2026-12-09, through the master chat): on the event list (events.csv), not the
# roster; packed into the kit with event = "Christmas2026".
import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from kit import Animal

A = Animal('GingerbreadBear', move='waddle', rarity='Epic', title='Gingerbread Bear',
           note="Baked for the Christmas fair, it walked off the tray before anybody could eat it")
A.tones('G', 'c47a3a').pal(IC='fffaf0', GR='c41e30', GL2='a6f04a', CH='4a2414', IR='2a1a10', BL='ff9fb0')
A.smooth('IC', 'GR', 'GL2', 'CH')
A.body(0.0, 2.6)
T = 0.8                                                                     # half the cookie's thickness (front at -T)

# ---- legs: short, apart, an icing zigzag across each ankle ----
A.bone_lr('leg.%', (0.95, 0, 2.3), (1.0, 0, 0.3))
A.s(-T, T, 0.3, 1.6, 0.0, 2.4, 'G1', 'leg.%')
A.s(-T + 0.15, T - 0.15, 1.6, 1.8, 0.3, 2.0, 'G3', 'leg.%')                 # baked edge
for i, (x0, x1) in enumerate(((0.35, 0.65), (0.65, 0.95), (0.95, 1.25), (1.25, 1.55))):
    A.s(-T - 0.06, -T + 0.02, x0, x1, 0.55 + 0.12 * (i % 2), 0.75 + 0.12 * (i % 2), 'IC', 'leg.%')

# ---- the body: a thick cookie with stepped edges, three gumdrop buttons, a bow tie ----
A.b(-T, T, -1.75, 1.75, 2.0, 5.1, 'G1')
A.s(-T + 0.15, T - 0.15, 1.75, 2.0, 2.4, 4.7, 'G3')                         # baked edges at the sides ...
A.b(-T + 0.15, T - 0.15, -1.45, 1.45, 1.75, 2.0, 'G4')                       # ... and under the belly
for z, key in ((4.25, 'GR'), (3.45, 'GL2'), (2.65, 'GR')):                   # gumdrops: a dome of two boxes
    A.b(-T - 0.22, -T + 0.02, -0.32, 0.32, z - 0.28, z + 0.22, key)
    A.b(-T - 0.34, -T - 0.2, -0.2, 0.2, z - 0.16, z + 0.14, key)
A.b(-T - 0.12, -T + 0.02, -0.75, 0.75, 4.75, 5.15, 'IC')                      # bow tie: two wings ...
A.b(-T - 0.2, -T - 0.1, -0.2, 0.2, 4.8, 5.1, 'GR')                           # ... and a red knot

# ---- arms held out to the sides, tilted down a little, an icing zigzag cuff at each wrist ----
A.bone_lr('arm.%', (1.7, 0, 4.4), (3.4, 0, 3.6))
A.rbs((2.55, 0, 4.0), (2.1, 2 * T, 1.2), 'G1', 'arm.%', rot=(0, 25, 0))
A.rbs((2.62, 0, 4.0), (1.9, 2 * T - 0.3, 1.45), 'G3', 'arm.%', rot=(0, 25, 0))   # baked edge
A.rbs((3.15, -T - 0.02, 3.72), (0.2, 0.1, 1.25), 'IC', 'arm.%', rot=(0, 25, 0))  # cuff ...
A.rbs((2.95, -T - 0.02, 3.82), (0.2, 0.1, 1.25), 'IC', 'arm.%', rot=(0, 25, 0))

# ---- head: round with round ears, icing eyes and smile, a chocolate nose, pink cheeks; its top stays plain ----
A.bone('head', (0, 0, 5.0), (0, 0, 6.5))
A.b(-T + 0.1, T - 0.1, -0.75, 0.75, 4.9, 5.7, 'G1', 'head')                 # neck box
A.b(-T, T, -1.6, 1.6, 5.5, 8.0, 'G1', 'head')
A.s(-T + 0.15, T - 0.15, 1.6, 1.82, 5.85, 7.65, 'G3', 'head')               # baked edges
A.b(-T + 0.15, T - 0.15, -1.25, 1.25, 8.0, 8.25, 'G2', 'head')
A.s(-T + 0.1, T - 0.1, 0.95, 1.85, 7.7, 8.65, 'G1', 'head')                 # ears ...
A.s(-T - 0.04, -T + 0.12, 1.15, 1.65, 7.95, 8.42, 'IC', 'head')             # ... with an icing ring ...
A.s(-T - 0.08, -T + 0.12, 1.28, 1.52, 8.08, 8.3, 'G2', 'head')              # ... round a cookie centre
A.eyes(-T, 0.3, 6.75, w=0.62, h=0.62, style='white', blush='BL', bw=0.38)
A.b(-T - 0.16, -T + 0.02, -0.58, 0.58, 5.7, 6.55, 'G2', 'head')             # muzzle
A.b(-T - 0.24, -T - 0.14, -0.24, 0.24, 6.18, 6.45, 'CH', 'head')            # chocolate nose
A.b(-T - 0.22, -T - 0.14, -0.38, 0.38, 5.8, 5.92, 'IC', 'head')             # icing smile
A.s(-T - 0.22, -T - 0.14, 0.38, 0.52, 5.92, 6.06, 'IC', 'head')
globals().update(A.module())
