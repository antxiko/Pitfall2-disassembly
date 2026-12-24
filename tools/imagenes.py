#!/usr/bin/env python3
"""Las imagenes fijas de la web, dibujadas desde la ROM con tools/pinta.py. Solo el titulo lleva letras de la BIOS del ordenador, y la ruta de la partida
sale de jugarla. Las grandes van a 1:1 y con una reducida (_peq).

Uso: imagenes.py <carpeta>
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import pinta  # noqa: E402
import vdp  # noqa: E402
from PIL import Image, ImageDraw  # noqa: E402

FONDO = (40, 40, 40)
PRIMERA = 1                                                            # la fila 0 del plano no llega a verse


def sueltos(p, lista, ancho, alto, fondo=(0, 0, 0)):
    im = Image.new("RGB", (ancho, alto), fondo)
    p.pega(im.load(), [(y - 1, x, d, c) for y, x, d, c in lista], ancho, alto)
    return im


def fila(L, por=4, hueco=6, columnas=None):
    n = columnas or len(L)
    w, h = max(x.width for x in L), max(x.height for x in L)
    W = Image.new("RGB", (n * (w + hueco) + hueco, (len(L) + n - 1) // n * (h + hueco) + hueco), FONDO)
    for k, x in enumerate(L):
        W.paste(x, (hueco + k % n * (w + hueco), hueco + k // n * (h + hueco)))
    return W.resize((W.width * por, W.height * por), Image.NEAREST)


def letras():
    import maquina
    b = maquina.bios()
    assert b, "el titulo lleva las letras de la BIOS (variable MSX_BIOS)"
    return b[0x1CBF:0x1FBF]


HARRY = (0x8AD9, 0x8B20, 0x8B67, 0x8BAF, 0x8BF6, 0x8C3E, 0x8C7E, 0x8CB8)


def harry(p, paso, izquierda=False, fondo=(0, 0, 0)):
    """Harry de pie, andando (0 a 4), quieto (5), en la escalera (6) o en el aire (7)."""
    if izquierda:
        d = [12 * paso + 4 * k + 4 for k in range(3)]
    else:
        p.z(0x3FA0, HARRY[paso])
        d = [0xF4, 0xF8, 0xFC]
    return sueltos(p, [(0, 0, d[0], 11), (0, 0, d[1], 4), (16, 0, d[2], 12)], 16, 32, fondo)


def nada(p, paso, izquierda=False):
    if izquierda:
        p.z(0x3FE0, 0x8FD1 if paso & 1 else 0x8FE2)
        d = [0x64, 0x68 + 4 * paso, 0xFC]
    else:
        p.z(0x3FC0, F.W(0x8FF1 + 2 * paso))
        p.z(0x3FE0, 0x8FB1 if paso & 1 else 0x8FC2)
        p.z(0x3FA0, 0x8CF4)
        d = [0xF4, 0xF8, 0xFC]
    return sueltos(p, [(0, 0, d[0], 11), (0, 0, d[1], 4), (16, 0, d[2], 12)], 16, 32, vdp.PALETA[7])


def colgado(p, izquierda=False):
    if izquierda:
        p.z(0x3FA0, 0x8F1A)
        d = [0xF4, 0xF8, 0x48]
    else:
        p.z(0x3FA0, 0x8EEE)
        p.z(0x3FE0, 0x8C6F)
        d = [0xF4, 0xF8, 0xFC]
    return sueltos(p, p.globo(0, 0, 0xEC if izquierda else 0xF0) + [(29, 0, d[0], 11), (29, 0, d[1], 4), (45, 0, d[2], 12)], 16, 64)


def bicho(p, clase, n, **k):
    """Un objeto suelto, recortado: se busca una celda con el y se pinta con la celda a la altura 0."""
    L = p.objeto(n, 0, **k)
    y0, x0 = min(q[0] for q in L), min(q[1] for q in L)
    alto = max(q[0] for q in L) - y0 + 16
    ancho = max(q[1] for q in L) - x0 + 16
    return sueltos(p, [(y - y0, x - x0, d, c) for y, x, d, c in L], ancho, alto, vdp.PALETA[7] if n < 0x18 or clase == 8 else (0, 0, 0))


def main(d, ruta=True):
    os.makedirs(d, exist_ok=True)
    hecho = []

    def guarda(n, im, por=1, peq=0):
        im = im.convert("RGB")
        if por > 1:
            im = im.resize((im.width * por, im.height * por), Image.NEAREST)
        im.save(os.path.join(d, n + ".png"))
        if peq:
            im.resize((im.width // peq, im.height // peq), Image.BOX).save(os.path.join(d, n + "_peq.png"))
        hecho.append("%s %dx%d" % (n, im.width, im.height))
    m = pinta.mapa(range(PRIMERA, 32))
    guarda("mapa", m, peq=3)
    vacio = pinta.mapa(range(PRIMERA, 32), objetos=False)
    guarda("mapa_sin_nada", vacio, peq=3)
    f = lambda a: 56 * (a - PRIMERA)                                   # noqa: E731
    guarda("lagos", m.crop((512, f(3), 1792, f(8))), peq=2)
    guarda("superficie", m.crop((0, f(1), 2048, f(4))), peq=2)
    guarda("rio", m.crop((0, f(29), 2048, f(32))), peq=2)
    if ruta:
        import coteja
        L = coteja.recorrido()
        r = m.copy()
        g = ImageDraw.Draw(r)
        ant = None
        for x, y in L:
            y -= 56 * PRIMERA
            if ant and abs(ant[0] - x) < 60 and abs(ant[1] - y) < 60:
                g.line((ant[0], ant[1], x, y), fill=(255, 0, 255), width=3)
            ant = (x, y)
        guarda("mapa_ruta", r, peq=3)
    le = letras()
    p = pinta.Pantalla().titulo(le)
    im = p.imagen()
    p.pega(im.load(), p.sprites, 256, 192)
    guarda("titulo", im, por=2)
    p = pinta.Pantalla().monta(le)
    p.cifras(le[0x80:0xD0])
    p.rellena(0x21A8, 0x50, 7)
    p.marcador(4000)
    p.pantalla(8, 3)
    im = p.imagen()
    H = [(F.B(0x8F74 + 4 * k, 4)) for k in range(3)]
    p.z(0x3FA0, HARRY[5])
    L = []
    for k in range(4):
        L += p.objeto(8 + 8 * k, p.altura_celda(k))
    L += [(h[0], h[1], (0xF4, 0xF8, 0xFC)[k], (11, 4, 12)[k]) for k, h in enumerate(H)]
    p.pega(im.load(), L + [(0xB8, 0x18, 0xA0, 1)], 256, 192)
    guarda("entrada", im, por=2)
    # los muñecos
    p = pinta.Pantalla().monta(le)
    guarda("harry", fila([harry(p, k, z) for z in (False, True) for k in range(8)], columnas=8))
    guarda("harry_nada", fila([nada(p, k, z) for z in (False, True) for k in range(4)], columnas=4))
    guarda("harry_globo", fila([colgado(p), colgado(p, True)]))
    una = lambda c: F.donde(c)[0]                                      # noqa: E731
    B = {"murcielago": [dict(f=0, n=0x11), dict(f=8, n=0x11), dict(f=0, n=0x28), dict(f=8, n=0x28)], "condor": [dict(f=q, paso=s) for s in (2, -2) for q in (0, 16)],
         "escorpion": [dict(t=q, paso=s) for s in (1, -1) for q in (0, 1)], "rana": [dict(t=q) for q in (0x20, 0x4A, 0x60, 0x0A)], "anguila": [dict(f=q, azar=z) for z in (0, 8) for q in (0, 8)],
         "oro": [dict(brillo=0), dict(brillo=1)], "cruz": [{}], "rata": [dict(t=0), dict(t=4)], "quickclaw": [dict(t=0), dict(t=2)], "rhonda": [{}], "diamante": [{}]}
    clase = {v.lower(): k for k, v in F.OBJETOS.items() if k != 2}
    clase["oro"] = 2
    for n, casos in B.items():
        L = []
        for k in casos:
            k = dict(k)
            c = clase[n]
            L.append(bicho(p, c, k.pop("n", una(c)), **k))
        guarda(n, fila(L))
    guarda("globo", fila([sueltos(p, p.globo(0, 0, q), 16, 32) for q in (0xEC, 0xEC, 0xF0)][1:]))
    # los tipos de suelo: cada celda, y la de debajo
    T = [(t, next(n for n in range(0x18, 0xF8) if F.tipo(n) == t and not (t in (2, 3, 0) and n < 0x20))) for t in (0, 1, 2, 3, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14) if any(F.tipo(n) == t for n in range(0x18, 0xF8))]
    T[0] = (0, 0x45)
    L = [vacio.crop((256 * (n & 7), f(n >> 3), 256 * (n & 7) + 256, f(n >> 3) + 56)) for t, n in T]
    guarda("tipos_de_suelo", fila(L, por=2, columnas=2))
    guarda("pie_de_escalera", vacio.crop((80, f(6) - 40, 176, f(6) + 24)), por=4)
    print("tipos:", " ".join("%X=%02X" % x for x in T))
    # las cuatro alturas de los mismos caracteres
    p = pinta.Pantalla().monta(le)
    p.pantalla(0x2E)
    L = []
    for fase in range(4):
        im = Image.new("RGB", (128, 32))
        for c in range(64):
            a = 0x800 + 8 * (fase * 64 + c)
            for y in range(8):
                for x in range(8):
                    k = p.v[0x2000 + a + y]
                    im.putpixel((c % 16 * 8 + x, c // 16 * 8 + y), vdp.PALETA[k >> 4 if p.v[a + y] >> (7 - x) & 1 else k & 15])
        L.append(im)
    guarda("cuatro_alturas", fila(L, por=4, columnas=2))
    print(len(hecho), "imagenes:", "; ".join(hecho))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "work/web")
