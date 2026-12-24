#!/usr/bin/env python3
"""Las cuatro melodias y los cinco efectos, sacados ejecutando la rutina de musica del cartucho (0xADBF y 0xAF71) sesenta veces por segundo en el Z80 de
tools/z80run.py. Lo que manda al PSG va a tools/psg_sintesis.py.

Uso: sonidos.py <carpeta_mp3>
"""
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import formatos as F  # noqa: E402
from bios import Msx  # noqa: E402

MELODIAS = [("musica_tesoro", 1), ("musica_cuevas", 2), ("musica_cruz", 3), ("musica_globo", 4)]
EFECTOS = [("fx_salto", 1), ("fx_tesoro", 2), ("fx_globo", 3), ("fx_caida", 4), ("fx_cruz", 5)]
MUSICA, AL_PSG, MELODIA, EFECTO, BAJA = 0xADBF, 0xAF71, 0xE065, 0xE066, 0xE115


class Motor(Msx):
    def __init__(self, melodia):
        super().__init__(F.CARTUCHO, 0x8000)
        self.escr, self._reg = [], 0
        maq, escribe = self.maq, self.maq.escribe

        def sale(p, v):
            if p & 0xFF == 0xA0:
                self._reg = v & 15
            elif p & 0xFF == 0xA1:
                self.escr.append((self._reg, v))
            escribe(p, v)
        maq.escribe = sale
        self.mem[MELODIA], self.mem[BAJA] = melodia, 7                 # como al empezar la partida (0x80C3)

    def tic(self):
        self.escr = []
        self.llama(MUSICA)
        self.llama(AL_PSG)
        return self.escr


def melodia(n):
    """Una vuelta entera, y que melodia pone despues."""
    m, o = Motor(n), []
    while not o or m.mem[MELODIA] & 0x80:
        o.append(m.tic())
        assert len(o) < 20000
    return o, m.mem[MELODIA]


def efecto(n):
    m, o = Motor(5), []
    m.mem[EFECTO] = n
    while not o or m.mem[EFECTO]:
        o.append(m.tic())
        assert len(o) < 300
    o.append(m.tic())
    return o


def mp3s(carpeta):
    import psg_sintesis as ps
    os.makedirs(carpeta, exist_ok=True)
    for n, i in MELODIAS:
        c, sigue = melodia(i)
        print("%-16s melodia %d, %5d tics, %5.1f s; despues, la %d" % (n, i, len(c), len(c) / 60, sigue), flush=True)
        ps.a_mp3(ps.sintetiza(c + [[(8, 0), (9, 0), (10, 0)]] * 15, 60, {7: 0xB8}), os.path.join(carpeta, n + ".mp3"), 0)
    for n, i in EFECTOS:
        c = efecto(i)
        assert not ps.sonido_mudo(c), n
        print("%-16s efecto %d, %3d tics" % (n, i, len(c)), flush=True)
        ps.a_mp3(ps.sintetiza(c + [[]] * 10, 60, {7: 0xB8}), os.path.join(carpeta, n + ".mp3"), 0)


if __name__ == "__main__":
    mp3s(sys.argv[1] if len(sys.argv) > 1 else "work/web")
