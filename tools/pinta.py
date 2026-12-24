#!/usr/bin/env python3
"""Las pantallas del juego dibujadas desde la ROM: las rutinas de dibujo del cartucho (0xB283-0xBDDC, 0xA5AB-0xAA6E y 0x829B) escritas otra vez en
Python. No ejecuta codigo del Z80. Los nombres llevan la direccion de la rutina que copian.

    p = Pantalla(); p.partida(fila, columna); p.imagen()
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402

REGS = bytes([0x02, 0xE2, 0x06, 0xFF, 0x03, 0x36, 0x07, 0x00])


class Pantalla:
    def __init__(self):
        self.v = bytearray(0x4000)
        self.m = bytearray(0x4000) + bytearray(F.ROM) + bytearray(0x4000)
        self.r = bytearray(REGS)

    # ------------------------------------------------------------ memoria de video
    def w(self, a):
        return self.m[a] | self.m[a + 1] << 8

    def pw(self, a, v):
        self.m[a], self.m[a + 1] = v & 255, v >> 8

    def z(self, dest, de, veces=1, o=0):
        """0xBF02: descomprime la lista de `de` en la VRAM."""
        for p, b in F.descomprime(de, veces, o, self.m)[0]:
            self.v[dest + p & 0x3FFF] = b

    def rellena(self, a, n, b):                                        # 0xBE4E
        self.v[a:a + n] = bytes([b]) * n

    def copia(self, de, a, n):                                         # 0xB337, byte a byte
        for i in range(n):
            self.v[a + i & 0x3FFF] = self.v[de + i & 0x3FFF]

    # ------------------------------------------------------------ el arranque
    def espejo(self, de, a, n):                                        # 0xA414: n dibujos de 16 x 16, del reves
        t = bytearray(self.v[de:de + 32 * n])
        for k in range(n):
            for i in range(16):
                iz, d = t[32 * k + i], t[32 * k + 16 + i]
                g = lambda b: int(format(b, "08b")[::-1], 2)           # noqa: E731
                t[32 * k + i], t[32 * k + 16 + i] = g(d), g(iz)
        self.v[a:a + 32 * n] = t

    def arranque(self):                                                # 0x803C: los dibujos de los sprites
        self.z(0x3820, 0x8AD9, 15)
        self.espejo(0x3820, 0x3820, 0x18)
        self.espejo(0x3B20, 0x3B20, 6)
        self.espejo(0x3D20, 0x3E20, 8)

    def tres(self, a, de):                                             # 0xB322: la misma lista en los tres tercios
        for k in range(3):
            self.z(a + 0x800 * k, de)

    def franja(self, a, tabla, de):                                    # 0xB347 / 0xB357: cada caracter, dos lineas mas abajo que en la fase anterior
        while self.m[tabla] != 0x33:
            b = self.m[tabla]
            tabla += 1
            self.v[a:a + 2] = bytes([b, b])
            self.copia(de, a + 2, 6)
            self.copia(de + 6, a + 0x80, 2)
            self.copia(de + 0x80, a + 0x82, 6)
            a += 8
            de += 8

    def agua(self, a, b):                                              # 0xB559
        self.z((a + b) << 8 | 0xD0, self.w(0xB604 + a))
        self.z((a + b | 0x20) << 8, 0xB57C if a == 6 else 0xB58F)

    def repite(self, hl, de, n=0x58):                                  # 0xB52F: hl <- de
        self.copia(de, hl, n)
        if hl >> 8 & 6:
            self.copia(de & 0xFF00 | hl & 0xFF | 0x80, hl | 0x80, n)

    def fondo(self):                                                   # 0xB314
        for a in (9, 11, 13, 15):
            self.repite(a << 8 | 0x28, a + 8 << 8 | 0x28)
            self.repite((a | 0x20) << 8 | 0x28, (a + 8 | 0x20) << 8 | 0x28)

    def dos_fases(self, letra):                                        # 0xB283
        for i in range(0x300):                                         # 0xBE43: las letras de la BIOS
            self.v[0x100 + i] = letra[i]
        self.copia(0x0130, 0x0530, 0x300)
        self.tres(0x0000, 0x851C)
        self.tres(0x0200, 0x86ED)
        self.tres(0x2000, 0x8933)
        self.tres(0x2200, 0x8991)
        self.z(0x1C00, 0x9153)
        self.z(0x10E0, 0x99AA)
        self.z(0x30E0, 0x9A3B)
        self.franja(0x1300, 0xB3C8, 0x1100)
        self.franja(0x3300, 0xB3D9, 0x3100)
        for a in (0, 2, 4, 6):
            self.agua(a, 0x10)
        self.fondo()

    def otras_dos_fases(self):                                         # 0xB2ED
        self.tres(0x0400, 0x875E)
        self.tres(0x0600, 0x87C5)
        self.tres(0x2400, 0x89DB)
        self.tres(0x2600, 0x8A25)
        self.franja(0x1500, 0xB3C8, 0x1300)
        self.franja(0x3500, 0xB3D9, 0x3300)
        self.franja(0x1700, 0xB3C8, 0x1500)
        self.franja(0x3700, 0xB3D9, 0x3500)
        for a in (0, 2, 4, 6):
            self.agua(a, 0x10)
        self.fondo()

    def monta(self, letra=bytes(0x300)):
        """0x8027-0x8143: todo lo que se carga antes de jugar."""
        self.arranque()
        self.dos_fases(letra)
        self.rellena(0x21A8, 0x50, 7)                                  # 0x8098: las cifras, en azul claro
        for a, de in ((0x3180, 0x8A7E), (0x1AE0, 0x8A71), (0x1EE0, 0x8A71), (0x1180, 0x8A95)):
            self.z(a, de)
        self.otras_dos_fases()
        self.nom, self.fijos = 0x1C00, []
        self.e031 = 0
        self.t = 0                                                     # E032, el contador de cuadros
        self.olas_vivas, self.sentido, self.pasillo = False, 2, 4                                               # E03E
        self.m[0xE0FD:0xE0FD + 24] = bytes(24)
        return self

    # ------------------------------------------------------------ las celdas (0xB639-0xBDDC)
    def pantalla(self, arriba, filas=7, fase=0):
        """0xB3F6: cuatro celdas, una debajo de otra. `arriba` es la primera (E034), filas las que se ven de ella (E039) y fase, los cuartos (E02E)."""
        self.e034, self.e039, self.e02e, self.e02f = arriba, filas, fase, fase >> 6 << 1
        h, a, b, c = 7, arriba, filas, 7 - filas
        for k in range(4):
            if k == 3:
                b = 0x1C - h
                if not b:
                    break
            self.celda(a & 255, b, c, h)
            h += b
            a, b, c = a + 8, 7, 0
        return self

    def celda(self, a, b, c, h):                                       # 0xB639
        T = F.celda
        self.n, self.t37, self.t35 = a, T(a - 8 & 255) & 15, T(a) & 15
        e = 0x9113 + 4 * self.t35
        de, rutina = self.w(e), self.w(e + 2)
        self.sitio = (h - 5) * 32 + self.nom                           # 0xB68A, E04E
        self.filas, self.salta = b, c
        getattr(self, "r%04X" % rutina)(self.sitio, de)

    def lista(self, hl, de):                                           # 0xB962
        for _ in range(self.salta):
            de = self.siguiente(de)
        self.z(hl, de, self.filas, self.e02e)

    def siguiente(self, a):                                            # 0xB60C
        m = self.m
        while True:
            k = m[a]
            a += 1
            if k == 0xFF:
                return a
            if k == 0xF9:
                a = self.w(a)
            elif k == 0xFA:
                a += 3
            elif k in (0xFB, 0xFE):
                a += 2
            elif k & 0x80:
                a += 1
            else:
                a += k + 1

    def tercio(self, hl):                                              # 0xBDDC
        return (hl >> 8 & 3) * 8 + self.e02f + 0x20

    def ram(self, a, datos):
        self.m[a:a + len(datos)] = bytes(datos)

    def llena(self, a, de, o=0):                                       # 0xBF9A, una lista
        while self.m[de] != 0xFF:
            k = self.m[de]
            if k & 0x80:
                self.ram(a, [self.m[de + 1] | o] * ((k & 127) + 1))
                a, de = a + (k & 127) + 1, de + 2
            else:
                self.ram(a, [x | o for x in self.m[de + 1:de + 2 + k]])
                a, de = a + k + 1, de + k + 2
        return a, de + 1

    def corre(self, hl, de, b, c):                                     # 0xB90F: suma c a los caracteres de dibujo
        for i in range(b):
            x = self.m[hl + i]
            self.m[de + i] = x if x < 0x0A or x >= 0xF0 else x + c & 255
        return hl + b, de + b

    def bordes(self, hl):
        """0xB71F: las diez tiras de cinco caracteres de los lados, segun el tipo de arriba y el de la celda."""
        m, n, w = self.m, self.n, self.w
        self.e139 = self.tercio(hl) & 0x1F
        self.e13a = self.tercio(hl if hl >> 8 & 3 == 2 else hl + 0xA0) & 0x1F
        for k in range(10):
            self.ram(0xE14F + 5 * k, m[0x915C:0x9161])
        s = 0x9158 + (self.e02e >> 6)
        s0 = s = s + m[s]
        pared_i = lambda x: F.pared((x & 0xF8) | (x - 1 & 7))        # noqa: E731
        pared_d = F.pared
        # el lado izquierdo
        de, k37, k35 = 0xE14F, self.t37, self.t35
        c = 0x14
        sigue = True
        if k37 == 15:                                                  # 0xB6C8
            if n & 1:
                sigue = False
            else:
                s, de = self.corre(s, de, 5, 0xF6)
                y = (self.e139 | 0x20) << 8 | 0x50
                if self.v[y] != 0x67:
                    self.z(y, 0xB91F)
                if self.e02e == 0x80:
                    m[de - 2] = 0x1D
        elif k37 & 14 == 8 or n == 0x10 or not pared_i(n - 8 & 255):
            s, de = s + 5, de + 5
        else:
            c = 0x19
        if sigue:
            self.lado(s, de, c, n, k35, pared_i, 0xA0, 0xF8, 0x50, 0xF6, izq=True)
        # el lado derecho
        s, de, c = s0 + 0x19, 0xE168, 0x14
        if k37 == 15 or k37 == 14:                                     # 0xB6FE / 0xB6A7
            if not n & 1:
                return
            s, de = self.corre(s, de, 5, 0x0A)
            if self.e02e == 0x80:
                m[0xE169] = 0x1D if k37 == 15 else 9
        elif k37 & 14 == 8 or n == 0x17 or not pared_d(n - 8 & 255):
            s, de = s + 5, de + 5
        else:
            c = 0x19
        self.lado(s, de, c, n, k35, pared_d, 0x50, 0x1F, 0xA0, 0x0A, izq=False)

    def lado(self, s, de, c, n, k35, pared, col, car, col2, suma, izq):    # 0xB789 / 0xB7EA
        m = self.m
        if k35 in (14, 15):                                            # 0xB81B, 0xB82E, 0xB840, 0xB857
            if bool(n & 2) == izq:
                return
            if k35 == 14:
                self.ram(de, m[s:s + 5])
                s, de = s + 5, de + 5
            self.corre(s, de, 0x14, suma)
            hl, col = de, col2
        else:
            if k35 & 14 == 8 or not pared(n):
                c -= 0x14
                if not c:
                    return
            self.ram(de, m[s:s + c])
            hl = de
        # 0xB883
        e = 0x60
        if k35 >= 9:
            e = 0x67
            i = m.find(4, hl, hl + 9)
            if i >= 0:
                m[i] = 9
        if not (self.e034 == 0x3C and e == 0x67):
            for x in (self.e139, self.e13a):                           # 0xB8B5
                h, y = (x | 0x20) << 8, col + 0x18
                if k35 == 15:
                    if self.v[h | y] != 0x63:
                        self.z(h | col, 0xB91F)
                elif self.v[h | y] != e:
                    self.rellena(h | col, 0x30, e)
        for x in (self.e139, self.e13a):                               # 0xB8EB
            i = 0xE0FD + x + (1 if col & 0x80 else 0)
            if m[i] != car:
                m[i] = car
                self.z(x << 8 | col, 0x8834 + (car & 0x20) + self.e02e)

    def agua_debajo(self, hl):                                         # 0xBA69
        if self.n & 0xF8 != 0x18:
            a = (hl >> 8 & 3) * 8
            if self.v[(a + self.e02f + 0x20) << 8 | 0xF0] != 0x60:
                self.agua(self.e02f, a)

    def techo(self, hl, b):                                            # 0xBC0F
        hl += 0x20
        if hl >> 8 & 3 != 3:
            self.rellena(self.tercio(hl) << 8 | 0xD8, 8, b)

    def superficie(self):                                              # 0xB9C2, 0xB4C4: la fila de la superficie lleva otros dibujos
        a = ((self.sitio + 0x20 >> 8 & 1) + 7) & 8
        for d, c in ((a + self.e02f, 0), (a + self.e02f | 0x20, 8)):
            self.z(d << 8 | 0xD0, self.w(0xB9D6 + self.e02f + c))

    def trozos(self, normal, arriba, resto):
        """E13D y E13F: el agujero del suelo; en la superficie, otros dibujos."""
        d = normal
        if self.n & 0xF8 == 0x18:
            self.superficie()
            d = arriba
        self.pw(0xE13D, d)
        self.pw(0xE13F, d + resto)

    def con_escalera(self):
        return self.t37 & 6 == 2

    def liana(self):                                                   # 0xBD14
        self.pw(0xE141, 0x935E if self.e02e and self.con_escalera() else 0x935B)

    def rB978(self, hl, de):                                          # suelo entero
        self.pw(0xE13B, 0x9255 if self.e02e else 0x9295)
        self.trozos(0x92A4, 0x92B6, 0x0F)
        if self.con_escalera():
            self.pw(0xE13D, 0x9281)
        self.bordes(hl)
        self.lista(hl, de)

    def rB9E6(self, hl, de):                                          # agujero
        self.liana()
        self.pw(0xE13B, 0x92F9 if self.e02e else 0x9295)
        self.trozos(0x9325, 0x9340, 0x14)
        self.bordes(hl)
        self.lista(hl, de)

    def rBA25(self, hl, de):                                          # agujero con escalera
        self.liana()
        self.pw(0xE13B, 0x93CF if self.e02e else 0x93FB)
        self.trozos(0x9325, 0x9340, 0x14)
        self.bordes(hl)
        self.lista(hl, de)
        self.agua_debajo(hl)

    def rBA8B(self, hl, de):                                          # tres agujeros y escalera
        self.liana()
        self.pw(0xE13B, 0x9461 if self.e02e else 0x93FB)
        self.bordes(hl)
        self.lista(hl, de)

    def oleaje(self):                                                  # 0xBD2D
        if self.olas_vivas and not self.t & 3:                         # cada cuatro cuadros, otro dibujo: de 0 a 10 y vuelta
            self.pasillo = self.pasillo + self.sentido & 255
            if self.pasillo in (0, 10):
                self.sentido = 2 if self.pasillo == 0 else -2
        d = self.w(0x999E + self.pasillo)
        self.m[0xE1B5] = 0x1F
        self.m[0xE193] = 0x1F
        a, _ = self.llena(0xE194, d)
        a, _ = self.llena(a + 2, d, 0x10) if self.e02e else self.llena(a + 2, 0x98E4)
        self.m[a] = 0xFD
        self.m[0xE1B4] = 0xFD
        hl = self.sitio + 0x40
        h = min(hl >> 8 & 3, 2) * 8
        if self.v[(h + 0x20) << 8 | 0xF0] != 0x60:
            self.agua(self.e02f, h)
        h = self.tercio(self.sitio) + 1
        if self.v[h << 8] != 0x70:
            self.rellena(h << 8, 0x28, 0x70)
            self.rellena(h << 8 | 0x80, 0x28, 0x70)
            h &= 0x0F
            self.repite(h << 8, (h & 7 | 0x10) << 8, 0x28)

    def rBAAA(self, hl, de):                                          # agua (C) y la orilla con pared (E)
        self.pw(0xE13D, 0x96C1 if self.n == 0xF7 else 0x96BE)
        self.oleaje()
        if self.n == 0x2C:
            self.ram(0xE195, (9, 9))
            self.ram(0xE1B7, (9, 9))
            de = 0x9863
        self.bordes(hl)
        self.lista(hl, de)

    def rBADE(self, hl, de):                                          # salto de agua
        self.llena(*self.llena_dos(0xE193, 0xBAF8))
        self.bordes(hl)
        self.lista(hl, de)

    def llena_dos(self, a, de):
        """0xBF98 lee una lista; en 0xBAF8 hay una sola, con los FD dentro."""
        self.llena(a, de)
        return a, de

    def cascada(self, hl):                                             # 0xBB42: dos sprites que tapan la orilla
        c = (hl >> 8 & 3 | hl & 0xFF) >> 2 | (hl & 3 | hl >> 8 & 3) << 6 & 0xFF
        b = (self.e02f | c) + 0x0D & 255
        if c == 0x10:
            b = b + (self.e039 - 7) * 8 & 255
        return b

    def orilla(self, hl, de, izq):                                     # 0xBB04, 0xBB7D
        self.oleaje()
        for a, d in ((0xE194, 0xBBBC), (0xE1B6, 0xBBBF)) if izq else ((0xE1AE, 0xBBBC), (0xE1D0, 0xBBBF)):
            self.llena(a, d)                                           # la fila de arriba en blanco; la de abajo, tierra
        t = (0x98FD, 0x990A) if izq else (0x98E7, 0x98F4)
        self.pw(0xE13B, t[0] if self.e02e else t[1])
        y = self.cascada(hl)
        self.fijos = [(y, 0 if izq else 0xD0, 0x90, 7), (y, 0x20 if izq else 0xF0, 0x94, 7)]
        self.bordes(hl)
        self.lista(hl, de)

    def rBB04(self, hl, de):
        self.orilla(hl, de, True)

    def rBB7D(self, hl, de):
        self.orilla(hl, de, False)

    def rBBC7(self, hl, de):                                          # pozo abierto
        self.pw(0xE13D, 0x96C1 if self.n == 0x25 else 0x96BE)
        self.bordes(hl)
        self.lista(hl, de)

    def rBBE1(self, hl, de):
        self.bordes(hl)
        self.lista(hl, de)
        self.agua_debajo(hl)
        self.techo(hl, 0x6A)

    def rBBF8(self, hl, de):
        self.bordes(hl)
        self.lista(hl, de)
        self.agua_debajo(hl)
        self.techo(hl, 0x67)

    def rBC29(self, hl, de):                                          # repisa a un lado
        s = 0x94BE
        if F.pared(self.n - 8 & 255):
            s, de = 0x94D4, 0x94EA
        self.pw(0xE13B, s if self.e02e else s + 0x0D)
        self.bordes(hl)
        self.lista(hl, de)

    def rBC56(self, hl, de):                                          # el cielo, la selva y el pozo del globo
        n = self.n
        if n < 0x10:
            self.lista(hl, 0x95B1)
        elif n < 0x18:
            de = 0x95C6 if n & 7 not in (0, 7) and n & 1 else 0x96C5
            self.pw(0xE13B, de + (0x1B if self.e02e else 0))
            self.bordes(hl)
            self.lista(hl, de + 0x3D)
        else:
            c = (hl >> 8 & 3 | hl & 0xFF) >> 2 | (hl & 3 | hl >> 8 & 3) << 6 & 0xFF
            y = (self.e02f | c) - 8 * self.salta + 8 & 255
            self.fijos = [(y, 8, 0xE4, 7), (y + 8 & 255, 8, 0xE8, 7), (y + 16 & 255, 8, 0xF0, 15), (y + 46 & 255, 8, 0xEC, 15)]
            self.z(0x3F60, self.w(0x8518 + (self.t & 2)))
            self.tira(0x849A)
            self.lista(hl, de)

    def tira(self, de):                                                # 0xAA5D
        if self.m[0xE055] != de & 0xFF:
            self.m[0xE055] = de & 0xFF
            self.z(0x3F20, de)

    # ------------------------------------------------------------ los sprites (0xA5AB-0xAA6E)
    def altura_celda(self, k):
        """La C de 0xA5AB para la celda k de la pantalla."""
        return 0x10 - ((self.e039 ^ 7) * 8 + (self.e02e >> 6 ^ 3) * 2) + 56 * k

    def vuelo(self, dib, f):                                           # 0xA64E: devuelve (altura, dibujo)
        a = f - 0x18 if f >= 0x18 else f
        otro = 6 <= a < 12
        if a >= 12:
            a = 23 - a
            otro = a < 6
        return self.m[0xAA75 + 2 * a], dib + (4 if otro else 0)

    def objeto(self, n, h, x=None, paso=1, t=0, f=0, azar=0, brillo=0):
        """Los sprites del objeto de la celda n con la celda a la altura h: [(y, x, dibujo, color)]. Los dibujos E4-EC son los que toque cargar."""
        k = F.objeto(n)
        suelo = 0x38 if F.tipo(n + 8 & 255) == 9 else 0x34
        if k == 1:
            return [(h + 0x3A, 0x3A, 0x8C, 6)]
        if k in (2, 3):
            return [(h + suelo, 0x30 if k == 2 else 0xC0, 0x84 + (brillo & 1) * 4, 15)]
        if k == 4:
            self.tira(0x8F84)
            return [(h + 0x31, 0x33 if x is None else x, 0xE4 if t & 4 else 0xE8, 14)]
        if k == 5:
            self.tira(0x8FFB if t & 2 else 0x9040)
            return [(h + 0x2E, 0x30, 0xE4, 11), (h + 0x2E, 0x40, 0xE8, 11), (h + 0x3E, 0x31, 0xEC, 11)]
        if k == 6:
            self.tira(0x90A4)
            return [(h + 0x30, 0x40, 0xE4, 11), (h + 0x30, 0x40, 0xE8, 6), (h + 0x40, 0x40, 0xEC, 2)]
        if k == 7:
            self.tira(0x9083)
            return [(h + 0x40, 0x40, 0xE4, 15), (h + 0x30, 0x40, 0xE8, 11)]
        if k == 8:
            y, d = self.vuelo(0x98, f)
            return [(h + y + 0x26, 0x78 if x is None else x, d, 1 if azar & 8 else 15)]
        if k == 9:
            y, d = self.vuelo(0x7C, f)
            c = (1, 1) if n < 0x12 else (3, 14)
            x = 0x20 if x is None else x
            return [(h + y + 0x24, x, d, c[0]), (h + y + 0x24, x + 1, d, c[1])]
        if k == 10:
            a = f if f < 0x18 else 0x2F - f
            d = 0xA4 + (8 if (a >= 12) == (f < 0x18) else 0) + (0x20 if paso < 0 else 0)
            y, x = h + 2 * self.m[0xAA75 + a] + 0x27, 0xD0 if x is None else x
            return [(y, x, d, 15), (y, x, d + 4, 8)]
        if k == 11:
            return [(h + 0x39, 0x68 if x is None else x, (0xB4 if t & 3 else 0xB8) + (0x20 if paso < 0 else 0), 15)]
        if k == 12:
            a = t & 0x3F
            u = a if a < 0x20 else 0
            u = (u ^ 0x1F if u >= 0x10 else u) ^ 0x0F
            c = a if a < 0x20 else 0x1F
            c = c if t & 0x40 else c ^ 0x1F
            b = t ^ 0x40 if t & 0x30 == 0x30 else t
            return [(h + u + 0x30, c + 0x69, (0xBC if t & 0x20 else 0xC0) + (0 if b & 0x40 else 0x20), 2)]
        return []

    def globo(self, y, x, cordel=0xEC):                                # 0xA741
        self.tira(0x90C5)
        return [(y, x, 0xE4, 4), (y, x, 0xE8, 9), (y + 16, x, cordel, 15)]

    def pega(self, px, lista, ancho, alto, dy=0, dx=0):
        """Sprites de 16 x 16 en una imagen; el primero de la lista, encima."""
        import vdp
        for y0, x0, d, c in reversed(lista):
            if not c & 15:
                continue
            a = 0x3800 + 8 * (d & 0xFC)
            for y in range(16):
                w = self.v[a + y] << 8 | self.v[a + y + 16]
                for x in range(16):
                    if w >> (15 - x) & 1 and 0 <= y0 + 1 + y + dy < alto and 0 <= x0 + x + dx < ancho:
                        px[x0 + x + dx, y0 + 1 + y + dy] = vdp.PALETA[c & 15]

    # ------------------------------------------------------------ lo que se prepara al correr la pantalla (0xB418-0xB4C3)
    def adelanta(self, baja):
        """`baja`: E031 con el bit 6, el mundo sube y Harry va hacia abajo; si no, al reves."""
        def fondo(c):                                                  # 0xB50E
            a = (self.e02e >> 6 << 1) + c + 1
            for h in (a, a | 0x20):
                self.repite(h << 8 | 0x28, h + 8 << 8 | 0x28)

        def dos(tabla, c, b):                                          # 0xB47C
            a, t = self.e02f, tabla + 2 * self.e02f
            hl = (a + c + 1) << 8 | b
            self.z(hl, self.w(t))
            self.z(hl | 0x80, self.w(t + 2))
            return hl

        def hierba(c):                                                 # 0xB459
            hl = dos(0xB4EE, c, 0x40) | 0x2000
            self.rellena(hl, 0x40, 0xC7)
            if self.e02e:
                self.rellena(hl | 0x80, 0x40, 0xC7)
        f, r = self.e034 & 0xF8, self.e039
        if r in (1, 6):
            if f == 0x10 and baja:
                self.z(dos(0xB4FE, 8 if r == 6 else 0, 0) | 0x2000, 0x8977)
        elif r == 4 and f in (8, 0x10):
            c = 8 if f == 8 else 0
            if f == 8:
                hierba(c) if baja else fondo(c)
            elif baja:
                hierba(c)
            else:
                self.agua(self.e02f, 8)
                fondo(c)

    # ------------------------------------------------------------ marcador y titulo
    def marcador(self, puntos):                                        # 0xBE62
        t = "%06d" % puntos
        n = len(t) - len(t.lstrip("0"))
        n = min(n, 5)
        for k in range(6):
            for a in (0x1828, 0x1C28):
                self.v[a + k] = 9 if k < n else 0x35 + int(t[k])

    def cifras(self, bios):
        """Las cifras del ordenador, a los caracteres 35 a 3E (0x8092)."""
        self.v[0x1A8:0x1F8] = bios

    def titulo(self, letra, cortina=-1, bios=None):
        """0x829B. `letra`: CGTABL + 0x100, 768 bytes de la BIOS. cortina: columnas de cada lado que ya son de la pantalla del juego."""
        self.arranque()
        self.dos_fases(letra)
        self.cifras(letra[0x80:0xD0])
        self.rellena(0x21A8, 0x50, 7)
        for a, de in ((0x3180, 0x8A7E), (0x1AE0, 0x8A71), (0x1EE0, 0x8A71), (0x1180, 0x8A95)):
            self.z(a, de)
        self.nom, self.fijos, self.t, self.pasillo, self.olas_vivas, self.sentido = 0x1C00, [], 0, 4, False, 2
        self.marcador(4000)
        self.pantalla(8, 3)
        self.copia(0x0530, 0x0D30, 0x300)
        self.copia(0x0530, 0x1530, 0x300)
        for a, n in ((0x2530, 0x2D0), (0x2C48, 0x3B8), (0x3530, 0x2D0)):
            self.rellena(a, n, 0xF0)
        self.z(0x1800, 0x8389, 1, 0x80)
        for a, de in ((0x0400, 0x8A95), (0x0C00, 0x8A95), (0x2400, 0x8A7E)):
            self.z(a, de)
        sp = bytearray(F.B(0x840D, 9))
        for c in range(cortina + 1):
            if c == 5:
                sp = bytearray(F.B(0x8417, 9))
            for f in range(24):
                for x in (c, 31 - c):
                    self.v[0x1800 + 32 * f + x] = self.v[0x1C00 + 32 * f + x]
        self.nom = 0x1800
        L = []
        for k in range(0, 9, 4):
            if sp[k] == 0xD0:
                break
            L.append(tuple(sp[k:k + 4]))
        self.sprites = L
        return self

    # ------------------------------------------------------------ la foto
    def imagen(self):
        from PIL import Image
        import vdp
        im = Image.new("RGB", (256, 192))
        px = im.load()
        nom = self.nom
        for y in range(192):
            for x in range(256):
                c = self.v[nom + y // 8 * 32 + x // 8]
                q = (y // 64 << 8 | c) * 8 + (y & 7)
                k = self.v[0x2000 + q]
                px[x, y] = vdp.PALETA[k >> 4 if self.v[q] >> (7 - (x & 7)) & 1 else k & 15]
        return im


def mapa(filas=range(F.FILAS), columnas=range(8), objetos=True, t=0, f=0):
    """El plano entero a tamano real: 256 x 56 puntos por celda. Cada celda se pinta con la pantalla puesta en su sitio, y de ella se coge su tira."""
    from PIL import Image
    filas, columnas = list(filas), list(columnas)
    W = Image.new("RGB", (256 * len(columnas), 56 * len(filas)))
    px = W.load()
    sobra = []
    for j, fi in enumerate(filas):
        for i, co in enumerate(columnas):
            n = fi * 8 + co
            p = Pantalla().monta()
            p.t = t
            p.pantalla(n - 8 & 255)
            W.paste(p.imagen().crop((0, 72, 256, 128)), (256 * i, 56 * j))
            p.pega(px, [(y - 72, x, d, c) for y, x, d, c in p.fijos if 40 <= y < 128] if F.tipo(n) in (4, 7, 11, 13) else [], W.width, W.height, 56 * j, 256 * i)
            if objetos:
                h = p.altura_celda(1)
                sobra.append((p, [(y - 72, x, d, c) for y, x, d, c in p.objeto(n, h, t=t, f=f)], 56 * j, 256 * i))
    for p, L, dy, dx in sobra:
        p.pega(px, L, W.width, W.height, dy, dx)
    return W
