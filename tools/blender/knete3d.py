"""Knetwelt als 3D-Modelle, zu Bildern gerendert (Weg B aus konzept/KNETWELT_ANALYSE.md).
Aufruf aus dem Hauptordner:  python tools/blender/knete3d.py haus baum kapsel apfel pidi   [--probe = klein und schnell]
Braucht Blender als Python-Modul: pip install bpy
Maße: 1 Einheit = 1 Feld. Kamera wie im Spiel: 45 Grad gedreht, 30 Grad von oben, ohne Fluchtpunkt.
Bilder in vierfacher Größe: ein Feldbild ist 768 x 1024, die Feldmitte liegt bei (384 | 800). Durchsichtig, Schatten mit drin."""
import bpy, bmesh, math, sys, os, json, random
from mathutils import Vector, Matrix

ZIEL = "assets/roh_k4/"
PPU = 256 * math.sqrt(2)          # Pixel je Einheit quer im Bild (vierfach)
PROBE = "--probe" in sys.argv
R = Vector((math.cos(math.radians(45)), math.sin(math.radians(45)), 0))                 # im Bild nach rechts
U = Vector((-math.sin(math.radians(45)) * .5, math.cos(math.radians(45)) * .5, math.sin(math.radians(60))))   # im Bild nach oben
D = Vector((-math.sin(math.radians(45)) * math.sin(math.radians(60)), math.cos(math.radians(45)) * math.sin(math.radians(60)), -.5))  # Blickrichtung

# ---------- Szene ----------
def neu():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    import addon_utils
    addon_utils.enable("cycles")
    s = bpy.context.scene
    s.render.engine = 'CYCLES'
    s.cycles.device = 'CPU'
    s.cycles.samples = 24 if PROBE else 96
    s.cycles.use_denoising = True
    s.cycles.max_bounces = 4
    s.render.threads_mode = 'FIXED'; s.render.threads = 2
    s.render.film_transparent = True
    s.render.use_persistent_data = True
    s.view_settings.view_transform = 'Standard'
    s.render.image_settings.file_format = 'PNG'; s.render.image_settings.color_mode = 'RGBA'
    w = bpy.data.worlds.new("himmel"); s.world = w; w.use_nodes = True
    w.node_tree.nodes["Background"].inputs[0].default_value = (.82, .9, 1, 1)
    w.node_tree.nodes["Background"].inputs[1].default_value = .42
    # Sonne von links vorn oben, weich
    licht = bpy.data.lights.new("sonne", 'SUN'); licht.energy = 1.55; licht.angle = math.radians(14); licht.color = (1, .96, .88)
    o = bpy.data.objects.new("sonne", licht); s.collection.objects.link(o)
    o.rotation_euler = Vector((-.12, -.6, 1.0)).to_track_quat('Z', 'Y').to_euler()
    # Kantenlicht von hinten rechts: zeichnet die Formen nach, wirft keinen zweiten Schatten
    kante = bpy.data.lights.new("kante", 'SUN'); kante.energy = .55; kante.angle = math.radians(20); kante.color = (.8, .9, 1)
    try: kante.use_shadow = False
    except Exception: pass
    o2 = bpy.data.objects.new("kante", kante); s.collection.objects.link(o2)
    o2.rotation_euler = Vector((.7, .55, .5)).to_track_quat('Z', 'Y').to_euler()
    try: s.view_settings.look = 'Medium High Contrast'
    except Exception: pass
    kam = bpy.data.cameras.new("kamera"); kam.type = 'ORTHO'
    k = bpy.data.objects.new("kamera", kam); s.collection.objects.link(k); s.camera = k
    k.rotation_euler = (math.radians(60), 0, math.radians(45))
    boden = flaeche("boden", 30); boden.is_shadow_catcher = True
    return s

def kamera(breit, hoch, ax, ay, ppu=PPU, neig=60):
    """Der Nullpunkt der Welt landet im Bild bei (ax | ay). neig 60 ist die Schrägsicht des Spiels (30 Grad von oben).
    Pidi wird flacher aufgenommen (neig 76): So sieht man ihn von vorn wie in der Vorlage, nicht von oben"""
    s = bpy.context.scene
    k = s.camera
    k.rotation_euler = (math.radians(neig), 0, math.radians(45))
    m = k.rotation_euler.to_matrix()
    rechts, auf, sicht = m @ Vector((1, 0, 0)), m @ Vector((0, 1, 0)), m @ Vector((0, 0, -1))
    teiler = 3 if PROBE else 1
    s.render.resolution_x = breit // teiler; s.render.resolution_y = hoch // teiler
    k.data.ortho_scale = max(breit, hoch) / ppu
    mitte = rechts * ((breit / 2 - ax) / ppu) + auf * ((ay - hoch / 2) / ppu)
    k.location = mitte - sicht * 30

def male(pfad):
    bpy.context.scene.render.filepath = os.path.abspath(pfad)
    bpy.ops.render.render(write_still=True)
    sauber(pfad)

SCHATTEN = (14, 30, 22)      # Schattenfarbe: dunkles Blaugrün, passt auf Wiese, Sand und Weg
def sauber(pfad):
    """Nacharbeit: Der Boden fängt neben dem Schatten auch helles Streulicht, das gäbe einen milchigen Hof auf der Wiese.
    Außerhalb des Gegenstands bleibt deshalb nur die Verdunklung übrig, in einer festen Schattenfarbe.
    Zum Bildrand läuft alles weich aus."""
    import numpy as np, cv2
    from PIL import Image
    bild = np.array(Image.open(pfad).convert("RGBA"))
    a = bild[:, :, 3].astype(np.float32)
    fest = cv2.dilate((a > 200).astype(np.uint8), np.ones((7, 7), np.uint8)) > 0
    hell = bild[:, :, :3].max(axis=2).astype(np.float32) / 255
    a[~fest] *= np.clip(1 - hell[~fest] * 1.6, 0, 1) * .8
    a[~fest] = np.clip((a[~fest] - 14) * 1.12, 0, 255)       # den ganz schwachen, weiten Hof des Himmelslichts weglassen
    bild[~fest, :3] = SCHATTEN
    h, w = a.shape; rand = 12
    blende = np.minimum(np.minimum(np.arange(w), np.arange(w)[::-1])[None, :], np.minimum(np.arange(h), np.arange(h)[::-1])[:, None])
    bild[:, :, 3] = (a * np.clip(blende / rand, 0, 1)).astype(np.uint8)
    Image.fromarray(bild).save(pfad)

def raeume():
    for o in list(bpy.data.objects):
        if o.name not in ("sonne", "kante", "kamera", "boden"): bpy.data.objects.remove(o, do_unlink=True)

# ---------- Knete ----------
_stoffe = {}
def knete(farbe, rau=.6, huckel=.35, glanz=0.0, sss=0.0):
    schluessel = (tuple(farbe), rau, huckel, glanz, sss)
    if schluessel in _stoffe: return _stoffe[schluessel]
    m = bpy.data.materials.new("knete"); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = rau
    if "Coat Weight" in b.inputs: b.inputs["Coat Weight"].default_value = glanz
    if sss > 0 and "Subsurface Weight" in b.inputs:      # Licht dringt ein Stück ein: weiche, warme Schatten wie bei echter Knete
        b.inputs["Subsurface Weight"].default_value = sss; b.inputs["Subsurface Radius"].default_value = (1.0, .35, .2); b.inputs["Subsurface Scale"].default_value = .06
    ort = nt.nodes.new("ShaderNodeTexCoord")
    fein = nt.nodes.new("ShaderNodeTexNoise"); fein.inputs["Scale"].default_value = 42; fein.inputs["Detail"].default_value = 5
    grob = nt.nodes.new("ShaderNodeTexNoise"); grob.inputs["Scale"].default_value = 5; grob.inputs["Detail"].default_value = 2
    nt.links.new(ort.outputs["Object"], fein.inputs["Vector"]); nt.links.new(ort.outputs["Object"], grob.inputs["Vector"])
    summe = nt.nodes.new("ShaderNodeMath"); summe.operation = 'ADD'
    nt.links.new(fein.outputs[0], summe.inputs[0]); nt.links.new(grob.outputs[0], summe.inputs[1])
    beule = nt.nodes.new("ShaderNodeBump"); beule.inputs["Strength"].default_value = huckel; beule.inputs["Distance"].default_value = .012
    nt.links.new(summe.outputs[0], beule.inputs["Height"]); nt.links.new(beule.outputs[0], b.inputs["Normal"])
    # sanfte Farbflecken wie bei handgekneteter Masse
    misch = nt.nodes.new("ShaderNodeMixRGB"); misch.blend_type = 'MULTIPLY'; misch.inputs[1].default_value = (*farbe, 1)
    rampe = nt.nodes.new("ShaderNodeValToRGB"); rampe.color_ramp.elements[0].position = .3; rampe.color_ramp.elements[0].color = (.86, .86, .86, 1); rampe.color_ramp.elements[1].position = .7
    nt.links.new(grob.outputs[0], rampe.inputs[0]); nt.links.new(rampe.outputs[0], misch.inputs[2]); misch.inputs[0].default_value = 1
    nt.links.new(misch.outputs[0], b.inputs["Base Color"])
    _stoffe[schluessel] = m
    return m

def _objekt(name, bm, farbe, glatt=True, **stoff):
    me = bpy.data.meshes.new(name); bm.to_mesh(me); bm.free()
    for p in me.polygons: p.use_smooth = glatt
    o = bpy.data.objects.new(name, me); bpy.context.scene.collection.objects.link(o)
    if farbe is not None: me.materials.append(knete(farbe, **stoff))
    return o

def weich(o, rund=.03, stufen=2, wellig=.006, groesse=.25):
    """Runde Kanten und leichte Dellen: sieht nach Hand geformt aus"""
    if rund > 0:
        b = o.modifiers.new("kante", 'BEVEL'); b.width = rund; b.segments = 3; b.limit_method = 'ANGLE'
    if stufen > 0:
        u = o.modifiers.new("fein", 'SUBSURF'); u.levels = stufen; u.render_levels = stufen
    if wellig > 0:
        t = bpy.data.textures.new("delle", 'CLOUDS'); t.noise_scale = groesse
        d = o.modifiers.new("delle", 'DISPLACE'); d.texture = t; d.strength = wellig; d.mid_level = .5; d.texture_coords = 'GLOBAL'
    return o

def flaeche(name, gr):
    bm = bmesh.new(); bmesh.ops.create_grid(bm, x_segments=1, y_segments=1, size=gr / 2)
    return _objekt(name, bm, None, False)

def kasten(gr, ort, farbe, rund=.03, dreh=(0, 0, 0), stufen=1, wellig=.005, **stoff):
    bm = bmesh.new(); bmesh.ops.create_cube(bm, size=1)
    bmesh.ops.scale(bm, vec=gr, verts=bm.verts)
    o = _objekt("kasten", bm, farbe, **stoff); o.location = ort; o.rotation_euler = dreh
    return weich(o, min(rund, min(gr) * .45), stufen, wellig)

def kugel(radien, ort, farbe, dreh=(0, 0, 0), wellig=.0, groesse=.25, teile=3, **stoff):
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=teile, radius=1)
    if isinstance(radien, (int, float)): radien = (radien, radien, radien)
    bmesh.ops.scale(bm, vec=radien, verts=bm.verts)
    o = _objekt("kugel", bm, farbe, **stoff); o.location = ort; o.rotation_euler = dreh
    return weich(o, 0, 1, wellig, groesse)

def walze(r1, r2, hoehe, ort, farbe, dreh=(0, 0, 0), ecken=20, rund=.012, wellig=.004, **stoff):
    """steht auf ihrem Fuß bei 'ort'"""
    bm = bmesh.new(); bmesh.ops.create_cone(bm, cap_ends=True, cap_tris=False, segments=ecken, radius1=r1, radius2=r2, depth=hoehe)
    bmesh.ops.translate(bm, vec=(0, 0, hoehe / 2), verts=bm.verts)
    o = _objekt("walze", bm, farbe, **stoff); o.location = ort; o.rotation_euler = dreh
    return weich(o, rund, 1, wellig)

def profil(punkte, laenge, ort, farbe, rund=.03, **stoff):
    """Umriss in (y, z), entlang x gezogen: Hauswand mit Giebel"""
    bm = bmesh.new()
    vorn = [bm.verts.new((laenge / 2, y, z)) for y, z in punkte]
    hinten = [bm.verts.new((-laenge / 2, y, z)) for y, z in punkte]
    bm.faces.new(vorn); bm.faces.new(list(reversed(hinten)))
    n = len(punkte)
    for i in range(n): bm.faces.new([vorn[(i + 1) % n], vorn[i], hinten[i], hinten[(i + 1) % n]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = _objekt("profil", bm, farbe, **stoff); o.location = ort
    return weich(o, rund, 2, .006)

def gruppe(name, teile, ort=(0, 0, 0)):
    leer = bpy.data.objects.new(name, None); bpy.context.scene.collection.objects.link(leer); leer.location = ort
    for t in teile: t.parent = leer
    return leer

# ---------- Farben ----------
LACHS, LACHS_D = (.94, .34, .2), (.86, .29, .17)
CREME, ROT, HOLZ, HOLZ_D = (.93, .8, .56), (.78, .07, .05), (.6, .36, .16), (.42, .24, .1)
STEIN, BLAU, GRUEN, GRUEN_H, WEISS = (.5, .51, .56), (.2, .55, .9), (.2, .52, .1), (.36, .66, .14), (.92, .92, .9)
GELB, SCHWARZ = (.98, .72, .08), (.02, .02, .025)

# ---------- Modelle ----------
def reif(radius, dicke, ort, farbe, dreh=(0, 0, 0), **stoff):
    """Geschlossener Ring aus einer runden Wurst, liegt flach in der Ebene x/y"""
    kurve = bpy.data.curves.new("reif", 'CURVE'); kurve.dimensions = '3D'
    sp = kurve.splines.new('NURBS'); n = 12; sp.points.add(n - 1)
    for i, q in enumerate(sp.points):
        a = i * math.tau / n; q.co = (math.cos(a) * radius * 1.04, math.sin(a) * radius * 1.04, 0, 1)
    sp.use_cyclic_u = True; sp.order_u = 4
    kurve.bevel_depth = dicke; kurve.bevel_resolution = 4; kurve.resolution_u = 8
    kurve.materials.append(knete(farbe, **stoff))
    o = bpy.data.objects.new("reif", kurve); bpy.context.scene.collection.objects.link(o)
    o.location = ort; o.rotation_euler = dreh
    return o

def stab(von, bis, r, farbe, **stoff):
    von, bis = Vector(von), Vector(bis)
    o = walze(r, r, (bis - von).length, von, farbe, ecken=10, rund=r * .4, wellig=0, **stoff)
    o.rotation_euler = (bis - von).to_track_quat('Z', 'Y').to_euler()
    return o

def blume(ort, farbe, gr=1.0):
    x, y, z = ort
    walze(.008 * gr, .006 * gr, .09 * gr, (x, y, z), (.12, .4, .06), ecken=6, rund=0, wellig=0)
    for i in range(5):
        a = i * math.tau / 5
        kugel((.024 * gr, .024 * gr, .013 * gr), (x + math.cos(a) * .028 * gr, y + math.sin(a) * .028 * gr, z + .094 * gr), farbe, teile=2, huckel=.1)
    kugel(.017 * gr, (x, y, z + .1 * gr), (1.0, .68, .04), teile=2, huckel=0)
    kugel((.032 * gr, .015 * gr, .006 * gr), (x + .026 * gr, y - .01 * gr, z + .034 * gr), (.17, .46, .05), dreh=(0, -.5, -.4), teile=2)

def gras(ort, n=4, gr=1.0):
    x, y, z = ort
    for k in range(n):
        a = k * 2.4 + x * 20
        walze(.017 * gr, .003 * gr, (.06 + .028 * (k % 3)) * gr, (x + math.cos(a) * .02 * gr, y + math.sin(a) * .02 * gr, z), (.2, .52, .08) if k % 2 else (.13, .4, .05),
              dreh=(math.cos(a) * .4, math.sin(a) * .4, 0), ecken=6, rund=0, wellig=0)

def stein(ort, r, ton=1.0):
    kugel((r, r * .85, r * .62), (ort[0], ort[1], ort[2] + r * .35), tuple(c * ton for c in STEIN), dreh=(0, 0, ort[0] * 9 + ort[1] * 5), wellig=.012, groesse=.07, teile=3)

def busch(ort, r, beeren=None):
    x, y, z = ort
    for i, (dx, dy, dz, q) in enumerate(((0, 0, .6, 1), (.6, .1, .45, .75), (-.55, -.15, .45, .8), (.1, -.6, .4, .72), (-.1, .55, .45, .7))):
        kugel(r * q, (x + dx * r, y + dy * r, z + dz * r), (.1, .36, .04) if i % 2 else (.15, .44, .05), wellig=.02, groesse=.1, teile=3, huckel=.5)
    if beeren:
        for i in range(6):
            a = i * 1.9 + .4
            kugel(r * .15, (x + math.cos(a) * r * .8 + r * .2, y + math.sin(a) * r * .8 - r * .25, z + r * (.7 + .3 * math.sin(i * 2.1))), beeren, teile=2, glanz=.6, huckel=0)

def pilz(ort, gr=1.0):
    x, y, z = ort
    walze(.02 * gr, .015 * gr, .055 * gr, (x, y, z), (.95, .92, .85), ecken=8, rund=.004, wellig=0)
    kugel((.05 * gr, .05 * gr, .032 * gr), (x, y, z + .065 * gr), (.85, .08, .06), teile=3, glanz=.5, huckel=.1)
    for i in range(4):
        a = i * 1.7 + .3
        kugel(.009 * gr, (x + math.cos(a) * .028 * gr, y + math.sin(a) * .028 * gr, z + .086 * gr), (1, 1, 1), teile=2, huckel=0)

def haus():
    """Wohnhaus Stufe 1 nach dem Knet-Bausatz: Feldsteinsockel, Fachwerk, dicke Dachziegel, Fensterläden, Blumenkasten, Laterne, Rauch"""
    b, t, h, g = .66, .7, .46, .42          # Breite (y), Tiefe (x), Wandhöhe, Giebelhöhe
    WAND, BALKEN, LADEN, PUTZ = (.95, .82, .6), (.3, .15, .06), (.1, .42, .3), (.99, .93, .8)
    rng = random.Random(4)
    # Sockel aus Feldsteinen
    kasten((t + .05, b + .05, .1), (0, 0, .05), tuple(c * .8 for c in STEIN), rund=.03)
    for i in range(8):
        stein((t / 2 + .035, -b / 2 + .05 + i * (b - .1) / 7, 0), .042 + .014 * rng.random(), .8 + .4 * rng.random())
        stein((-t / 2 + .05 + i * (t - .1) / 7, -b / 2 - .035, 0), .042 + .014 * rng.random(), .8 + .4 * rng.random())
    profil([(-b / 2, .06), (b / 2, .06), (b / 2, h), (0, h + g), (-b / 2, h)], t, (0, 0, 0), WAND, rund=.04)
    # Fachwerk: Eckpfosten, Schwellen, Balken unter Giebel und Traufe, Streben im Giebel
    for x, y in ((t / 2, -b / 2), (t / 2, b / 2), (-t / 2, -b / 2)):
        kasten((.075, .075, h - .06), (x, y, .09 + (h - .06) / 2), BALKEN, rund=.022, wellig=.007)
    kasten((.05, b + .03, .06), (t / 2 + .014, 0, h + .005), BALKEN, rund=.02, wellig=.006)
    kasten((t + .03, .05, .06), (0, -b / 2 - .014, h - .012), BALKEN, rund=.02, wellig=.006)
    kasten((t + .03, .05, .05), (0, -b / 2 - .014, .125), BALKEN, rund=.018)
    kasten((.05, b + .03, .05), (t / 2 + .014, 0, .125), BALKEN, rund=.018)
    kasten((.045, .05, g * .52), (t / 2 + .014, 0, h + g * .78), BALKEN, rund=.018)                   # Firstständer
    kasten((.05, .05, h - .16), (.02, -b / 2 - .014, .1 + (h - .1) / 2), BALKEN, rund=.018)            # Pfosten in der Seitenwand
    # Tür mit Bogen: Rahmen, drei Bretter, Querriegel, Knauf, Stufe, Trittsteine
    ty = -.15
    kasten((.05, .25, .34), (t / 2 + .016, ty, .255), BALKEN, rund=.075)
    for k in range(3): kasten((.04, .06, .27), (t / 2 + .036, ty + (k - 1) * .063, .235), tuple(c * (.9 + .14 * (k % 2)) for c in HOLZ), rund=.022, wellig=.004)
    kasten((.03, .2, .026), (t / 2 + .052, ty, .31), BALKEN, rund=.01); kasten((.03, .2, .026), (t / 2 + .052, ty, .16), BALKEN, rund=.01)
    kugel(.018, (t / 2 + .066, ty + .062, .235), GELB, glanz=.8, huckel=0)
    kasten((.14, .3, .055), (t / 2 + .09, ty, .035), STEIN, rund=.022)
    stein((t / 2 + .23, ty - .03, -.01), .07, 1.15); stein((t / 2 + .36, ty + .04, -.012), .06, 1.0)
    # Laterne über der Tür
    kasten((.07, .025, .025), (t / 2 + .04, ty, .5), BALKEN, rund=.008)
    kasten((.05, .05, .065), (t / 2 + .075, ty, .455), (1, .78, .2), rund=.016, glanz=.7, huckel=0, rau=.2)
    kasten((.072, .072, .02), (t / 2 + .075, ty, .494), BALKEN, rund=.008); kasten((.06, .06, .016), (t / 2 + .075, ty, .418), BALKEN, rund=.006)
    # rundes Fenster im Giebel
    rund = reif(.058, .017, (t / 2 + .022, .0, h + g * .3), BALKEN, dreh=(0, math.pi / 2, 0))
    kugel((.012, .054, .054), (t / 2 + .014, .0, h + g * .3), BLAU, glanz=.9, rau=.2, huckel=0)
    kasten((.03, .012, .1), (t / 2 + .022, 0, h + g * .3), BALKEN, rund=.005); kasten((.03, .1, .012), (t / 2 + .022, 0, h + g * .3), BALKEN, rund=.005)
    def fenster(ort, quer, kiste):
        """quer 0: Giebelseite (+x), 1: Traufseite (-y). Mit Sprossen, Läden und Blumenkasten"""
        w = 0 if quer == 0 else math.radians(-90)
        def pu(dx, dy, dz): return Vector(ort) + (Vector((dx, dy, dz)) if quer == 0 else Vector((dy, -dx, dz)))      # dx aus der Wand, dy an der Wand entlang
        kasten((.045, .2, .2), pu(0, 0, 0), BALKEN, rund=.026, dreh=(0, 0, w))
        kasten((.03, .14, .14), pu(.016, 0, 0), BLAU, rund=.015, dreh=(0, 0, w), glanz=.9, rau=.2, huckel=0)
        kasten((.036, .016, .14), pu(.022, 0, 0), PUTZ, rund=.006, dreh=(0, 0, w)); kasten((.036, .14, .016), pu(.022, 0, 0), PUTZ, rund=.006, dreh=(0, 0, w))
        for s_ in (-1, 1):
            kasten((.026, .08, .2), pu(.022, s_ * .15, 0), LADEN, rund=.016, dreh=(0, 0, w - s_ * .3), wellig=.004)
            kasten((.012, .05, .016), pu(.04, s_ * .155, .05), tuple(c * .7 for c in LADEN), rund=.005, dreh=(0, 0, w - s_ * .3)); kasten((.012, .05, .016), pu(.04, s_ * .155, -.05), tuple(c * .7 for c in LADEN), rund=.005, dreh=(0, 0, w - s_ * .3))
        if kiste:
            kasten((.075, .23, .055), pu(.05, 0, -.135), HOLZ, rund=.02, dreh=(0, 0, w), wellig=.004)
            for i, f in enumerate(((1, .3, .5), (1, .72, .08), (.95, .22, .28))):
                q = pu(.055, (i - 1) * .072, -.115)
                kugel((.036, .036, .028), q, (.14, .42, .05), teile=2, wellig=.012, groesse=.05, huckel=.5)
                blume((q.x, q.y, q.z), f, .72)
    fenster((t / 2 + .014, .17, .3), 0, True)
    fenster((-.17, -b / 2 - .014, .29), 1, True); fenster((.2, -b / 2 - .014, .29), 1, False)
    # Dach: je Seite vier Reihen dicker, runder Ziegel in leicht wechselnden Tönen
    neigung = math.atan2(g + .07, b / 2 + .075)
    lang = math.hypot(g + .07, b / 2 + .075) + .02
    for seite in (-1, 1):
        for reihe in range(4):
            a = (reihe + .5) / 4
            y = seite * (a * (b / 2 + .075)); z = h + g + .035 - a * (g + .07) + .014 * reihe
            for k in range(6):
                x = (k - 2.5) * (t + .22) / 6 + (.035 if reihe % 2 else -.035)
                ton = tuple(c * (1 + .13 * (rng.random() - .5) * 2) for c in ROT)
                kasten(((t + .22) / 6 - .006, lang / 4 + .045, .09), (x, y, z), ton, rund=.034, dreh=(seite * -neigung, 0, rng.uniform(-.04, .04)), wellig=.006)
        # heller Ortgang am Giebel
        kasten((.04, lang + .02, .05), (t / 2 + .125, seite * (b / 2 + .075) / 2, h + g / 2 - .04), PUTZ, rund=.016, dreh=(seite * -neigung, 0, 0))
    for k in range(7):     # Firstziegel wie aufgereihte Halbschalen
        kugel((.085, .075, .055), ((k - 3) * (t + .2) / 7, 0, h + g + .075), tuple(c * (.82 + .1 * (k % 2)) for c in ROT), teile=3, wellig=.006, groesse=.1)
    for x, y in ((-.2, -.22), (.14, -.34)):      # Moospolster aus kleinen Klümpchen
        for dx, dy, r in ((0, 0, .032), (.04, .012, .024), (-.03, .03, .02), (.012, -.035, .018)):
            zz = h + g + .035 - (abs(y + dy) / (b / 2 + .075)) * (g + .07) + .068
            kugel((r, r, r * .6), (x + dx, y + dy, zz), (.13, .33, .06), teile=2, wellig=.008, groesse=.03, huckel=.6)
    # Schornstein aus Steinen, darüber zwei Rauchwölkchen
    kasten((.13, .13, .3), (-.18, .13, h + g - .03), STEIN, rund=.025, wellig=.008)
    for i, (dx, dy, dz) in enumerate(((.066, -.03, .06), (.066, .03, -.03), (-.03, -.066, .0), (.03, -.066, .09))):
        kugel((.03, .035, .026) if abs(dx) > .05 else (.035, .03, .026), (-.18 + dx, .13 + dy, h + g + dz), tuple(c * (.75 + .5 * rng.random()) for c in STEIN), teile=2, wellig=.008, groesse=.05)
    kasten((.17, .17, .05), (-.18, .13, h + g + .13), tuple(c * .75 for c in STEIN), rund=.022)
    for dx, dz, r in ((.0, .23, .05), (-.03, .32, .065), (.02, .43, .05)):
        kugel(r, (-.18 + dx, .13 + dx, h + g + dz), (.96, .96, .97), teile=3, wellig=.012, groesse=.06, rau=.7, huckel=.2)
    # Drumherum: Apfelkorb, Beerenbusch, Blumen, Gras, Steine
    walze(.06, .08, .085, (-.02, -b / 2 - .15, 0), (.62, .38, .14), ecken=14, rund=.015, wellig=.006)
    reif(.08, .013, (-.02, -b / 2 - .15, .085), (.45, .25, .09)); reif(.068, .009, (-.02, -b / 2 - .15, .04), (.45, .25, .09))
    for dx, dy, dz in ((0, 0, .09), (.04, .02, .08), (-.035, .025, .08), (.0, -.04, .08)): apfel((-.02 + dx, -b / 2 - .15 + dy, dz - .02), .32)
    busch((-t / 2 - .04, -b / 2 - .1, 0), .1, (.2, .12, .6))
    for x, y, f in ((t / 2 + .12, .3, (1, .3, .5)), (t / 2 + .2, .2, (1, 1, 1)), (t / 2 + .06, .38, (1, .72, .08)), (.3, -b / 2 - .16, (1, 1, 1))): blume((x, y, 0), f, .9)
    for x, y in ((t / 2 + .16, .34), (t / 2 + .1, -.38), (.36, -b / 2 - .1), (-.3, -b / 2 - .2), (t / 2 + .3, -.3)): gras((x, y, 0), 4)

def baum():
    """Apfelbaum nach dem Knet-Blatt: dicker kurzer Stamm mit Rinde und Astloch, runde Krone aus Blattpolstern, am Fuß Gras, Blumen, Pilz"""
    STAMM, RINDE = (.36, .17, .07), (.2, .09, .035)
    rng = random.Random(11)
    walze(.15, .09, .5, (0, 0, 0), STAMM, ecken=16, wellig=.016)
    for w in range(6):   # Wurzeln
        a = w * math.tau / 6 + .4
        kugel((.12, .055, .07), (math.cos(a) * .14, math.sin(a) * .14, .04), STAMM, dreh=(0, 0, a), wellig=.01, groesse=.1)
    for w in range(8):   # Rillen in der Rinde
        a = w * math.tau / 8 + .2
        bogen([(math.cos(a + d) * (.147 - z * .118), math.sin(a + d) * (.147 - z * .118), z) for z, d in ((.09, 0), (.21, .1), (.34, -.06), (.45, .04))], .008, RINDE)
    blick = Vector((1, -1, 0)).normalized()
    reif(.036, .013, blick * .118 + Vector((0, 0, .27)), tuple(c * 1.25 for c in STAMM), dreh=blick.to_track_quat('Z', 'Y').to_euler())     # Astloch
    loch = kugel((.03, .03, .012), blick * .112 + Vector((0, 0, .27)), (.08, .035, .015), teile=2, huckel=0); loch.rotation_euler = blick.to_track_quat('Z', 'Y').to_euler()
    ast = stab((.05, .06, .36), (.2, .2, .52), .03, STAMM)                                                                                # Aststummel
    # Krone: große Polster, darauf viele kleine Blattpolster und einzelne Blätter
    polster = ((0, 0, 1.02, .37), (.28, .05, .86, .29), (-.27, -.06, .88, .3), (.03, -.29, .84, .29), (-.05, .28, .88, .29),
               (.13, -.1, 1.25, .26), (-.15, .07, 1.21, .26), (.23, -.25, 1.05, .21), (-.23, -.25, 1.06, .22))
    gruen = ((.07, .29, .03), (.11, .37, .04), (.17, .46, .05), (.24, .54, .07))
    for i, (x, y, z, r) in enumerate(polster):
        kugel(r, (x, y, z), gruen[1] if i % 2 else gruen[0], wellig=.03, groesse=.16, teile=4, huckel=.5)
    for i in range(95):
        x, y, z, r = polster[rng.randrange(len(polster))]
        d = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(.25, 1))).normalized()
        ort = Vector((x, y, z)) + d * r * .93
        if ort.z < .62: continue
        q = rng.uniform(.05, .085)
        ton = gruen[3] if d.z > .55 else (gruen[2] if d.z > .0 else gruen[1])
        k = kugel((q, q, q * .62), ort, tuple(c * rng.uniform(.9, 1.1) for c in ton), teile=2, wellig=.008, groesse=.05, huckel=.5)
        k.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    for i in range(16):   # einzelne Blätter, die aus der Krone ragen
        x, y, z, r = polster[rng.randrange(len(polster))]
        d = Vector((rng.gauss(0, 1), rng.gauss(0, 1), rng.gauss(.1, .8))).normalized()
        k = kugel((.03, .012, .055), Vector((x, y, z)) + d * (r + .03), gruen[3], teile=2, huckel=.2)
        k.rotation_euler = d.to_track_quat('Z', 'Y').to_euler()
    # am Fuß
    for x, y in ((.24, -.2), (-.26, -.16), (.1, .3), (.34, .08), (-.12, -.32)): gras((x, y, 0), 4)
    blume((.3, -.3, 0), (1, 1, 1), .95); blume((-.2, -.34, 0), (1, .3, .5), .9); blume((.38, -.1, 0), (1, .72, .08), .8)
    pilz((.02, -.3, 0), 1.1); pilz((.1, -.36, 0), .7)
    stein((-.32, -.02, 0), .06, 1.0); stein((.3, .22, 0), .045, 1.2)

def kapsel():
    """Landekapsel nach dem Knet-Blatt: weißes Ei mit Plattennähten, rot-weißes Band, Bullauge mit Nieten, rote Tür mit Leiter, dicke Beine, Fahne"""
    blick = Vector((1, -1, 0)).normalized(); quer = Vector((1, 1, 0)).normalized(); oben = Vector((0, 0, 1))
    drehung = blick.to_track_quat('Z', 'Y').to_euler()
    HELL, GRAU, DUNKEL = (.93, .93, .9), (.42, .44, .5), (.16, .17, .2)
    MZ, RX, RZ = .7, .3, .44
    def rad(z): return RX * math.sqrt(max(1 - ((z - MZ) / RZ) ** 2, 0))
    kugel((RX, RX, RZ), (0, 0, MZ), HELL, wellig=.004, teile=4, rau=.4, huckel=.2, glanz=.3)
    # Plattennähte: zwei Ringe und sechs Längsnähte
    for z in (.9, 1.02): reif(rad(z) + .002, .0065, (0, 0, z), GRAU)
    for i in range(6):
        a = math.radians(15 + i * 60)
        bogen([(math.cos(a) * (rad(z) + .003), math.sin(a) * (rad(z) + .003), z) for z in (.53, .66, .78, .9)], .006, GRAU)
    # rot-weiß gestreiftes Band
    n = 18; rb = rad(.44) + .012
    for i in range(n):
        a = i * math.tau / n
        kasten((.05, math.tau * rb / n + .004, .13), (math.cos(a) * rb, math.sin(a) * rb, .43), ROT if i % 2 else HELL, rund=.02, dreh=(0, 0, a), wellig=.003, rau=.4)
    reif(rad(.5) + .01, .012, (0, 0, .5), GRAU); reif(rad(.365) + .012, .012, (0, 0, .365), GRAU)
    walze(.15, .1, .11, (0, 0, .17), DUNKEL, ecken=24, rund=.02)                         # Düse
    reif(.15, .014, (0, 0, .175), GRAU)
    # Bullauge mit acht Nieten
    mitte = Vector((0, 0, .82)) + blick * (rad(.82) - .02)
    for teil, radien, farbe, vor, stoff in (("ring", (.13, .13, .05), GRAU, 0, {}), ("glas", (.095, .095, .05), BLAU, .022, dict(glanz=1.0, rau=.1, huckel=0))):
        o = kugel(radien, mitte + blick * vor, farbe, teile=4, **stoff); o.rotation_euler = drehung
    for i in range(8):
        a = i * math.tau / 8 + .39
        kugel(.012, mitte + blick * .036 + (quer * math.cos(a) + oben * math.sin(a)) * .112, HELL, teile=2, glanz=.6, huckel=0)
    licht = kugel((.026, .034, .012), mitte + blick * .064 + oben * .036 - quer * .034, (1, 1, 1), teile=2, huckel=0); licht.rotation_euler = drehung
    kugel(.01, mitte + blick * .066 - oben * .03 + quer * .036, (1, 1, 1), teile=2, huckel=0)
    # Tür mit kleinem Fenster und Griff, davor eine Leiter
    tz = .56; tuer = mitte.copy(); tuer = Vector((0, 0, tz)) + blick * (rad(tz) - .005)
    o = kasten((.15, .17, .04), tuer, ROT, rund=.035, rau=.4); o.rotation_euler = drehung
    o = kasten((.17, .19, .02), tuer - blick * .008, GRAU, rund=.04); o.rotation_euler = drehung
    o = kugel((.032, .032, .012), tuer + blick * .022 + oben * .03, BLAU, teile=3, glanz=1.0, rau=.1, huckel=0); o.rotation_euler = drehung
    kugel(.013, tuer + blick * .028 - oben * .04 + quer * .04, GELB, teile=2, glanz=.8, huckel=0)
    for s_ in (-1, 1): stab(Vector((0, 0, .46)) + blick * .27 + quer * s_ * .05, Vector((0, 0, .02)) + blick * .5 + quer * s_ * .05, .012, GRAU)
    for k in range(4):
        w = (k + .5) / 4; q = Vector((0, 0, .46)).lerp(Vector((0, 0, .02)), w) + blick * (.27 + .23 * w)
        stab(q - quer * .055, q + quer * .055, .01, GRAU)
    # drei dicke Beine mit rotem Knie und Tellerfuß
    for i in range(3):
        a = math.radians(15 + i * 120)          # kein Bein vor der Leiter
        aus = Vector((math.cos(a), math.sin(a), 0))
        obn = Vector((0, 0, .36)) + aus * .2; knie = aus * .36 + Vector((0, 0, .22)); unten = aus * .43 + Vector((0, 0, .04))
        stab(obn, knie, .05, HELL, rau=.4); stab(knie, unten, .042, HELL, rau=.4)
        kugel(.06, knie, ROT, teile=3, rau=.4)
        kugel((.095, .095, .04), unten, GRAU, teile=3); kugel((.07, .07, .03), unten + Vector((0, 0, .025)), DUNKEL, teile=2)
    # Kappe, Fahnenstange mit Kugel, Wimpel
    kugel((.09, .09, .04), (0, 0, MZ + RZ - .012), ROT, teile=3, rau=.4)
    stab((0, 0, MZ + RZ), (0, 0, MZ + RZ + .36), .012, GRAU)
    kugel(.026, (0, 0, MZ + RZ + .37), GELB, teile=2, glanz=.7, huckel=0)
    bm = bmesh.new(); z0 = MZ + RZ + .33
    v = [bm.verts.new(p) for p in ((0, -.01, z0), (0, -.01, z0 - .15), (.2, -.01, z0 - .075), (0, .01, z0), (0, .01, z0 - .15), (.2, .01, z0 - .075))]
    bm.faces.new(v[:3]); bm.faces.new(v[3:][::-1]); bm.faces.new([v[0], v[3], v[5], v[2]]); bm.faces.new([v[1], v[2], v[5], v[4]]); bm.faces.new([v[0], v[1], v[4], v[3]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    f = _objekt("fahne", bm, GELB, glatt=False); weich(f, .006, 0, 0); f.rotation_euler = (0, 0, math.radians(-25))
    # Landeplatz: Steine, Gras, eine Blume
    for x, y, r in ((.46, -.1, .05), (-.1, -.5, .045), (.3, .42, .04)): stein((x, y, 0), r, 1.0)
    for x, y in ((.4, -.4), (-.3, -.44), (.5, .2)): gras((x, y, 0), 4)
    blume((.44, -.26, 0), (1, .72, .08), .85)

def apfel(ort=(0, 0, 0), gr=1.0):
    kugel((.13 * gr, .13 * gr, .115 * gr), Vector(ort) + Vector((0, 0, .115 * gr)), (.82, .06, .05), wellig=.004 * gr, groesse=.1, teile=3, glanz=.5, rau=.35, huckel=.15)
    walze(.012 * gr, .009 * gr, .06 * gr, Vector(ort) + Vector((0, 0, .215 * gr)), HOLZ_D, dreh=(.2, .15, 0), ecken=8, rund=0, wellig=0)
    kugel((.06 * gr, .03 * gr, .012 * gr), Vector(ort) + Vector((.05 * gr, -.01 * gr, .255 * gr)), GRUEN_H, dreh=(0, -.5, .3), teile=2)

def stamm():
    """Ware Stamm: liegendes Rundholz mit hellen Schnittflächen"""
    walze(.1, .1, .42, (-.21, 0, .1), (.36, .17, .07), dreh=(0, math.pi / 2, 0), ecken=18, rund=.02, wellig=.006)
    for x in (-.212, .212):
        walze(.082, .082, .012, (x - .006, 0, .1), (.85, .6, .3), dreh=(0, math.pi / 2, 0), ecken=18, rund=.004, wellig=0)
        walze(.035, .035, .014, (x - .007, 0, .1), (.6, .36, .16), dreh=(0, math.pi / 2, 0), ecken=14, rund=.004, wellig=0)

def brett():
    """Ware Brett: zwei helle Bretter übereinander"""
    kasten((.5, .17, .045), (0, 0, .03), (.8, .52, .22), rund=.014, wellig=.004)
    kasten((.5, .17, .045), (.03, .03, .08), (.88, .62, .3), rund=.014, dreh=(0, 0, .12), wellig=.004)

def stern():
    """Stern für die Leiste: schaut genau zur Kamera"""
    bm = bmesh.new()
    ecken = [bm.verts.new((math.sin(i * math.pi / 5) * (.3 if i % 2 == 0 else .15), math.cos(i * math.pi / 5) * (.3 if i % 2 == 0 else .15), 0)) for i in range(10)]
    mitte = bm.verts.new((0, 0, .09))
    for i in range(10): bm.faces.new([ecken[i], ecken[(i + 1) % 10], mitte])
    bm.faces.new(list(reversed(ecken)))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = _objekt("stern", bm, (1.0, .62, .02), rau=.4, huckel=.2, glanz=.5)
    weich(o, .03, 2, .004, .2)
    o.rotation_euler = (math.radians(60), 0, math.radians(45)); o.location = (0, 0, .4)

def hammer():
    """Werkzeug fürs Bauen: Holzstiel, grauer Kopf"""
    t = [walze(.03, .026, .44, (0, 0, 0), (.6, .36, .16), ecken=12, rund=.01, wellig=.003),
         kasten((.13, .3, .13), (0, 0, .44), (.34, .36, .42), rund=.03, wellig=.004, rau=.4, glanz=.3)]
    g = gruppe("hammer", t, (0, 0, .12)); g.rotation_euler = (.5, .35, math.radians(-30))

def bogen(punkte, dicke, farbe):
    """Eine runde Wurst entlang der Punkte: Brauen, Lächeln"""
    kurve = bpy.data.curves.new("bogen", 'CURVE'); kurve.dimensions = '3D'
    sp = kurve.splines.new('NURBS'); sp.points.add(len(punkte) - 1)
    for q, w in zip(sp.points, punkte): q.co = (w[0], w[1], w[2], 1)
    sp.use_endpoint_u = True; sp.order_u = 3
    kurve.bevel_depth = dicke; kurve.bevel_resolution = 4; kurve.use_fill_caps = True; kurve.resolution_u = 12
    kurve.materials.append(knete(farbe, rau=.4, huckel=0))
    o = bpy.data.objects.new("bogen", kurve); bpy.context.scene.collection.objects.link(o)
    return [o] + [kugel(dicke, w, farbe, teile=2, rau=.4, huckel=0) for w in (punkte[0], punkte[-1])]

def halbkugel(radien, ort, farbe, schnitt=0.0, dreh=(0, 0, 0), **stoff):
    """Kugel, oben bei 'schnitt' (-1 bis 1) glatt abgeschnitten: ein lachender Mund"""
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=3, radius=1)
    erg = bmesh.ops.bisect_plane(bm, geom=bm.verts[:] + bm.edges[:] + bm.faces[:], plane_co=(0, 0, schnitt), plane_no=(0, 0, 1), clear_outer=True)
    bmesh.ops.contextual_create(bm, geom=[e for e in erg["geom_cut"] if isinstance(e, bmesh.types.BMEdge)])
    bmesh.ops.scale(bm, vec=radien, verts=bm.verts)
    o = _objekt("halb", bm, farbe, **stoff); o.location = ort; o.rotation_euler = dreh
    return o

# Pidi, vierte Fassung: Ercans Zeichnung (konzept/stil/vorlage_pidi.png) ist das Maß. tools/blender/vorlage_messen.py vermisst sie,
# hier wird sie in Knete nachgebaut: Der Körper folgt dem gemessenen Umriss Zeile für Zeile, Augen, Pupillen, Lichter, Brauen und Mund
# werden aus der Blickrichtung des Spielbilds auf den Körper gesetzt. So liegt im Bild alles dort, wo es in der Zeichnung liegt.
# Die Hände sind eigene Bilder: Fäuste, die frei neben dem Körper schweben (wie bei Rayman).
V = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "pidi_vorlage.json")))
PH = .6                                              # Körperhöhe in Feldern
PIDI_B, PIDI_H, PIDI_X, PIDI_Y, PIDI_NEIG = 320, 384, 160, 344, 76        # Bildgröße, Standpunkt, Kameraneigung (flacher als das Spiel)
PIDI_DREH = -8                                       # so weit ist Pidi im Bild von vorn zur Kamera gedreht, wie in der Zeichnung
_n, _d = math.radians(PIDI_NEIG), math.radians(45 - PIDI_DREH)
P_RECHTS = Vector((math.cos(_d), math.sin(_d), 0))                                      # im Bild nach rechts, in Pidis eigenen Achsen
P_AUF = Vector((-math.sin(_d) * math.cos(_n), math.cos(_d) * math.cos(_n), math.sin(_n)))    # im Bild nach oben
P_SICHT = Vector((-math.sin(_d) * math.sin(_n), math.cos(_d) * math.sin(_n), -math.cos(_n)))  # Blickrichtung der Kamera
P_ZUR_KAMERA = Matrix((-P_SICHT, P_RECHTS, P_AUF)).transposed()                         # dreht ein Teil so, dass seine x-Achse zur Kamera zeigt
VS = PH * math.sin(_n) / (V["unten"] - V["oben"])    # Felder je Pixel der Zeichnung
VX0 = sum((z[1] + z[2]) / 2 for z in V["umriss"][-12:-2]) / 10      # Mitte des Körpers unten: dort steht Pidi
HAUT, HANDFARBE, MUNDFARBE, ZUNGE = (.89, .32, .2), (.6, .215, .13), (.2, .055, .035), (.6, .17, .13)
BRAUE = (.012, .01, .012)
_koerper_netz = None
AUGE_HINTEN_STRICH = 7                                     # Rückansicht: um so viel ist das Auge größer als gemessen (sein Strich), in Pixeln der Zeichnung

def _umriss_glatt():
    """Gemessener Umriss, geglättet (der Strich der Zeichnung ist nicht ganz ruhig), oben und unten als runde Kuppel statt als Kante"""
    u = [list(z) for z in V["umriss"]]
    for lauf in range(3):
        alt = [list(z) for z in u]
        for i in range(1, len(u) - 1):
            for k in (1, 2): u[i][k] = (alt[i - 1][k] + 2 * alt[i][k] + alt[i + 1][k]) / 4
    return u
_U = _umriss_glatt()
_Y1, _Y2 = V["oben"] + 58, V["unten"] - 62          # darüber und darunter: Kuppel

def _roh(y):
    for a, b in zip(_U, _U[1:]):
        if a[0] <= y <= b[0]:
            k = (y - a[0]) / (b[0] - a[0]); l = a[1] + (b[1] - a[1]) * k; r = a[2] + (b[2] - a[2]) * k
            return (r - l) / 2, (l + r) / 2
    z = _U[0] if y < _U[0][0] else _U[-1]
    return (z[2] - z[1]) / 2, (z[1] + z[2]) / 2

# Rechts unten (Ercan, 28.12.2026: „diesen unteren Bereich bitte abrunden“): Die Zeichnung hat am breitesten Punkt eine Ecke und läuft
# von dort gerade zur Standfläche. Ab knapp unter der Wange folgt der rechte Rand deshalb einem runden Bauch: weich hinaus bis zum
# breitesten Punkt, von dort als Ellipsenbogen bis ganz nach unten. Alles darüber (Augenpartie, Brauen) bleibt genau wie gemessen.
_RY0, _RYW, _RXW = 346, 440, 508                      # ab dieser Zeile rund; breitester Punkt: Zeile und Rand
_R_ALT, _M_ALT = _roh(_Y2)                            # gemessene Zeile, an der die Kuppel unten beginnt: für den linken Rand
_RX0 = sum(_roh(_RY0)); _RS0 = (_RX0 - sum(_roh(_RY0 - 12))) / 12      # Rand und seine Richtung dort, wo der runde Bauch ansetzt

def _rechts_rund(y):
    """Rechter Rand unterhalb der Wange, in Pixeln der Zeichnung"""
    if y <= _RYW:
        h = _RYW - _RY0; t = (y - _RY0) / h
        return (2 * t ** 3 - 3 * t ** 2 + 1) * _RX0 + (t ** 3 - 2 * t ** 2 + t) * h * _RS0 + (3 * t ** 2 - 2 * t ** 3) * _RXW
    t = min((y - _RYW) / (V["unten"] - _RYW), 1)
    return _M_ALT + (_RXW - _M_ALT) * math.sqrt(1 - t * t)
for _z in _U:
    if _z[0] > _RY0: _z[2] = _rechts_rund(_z[0])

# Rückansicht (Ercan, 28.12.2026: „Es ging mir um die Beule am Kopf“): In der Zeichnung gehört auf Augenhöhe das hintere Auge zum Umriss,
# es steht dort über den Kopf hinaus. Der Körper der Vorderseite folgt diesem Umriss, das Auge sitzt darauf. Von hinten ist das Auge
# abgewandt, dieselbe Wölbung sähe wie eine Beule am Kopf aus. Der Kopf der Rückansicht läuft dort deshalb ruhig durch, vom Hinterkopf
# bis in die Taille. Die Wölbung im Umriss macht wie in der Zeichnung das Auge selbst, das dahinter hervorschaut.
_HY0, _HY1 = 172, 334                                 # zwischen diesen Zeilen läuft der rechte Rand von hinten glatt
_HX0, _HX1 = sum(_roh(_HY0)), sum(_roh(_HY1))
_HS0, _HS1 = (_HX0 - sum(_roh(_HY0 - 12))) / 12, (sum(_roh(_HY1 + 6)) - _HX1) / 6

def _rechts_hinten(y):
    """Rechter Rand des Körpers in der Rückansicht, in Pixeln der Zeichnung"""
    if not _HY0 < y < _HY1: return sum(_roh(y))
    h = _HY1 - _HY0; t = (y - _HY0) / h
    return (2 * t ** 3 - 3 * t ** 2 + 1) * _HX0 + (t ** 3 - 2 * t ** 2 + t) * h * _HS0 + (3 * t ** 2 - 2 * t ** 3) * _HX1 + (t ** 3 - t ** 2) * h * _HS1

def _zeile(y, hinten=False):
    """Umriss in Höhe y der Zeichnung: [Halbmesser, Versatz der Mitte, Kuppel], die ersten beiden in Feldern. Kuppel: 1 = volle Tiefe, 0 = Spitze"""
    kuppel = 1.0
    if y < _Y1:
        r, m = _roh(_Y1); k = (_Y1 - y) / (_Y1 - V["oben"]); kuppel = math.sqrt(max(1 - k * k, 0)); r *= kuppel
    elif y > _Y2:
        k = (y - _Y2) / (V["unten"] - _Y2); kuppel = math.sqrt(max(1 - k * k, 0))
        links = _M_ALT - _R_ALT * kuppel; rechts = max(_rechts_rund(y), links)      # links wie bisher, rechts der runde Bauch
        r, m = (rechts - links) / 2, (rechts + links) / 2
    else:
        r, m = _roh(y)
        if hinten and _HY0 < y < _HY1:
            links = m - r; rechts = _rechts_hinten(y); r, m = (rechts - links) / 2, (rechts + links) / 2
    return r * VS, (m - VX0) * VS, kuppel

def auf_haut(px, py, vor=0.0, hinten=False):
    """Punkt der Zeichnung (in ihren Pixeln) auf der Körperoberfläche, gesehen aus der Kamera des Spielbilds. vor: so weit von der Haut weg.
    hinten: der Punkt auf der abgewandten Seite (für Teile, die in der Rückansicht hinter dem Körper liegen)"""
    s_ = -1 if hinten else 1
    for versuch in range(12):
        start = P_RECHTS * ((px - VX0) * VS) + P_AUF * ((V["unten"] - py) * VS) - P_SICHT * 3 * s_
        ort = _koerper_netz.ray_cast(start, P_SICHT * s_)[0]
        if ort is not None: return ort - P_SICHT * vor * s_
        px += 4 if px < VX0 else -4          # knapp neben dem Rand: ein Stück zur Mitte rücken
    return Vector((0, 0, PH / 2))

def zur_kamera(o, dreh=0.0):
    o.rotation_euler = (P_ZUR_KAMERA @ Matrix.Rotation(dreh, 3, 'X')).to_euler(); return o

def pidi(lid=1.0, blick=(0.0, 0.0), hinten=False, merke=False):
    """Pidi schaut nach +x. lid 1 = Augen offen, 0 = zu. blick verschiebt die Pupillen (rechts, oben) in Pixeln der Zeichnung. Ohne Hände"""
    global _koerper_netz, _koerper_roh
    from mathutils.bvhtree import BVHTree
    teile = []
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=5, radius=1)
    # Der Umriss gilt für die Blickrichtung des Spielbilds. Quer zum Blick folgt jede Schicht genau der Zeichnung (Breite und Mitte),
    # in der Tiefe ist sie ruhig und rund. So entsteht im Bild der gezeichnete Umriss, ohne Stufe auf der Vorderseite.
    quer_bild = P_RECHTS; zur_kam = Vector((P_RECHTS.y, -P_RECHTS.x, 0))
    hoehe = V["unten"] - V["oben"]
    for v in bm.verts:
        c = v.co.copy(); rund_ = math.hypot(c.x, c.y)
        y = V["oben"] + (1 - c.z) / 2 * hoehe                              # Zeile der Zeichnung
        r, versatz, kuppel = _zeile(y, hinten)
        k = (y - V["oben"]) / hoehe                                        # 0 oben, 1 unten
        tief = (.168 + .05 * k) * kuppel                                   # Tiefe: oben schlanker, unten voller, mit derselben Kuppel
        cx, cy = (c.x / rund_, c.y / rund_) if rund_ > 1e-6 else (0, 0)
        ort = quer_bild * (versatz + cx * r) + zur_kam * (cy * tief - .03 * (1 - k) ** 2)      # der Kopf lehnt eine Spur von der Kamera weg
        v.co = Vector((ort.x, ort.y, (V["unten"] - y) * VS / math.sin(_n)))
    for lauf in range(2): bmesh.ops.smooth_vert(bm, verts=bm.verts, factor=.5, use_axis_x=True, use_axis_y=True, use_axis_z=True)
    _koerper_netz = BVHTree.FromBMesh(bm)
    if merke: _koerper_roh = bm.copy()                # für die Kleidung: sie wird aus derselben Haut geschnitten
    koerper = _objekt("koerper", bm, HAUT, rau=.55, huckel=.2, sss=.3)
    weich(koerper, 0, 1, .003, .22); teile.append(koerper)
    if hinten:
        # Von hinten: derselbe Körper in derselben Stellung, so bleibt die typische Form. Das Gesicht ist auf der abgewandten Seite.
        # Das hintere Auge sitzt genau an seinem gezeichneten Platz und schaut hinter dem glatten Kopf hervor: Mit seinem Strich
        # (rund 7 Pixel) reicht es bis an den Umriss der Vorderseite. Kopf und Auge zusammen ergeben damit denselben Umriss wie von vorn.
        a = V["augen"][1]; rx, ry = (a[2] + AUGE_HINTEN_STRICH) * VS, (a[3] + AUGE_HINTEN_STRICH) * VS
        ort = P_RECHTS * ((a[0] - VX0) * VS) + P_AUF * ((V["unten"] - a[1]) * VS) + P_SICHT * .03
        teile.append(zur_kamera(kugel((rx * .4, rx, ry), ort, (1, 1, 1), teile=4, rau=.3, huckel=0, glanz=.5)))
        bq = V["brauen"][1]; by = sum(q[1] for q in bq) / len(bq); kante = _rechts_hinten(by)
        ort = P_RECHTS * ((kante - 4 - VX0) * VS) + P_AUF * ((V["unten"] - by) * VS) + P_SICHT * .02
        teile.append(zur_kamera(kugel((.008, 20 * VS, 9 * VS), ort, BRAUE, teile=3, rau=.4, huckel=0), .5))
        return gruppe("pidi", teile), PH
    # Augen: das vordere ist größer, wie in der Zeichnung. Pupillen und Lichter liegen auf dem Auge
    for i, (a, pu, li) in enumerate(zip(V["augen"], V["pupillen"], V["lichter"])):
        rx, ry = a[2] * VS * 1.04, a[3] * VS * 1.04; tief = rx * .42                 # flach wie ein Knopf, der ganze Rand bleibt sichtbar
        mitte = auf_haut(a[0], a[1]) - P_SICHT * (.012 if i == 0 else -.004)   # das vordere Auge liegt vor dem hinteren
        if lid > .3:
            teile.append(zur_kamera(kugel((tief, rx, ry * lid), mitte, (1, 1, 1), teile=4, rau=.3, huckel=0, glanz=.5)))
            dx, dy = (pu[0] - a[0] + blick[0]) * VS, (a[1] - pu[1] + blick[1]) * VS * lid
            vorn = tief * math.sqrt(max(1 - (dx / rx) ** 2 - (dy / (ry * lid)) ** 2, .05))
            prx, pry = pu[2] * VS, pu[3] * VS * lid
            pm = mitte + P_RECHTS * dx + P_AUF * dy - P_SICHT * (vorn - prx * .1)
            teile.append(zur_kamera(kugel((prx * .3, prx, pry), pm, SCHWARZ, teile=4, rau=.1, huckel=0, glanz=1)))
            lm = pm + P_RECHTS * ((li[0] - pu[0]) * VS) + P_AUF * ((pu[1] - li[1]) * VS * lid) - P_SICHT * (prx * .27)
            teile.append(zur_kamera(kugel((.004, li[2] * VS * 1.05, li[3] * VS * .5 * lid), lm, (1, 1, 1), teile=3, huckel=0), -.7))
        else:               # Auge zu: Lid in Hautfarbe, darauf ein Bogen
            teile.append(zur_kamera(kugel((tief, rx, ry), mitte, tuple(c * .9 for c in HAUT), teile=4, rau=.55, huckel=.2, sss=.3)))
            teile += bogen([mitte + P_RECHTS * (rx * k) - P_AUF * (ry * (.12 - .3 * k * k)) - P_SICHT * (tief * math.sqrt(1 - .7 * k * k) * 1.02) for k in (-.8, -.4, 0, .4, .8)], .008, BRAUE)
    # Brauen: Spalte für Spalte wie gemessen, mit ihrer Dicke: Keile, innen dick, außen spitz
    for punkte in V["brauen"]:
        bm = bmesh.new(); ringe = []
        for x, yc, dick in punkte:
            m = auf_haut(x, yc - (1 - lid) * 6, .007); halb = max(dick, 3) / 2 * VS * 1.3       # etwas dicker, das Glätten nimmt wieder weg
            ringe.append([bm.verts.new(m + P_AUF * (math.cos(w) * halb) - P_SICHT * (math.sin(w) * .008)) for w in (k * math.tau / 10 for k in range(10))])
        for ra, rb in zip(ringe, ringe[1:]):
            for k in range(10): bm.faces.new([ra[k], ra[(k + 1) % 10], rb[(k + 1) % 10], rb[k]])
        bm.faces.new(list(reversed(ringe[0]))); bm.faces.new(ringe[-1])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        braue = _objekt("braue", bm, BRAUE, rau=.4, huckel=0); weich(braue, 0, 1, 0); teile.append(braue)
    # Mund: oben gerade, unten rund, darin die Zunge. Als flache Einlage auf der Haut
    mx, my, mb, mh = V["mund"]
    def einlage(umriss_px, farbe, vor):
        bm = bmesh.new()
        ecken = [bm.verts.new(auf_haut(x, y, vor)) for x, y in umriss_px]
        mitte = bm.verts.new(auf_haut(sum(x for x, y in umriss_px) / len(umriss_px), sum(y for x, y in umriss_px) / len(umriss_px), vor + .003))
        for k in range(len(ecken)): bm.faces.new([ecken[k], ecken[(k + 1) % len(ecken)], mitte])
        bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
        teile.append(_objekt("einlage", bm, farbe, rau=.45, huckel=0))
    einlage([(mx - mb + 3, my), (mx + mb - 3, my)] + [(mx + math.cos(w) * mb, my + 4 + math.sin(w) * (mh - 4)) for w in (k * math.pi / 12 for k in range(13))], MUNDFARBE, .002)
    einlage([(mx + math.cos(w) * mb * .6, my + mh * .7 + math.sin(w) * mh * .24) for w in (k * math.tau / 14 for k in range(14))], ZUNGE, .004)
    return gruppe("pidi", teile), PH

def faust(hinten=False, farbe=None):
    """Pidis Hand genau wie in Ercans Zeichnung: Der gemessene Umriss der Faust wird zum runden Kissen aus Knete, am rechten Ende die Falte.
    Im Bild hat sie damit Form und Größe der Zeichnung. Gebaut in Bildachsen: x zur Kamera, y im Bild nach rechts, z nach oben.
    hinten: ohne Falte, für die Rückansicht"""
    hf = farbe or HANDFARBE                           # Handschuhe: dieselbe Faust in anderer Farbe
    cx, cy = V["hand"][2], V["hand"][3]; dick = V["hand"][1] * VS * .74
    bm = bmesh.new()
    rand = [((q[0] - cx) * VS, (cy - q[1]) * VS) for q in V["hand_umriss"]]
    vorn = [bm.verts.new((dick / 2, y, z)) for y, z in rand]; hint = [bm.verts.new((-dick / 2, y, z)) for y, z in rand]
    bm.faces.new(vorn); bm.faces.new(list(reversed(hint)))
    for i in range(len(rand)): bm.faces.new([vorn[i], hint[i], hint[(i + 1) % len(rand)], vorn[(i + 1) % len(rand)]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    o = _objekt("faust", bm, hf, rau=.55, huckel=.22, sss=.25)
    kante = o.modifiers.new("kante", 'BEVEL'); kante.width = dick * .46; kante.segments = 8; kante.limit_method = 'ANGLE'; kante.angle_limit = math.radians(50)
    neu_ = o.modifiers.new("verschmelzen", 'REMESH'); neu_.mode = 'VOXEL'; neu_.voxel_size = .003; neu_.use_smooth_shade = True
    glatt = o.modifiers.new("glatt", 'SMOOTH'); glatt.factor = .5; glatt.iterations = 5
    teile = [o]
    if not hinten and V["hand_falte"]:
        f = V["hand_falte"]; oben_, unten_ = f[0], f[-1]
        pfad = [(oben_[0] - .5, oben_[1] - 7)] + [tuple(q) for q in f] + [(unten_[0] + 1.5, unten_[1] + 7), (unten_[0] + 3.5, unten_[1] + 13)]
        # Die Falte liegt knapp vor der Faust: Aus Sicht der Kamera sitzt sie damit genau dort, wo sie gezeichnet ist
        teile += bogen([(dick / 2 + .003, (q[0] - cx) * VS, (cy - q[1]) * VS) for q in pfad], .0042, tuple(c * .4 for c in hf))
    return gruppe("faust", teile)

# Bilder für das Spiel. Hüpfen, Stauchen, Strecken, Atmen und die schwebenden Hände bewegt das Spiel stufenlos selbst (Insel._male_pidi_k4),
# gerendert wird nur, was sich in 3D ändert: Lider, Blick, Vorder- und Rückseite, dazu die Faust und der Schatten.
# ---------- Kleidung und Jobs (Ercan, 28.12.2026: „Wir müssen sie anziehen“, verschiedene Jobs und Aussehen, auch weiblich) ----------
# Jede Tracht ist ein eigenes Bild, das im Spiel über dem Körper liegt: so bleiben Blinzeln, Blick und Bewegung für alle gleich.
# Stoff entsteht aus derselben Haut wie der Körper, eine Spur dicker, und wird zugeschnitten. Darum sitzt er überall wie angegossen.
_koerper_roh = None
_ZUR_KAM_H = Vector((P_RECHTS.y, -P_RECHTS.x, 0))      # waagerecht zur Kamera hin
def _zh(y): return (V["unten"] - y) * VS / math.sin(_n)

def _halbraum(y, senke=0.0, oben=False, quer=0.0):
    """Schnittform: alles unter (oder über) der Zeile y der Zeichnung. Die Kamera schaut leicht von oben: Damit die Kante im Bild
    gerade in Zeile y liegt, steigt die Schnittebene zur Kamera hin an. senke > 0: die Kante hängt in der Bildmitte etwas durch
    (wie ein runder Ausschnitt), quer > 0: im Bild rechts tiefer"""
    n = (Vector((0, 0, 1)) + _ZUR_KAM_H * (senke - math.cos(_n) / math.sin(_n)) + P_RECHTS * math.tan(quer)).normalized()
    o = kasten((3, 3, 3), Vector((0, 0, _zh(y))) + n * (1.5 if oben else -1.5), None, rund=0, stufen=0, wellig=0)
    o.rotation_euler = n.to_track_quat('Z', 'Y').to_euler(); o.hide_render = True; o.visible_camera = False
    return o

def _stoff(dicke, formen, farbe, **stoff):
    """Stück der Haut, um 'dicke' aufgetragen, nur dort, wo alle Schnittformen es zulassen"""
    b = _koerper_roh.copy(); bmesh.ops.recalc_face_normals(b, faces=b.faces); b.normal_update()      # der Körper ist gespiegelt gebaut: Flächen erst nach außen drehen
    for v in b.verts: v.co += v.normal * dicke
    o = _objekt("stoff", b, farbe, **stoff); weich(o, 0, 1, .003, .22); o.modifiers["delle"].strength = -.003
    for f in formen:
        m = o.modifiers.new("schnitt", 'BOOLEAN'); m.operation = 'INTERSECT'; m.object = f; m.solver = 'EXACT'
    return [o] + list(formen)

def _flicken(umriss_px, farbe, vor=.009, **stoff):
    """aufgesetztes Stück an der Stelle der Zeichnung: Tasche, Punkt, Abzeichen"""
    bm = bmesh.new(); ecken = [bm.verts.new(auf_haut(x, y, vor)) for x, y in umriss_px]
    mitte = bm.verts.new(auf_haut(sum(x for x, y in umriss_px) / len(umriss_px), sum(y for x, y in umriss_px) / len(umriss_px), vor + .003))
    for k in range(len(ecken)): bm.faces.new([ecken[k], ecken[(k + 1) % len(ecken)], mitte])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return _objekt("flicken", bm, farbe, rau=.55, huckel=0, **stoff)

def _scheitel(x=247, y=46):
    """Punkt oben auf dem Kopf, in der Mitte der Tiefe"""
    return P_RECHTS * ((x - VX0) * VS) + _ZUR_KAM_H * -.03 + Vector((0, 0, _zh(y)))

def _kante(x, y=384, senke=.26):
    """Zeile, in der die Kante der Kleidung im Bild an der Stelle x liegt (Schätzung aus der Wölbung des Bauchs)"""
    return y + senke * .19 * math.sqrt(max(1 - ((x - 285) / 215) ** 2, 0)) * math.sin(_n) / VS

def _kleid(farbe, band, y=384, senke=.26, dick=.005):
    """Kleidung für den Rumpf mit rundem Ausschnitt: an den Seiten bis zur Wange, vorn im Bogen unter dem Mund entlang (wie bei
    Ercans früheren Figuren), hinten höher. Oben ein Bund in zweiter Farbe"""
    return (_stoff(dick, [_halbraum(y, senke)], farbe, rau=.75, huckel=.45) +
            _stoff(dick + .005, [_halbraum(y, senke), _halbraum(y + 17, senke, oben=True)], band, rau=.7, huckel=.3))

def ton_(farbe, f): return tuple(min(c * f, 1.0) for c in farbe)

def _gesicht(phi=.6, hinten=False):
    """Richtung, in die Pidi schaut: aus dem Bild heraus und etwas nach rechts. In der Rückansicht zeigt sie vom Betrachter weg"""
    return ((_ZUR_KAM_H * (-1 if hinten else 1)) * math.cos(phi) + P_RECHTS * math.sin(phi)).normalized()

def _hemd(farbe, vorn, taschen=True, kragen=True, y=384, senke=.26):
    """Hemd nach Ercans Arbeiter-Figur: reicht im Bogen bis unter den Mund, vorn ein Kragen mit zwei Spitzen, dazwischen ein Stück Haut,
    darunter zwei Brusttaschen mit Klappe"""
    t = _stoff(.005, [_halbraum(y, senke)], farbe, rau=.75, huckel=.45)
    if not vorn: return t
    k = _kante(373, y, senke); hell, dunkel = ton_(farbe, 1.5), ton_(farbe, .72)
    if kragen:
        t.append(_flicken([(352, k - 6), (394, k - 6), (373, k + 46)], HAUT, vor=.009))                                    # Ausschnitt: Haut
        t.append(_flicken([(306, k - 16), (350, k - 8), (372, k + 44), (332, k + 30)], hell, vor=.014))                    # linke Kragenspitze
        t.append(_flicken([(440, k - 22), (396, k - 8), (374, k + 44), (414, k + 28)], hell, vor=.014))                    # rechte Kragenspitze
    if taschen:
        for x, y_, b, h in ((300, k + 86, 34, 26), (440, k + 58, 24, 20)):
            t.append(_flicken([(x - b, y_ - h * .5), (x + b, y_ - h * .5), (x + b, y_ + h * .7), (x, y_ + h), (x - b, y_ + h * .7)], dunkel, vor=.010))
            t.append(_flicken([(x - b - 3, y_ - h * .8), (x + b + 3, y_ - h * .8), (x + b + 3, y_ - h * .2), (x - b - 3, y_ - h * .2)], hell, vor=.014))
    return t

def _helm(farbe, hinten):
    """Arbeiterhelm nach Ercans Figur: groß, sitzt wie eine Schale über dem Kopf bis knapp über die Augen, vorn ein breiter, flacher Schirm"""
    t = _stoff(.05, [_halbraum(202, -.2, oben=True)], farbe, rau=.5, huckel=.2, glanz=.3)
    f = _gesicht(.6, hinten); z = Vector((0, 0, 1)); w = .22
    ort = auf_haut(392, 178, .0, hinten) + f * .15 + z * .004
    schirm = kugel((.2, .19, .016), ort, ton_(farbe, 1.04), teile=4, huckel=.2, glanz=.3)
    xa, za = (f * math.cos(w) - z * math.sin(w)), (z * math.cos(w) + f * math.sin(w))
    schirm.rotation_euler = Matrix((xa, za.cross(xa), za)).transposed().to_euler(); t.append(schirm)
    return t

def _glas():
    """Glas für den Helm: in der Mitte fast unsichtbar, zum Rand hin milchig, so liest man die Kugel wie in der Zeichnung an ihrem Umriss"""
    m = bpy.data.materials.new("glas"); m.use_nodes = True; nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Base Color"].default_value = (.9, .97, 1, 1); b.inputs["Roughness"].default_value = .04
    lw = nt.nodes.new("ShaderNodeLayerWeight"); lw.inputs["Blend"].default_value = .3
    mu = nt.nodes.new("ShaderNodeMath"); mu.operation = 'MULTIPLY_ADD'; mu.inputs[1].default_value = .8; mu.inputs[2].default_value = .05
    nt.links.new(lw.outputs["Facing"], mu.inputs[0]); nt.links.new(mu.outputs[0], b.inputs["Alpha"])
    return m

def tracht(name, hinten=False):
    """alle Teile einer Tracht in Pidis eigenen Achsen. Teile, die nur vorn sitzen (Kragen, Taschen, Schirm), liegen in der Rückansicht auf der abgewandten Seite"""
    t = []; vorn = not hinten
    if name == "arbeiter":      # Ercans Figur: großer gelber Helm mit Schirm, dunkelblaues Hemd mit Kragen und zwei Taschen, gelbe Handschuhe
        t += _hemd((.03, .15, .34), vorn) + _helm((.9, .8, .1), hinten)
    if name == "astronaut":     # Ercans Figur: weißer Anzug mit grauem Halsring, zwei roten Streifen und rotem Dreieck, Glashelm mit grauem Ohrstück, graue Handschuhe
        GRAU, R_ = (.6, .6, .64), (.8, .03, .05)
        t += _stoff(.007, [_halbraum(384, .26)], (.96, .96, .97), rau=.6, huckel=.3)
        t += _stoff(.02, [_halbraum(384, .26), _halbraum(404, .26, oben=True)], GRAU, rau=.5, huckel=.2)
        if vorn:
            k = _kante(373)
            for x in (322, 428): t.append(_flicken([(x - 9, k + 22), (x + 9, k + 22), (x + 11 + (x - 373) * .12, 545), (x - 11 + (x - 373) * .12, 545)], R_, vor=.011))
            t.append(_flicken([(373, k + 40), (398, k + 86), (348, k + 86)], R_, vor=.011))
        m = P_RECHTS * ((290 - VX0) * VS) + _ZUR_KAM_H * -.01 + Vector((0, 0, _zh(225)))
        glas = kugel(.305, m, None, teile=5); glas.data.materials.append(_glas()); t.append(glas)
        for th, f0, f1 in ((50, 112, 158), (63, 124, 146)):      # zwei Glanzbögen oben links, wie in der Zeichnung
            pk = [m + (-P_SICHT * math.cos(math.radians(th)) + (P_RECHTS * math.cos(math.radians(f_)) + P_AUF * math.sin(math.radians(f_))) * math.sin(math.radians(th))) * .307
                  for f_ in (f0 + (f1 - f0) * i / 6 for i in range(7))]
            if vorn: t += bogen([tuple(q) for q in pk], .007, (1, 1, 1))
        t.append(reif(.25, .02, m + Vector((0, 0, _zh(395) - _zh(225))), GRAU))      # Halsring unter dem Glas
        f = (P_RECHTS * .86 + _ZUR_KAM_H * (-.5 if hinten else .5)).normalized()          # Ohrstück an der Seite des Kopfes
        ohr = auf_haut(452, 296, .0, hinten)
        for r, d, fa in ((.075, .05, (.72, .72, .76)), (.05, .065, (.5, .5, .54)), (.028, .078, (.68, .68, .72))):
            o = walze(r, r, d, ohr - f * .01, fa, ecken=20, rund=.012, wellig=0, glanz=.3); o.rotation_euler = f.to_track_quat('Z', 'Y').to_euler(); t.append(o)
    if name == "bewohner":      # Vorschlag in derselben Art: Hemd mit Kragen, dazu die Haare aus Ercans Skizze
        t += _hemd((.1, .42, .2), vorn, taschen=False) + _haare((.1, .06, .04))
    if name == "bewohnerin":    # Vorschlag: Hemd in Rot, Schleife, Wimpern
        t += _hemd((.62, .08, .2), vorn, taschen=False)
        if vorn:
            for i, a in enumerate(V["augen"]):
                for w in ((112, 132, 152) if i == 0 else (68, 48, 28)):
                    wr = math.radians(w); q = auf_haut(a[0] + math.cos(wr) * a[2] * 1.13, a[1] - math.sin(wr) * a[3] * 1.1, .014)
                    t.append(zur_kamera(kugel((.004, .0065, .024), q, BRAUE, teile=2, huckel=0), wr - math.pi / 2))
        m = _scheitel(292, 50)
        for s_ in (-1, 1): t.append(zur_kamera(kugel((.03, .075, .05), m + P_RECHTS * (s_ * .07) + Vector((0, 0, .03)), (1, .38, .6), teile=3, huckel=.2), s_ * -.35))
        t.append(kugel(.03, m + Vector((0, 0, .03)), (.95, .3, .52), teile=3, huckel=.2))
    return t

def _haare(farbe):
    """Haarschopf wie in Ercans Skizze: fünf spitze Strähnen oben auf dem Kopf, die linke lang und nach links geschwungen"""
    t = []
    for i, (x, lang, lehn) in enumerate(((222, .14, .5), (240, .11, .28), (258, .12, .08), (276, .1, -.1), (292, .08, -.26))):
        d = (P_AUF * math.cos(lehn) - P_RECHTS * math.sin(lehn)).normalized(); fuss = _scheitel(x, 56 + abs(x - 250) * .1) - d * .012
        o = walze(.026, .004, lang, fuss, farbe, ecken=8, rund=0, wellig=0); o.rotation_euler = d.to_track_quat('Z', 'Y').to_euler(); t.append(o)
        if i == 0:      # die Spitze der langen Strähne biegt sich weiter nach links
            d2 = (P_AUF * math.cos(1.0) - P_RECHTS * math.sin(1.0)).normalized()
            o = walze(.011, .002, .07, fuss + d * lang * .82, farbe, ecken=8, rund=0, wellig=0); o.rotation_euler = d2.to_track_quat('Z', 'Y').to_euler(); t.append(o)
    return t

TRACHTEN = {"arbeiter": (.9, .8, .1), "astronaut": (.42, .42, .47), "bewohner": None, "bewohnerin": None}      # Name: Farbe der Handschuhe (None = bloße Hände)

def tracht_bild(name, hinten):
    """Bild nur mit der Tracht: Der Körper ist dabei unsichtbar, verdeckt aber alles, was hinter ihm liegt"""
    raeume(); g, kopf = pidi(hinten=hinten, merke=True)
    for o in list(g.children): o.is_holdout = True
    for teil in tracht(name, hinten): teil.parent = g
    g.rotation_euler = (0, 0, math.radians(PIDI_DREH))
    kamera(PIDI_B, PIDI_H, PIDI_X, PIDI_Y, neig=PIDI_NEIG); male(ZIEL + "pidi_t_%s_%s.png" % (name, "h" if hinten else "v"))

PIDI_BILDER = [("v", {}), ("v_zu1", dict(lid=.5)), ("v_zu2", dict(lid=0.0)), ("v_l", dict(blick=(-14, 2))), ("v_r", dict(blick=(10, 4))), ("v_hoch", dict(blick=(2, 16))), ("h", dict(hinten=True))]
HAND_B, HAND_X = 128, 64          # Bild der Faust, Mitte

def pidi_bild(name, werte, pfad=None):
    # Die Rückseite hat dieselbe Stellung wie die Vorderseite: Von hinten gesehen lehnt der Kopf zur selben Bildseite, der Umriss ist derselbe
    raeume(); g, kopf = pidi(**werte)
    g.rotation_euler = (0, 0, math.radians(PIDI_DREH))
    kamera(PIDI_B, PIDI_H, PIDI_X, PIDI_Y, neig=PIDI_NEIG); male(pfad or ZIEL + "pidi_" + name + ".png")

# ---------- Aufträge ----------
def feldbild(name, bauen, breit=896, mass=1.0):
    """Feldmitte bei (384 | 800). Für lange Schatten ist das Bild nach rechts breiter.
    mass vergrößert das ganze Modell um die Feldmitte, damit es sein Feld gut füllt.
    Zwei Durchgänge: erst der Gegenstand allein (saubere Kanten ohne Hof), dann nur sein Schatten. Beides wird übereinandergelegt"""
    raeume(); bauen()
    fremd = ("sonne", "kante", "kamera", "boden")
    for o in bpy.data.objects:
        if o.parent is None and o.name not in fremd:
            o.location = Vector(o.location) * mass; o.scale = Vector(o.scale) * mass
    kamera(breit, 1024, 384, 800)
    sz = bpy.context.scene; boden = bpy.data.objects["boden"]; ziel = ZIEL + name + ".png"
    boden.hide_render = True
    sz.render.filepath = os.path.abspath(ziel); bpy.ops.render.render(write_still=True)
    boden.hide_render = False
    for o in bpy.data.objects:
        if o.name not in fremd: o.visible_camera = False
    proben = sz.cycles.samples; sz.cycles.samples = min(proben, 48)
    male(ziel[:-4] + "_schatten.png"); sz.cycles.samples = proben
    from PIL import Image
    schatten = Image.open(ziel[:-4] + "_schatten.png").convert("RGBA"); schatten.alpha_composite(Image.open(ziel).convert("RGBA"))
    schatten.save(ziel); os.remove(ziel[:-4] + "_schatten.png")

if __name__ == "__main__":
    os.makedirs(ZIEL, exist_ok=True); open(ZIEL + ".gdignore", "w").close()
    neu()
    was = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "haus" in was: feldbild("b_haus1", haus, mass=1.12)
    if "baum" in was: feldbild("n_apfelbaum", baum, mass=1.08)
    if "kapsel" in was: feldbild("b_landeplatz", kapsel, mass=1.08)
    if "apfel" in was:
        # Ware: ohne Boden und Schatten, sie liegt auch in Kisten, auf Köpfen und in der Leiste
        raeume(); apfel(); bpy.data.objects["boden"].hide_render = True
        kamera(288, 288, 144, 230, ppu=PPU * 2.5); male(ZIEL + "d_apfel.png")
        bpy.data.objects["boden"].hide_render = False
    for name, bauen, ax, ay, mass in (("d_stamm", stamm, 144, 190, 1.55), ("d_brett", brett, 144, 180, 1.4), ("stern", stern, 144, 144 + 125, 1.25), ("z_hammer", hammer, 212, 262, 1.3)):
        if name[2:] in was or name in was:
            raeume(); bauen(); bpy.data.objects["boden"].hide_render = True
            kamera(288, 288, ax, ay, ppu=PPU * mass); male(ZIEL + name + ".png")
            bpy.data.objects["boden"].hide_render = False
    if "pidi" in was:
        nur = os.environ.get("PIDI_NUR", "").split(",") if os.environ.get("PIDI_NUR") else None      # einzelne Bilder: PIDI_NUR=v_a0,v_zu2
        sz = bpy.context.scene; sz.cycles.samples = 24 if PROBE else 128
        himmel = sz.world.node_tree.nodes["Background"].inputs[1]; himmel.default_value = .62          # Pidi heller und weicher ausgeleuchtet
        bpy.data.objects["boden"].hide_render = True                  # Pidi ohne Schatten, der kommt als eigenes Bild
        for name, werte in PIDI_BILDER:
            if nur is None or name in nur: pidi_bild(name, dict(werte))
        for name in ("hand_v", "hand_h"):
            if nur is None or name in nur:
                raeume(); g = faust(hinten=name == "hand_h")
                g.rotation_euler = (Matrix.Rotation(math.radians(PIDI_DREH), 3, 'Z') @ P_ZUR_KAMERA).to_euler()
                kamera(HAND_B, HAND_B, HAND_X, HAND_X, neig=PIDI_NEIG); male(ZIEL + "pidi_" + name + ".png")
        himmel.default_value = .42
        bpy.data.objects["boden"].hide_render = False
        if nur is None or "schatten" in nur:      # Schatten in der Schrägsicht des Spiels, er liegt auf der Wiese
            raeume(); g, kopf = pidi(); g.rotation_euler = (0, 0, math.radians(PIDI_DREH))
            for o in bpy.data.objects:
                if o.name not in ("sonne", "kante", "kamera", "boden"): o.visible_camera = False
            kamera(PIDI_B, PIDI_H, PIDI_X, PIDI_Y); male(ZIEL + "pidi_schatten.png")
            # Pidi ist flacher aufgenommen als der Boden: Der Schatten wird weich und blass, sonst steht er auf einem dunklen Teller
            import numpy as np, cv2
            from PIL import Image
            sb = np.array(Image.open(ZIEL + "pidi_schatten.png").convert("RGBA")); al = cv2.GaussianBlur(sb[:, :, 3].astype(np.float32), (0, 0), 7)
            al = np.roll(np.minimum(al, 105) * .9, -6, axis=0); sb[:, :, 3] = al.astype(np.uint8); sb[:, :, :3] = SCHATTEN; Image.fromarray(sb).save(ZIEL + "pidi_schatten.png")
        # Maße fürs Spiel in Spielpunkten (ein Viertel der Bildpixel): Kopfhöhe für den Turm, Bildgrößen, Standpunkt, Plätze der Hände wie in der Zeichnung
        k = VS * PPU / 4
        json.dump({"kopf": round(PH * PPU * math.sin(_n) / 4, 1), "bild": [PIDI_B / 4, PIDI_H / 4], "stand": [PIDI_X / 4, PIDI_Y / 4], "hand": HAND_B / 4,
                   "nah": [round((V["hand"][2] - VX0) * k, 1), round(-(V["unten"] - V["hand"][3]) * k, 1)],
                   # hintere Hand: liegt hinter dem Körper an und schaut so weit heraus wie in der Zeichnung (dort rund 36 Pixel)
                   "fern": [round((sum(_roh(V["hand_fern_rand"][1])) + 36 - V["hand"][0] / 2 * .92 - VX0) * k, 1), round(-(V["unten"] - V["hand_fern_rand"][1]) * k, 1)]}, open("assets/bilder/pidi_k4.json", "w"))
    if "tracht" in was:      # Kleidung als eigene Bilder, dazu Fäuste in den Handschuhfarben. Einzelne: TRACHT_NUR=arbeiter,baecker
        nur = os.environ.get("TRACHT_NUR", "").split(",") if os.environ.get("TRACHT_NUR") else list(TRACHTEN)
        sz = bpy.context.scene; sz.cycles.samples = 24 if PROBE else 128
        himmel = sz.world.node_tree.nodes["Background"].inputs[1]; himmel.default_value = .62
        bpy.data.objects["boden"].hide_render = True
        sz.cycles.film_transparent_glass = True          # das Glas des Astronautenhelms bleibt im Bild durchsichtig
        for name in nur:
            for hinten in (False, True): tracht_bild(name, hinten)
            if TRACHTEN[name]:
                for seite in ("v", "h"):
                    raeume(); g = faust(hinten=seite == "h", farbe=TRACHTEN[name])
                    g.rotation_euler = (Matrix.Rotation(math.radians(PIDI_DREH), 3, 'Z') @ P_ZUR_KAMERA).to_euler()
                    kamera(HAND_B, HAND_B, HAND_X, HAND_X, neig=PIDI_NEIG); male(ZIEL + "pidi_hand_%s_%s.png" % (name, seite))
            print("fertig: Tracht", name, flush=True)
        himmel.default_value = .42; bpy.data.objects["boden"].hide_render = False
    print("fertig:", was)
