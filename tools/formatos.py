#!/usr/bin/env python3
"""Los formatos del cartucho, leidos de la ROM: el plano de las cavernas, las tablas y el descompresor (0xBF02). Sin numpy ni PIL."""
import os

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
with open(os.path.join(RAIZ, "pitfall2.rom"), "rb") as _f:
    CARTUCHO = _f.read()
ROM = b"\xFF" * 0x4000 + CARTUCHO                                      # como la ve el Z80 desde 0x4000
PLANO, PAREDES = 0x9A5C, 0x9B5C
FILAS, COLUMNAS = 32, 8
ORO = (2, 3)
OBJETOS = {0: "nada", 1: "cruz", 2: "oro", 3: "oro", 4: "rata", 5: "Quickclaw", 6: "Rhonda", 7: "diamante", 8: "anguila", 9: "murcielago", 10: "condor",
           11: "escorpion", 12: "rana"}
MILES = 0xAC66


def B(a, n=1):
    return ROM[a - 0x4000:a - 0x4000 + n]


def W(a):
    return ROM[a - 0x4000] | ROM[a - 0x3FFF] << 8


def celda(n):
    """El byte del plano: objeto en la cifra alta, techo (tipo de suelo de la fila de arriba) en la baja."""
    return ROM[PLANO - 0x4000 + (n & 0xFF)] if n < 256 else ROM[PLANO - 0x4000 + n]


def tipo(n):
    return celda(n) & 15


def objeto(n):
    return celda(n) >> 4


def pared(n):
    """Si hay pared entre la celda n y la de su derecha (0xB937)."""
    return bool(B(PAREDES + (n >> 3 & 31))[0] & 0x80 >> (n & 7))


def donde(clase):
    c = clase if isinstance(clase, tuple) else (clase,)
    return [n for n in range(256) if objeto(n) in c]


def puntos(clase):
    """Los miles que da cada objeto de clase 2 a 7 (0xAB54: dos cifras BCD de millar)."""
    v = B(MILES + clase)[0]
    return ((v >> 4) * 10 + (v & 15)) * 1000


def maximo():
    return 4000 + sum(puntos(k) * len(donde(k)) for k in range(2, 8))


def descomprime(a, veces=1, o=0, mem=None, pausa=None):
    """0xBF02. Devuelve [(desplazamiento, byte)]: codigos 00-7F literal de n+1, 80-F8 repeticion, F9 salta, FA trozo de la memoria en vez de los n
    bytes que siguen si no esta vacio, FB llama por puntero, FC adelanta n, FD vuelve, FE llama, FF fin de lista."""
    M = mem if mem is not None else None
    lee = (lambda d: M[d]) if M is not None else (lambda d: ROM[d - 0x4000])
    pal = lambda d: lee(d) | lee(d + 1) << 8                           # noqa: E731
    sal, p, pila = [], 0, []
    while True:
        k = lee(a)
        a += 1
        if k == 0xFF or (k == 0xFD and not pila):
            veces -= 1
            if not veces:
                return sal, a
        elif k == 0xFD:
            a = pila.pop()
        elif k == 0xFC:
            p += lee(a)
            a += 1
        elif k in (0xFB, 0xFE):
            pila.append(a + 2)
            a = pal(a) if k == 0xFE else pal(pal(a))
        elif k == 0xFA:
            w, n = pal(a), lee(a + 2)
            a += 3
            if lee(w) != 0xFD:
                pila.append(a + n)
                a = w
        elif k == 0xF9:
            a = pal(a)
        elif k & 0x80:
            sal += [(p + i, lee(a) | o) for i in range((k & 0x7F) + 1)]
            p += (k & 0x7F) + 1
            a += 1
        else:
            sal += [(p + i, lee(a + i) | o) for i in range(k + 1)]
            p += k + 1
            a += k + 1


if __name__ == "__main__":
    for f in range(FILAS):
        print("%02X" % (f * 8), " ".join("%-10s%X" % (OBJETOS[objeto(f * 8 + c)], tipo(f * 8 + c)) for c in range(8)))
    print("oro:", len(donde(ORO)), "cruces:", len(donde(1)), "maximo:", maximo())
