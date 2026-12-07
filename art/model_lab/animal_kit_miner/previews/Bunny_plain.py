# Preview creature for studlib_dfa.py: the pipeline's Bunny, bare, framed like the kit version. Run through art/model_lab/run_kit.py (see render_previews.sh).
import os, sys
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
import miner_kit
globals().update(miner_kit.creature('Bunny', kit=False))
