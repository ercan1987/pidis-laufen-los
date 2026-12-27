"""Knetwelt als 3D-Modelle, zu Bildern gerendert (Weg B aus konzept/KNETWELT_ANALYSE.md).
Aufruf aus dem Hauptordner:  python tools/blender/knete3d.py haus baum kapsel apfel pidi   [--probe = klein und schnell]
Braucht Blender als Python-Modul: pip install bpy
Maße: 1 Einheit = 1 Feld. Kamera wie im Spiel: 45 Grad gedreht, 30 Grad von oben, ohne Fluchtpunkt.
Bilder in vierfacher Größe: ein Feldbild ist 768 x 1024, die Feldmitte liegt bei (384 | 800). Durchsichtig, Schatten mit drin."""
import bpy, bmesh, math, sys, os, json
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
    kam = bpy.data.cameras.new("kamera"); kam.type = 'ORTHO'
    k = bpy.data.objects.new("kamera", kam); s.collection.objects.link(k); s.camera = k
    k.rotation_euler = (math.radians(60), 0, math.radians(45))
    boden = flaeche("boden", 30); boden.is_shadow_catcher = True
    return s

def kamera(breit, hoch, ax, ay, ppu=PPU):
    """Der Nullpunkt der Welt landet im Bild bei (ax | ay)"""
    s = bpy.context.scene
    k = s.camera
    teiler = 3 if PROBE else 1
    s.render.resolution_x = breit // teiler; s.render.resolution_y = hoch // teiler
    k.data.ortho_scale = max(breit, hoch) / ppu
    mitte = R * ((breit / 2 - ax) / ppu) + U * ((ay - hoch / 2) / ppu)
    k.location = mitte - D * 30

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
        if o.name not in ("sonne", "kamera", "boden"): bpy.data.objects.remove(o, do_unlink=True)

# ---------- Knete ----------
_stoffe = {}
def knete(farbe, rau=.6, huckel=.35, glanz=0.0):
    schluessel = (tuple(farbe), rau, huckel, glanz)
    if schluessel in _stoffe: return _stoffe[schluessel]
    m = bpy.data.materials.new("knete"); m.use_nodes = True
    nt = m.node_tree; b = nt.nodes["Principled BSDF"]
    b.inputs["Roughness"].default_value = rau
    if "Coat Weight" in b.inputs: b.inputs["Coat Weight"].default_value = glanz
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
LACHS, LACHS_D = (.96, .38, .23), (.72, .24, .14)
CREME, ROT, HOLZ, HOLZ_D = (.93, .8, .56), (.78, .07, .05), (.6, .36, .16), (.42, .24, .1)
STEIN, BLAU, GRUEN, GRUEN_H, WEISS = (.5, .51, .56), (.2, .55, .9), (.2, .52, .1), (.36, .66, .14), (.92, .92, .9)
GELB, SCHWARZ = (.98, .72, .08), (.02, .02, .025)

# ---------- Modelle ----------
def haus():
    b, t, h, g = .68, .72, .4, .4          # Breite (y), Tiefe (x), Wandhöhe, Giebelhöhe: niedrige Wand, großes Dach
    profil([(-b / 2, 0), (b / 2, 0), (b / 2, h), (0, h + g), (-b / 2, h)], t, (0, 0, 0), CREME, rund=.045)
    # Dach: je Seite vier Reihen dicker Ziegel, die wie Schindeln übereinanderliegen
    neigung = math.atan2(g, b / 2)
    lang = math.hypot(g, b / 2) + .12
    for seite in (-1, 1):
        for reihe in range(4):
            a = (reihe + .5) / 4
            y = seite * (a * (b / 2 + .09))
            z = h + g + .03 - a * (g + .07) + .012 * reihe
            for k in range(5):
                x = (k - 2) * (t + .2) / 5 + (.03 if reihe % 2 else -.03)
                ton = tuple(c * (1 + .08 * (((k * 7 + reihe * 3 + (seite > 0)) % 3) - 1)) for c in ROT)
                kasten(((t + .2) / 5 - .008, lang / 4 + .04, .085), (x, y, z), ton, rund=.03, dreh=(seite * -neigung, 0, 0), wellig=.005)
    walze(.06, .06, t + .26, (-(t + .26) / 2, 0, h + g + .06), tuple(c * .9 for c in ROT), dreh=(0, math.radians(90), 0), ecken=12)   # First
    # Tür mit Bogen, Türknauf, Stufe
    kasten((.05, .17, .25), (t / 2 + .012, -.1, .125), HOLZ, rund=.05)
    kasten((.03, .21, .29), (t / 2 + .004, -.1, .14), HOLZ_D, rund=.06)
    kugel(.016, (t / 2 + .045, -.05, .13), GELB, glanz=.6)
    kasten((.12, .24, .035), (t / 2 + .07, -.1, .017), STEIN, rund=.015)
    # Fenster vorn und an der Seite: Rahmen, Scheibe, Kreuz
    for ort, dreh in (((t / 2 + .012, .15, .24), 0), ((.02, -b / 2 - .012, .22), 90)):
        w = math.radians(dreh)
        kasten((.04, .17, .19), ort, HOLZ, rund=.03, dreh=(0, 0, w))
        vor = Vector((math.cos(w), -math.sin(w), 0)) * .016 if dreh == 0 else Vector((0, -.016, 0))
        kasten((.03, .115, .135), Vector(ort) + vor, BLAU, rund=.02, dreh=(0, 0, w), glanz=.8, rau=.25)
        kasten((.036, .014, .135), Vector(ort) + vor * 1.3, HOLZ, rund=.006, dreh=(0, 0, w))
        kasten((.036, .115, .014), Vector(ort) + vor * 1.3, HOLZ, rund=.006, dreh=(0, 0, w))
    # Schornstein
    kasten((.11, .11, .3), (-.16, .13, h + g - .02), STEIN, rund=.02)
    kasten((.15, .15, .05), (-.16, .13, h + g + .13), tuple(c * .8 for c in STEIN), rund=.02)
    # Steine und Grasbüschel am Sockel
    for x, y, r in ((t / 2 + .03, .27, .05), (-.2, -b / 2 - .05, .045), (t / 2 - .05, -b / 2 - .04, .035)):
        kugel((r, r, r * .6), (x, y, r * .4), STEIN, wellig=.01, groesse=.08)
    for x, y in ((t / 2 + .05, .12), (t / 2 + .04, .2), (.18, -b / 2 - .05), (-.05, -b / 2 - .06)):
        for k in range(3): walze(.016, .002, .07 + .02 * k, (x + .02 * k - .02, y + .012 * (k % 2), 0), GRUEN_H, dreh=(math.radians(8 * (k - 1)), math.radians(10 * (k - 1)), 0), ecken=6, rund=0, wellig=0)

def baum():
    STAMM = (.36, .17, .07)
    walze(.12, .075, .55, (0, 0, 0), STAMM, ecken=14, wellig=.012)
    for w in range(5):   # Wurzeln
        a = w * math.tau / 5 + .4
        kugel((.09, .05, .06), (math.cos(a) * .11, math.sin(a) * .11, .035), STAMM, dreh=(0, 0, a), wellig=.008, groesse=.1)
    # Krone: Klumpen aus Kugeln mit Blätterbeulen
    for x, y, z, r, hell in ((0, 0, 1.0, .36, 0), (.26, .06, .88, .27, 1), (-.25, -.05, .9, .28, 0), (.03, -.26, .86, .27, 1), (-.04, .26, .9, .27, 0),
                             (.12, -.1, 1.24, .26, 1), (-.14, .08, 1.2, .25, 0), (.2, -.22, 1.02, .2, 1), (-.22, -.22, 1.05, .2, 0)):
        # satte Blattfarben, runde Knetkugeln mit sanften Dellen
        o = kugel(r, (x, y, z), (.17, .46, .05) if hell else (.08, .31, .03), wellig=.035, groesse=.16, teile=4, huckel=.5)

def kapsel():
    # Ei: Kugel, unten etwas flacher. Roter Ring und rote Tür aus eigenen Teilen
    kugel((.29, .29, .4), (0, 0, .62), WEISS, wellig=.004, teile=4, rau=.45, huckel=.2)
    walze(.262, .29, .1, (0, 0, .33), ROT, ecken=32, rund=.02)
    walze(.2, .262, .07, (0, 0, .26), WEISS, ecken=32, rund=.02, rau=.45)
    blick = Vector((1, -1, 0)).normalized()
    # Bullauge zum Betrachter hin
    mitte = Vector((0, 0, .72)) + blick * .262
    ring = kugel((.115, .115, .05), mitte, STEIN, teile=3)
    ring.rotation_euler = blick.to_track_quat('Z', 'Y').to_euler()
    glas = kugel((.085, .085, .05), mitte + blick * .022, BLAU, teile=3, glanz=1.0, rau=.12, huckel=.0)
    glas.rotation_euler = ring.rotation_euler
    licht = kugel((.022, .03, .012), mitte + blick * .06 + Vector((0, 0, .035)) + R * -.03, (1, 1, 1), teile=2, huckel=0)
    licht.rotation_euler = ring.rotation_euler
    # Tür unter dem Bullauge
    tuer = kasten((.11, .13, .03), Vector((0, 0, .42)) + blick * .262, ROT, rund=.03)
    tuer.rotation_euler = (blick.to_track_quat('Z', 'Y').to_matrix().to_4x4() @ Matrix.Rotation(0, 4, 'Z')).to_euler()
    # drei Beine mit Tellerfüßen
    for i in range(3):
        a = math.radians(-45 + i * 120)
        aus = Vector((math.cos(a), math.sin(a), 0))
        oben = Vector((0, 0, .3)) + aus * .2; unten = aus * .37 + Vector((0, 0, .03))
        bein = walze(.04, .034, (oben - unten).length, unten, WEISS, ecken=12, rau=.45)
        bein.rotation_euler = (oben - unten).to_track_quat('Z', 'Y').to_euler()
        kugel((.07, .07, .035), unten, STEIN, teile=2)
    # Fahne
    walze(.012, .012, .3, (0, 0, 1.0), STEIN, ecken=8, rund=0, wellig=0)
    bm = bmesh.new()
    v = [bm.verts.new(p) for p in ((0, 0, 1.3), (0, 0, 1.18), (.16, .0, 1.24), (0, .012, 1.3), (0, .012, 1.18), (.16, .012, 1.24))]
    bm.faces.new(v[:3]); bm.faces.new(v[3:][::-1]); bm.faces.new([v[0], v[3], v[5], v[2]]); bm.faces.new([v[1], v[2], v[5], v[4]]); bm.faces.new([v[0], v[1], v[4], v[3]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    f = _objekt("fahne", bm, GELB, glatt=False); f.rotation_euler = (0, 0, math.radians(-25))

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

PH, PA, PB, PE = .54, .21, .24, .8       # Pidi: Höhe, halbe Tiefe (x), halbe Breite (y), Kantigkeit (1 = Kugel, kleiner = Kissen)
def _pidi_enge(u): return 1 - .2 * u    # unten breit, oben etwas schmaler
def haut(y, z):
    """x der Körperoberfläche vorn, für Gesicht und Arme"""
    u = .1 + .9 * (max(z, 0) / PH) ** (1 / 1.15); f = _pidi_enge(u); q = 2 / PE
    rest = 1 - abs(2 * u - 1) ** q - (abs(y) / (PB * f)) ** q
    return PA * f * max(rest, 0) ** (1 / q)

def pidi(arme_hoch=0.0, lid=1.0, blick_y=0.0):
    """Pidi schaut nach +x. Keine Beine: eine Knetbohne wie in der Vorlage, unten breit, oben rund,
    mit Stummelarmen, großen Augen und Brauen. Gibt [Gruppe, Kopfhöhe] zurück. arme_hoch 0 bis 1, lid 1 = Auge offen"""
    teile = []
    bm = bmesh.new(); bmesh.ops.create_icosphere(bm, subdivisions=4, radius=1)
    for v in bm.verts:
        c = [math.copysign(abs(w) ** PE, w) for w in v.co]       # Kissenform: oben breit und rund statt spitz
        u = (c[2] + 1) / 2                                        # 0 unten, 1 oben
        v.co.x = c[0] * PA * _pidi_enge(u); v.co.y = c[1] * PB * _pidi_enge(u)
        v.co.z = PH * max(0.0, (u - .1) / .9) ** 1.15             # flacher Boden, am dicksten im unteren Drittel
    koerper = _objekt("koerper", bm, LACHS, rau=.55, huckel=.3)
    weich(koerper, 0, 1, .006, .2); teile.append(koerper)
    # Augen: groß, berühren sich, stehen leicht heraus. Große Pupillen mit Lichtpunkt
    for s in (-1, 1):
        ort = Vector((haut(s * .078, .325) - .014, s * .078, .325))
        if lid > .3:
            teile.append(kugel((.058, .086, .102 * lid), ort, (1, 1, 1), teile=3, rau=.3, huckel=0, glanz=.6))
            pupille = ort + Vector((.036, -s * .012 + blick_y * .022, .012))
            teile.append(kugel((.028, .052, .062 * lid), pupille, SCHWARZ, teile=3, rau=.15, huckel=0, glanz=1))
            teile.append(kugel((.008, .016, .018), pupille + Vector((.024, -.02, .03 * lid)), (1, 1, 1), teile=2, huckel=0))
        else:               # Auge zu: Lid in Hautfarbe mit einem fröhlichen Bogen
            teile.append(kugel((.056, .086, .1), ort, LACHS_D, teile=3, rau=.55, huckel=.2))
            teile += bogen([ort + Vector((.058 - abs(y) * .25, y, z)) for y, z in ((-.06, .0), (0, -.03), (.06, .0))], .009, SCHWARZ)
        # Braue: sanfter, kräftiger Bogen über dem Auge
        bz = .455 - (1 - lid) * .02
        teile += bogen([(haut(s * y, z) + .008, s * y, z) for y, z in ((.028, bz - .006), (.08, bz + .016), (.132, bz - .02))], .015, SCHWARZ)
    # Mund: offenes Lachen, oben gerade, unten rund, mit Zunge
    mx = haut(0, .165)
    teile.append(halbkugel((.02, .06, .06), (mx - .004, 0, .188), (.3, .07, .05), schnitt=.25, rau=.5, huckel=0))
    teile.append(kugel((.012, .035, .018), (mx + .006, 0, .15), (.85, .3, .27), teile=2, huckel=0))
    # Stummelarme wie Fäustlinge, dunkler wie in der Vorlage. Beim Tragen streckt Pidi sie zur Seite und hält das Gleichgewicht
    for s in (-1, 1):
        runter = Vector((.08, s * .225, .15)); hoch = Vector((.02, s * .24, .28))
        ort = runter.lerp(hoch, arme_hoch)
        teile.append(kugel((.075 - .012 * arme_hoch, .06 + .02 * arme_hoch, .058), ort, LACHS_D, dreh=(-s * .3 * arme_hoch, 0, s * .35 * (1 - arme_hoch)), wellig=.004, groesse=.1, teile=3))
    return gruppe("pidi", teile), PH

# ---------- Bewegungen: je 12 Bilder, laufen im Kreis ----------
N = 12
def pose(art, i):
    """Für Bild i: Höhe über dem Boden, Stauchung (1 = normal), Neigung, Arme, Lid"""
    t = i / N
    p = dict(z=0.0, stauch=1.0, neig=0.0, arme=0.0, lid=1.0)
    if art == "stehen":
        p["stauch"] = 1 + .03 * math.sin(t * math.tau)
        p["lid"] = 0.0 if i == 9 else (.5 if i in (8, 10) else 1.0)
    else:
        hoch = .2 if art == "huepfen" else .11
        if t < .2:      # in die Knie
            k = t / .2; p["stauch"] = 1 - .2 * math.sin(k * math.pi / 2)
        elif t < .8:    # Flug
            k = (t - .2) / .6
            p["z"] = hoch * 4 * k * (1 - k)
            p["stauch"] = 1 + .16 * math.cos(k * math.pi) * (1 if k < .5 else .6)
            p["neig"] = .16 * math.cos(k * math.pi)
        else:           # Landung federt nach
            k = (t - .8) / .2; p["stauch"] = 1 - .22 * math.sin(k * math.pi) * (1 - k * .5)
        p["arme"] = 1.0 if art == "tragen" else .25 * math.sin(t * math.tau)
    return p

def stelle(g, p, richtung):
    s = p["stauch"]; q = 1 / math.sqrt(s)
    g.location = (0, 0, p["z"])
    g.scale = (q, q, s)
    g.rotation_euler = (0, p["neig"] - .1, math.radians(richtung))     # leicht zurückgelehnt: So sieht man von oben das Gesicht

# ---------- Aufträge ----------
def feldbild(name, bauen, breit=896, mass=1.0):
    """Feldmitte bei (384 | 800). Für lange Schatten ist das Bild nach rechts breiter.
    mass vergrößert das ganze Modell um die Feldmitte, damit es sein Feld gut füllt"""
    raeume(); bauen()
    for o in bpy.data.objects:
        if o.parent is None and o.name not in ("sonne", "kamera", "boden"):
            o.location = Vector(o.location) * mass; o.scale = Vector(o.scale) * mass
    kamera(breit, 1024, 384, 800); male(ZIEL + name + ".png")

if __name__ == "__main__":
    os.makedirs(ZIEL, exist_ok=True); open(ZIEL + ".gdignore", "w").close()
    neu()
    was = [a for a in sys.argv[1:] if not a.startswith("--")]
    if "haus" in was: feldbild("b_haus1", haus, mass=1.22)
    if "baum" in was: feldbild("n_apfelbaum", baum, mass=1.12)
    if "kapsel" in was: feldbild("b_landeplatz", kapsel, mass=1.22)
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
        # einzelne Bewegung neu rendern: PIDI_ART=tragen
        koepfe = json.load(open("assets/bilder/pidi_k4.json")) if os.path.exists("assets/bilder/pidi_k4.json") else {}
        for art in ("stehen", "huepfen", "tragen"):
            if os.environ.get("PIDI_ART", art) != art: continue
            koepfe[art] = []
            for richtung, kurz in ((0, "v"), (90, "h")):
                for i in range(N):
                    if PROBE and i not in (0, 5): continue
                    p = pose(art, i)
                    # nach vorn schaut Pidi ein Stück zur Kamera: So sieht man das Gesicht
                    raeume(); g, kopf = pidi(arme_hoch=max(p["arme"], 0), lid=p["lid"], blick_y=-1 if richtung == 0 else 0)
                    stelle(g, p, richtung - (22 if richtung == 0 else 0))
                    kamera(320, 384, 128, 320); male(ZIEL + "pidi_%s_%s_%02d.png" % (art, kurz, i))
                    # Kopfhöhe in Spielpunkten (ein Viertel der Bildpixel), für den Turm auf dem Kopf
                    if richtung == 0: koepfe[art].append(round((p["z"] + kopf * p["stauch"]) * PPU * math.sin(math.radians(60)) / 4, 1))
        if not PROBE: json.dump(koepfe, open("assets/bilder/pidi_k4.json", "w"))
    print("fertig:", was)
