"""Plot-distance shots, run in the SAME Blender session right after the pipeline's own renderer (studlib_dfa.py):

  blender -b --factory-startup --python-exit-code 1 --python art/model_lab/run_kit.py --python extra_shots.py --
      <art/animals_stud/studlib_dfa.py> <this folder> -- <previews/Fox_miner.py> render <ABS out/Fox_miner>

It reuses the scene the pipeline's render_all() left behind (its material, lights, ground and camera object) and only
moves the camera: a perspective camera with Roblox's default 70 degree field of view, 30 degrees above the ground,
at 25 and at 80 studs IN THE GAME (the animal is built at its design size, so the distance is divided by its
true-size scale), 1280 x 720. Each shot also gets a flat mask for the black silhouette. Writes only into <out>."""
import sys
sys.dont_write_bytecode = True
import bpy, os, math, json
from mathutils import Vector
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import miner_kit as MK

a = sys.argv[sys.argv.index('--') + 1:]; src, out = a[0], os.path.abspath(a[2])
stem = os.path.splitext(os.path.basename(src))[0]; name, variant = stem.split('_')
A, info = MK.wear(name, True, measure=False)                     # both versions are framed by the kit version
x0, x1, y0, y1, z0, z1 = A.bounds(); scale = info['game_scale']; U = MK.K.U
tgt = Vector((0, (y0 + y1) / 2 * U, (z0 + z1) / 2 * U))
sc = bpy.context.scene; cam = bpy.data.objects['Cam']; ground = bpy.data.objects['Ground']
cam.data.type = 'PERSP'; cam.data.sensor_fit = 'VERTICAL'; cam.data.angle_y = math.radians(70)
W, H = 1280, 720; sc.render.resolution_x, sc.render.resolution_y = W, H
R = os.path.join(out, 'render'); shots = []


def shoot(tag, D, yaw, pitch=30):
    y, p = math.radians(yaw), math.radians(pitch)
    d = Vector((math.sin(y) * math.cos(p), -math.cos(y) * math.cos(p), math.sin(p)))
    dist = D / scale * U                                         # metres in the scene
    cam.location = tgt + d * dist; cam.data.clip_start = 0.02; cam.data.clip_end = dist * 4 + 500
    cam.rotation_euler = (-d).to_track_quat('-Z', 'Y').to_euler()
    path = os.path.join(R, 'plot_%s.png' % tag); sc.render.filepath = path; bpy.ops.render.render(write_still=True)
    eng = sc.render.engine; ground.hide_render = True; sc.render.film_transparent = True
    sc.render.engine = 'BLENDER_WORKBENCH'; sc.display.shading.light = 'FLAT'
    sc.render.filepath = path[:-4] + '_mask.png'; bpy.ops.render.render(write_still=True)
    sc.render.engine = eng; ground.hide_render = False; sc.render.film_transparent = False
    shots.append(dict(tag=tag, game_studs=D, yaw=yaw, pitch=pitch, fov=70, px_per_game_stud=round(H / (2 * D * math.tan(math.radians(35))), 3)))


shoot('25', 25, -40); shoot('80', 80, -40); shoot('80_behind', 80, 140)
json.dump(dict(name=name, variant=variant, game_scale=scale, size_game=[round(v * scale, 2) for v in A.size()], shots=shots),
          open(os.path.join(out, 'plot.json'), 'w'), indent=1)
print('MINER_SHOTS', stem, len(shots), 'out=' + out)
