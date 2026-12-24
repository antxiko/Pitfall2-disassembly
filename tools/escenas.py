#!/usr/bin/env python3
"""Los GIF: el cartucho ejecutado en nuestra maquina (tools/maquina.py) y jugado con las teclas. La mayoria son trozos de la partida perfecta
(tools/partida.json); las otras se juegan aqui. Ninguna cambia la memoria del juego.

Uso: escenas.py <carpeta> [escena ...]
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import maquina  # noqa: E402
import partida as P  # noqa: E402
import vdp  # noqa: E402
from jugador import A, CUADRO, D, I, S, Jugador  # noqa: E402

# (nombre, del cuadro, al cuadro) de la partida perfecta
TROZOS = [("salida", 0, 110), ("murcielago_superficie", 95, 200), ("condor_y_escorpion", 330, 560), ("rana_escalera", 700, 880), ("oro_brilla", 1040, 1135), ("al_lago", 1380, 1500),
          ("catarata", 1640, 1840), ("bucea_oro", 1850, 2060), ("anguila", 2221, 2420), ("sale_del_agua", 2420, 2560), ("escalera_larga", 5034, 5200), ("tres_huecos", 4180, 4300),
          ("murcielago_cueva", 4754, 4960), ("globo_coge", 7930, 8110), ("globo_pinchado", 8090, 8180), ("globo_sube", 8900, 9215), ("globo_arriba", 11800, 11950),
          ("escorpion", 11955, 12100), ("rhonda", 12087, 12160), ("salta_al_diamante", 13640, 13810), ("diamante", 13800, 13900), ("salta_a_la_otra_repisa", 13970, 14120),
          ("condor", 15348, 15506), ("rata", 21095, 21256), ("quickclaw_y_fiesta", 22030, 22114)]


class Camara:
    """La pantalla que se ve en cada cuadro del juego, con lo que ha durado de verdad."""

    def __init__(self):
        self.L = []

    def __call__(self, m):
        self.L.append((m.indices(), m.cuadro))

    def guarda(self, carpeta, nombre, fin):
        while len(set(self.L[0][0])) == 1:                             # al cambiar de columna la pantalla se apaga un momento: no se empieza por ahi
            self.L.pop(0)
        g = vdp.Gif()
        for k, (b, t) in enumerate(self.L):
            sig = self.L[k + 1][1] if k + 1 < len(self.L) else fin
            g.pon(maquina.imagen(b), max(1, sig - t))
        r = os.path.join(carpeta, nombre + ".gif")
        g.guarda(r)
        print("%-24s %4d imagenes, %5.1f s, %4d KB" % (nombre, len(g), (fin - self.L[0][1]) / 60, os.path.getsize(r) // 1024), flush=True)


def trozos(d, pide):
    j = Jugador().empieza()
    c = 0
    for n, a, b in sorted(TROZOS, key=lambda x: x[1]):
        if pide and n not in pide:
            continue
        if a < c:                                                      # se solapan: de cero
            j.recupera(j.cero)
            c = 0
        if c == 0:
            j.cero = j.guarda()
        P.repite(j, None, c, a)
        cam = Camara()
        P.repite(j, cam, a, b)
        c = b
        if n == "quickclaw_y_fiesta":
            j.cada = cam
            j.paso(n=150)
            j.cada = None
        cam.guarda(d, n, j.cuadro)


def en(j, cuadro):
    j.recupera(j.cero)
    P.repite(j, None, 0, cuadro)
    j.pulsa()


def graba(j, d, n, que):
    j.cada = c = Camara()
    que()
    j.cada = None
    j.pulsa()
    c.guarda(d, n, j.cuadro)


def aparte(d, pide):
    quiere = lambda n: not pide or n in pide                           # noqa: E731
    j = Jugador()
    if quiere("titulo"):
        j.cuadros(150)
        c = Camara()
        while j.mem[0xE000] != 3:
            c(j)
            j.cuadros(1)
        tres = j.guarda()
        for _ in range(90):
            c(j)
            j.cuadros(1)
        c.L = c.L[-240:]                                               # el final del titulo y la cortina
        c.guarda(d, "titulo", j.cuadro)
    else:
        j.espera(lambda m: m.mem[0xE000] == 3)
        tres = j.guarda()
    if quiere("demostracion"):
        j.recupera(tres)
        j.espera(lambda m: m.mem[0xE000] == 0x80)
        j.hasta(CUADRO)
        j.paso(n=170)
        graba(j, d, "demostracion", lambda: j.paso(n=360))
    j.recupera(tres)
    j.empieza()
    j.cero = j.guarda()
    if quiere("muere"):
        en(j, 3560)

        def muere():
            while not j.est & 0x40:
                j.paso(D)
            while j.est & 0x40:
                j.paso()
            j.paso(n=20)
        graba(j, d, "muere", muere)
    if quiere("caida_100"):
        en(j, 1213)

        def cae():
            while j.puntos == 9000:
                j.paso(I)
            j.paso(n=25)
        graba(j, d, "caida_100", cae)
    if quiere("rata_empuja"):
        j.recupera(j.cero)
        j.ve(0x1A, 0x50)
        j.al_agua(0x2A)
        j.sal_del_agua(0x22, 0x28)

        def rata():
            j.paso(I, n=110)
            j.paso(n=60)
        graba(j, d, "rata_empuja", rata)
    if quiere("rio"):
        en(j, 7600)

        def rio():
            j.busca(lambda m: m.est == 0x20 and m.b(0xE052) == 0 and m.celda >= 0xF8, lambda m: abs(m.y - 31 * 56 - 0x18) + abs(m.x - 0x78),
                    [(D,), (I,), (), (D, S), (I, S)])
            j.nada(0xFF, 0x78, holgura=6)
            j.busca(lambda m: m.est & 8, lambda m: 0, [(A,), (), (D,), (I,)])
            j.busca(lambda m: m.celda == 0xEF and m.est == 0 and m.b(0xE051) == 0x38, lambda m: abs(m.y - 30 * 56), [(A,), (), (D,), (I,)])
        graba(j, d, "rio", rio)
    if quiere("olas"):
        en(j, 1500)
        graba(j, d, "olas", lambda: j.paso(n=80))


def main(d, *pide):
    os.makedirs(d, exist_ok=True)
    nombres = {n for n, _, _ in TROZOS}
    if not pide or set(pide) & nombres:
        trozos(d, pide)
    if not pide or set(pide) - nombres:
        aparte(d, pide)


if __name__ == "__main__":
    main(*(sys.argv[1:] or ["work/web"]))
