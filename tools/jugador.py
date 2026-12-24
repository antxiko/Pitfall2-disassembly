#!/usr/bin/env python3
"""El que juega: solo toca las teclas de la maquina de tools/maquina.py. Cada tramo se busca en copias de la maquina (A*: probar unas teclas durante unos
cuadros, volver atras, probar otras) sin que un bicho toque a Harry ni baje la puntuacion; lo que sale es una lista de teclas, y es lo que se juega.

    j = Jugador(); j.ve(celda, x)       que Harry este de pie en esa celda, en esa X
"""
import heapq
import json
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402

CUADRO = 0x818C
GUION = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "tools", "partida.json")
D, I, A, B, S = "derecha", "izquierda", "arriba", "abajo", "espacio"


class Jugador(M.Maquina):
    def __init__(self, **k):
        super().__init__(**k)
        self.enciende()
        self.diario = []
        self.cada = None
        self.nodos = 0

    def empieza(self):
        self.espera(lambda m: m.mem[M.MODO] == 3)
        self.toca(S)
        self.hasta(CUADRO)
        self.diario = []
        return self

    # ------------------------------------------------------------ lo que se mira
    def b(self, a):
        return self.mem[a]

    celda = property(lambda s: s.mem[M.CELDA])
    x = property(lambda s: s.mem[M.X])
    est = property(lambda s: s.mem[M.ESTADO])
    y = property(lambda s: (s.mem[M.CELDA] >> 3) * 56 + s.mem[M.ALTURA])
    puntos = property(lambda s: int("".join(str(s.mem[M.PUNTOS + i] & 15) for i in range(6))))

    # ------------------------------------------------------------ jugar
    def paso(self, *teclas, n=1):
        """n cuadros del juego con esas teclas."""
        self.pulsa(*teclas)
        for _ in range(n):
            if self.cada:
                self.cada(self)
            self.hasta(CUADRO)
        if self.diario and self.diario[-1][0] == list(teclas):
            self.diario[-1][1] += n
        else:
            self.diario.append([list(teclas), n])

    def _accion(self, t, n):
        """Una prueba: n cuadros, o el salto entero. False si le tocan o pierde puntos."""
        p = self.puntos
        self.pulsa(*t)
        hechos = 0
        salto = S in t
        while hechos < n or (salto and self.est & 4 and hechos < 30):
            self.hasta(CUADRO)
            hechos += 1
            if self.est & 0x40 or self.puntos < p:
                return 0
        return hechos

    def busca(self, meta, h, acciones, falla=True, **k):
        """Primero a pasos de ocho cuadros; si no sale, de cuatro y de dos."""
        for n, tope in ((8, 2500), (4, 12000), (2, 40000)):
            r = self._busca(meta, h, acciones, n=n, tope=tope, **k)
            if r is not None:
                return r
        if not falla:
            return None
        raise AssertionError("no lo encuentro: celda %02X x %02X estado %02X" % (self.celda, self.x, self.est))

    def _busca(self, meta, h, acciones, tope=6000, peso=1.0, n=8, clave=None, poda=None):
        ini = self.guarda()
        libre = [(0, 0, 0, ini, ())]
        visto, k = set(), 0
        while libre and k < tope:
            _, _, g, e, cam = heapq.heappop(libre)
            for t in acciones:
                self.recupera(e)
                q = self._accion(t, n)
                k += 1
                if not q or (poda and not meta(self) and poda(self)):
                    continue
                c = cam + ((t, q),)
                if meta(self):
                    self.recupera(ini)
                    for t, q in c:
                        self.paso(*t, n=q)
                    assert meta(self), "no repite"
                    self.pulsa()
                    self.nodos += k
                    return c
                m = self.mem
                cl = (m[M.CELDA], m[M.ALTURA], m[M.X] // n, m[M.ESTADO], m[0xE04A] >> 2, m[0xE04C], (g + q) // (3 * n), m[0xE054] >> 2, m[0xE05F], m[0xE056]) + (clave(self) if clave else ())
                if cl in visto:
                    continue
                visto.add(cl)
                heapq.heappush(libre, (g + q + peso * h(self), k, g + q, self.guarda(), c))
        self.recupera(ini)
        self.pulsa()
        self.nodos += k
        return None

    # ------------------------------------------------------------ los tramos
    def ve(self, celda, x, holgura=6, mas=(), **k):
        """Andando y saltando por el mismo piso, de celda en celda."""
        while self.celda >> 3 == celda >> 3 and abs(self.celda - celda) > 1:
            s = 1 if celda > self.celda else -1
            self.ve(self.celda + s, 0x30 if s > 0 else 0xC8, 0x18)
        X = (celda & 7) * 256 + x
        d = lambda m: abs((m.celda & 7) * 256 + m.x - X)               # noqa: E731
        hacia = D if (self.celda & 7) * 256 + self.x < X else I
        otra = I if hacia == D else D
        ac = [(hacia,), (hacia, S), (), (S,), (otra,)] + list(mas)
        if any(F.objeto(c - 8 & 255) == 12 for c in (self.celda, celda)) and not mas:
            ac += [(B,), (A,)]                                         # a la rana se la esquiva en la escalera
        return self.busca(lambda m: m.celda == celda and d(m) <= holgura and m.est == 0 and m.b(M.ALTURA) == 0x38, lambda m: d(m) / 2 + (0 if m.celda >> 3 == celda >> 3 else 80), ac, **k)

    def escalera(self, pisos):
        """Desde un lado del agujero, tantos pisos hacia arriba (negativos) o hacia abajo."""
        fin = self.celda + 8 * pisos
        t, otra = (B, A) if pisos > 0 else (A, B)
        y0 = (fin >> 3) * 56 + 0x38
        if abs(pisos) > 1:                                             # los pisos de en medio, sin soltarse
            s = 1 if pisos > 0 else -1
            y1 = self.y + s * 56 + (8 if s > 0 else -40)
            r = self.busca(lambda m: m.est & 0x7F == 8 and (m.y - y1) * s >= 0, lambda m: abs(m.y - y1) + (abs(m.x - 0x78) / 2 if not m.est & 8 else 0),
                           [(t,), (), (D,), (I,), (otra,), (D, S), (I, S)])
            for _ in range(abs(pisos) - 2):
                y1 += s * 56
                self.busca(lambda m: m.est & 0x7F == 8 and (m.y - y1) * s >= 0, lambda m: abs(m.y - y1), [(t,), (), (otra,)])
            return self.busca(lambda m: m.celda == fin and m.est == 0 and m.b(M.ALTURA) == 0x38, lambda m: abs(m.y - y0) + (8 if m.est & 8 else 0), [(t,), (), (D,), (I,), (otra,)])
        ini, diario = self.guarda(), [[x[0], x[1]] for x in self.diario]
        meta = lambda m: m.celda == fin and m.est == 0 and m.b(M.ALTURA) == 0x38   # noqa: E731
        h = lambda m: abs(m.y - y0) + (abs(m.x - 0x78) / 2 if abs(m.y - y0) > 8 else 0) + (8 if m.est & 8 else 0)   # noqa: E731
        ac = [(t,), (), (D,), (I,), (otra,)]
        for ultimo in (False, True):
            if not ultimo:
                try:
                    self.ve(self.celda, 0x58 if self.x < 0x78 else 0x98, 8)
                except AssertionError:
                    continue
            r = self.busca(meta, h, ac + ([(D, S), (I, S)] if ultimo else []), falla=ultimo)
            if r:
                return r
            self.recupera(ini)                                         # con un escorpion encima: desde donde estaba, y saltando
            self.diario = diario

    def tesoros(self):
        return self.b(M.COGIDOS) + sum(self.b(a) != 0 for a in (0xE060, 0xE061, 0xE062))

    def lejos(self, celda, x, y=0x38):
        """Cuadros que faltan, a ojo, andando a dos puntos y trepando a uno."""
        return abs((self.celda & 7) * 256 + self.x - (celda & 7) * 256 - x) / 2 + abs(self.y - (celda >> 3) * 56 - y)

    def coge(self, celda, x, mas=()):
        """El tesoro que se ve de pie en esa celda."""
        t = self.tesoros()
        if not (self.celda == celda and abs(self.x - x) < 0x50) and self.celda >> 3 == celda >> 3:
            self.ve(celda, x + 0x20 if (self.celda & 7) > (celda & 7) or (self.celda == celda and self.x > x) else x - 0x20, 8)
        return self.busca(lambda m: m.tesoros() > t and m.est == 0, lambda m: m.lejos(celda, x), [(D,), (I,), (), (D, S), (I, S)] + list(mas))

    def tirate(self, celda, lado, acciones=((D,), (I,), (), (D, S), (I, S))):
        """Saltar al pozo y dejarse caer apretando hacia un lado, hasta pisar esa celda."""
        X = 0x18 if lado == I else 0xD0
        return self.busca(lambda m: m.celda == celda and m.est == 0 and m.b(M.ALTURA) == 0x38, lambda m: m.lejos(celda, X), list(acciones))

    def al_agua(self, celda, acciones=((B,), (), (D,), (I,))):
        return self.busca(lambda m: m.celda == celda and m.est == 0x20 and m.b(0xE052) == 0, lambda m: abs(m.y - (celda >> 3) * 56 - 0x18), list(acciones))

    def al_agua_andando(self, celda):
        return self.al_agua(celda, ((D,), (I,), (), (B,)))

    def nada(self, celda, x, y=0x18, holgura=8, meta=None):
        ac = [(D,), (I,), (), (B,), (D, B), (I, B)]
        return self.busca(meta or (lambda m: m.celda == celda and abs(m.x - x) <= holgura and m.est == 0x20), lambda m: abs((m.celda & 7) * 256 + m.x - (celda & 7) * 256 - x) * 4 / 3 + abs(m.y - (celda >> 3) * 56 - y), ac)

    def coge_nadando(self, celda, x):
        t = self.tesoros()
        return self.nada(celda, x, 0x38, meta=lambda m: m.tesoros() > t)

    def sal_del_agua(self, celda, x):
        """Hasta estar de pie en la orilla."""
        return self.nada(celda, x, 0x38, meta=lambda m: m.celda == celda and m.est == 0 and m.b(M.ALTURA) == 0x38)

    def globo_en(self):
        """La X del globo que esta por llegar, o None."""
        L = [self.b(0xE009 + 8 * k) for k in range(4) if self.b(0xE006 + 8 * k) == 0x55]
        return L[0] if L else None

    def coge_globo(self):
        """El murcielago de dos pisos mas arriba se hace globo cuando vuelve a entrar por la izquierda (0xA706). Se le espera en la repisa."""
        cerca = lambda m: m.globo_en() is not None and -0x20 < m.x - m.globo_en() <= 0x40   # noqa: E731
        for _ in range(12):
            for _ in range(900):
                if cerca(self):
                    break
                self.paso()
                assert self.est == 0
            r = self.busca(lambda m: m.est == 0x80, lambda m: 0, [(), (S,), (I, S), (D, S), (D,), (I,)], falla=False, poda=lambda m: not cerca(m) or m.est & 2)
            if r:
                return r
            while cerca(self):                                         # este no: al siguiente, que viene a otra altura
                self.paso()
        raise AssertionError("no hay manera de coger el globo")

    def pincha(self, celda):
        """Colgado del globo hasta pasar esa repisa, y a caer en ella: porque un murcielago toca el globo, o arriba del todo, donde se va solo."""
        izq = F.pared(celda - 8)
        fila = (celda >> 3) - (1 if celda != 0x4C else 0)
        while self.celda >> 3 > fila + 2:
            f = (self.celda >> 3) - 1
            self.busca(lambda m: m.est == 0x80 and m.celda >> 3 <= f, lambda m: abs(m.y - f * 56 - 0x38), [(A,), (A, I), (A, D), (), (B,)])
        bien = (lambda m: m.x <= 0x26) if izq else (lambda m: m.x >= 0xC8)   # noqa: E731
        falta = lambda m: max(0, m.x - 0x20 if izq else 0xCE - m.x) / 2       # noqa: E731
        y0 = fila * 56 + 0x18
        return self.busca(lambda m: m.celda == celda and m.est == 0 and m.b(M.ALTURA) == 0x38 and bien(m),
                          lambda m: falta(m) + (abs(m.y - y0) / 2 + 60 if m.est == 0x80 else abs((celda >> 3) * 56 + 0x38 - m.y) / 2),
                          [(A,), (A, I), (A, D), (), (I,), (D,), (B,)])

    def di(self, que):
        print("%-34s celda %02X x %02X  %6d puntos  %2d tesoros  cuadro %6d  %5d pruebas" % (que, self.celda, self.x, self.puntos, self.b(M.COGIDOS), self.cuadro, self.nodos), flush=True)
