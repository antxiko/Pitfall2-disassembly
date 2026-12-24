#!/usr/bin/env python3
"""La partida perfecta: los 28 oros, la rata, Rhonda, el diamante y Quickclaw, sin que nada toque a Harry. 199.000 puntos.

La ruta sale del plano (0x9A5C) y de tres reglas del listado: aterrizar de una caida cuesta 100 puntos menos en la columna 4 (0xA2F4), en el agua
(0xA2E8) o en una repisa si se salto al pozo apretando hacia un lado (0xA256); los tres rescates acaban la partida, luego el ultimo tiene que ser el fin
de la ruta; y la rata solo se deja coger por la izquierda (0xAB41).

Uso: partida.py busca      busca las teclas tramo a tramo y las guarda en tools/partida.json
     partida.py            la juega con esas teclas y nada mas
"""
import json
import os
import pickle
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina as M  # noqa: E402
from jugador import A, B, CUADRO, D, GUION, I, S, Jugador  # noqa: E402

COPIAS = os.path.join(os.path.dirname(M.DLL), "copias")


def escaleras(*pisos):
    return [("escalera %+d" % n, "escalera", (n,)) for n in pisos]


def baja_y_coge(*L):
    """[(oro, celda donde se pisa, x, pisos que bajar antes)]"""
    o = []
    for n, oro, x in L:
        if n:
            o += escaleras(n)
        if oro:
            o.append(("oro %02X" % oro, "coge", (oro + 8, x)))
    return o


def sube_por(*celdas):
    """De escalera en escalera hacia arriba: cada una es la celda del suelo al que se llega, que es donde esta el agujero."""
    o, celdas = [], list(celdas)
    while celdas:
        n = celdas.pop(0)
        if isinstance(n, tuple):
            o.append(("oro %02X" % n[0], "coge", (n[0] + 8, n[1])))
            continue
        k = 1
        while celdas and celdas[0] == n - 8 * k:                       # la misma escalera sigue: se sube de una vez
            celdas.pop(0)
            k += 1
        o += [("al pie de la escalera de %02X" % n, "ve", (n + 8, 0x58, 0x20)), ("escalera hasta %02X" % (n - 8 * k + 8), "escalera", (-k,))]
    return o


IZ, DE = 0x30, 0xC0
RUTA = [("oro 17, en la superficie", "coge", (0x1F, DE)),
        ("a la escalera de la superficie", "ve", (0x1D, 0xA0)),
        ("de la escalera al lago", "al_agua", (0x35,)),
        ("a la catarata, y al fondo", "nada", (0x34, 0x80, 0x18, 0x60)),
        ("oro 34, en el fondo del lago", "coge_nadando", (0x3C, IZ)),
        ("a la orilla derecha", "sal_del_agua", (0x2D, 0xC8)),
        ("a la columna 7", "ve", (0x2F, 0x40))]
RUTA += baja_y_coge((1, 0x2F, IZ), (1, 0x36, IZ), (1, 0x3D, IZ))
RUTA += [("a la columna 7", "ve", (0x47, 0x40))] + baja_y_coge((1, 0x46, IZ))
RUTA += [("a la columna 7", "ve", (0x4F, 0x64))] + baja_y_coge((4, 0x66, IZ))
RUTA += [("a la columna 7", "ve", (0x6F, 0x64))] + baja_y_coge((1, 0x6F, DE), (3, 0x86, IZ))
RUTA += [("a la columna 7", "ve", (0x8F, 0x64))] + baja_y_coge((2, 0x97, DE), (2, 0xA6, DE), (0, 0xA5, IZ))
RUTA += [("a la columna 7", "ve", (0xAF, 0x64))] + baja_y_coge((4, 0xC7, IZ), (3, 0xDF, DE), (1, None, 0))
RUTA += [("al borde del pozo", "ve", (0xEC, 0xD8))]
# en cada repisa derecha se coge el globo que ha soltado el murcielago de dos pisos mas arriba; otro murcielago lo pincha, y se cae a la repisa de debajo
for repisa, sube, oro, x, mas in ((0xDC, (0xD5,), 0xCD, DE, (0xCD, 0xC5)), (0x9C, (0x95, 0x8D), 0x85, IZ, None), (0x7C, (0x75, 0x6D), 0x65, IZ, None), (0x5C, (0x55, 0x4D), 0x45, IZ, None)):
    RUTA += [("el globo", "coge_globo", ()), ("sube, y lo pinchan encima de %02X" % repisa, "pincha", (repisa,))]
    RUTA += sube_por(*sube) + [("oro %02X" % oro, "coge", (oro + 8, x))]
    if mas:
        RUTA += sube_por(mas[0]) + [("oro %02X" % mas[1], "coge", (mas[1] + 8, IZ))]
    RUTA += escaleras(2) + [("a la repisa", "ve", (repisa, 0xD8))]
RUTA += [("el globo", "coge_globo", ()), ("arriba del pozo, a la repisa izquierda", "pincha", (0x4C,))]
RUTA += sube_por(0x43) + [("Rhonda", "coge", (0x43, 0x40))] + baja_y_coge((5, None, 0), (4, 0x83, DE), (-4, None, 0))
RUTA += [("a la repisa", "ve", (0x6A, 0xD8)), ("salta al pozo, a la repisa del diamante", "tirate", (0x8A, I)),
         ("el diamante", "coge", (0x89, 0x40)), ("a la repisa", "ve", (0x8A, 0x18)), ("salta al otro lado", "tirate", (0xAA, D)), ("al centro", "ve", (0xAB, 0x58))]
RUTA += baja_y_coge((4, 0xC3, IZ), (4, None, 0)) + [("oro E0", "coge", (0xE8, IZ))]
RUTA += sube_por(0xE0, 0xD9, 0xD0, 0xC9, 0xC0, (0xB9, DE), 0xB8, 0xB0, 0xA9, 0xA1, 0x98, 0x91, (0x89, DE), 0x88, 0x80, (0x79, DE), 0x78, 0x71, 0x68, 0x61, 0x58, 0x51, 0x48, 0x41,
                 (0x38, IZ), 0x39, (0x30, DE), 0x31, 0x28, 0x20)
RUTA += [("la rata, por la izquierda", "coge", (0x21, 0xC1)), ("al primer lago", "al_agua_andando", (0x2A,)), ("oro 23, en el fondo", "coge_nadando", (0x2B, IZ)),
         ("a la orilla izquierda", "sal_del_agua", (0x22, 0x28)), ("Quickclaw", "coge", (0x20, 0x40))]


def juega(j, desde=0, hasta=None):
    os.makedirs(COPIAS, exist_ok=True)
    for k, (que, metodo, arg) in enumerate(RUTA):
        if hasta is not None and k >= hasta:
            break
        r = os.path.join(COPIAS, "%03d.bin" % k)
        firma = repr(RUTA[:k + 1])
        if k >= desde and os.path.exists(r):
            with open(r, "rb") as f:
                f0, e, d = pickle.load(f)
            if f0 == firma:
                b = j.guarda()
                b[:] = e
                j.recupera(b)
                j.diario = d
                continue
        getattr(j, metodo)(*arg)
        j.di(que)
        with open(r, "wb") as f:
            pickle.dump((firma, bytes(j.guarda()), j.diario), f)
    return j


def escribe(j):
    """Las teclas, y en que cuadro acaba cada tramo."""
    T = []
    for k, (que, _, _) in enumerate(RUTA):
        with open(os.path.join(COPIAS, "%03d.bin" % k), "rb") as f:
            T.append([que, sum(n for _, n in pickle.load(f)[2])])
    with open(GUION, "w", encoding="utf-8", newline="\n") as f:
        f.write('{"tramos": [\n' + ",\n".join(json.dumps(x) for x in T) + '],\n"teclas": [\n' + ",\n".join(json.dumps(x) for x in j.diario) + "]}\n")


def guion():
    with open(GUION, encoding="utf-8") as f:
        return json.load(f)


def repite(j, cada=None, desde=0, hasta=None):
    """La partida, tecla a tecla; o del cuadro `desde` al `hasta` (el jugador tiene que estar ya en `desde`)."""
    j.cada, c = cada, 0
    for t, n in guion()["teclas"]:
        a, b = max(c, desde), c + n if hasta is None else min(c + n, hasta)
        if b > a:
            j.paso(*t, n=b - a)
        c += n
    j.cada = None
    return j


if __name__ == "__main__":
    j = Jugador().empieza()
    if sys.argv[1:2] == ["busca"]:
        juega(j)
        escribe(j)
    else:
        repite(j)
        j.di("fin")
