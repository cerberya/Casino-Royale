"""Build with blender --background --factory-startup --python dev/foyer_artemis.py."""
from math import cos, sin, sqrt, pi, tau
from pathlib import Path

import bpy
import bmesh
from mathutils import Matrix, Vector
from mathutils.bvhtree import BVHTree
import numpy as np

ART = Path(__file__).resolve().parents[1] / "art"
SOURCE = ART / "foyer/source/artemis.glb"


def coordinates(mesh):
    points = np.empty(3 * len(mesh.vertices), dtype=np.float32)
    mesh.vertices.foreach_get("co", points)
    return points.reshape(-1, 3)


def sculpture():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    bpy.ops.import_scene.gltf(filepath=str(SOURCE), merge_vertices=True)
    pieces = [o for o in bpy.context.scene.objects if o.type == "MESH"]
    obj = max(pieces, key=lambda o: len(o.data.polygons))
    bpy.context.view_layer.objects.active = obj
    if len(pieces) > 1:
        bpy.ops.object.join()
    obj.data.transform(obj.matrix_world)
    obj.parent = None
    obj.matrix_world = Matrix.Identity(4)
    return obj


def simplify(obj):
    # Keep about the same triangle budget as the original foyer sculpture.
    mod = obj.modifiers.new("Stone", "DECIMATE")
    mod.ratio = 152000 / len(obj.data.polygons)
    bpy.ops.object.modifier_apply(modifier=mod.name)
    print("Reduced to", len(obj.data.polygons), "faces")


def repair(mesh):
    # Source-specific cuts, in the original 1 m Tripo coordinates. Keep the
    # fingers around the handle, freeing the bow from the quiver on her back.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    remove = []
    for v in bm.verts:
        x, depth, z = v.co * 1000
        shaft = 800 < z < 811 and (x < -288 or -237 < x < -27 - .75*(z-806))
        bow = (x < -120 and (z > 819 or z < 670)) or (x < -235 and z < 746)
        crown = (0 < x < 65 and depth < -32 and z > 930) or (
            x > 94 and depth > -34 and z > 953)
        if shaft or bow or crown:
            remove.append(v)
    bmesh.ops.delete(bm, geom=remove, context='VERTS')
    # Clean up narrow slivers before capping the cut surfaces.
    for _ in range(10):
        remove = [v for v in bm.verts if len(v.link_faces) < 2 or
                  (v.is_boundary and sum(e.is_boundary for e in v.link_edges) > 2)]
        if not remove:
            break
        bmesh.ops.delete(bm, geom=remove, context='VERTS')
    rim = {v for v in bm.verts if v.is_boundary}
    bmesh.ops.holes_fill(bm, edges=[e for e in bm.edges if e.is_boundary])
    smooth = rim | {e.other_vert(v) for v in rim for e in v.link_edges}
    bmesh.ops.triangulate(bm, faces=list(bm.faces))
    for _ in range(5):
        bmesh.ops.smooth_vert(bm, verts=list(smooth), factor=.45,
                              use_axis_x=True, use_axis_y=True, use_axis_z=True)
    assert all(e.is_manifold for e in bm.edges)
    bm.to_mesh(mesh)
    bm.free()
    mesh.update()


def sweep(bm, points, radii, axis, gold=False, sides=16):
    """Sweep a tapered section along a carved detail, coordinates in mm."""
    points = [Vector(p) * .001 for p in points]
    rings = []
    for i, (p, r) in enumerate(zip(points, radii)):
        tangent = (points[min(i+1, len(points)-1)] - points[max(i-1, 0)]).normalized()
        u = tangent.cross(Vector(axis)).normalized()
        v = tangent.cross(u)
        rings.append([bm.verts.new(p + .001 * float(r) * (u*cos(tau*j/sides) + v*sin(tau*j/sides)))
                      for j in range(sides)])
    for a, b in zip(rings, rings[1:]):
        for j in range(sides):
            bm.faces.new((a[j-1], a[j], b[j], b[j-1])).material_index = int(gold)
    bm.faces.new(list(reversed(rings[0]))).material_index = int(gold)
    bm.faces.new(rings[-1]).material_index = int(gold)


def details(mesh):
    bm = bmesh.new()
    bm.from_mesh(mesh)
    # A balanced recurve with the string passing in front of the forearm.
    tips = []
    for sign in (-1, 1):
        path = []
        widths = []
        for t in np.linspace(0, 1, 65):
            bend = 105*t*t - 32*t**10
            path.append(Vector((-261 + bend, 31 - bend*.64, 781 + sign*267*t)))
            widths.append(13 - 8*t + 1.3*sin(2*pi*t))
        sweep(bm, path[6:], widths[6:], (0, 1, 0))
        for i, length in [(10, 2), (14, 1), (55, 1)]:
            sweep(bm, path[i:i+length+1], [w+1.2 for w in widths[i:i+length+1]], (0, 1, 0), True)
        end = path[-1] + (path[-1]-path[-2]).normalized()*2
        sweep(bm, path[60:]+[end], [w+1.2 for w in widths[60:]]+[4.4], (0,1,0), True)
        tips.append(path[62])
    sweep(bm, tips, [1.35, 1.35], (1,0,0), True, 10)

    # The original split headdress becomes a crescent that follows her brow.
    side = Vector((.866, .5, 0))
    front = Vector((.5, -.866, 0))
    origin = Vector((86, -17, 0))
    band = [origin + 57*cos(a)*front + 55*sin(a)*side + Vector((0,0,937-22*sin(a)**2))
            for a in np.linspace(-1.4, 1.4, 50)]
    sweep(bm, band, [3.6]*len(band), (0,0,1), True)
    angles = np.linspace(-2.05, 2.05, 60)
    moon = [origin + 57*front + 31*sin(a)*side + Vector((0,0,967-29*cos(a))) for a in angles]
    sweep(bm, moon, [.45 + 6.1*cos(a*pi/4.1) for a in angles], front, True)

    bmesh.ops.triangulate(bm, faces=[p for p in bm.faces if len(p.verts) != 3])
    gold = {v for f in bm.faces if f.material_index for v in f.verts}
    bm.verts.index_update()
    gilding = {v.index for v in gold}
    bm.to_mesh(mesh)
    bm.free()
    # Center the foot of the sculpture, independent of the projecting bow.
    mesh.transform(Matrix.Scale(3.02, 4) @ Matrix.Translation((-.109, -.005, 0)))
    mesh.update()
    return gilding


def accessibility(mesh):
    # Bake soft shadows in folds and curls. The marble shader reads them from U.
    tree = BVHTree.FromPolygons(coordinates(mesh), [p.vertices[:] for p in mesh.polygons],
                               all_triangles=True)
    rays = []
    for i in range(64):
        t = (i + 0.5) / 64
        a = i * 2.39996323
        rays.append(Vector((sqrt(t)*cos(a), sqrt(t)*sin(a), sqrt(1-t))))
    result = []
    for v in mesh.vertices:
        local = v.normal.to_track_quat('Z', 'Y')
        start = v.co + v.normal * .001
        shade = 0
        for ray in rays:
            distance = tree.ray_cast(start, local @ ray, .35)[3]
            if distance is not None:
                shade += (1 - distance / .35) / (1 + 6 * distance)
        result.append(max(.2, 1 - shade / len(rays)))
    return result


def write_obj(mesh, gilding):
    ao = accessibility(mesh)
    with (ART / 'foyer_artemis.obj').open('w', newline='\n') as out:
        out.write('o Artemis\n')
        for v in mesh.vertices:
            x, y, z = v.co
            out.write(f'v {x:.6f} {z:.6f} {-y:.6f}\n')
        for v, light in zip(mesh.vertices, ao):
            out.write(f'vt {light:.5f} {int(v.index in gilding)}\n')
        for v in mesh.vertices:
            x, y, z = v.normal
            out.write(f'vn {x:.6f} {z:.6f} {-y:.6f}\n')
        for p in mesh.polygons:
            out.write('f ' + ' '.join(f'{i+1}/{i+1}/{i+1}' for i in p.vertices) + '\n')


if __name__ == '__main__':
    obj = sculpture()
    simplify(obj)
    repair(obj.data)
    gilding = details(obj.data)
    write_obj(obj.data, gilding)
