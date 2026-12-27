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

# Pidi, dritte Fassung: Zug um Zug nach dem Knet-Blatt (konzept/stil/blatt_a.jpg), das Ercans Zeichnung in Knete zeigt. Maße dort abgemessen,
# W = Körperbreite: Höhe 1,17 W, Auge 0,37 W breit und auf 62 % der Höhe, Pupille gut halb so groß wie das Auge, Braue 0,22 W lang, 0,05 W dick,
# auf 87 % der Höhe, Mund 0,15 W breit auf 40 % der Höhe, Arm 0,22 W dick ab 43 % der Höhe, Hand etwas dicker. Füße bleiben weg (Ercan: keine Beine).
PH, PA, PB, PE = .56, .225, .25, .78       # Höhe, halbe Tiefe (x), halbe Breite (y), Kantigkeit (1 = Kugel, kleiner = Kissen)
P_ENGE, P_BAUCH, P_LEHN = .06, .015, .03  # oben kaum schmaler, kleines Bäuchlein, Kopf eine Spur nach hinten
HAUT = (.98, .33, .16)
def _pidi_u(z): return .08 + .92 * (max(z, 0) / PH) ** (1 / 1.12)
def haut(y, z):
    """x der Körperoberfläche vorn, für Gesicht und Arme"""
    u = _pidi_u(z); f = 1 - P_ENGE * u; q = 2 / PE
    rest = 1 - abs(2 * u - 1) ** q - (abs(y) / (PB * f)) ** q
    return PA * f * max(rest, 0) ** (1 / q) + P_BAUCH * math.sin(math.pi * u) - P_LEHN * u * u

BRAUE = (.035, .02, .02)
def pidi(arme=0.0, lid=1.0, blick_y=0.0, trag=False, blick_z=0.0):
    """Pidi schaut nach +x. arme 0 = hängen locker, 1 = oben. lid 1 = Auge offen. blick verschiebt die Pupillen. trag = schaut zum Turm hoch"""
    teile = []
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=5, radius=1)
    for v in bm.verts:
        c = [math.copysign(abs(w) ** PE, w) for w in v.co]
        u = (c[2] + 1) / 2                                        # 0 unten, 1 oben
        f = (1 - P_ENGE * u) * (1 - .1 * (1 - u) ** 3)              # unten eine Spur eingezogen: steht wie ein runder Klumpen, nicht wie ein Klotz
        v.co.x = c[0] * PA * f + P_BAUCH * math.sin(math.pi * u) - P_LEHN * u * u
        v.co.y = c[1] * PB * f
        v.co.z = PH * max(0.0, (u - .08) / .92) ** 1.12
    koerper = _objekt("koerper", bm, HAUT, rau=.55, huckel=.22, sss=.3)
    weich(koerper, 0, 1, .004, .22); teile.append(koerper)
    if trag: arme, blick_z = .2, 1.0
    ez, ey, er, pr = PH * .62, .084, (.064, .1, .106), (.037, .056, .062)
    for s in (-1, 1):
        ort = Vector((haut(s * ey, ez) - er[0] * .45, s * ey, ez))
        if lid > .3:
            teile.append(kugel((er[0], er[1], er[2] * lid), ort, (1, 1, 1), teile=4, rau=.3, huckel=0, glanz=.5))
            pupille = ort + Vector((er[0] * .6, -s * .012 + blick_y * .022, -.006 + blick_z * .026))
            teile.append(kugel((pr[0], pr[1], pr[2] * lid), pupille, SCHWARZ, teile=4, rau=.1, huckel=0, glanz=1))
            teile.append(kugel((.011, .017, .019 * lid), pupille + Vector((pr[0] * .72, -.02, .028 * lid)), (1, 1, 1), teile=2, huckel=0))
            teile.append(kugel((.006, .008, .008), pupille + Vector((pr[0] * .82, .02, -.024 * lid)), (1, 1, 1), teile=2, huckel=0))
        else:               # Auge zu: Lid in Hautfarbe, darauf ein Bogen
            teile.append(kugel((er[0] * .96, er[1], er[2] * .98), ort, tuple(c * .9 for c in HAUT), teile=4, rau=.55, huckel=.2, sss=.3))
            teile += bogen([ort + Vector((er[0] * 1.02 - abs(y) * .32, y, z)) for y, z in ((-.062, .006), (0, -.028), (.062, .006))], .008, BRAUE)
        # Braue wie in der Vorlage: kurz, kräftig, hoch über dem Auge, sanft gewölbt. Innen eine Spur höher, das wirkt freundlich
        bz = PH * .87 - (1 - lid) * .014
        teile += bogen([(haut(s * y, z) + .009, s * y, z) for y, z in ((.042, bz - .002), (.066, bz + .017), (.1, bz + .015), (.126, bz - .012))], .0135, BRAUE)
        # Arm ab Schulterhöhe: dick, Ellbogen nach außen, runde Hand
        schulter = Vector((.03, s * (PB - .05), PH * .5))
        w = -1.05 + 1.65 * arme                                         # Winkel gegen die Waagerechte
        zeig = Vector((.32 - .12 * arme, s * math.cos(w), math.sin(w))).normalized()
        arm = kugel((.058, .058, .095), schulter + zeig * .064, HAUT, wellig=.003, groesse=.1, teile=3, rau=.55, huckel=.22, sss=.3)
        arm.rotation_euler = zeig.to_track_quat('Z', 'Y').to_euler(); teile.append(arm)
        hand = Vector((.03, 0, .0)) * (1 - arme)                     # Hände locker nach vorn wie in der Vorlage
        teile.append(kugel((.064, .062, .066), schulter + zeig * .135 + hand, HAUT, wellig=.003, groesse=.1, teile=3, rau=.55, huckel=.22, sss=.3))
    # Mund: kleines offenes Lachen dicht unter den Augen, mit Zunge
    mz = PH * .41; mx = haut(0, mz - .02)
    teile.append(halbkugel((.022, .042, .05), (mx - .008, 0, mz), (.33, .05, .04), schnitt=.25, rau=.5, huckel=0))
    teile.append(kugel((.012, .026, .016), (mx + .002, 0, mz - .034), (.95, .34, .3), teile=3, huckel=0))
    return gruppe("pidi", teile), PH

# Bilder für das Spiel. Hüpfen, Stauchen, Strecken und Atmen macht das Spiel stufenlos selbst (Insel._male_pidi_k4),
# gerendert wird nur, was sich in 3D ändert: Arme, Lider, Blick, Vorder- und Rückseite.
PIDI_BILDER = [("v_a%d" % i, dict(arme=i / 4)) for i in range(5)] + [("v_zu1", dict(lid=.5)), ("v_zu2", dict(lid=0.0)), ("v_l", dict(blick_y=1.3)), ("v_r", dict(blick_y=-1.6)),
    ("v_trag", dict(trag=True))] + [("h_a%d" % i, dict(arme=i / 4)) for i in range(5)] + [("h_trag", dict(trag=True))]
PIDI_B, PIDI_H, PIDI_X, PIDI_Y, PIDI_NEIG = 320, 384, 160, 344, 76        # Bildgröße, Standpunkt, Kameraneigung (flacher als das Spiel)

def pidi_bild(name, werte, pfad=None):
    vorn = name.startswith("v")
    raeume(); g, kopf = pidi(blick_y=werte.pop("blick_y", -.5 if vorn else 0), **werte)
    g.rotation_euler = (0, -.05 if vorn else .03, math.radians(-30 if vorn else 100))      # von vorn ein Stück zur Kamera gedreht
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
        himmel.default_value = .42
        bpy.data.objects["boden"].hide_render = False
        if nur is None or "schatten" in nur:      # Schatten in der Schrägsicht des Spiels, er liegt auf der Wiese
            raeume(); g, kopf = pidi(); g.rotation_euler = (0, 0, math.radians(-30))
            for o in bpy.data.objects:
                if o.name not in ("sonne", "kante", "kamera", "boden"): o.visible_camera = False
            kamera(PIDI_B, PIDI_H, PIDI_X, PIDI_Y); male(ZIEL + "pidi_schatten.png")
            # Pidi ist flacher aufgenommen als der Boden: Der Schatten wird weich und blass, sonst steht er auf einem dunklen Teller
            import numpy as np, cv2
            from PIL import Image
            sb = np.array(Image.open(ZIEL + "pidi_schatten.png").convert("RGBA")); al = cv2.GaussianBlur(sb[:, :, 3].astype(np.float32), (0, 0), 7)
            al = np.roll(np.minimum(al, 105) * .9, -6, axis=0); sb[:, :, 3] = al.astype(np.uint8); sb[:, :, :3] = SCHATTEN; Image.fromarray(sb).save(ZIEL + "pidi_schatten.png")
        # Kopfhöhe in Spielpunkten (ein Viertel der Bildpixel), für den Turm auf dem Kopf
        json.dump({"kopf": round(PH * PPU * math.sin(math.radians(PIDI_NEIG)) / 4, 1), "bild": [PIDI_B / 4, PIDI_H / 4], "stand": [PIDI_X / 4, PIDI_Y / 4]}, open("assets/bilder/pidi_k4.json", "w"))
    print("fertig:", was)
