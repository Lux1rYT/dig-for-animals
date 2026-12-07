# A minimal example of the prop module format (not a design): copies nothing, just shows the fields.
NAME = 'SoapDish'
BOUNDS = ((-6, 6), (-6, 6), (0, 7))
SETUP = dict(collide=[], shadow=True)
COLOURS = {'lilacShade': (196, 176, 232, 'plastic')}


def build(g):
    g.box(-6, 6, -6, 6, 0, 1, 'softWhite')
    g.box(-3, 3, -2, 2, 1, 4, 'paleLilac')
    g.box(-3, 3, -2, 2, 1, 1.5, 'lilacShade')
