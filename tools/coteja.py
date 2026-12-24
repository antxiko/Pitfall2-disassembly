#!/usr/bin/env python3
"""Cada pantalla del plano, dibujada con tools/pinta.py, contra la que pinta el cartucho en la misma situacion. Aqui si se cambia la memoria: se coloca a Harry
en cada celda y se deja que el juego pinte. Se comparan los puntos de la tabla de nombres recien pintada y los sprites de los objetos.

Uso: coteja.py partida | coteja.py [fila ...]   (de la 1 a la 29: la 0 no se ve nunca)
"""
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import formatos as F  # noqa: E402
import maquina  # noqa: E402
import pinta  # noqa: E402

CUADRO = 0x818C


def puntos(m, v, nombres):
    """La tela sin sprites con la tabla de nombres de esa direccion."""
    import ctypes as ct
    o = (ct.c_uint8 * (256 * 192))()
    r = bytearray(pinta.REGS)
    r[2] = nombres >> 10
    m.d.pantalla_de(o, bytes(v), bytes(r), 0)
    return bytes(o)


def coloca(m, arriba, filas=7, fase=0, pie=None, olas=None):
    """Harry quieto, los bichos parados (E063 en marcha sin estar muerto) y la pantalla en su sitio; el juego pinta tres cuadros."""
    for a, x in ((0xE034, arriba), (0xE039, filas), (0xE02E, fase), (0xE02F, fase >> 6 << 1), (0xE031, 0), (0xE050, 0x10), (0xE063, 1), (0xE051, 0x38),
                 (0xE047, (arriba + 16 & 255) if pie is None else pie), (0xE0DC, 0x68), (0xE0E0, 0x68), (0xE0E4, 0x78)):
        m.mem[a] = x
    if olas is not None:
        m.mem[0xE03E] = olas
    # que A543 vuelva a llenar los cuatro objetos: se llama como una subrutina, desde el bucle de espera
    pila = m.z.sp
    m.z.sp -= 2
    m.pw(m.z.sp, CUADRO)
    m.z.pc = 0xA543
    m.hasta(CUADRO)
    m.z.sp = pila
    for _ in range(3):
        for a, x in ((0xE031, 0), (0xE050, 0x10), (0xE051, 0x38), (0xE0DC, 0x68)):
            m.mem[a] = x
        for a in range(0xE05F, 0xE063):
            m.mem[a] = 0                                               # que no de nada por cogido
        m.hasta(CUADRO)


def compara(m, p):
    """Puntos distintos de la zona de juego (filas 2 a 22). `p` es la misma de principio a fin: el juego no vuelve a cargar los caracteres que cree
    tener, y lo que se ve depende de lo que se haya pintado antes."""
    M = m.mem
    p.nom, p.pasillo, p.t = M[0xE03C] << 8, M[0xE03E], M[0xE032]
    p.pantalla(M[0xE034], M[0xE039], M[0xE02E])
    a, b = puntos(m, m.vram, p.nom), puntos(m, p.v, p.nom)
    dif = [i for i in range(16 * 256, 184 * 256) if a[i] != b[i]]
    return dif, a, b


def objetos(m, p):
    """Lo que hay en E0A0-E0CF, y lo que dice pinta.py de las cuatro celdas."""
    malos = []
    for k in range(4):
        n = m.mem[0xE034] + 8 * k & 255
        h = p.altura_celda(k)
        if h + 0x28 >= 0xB0:
            continue
        s = m.mem[0xE001] - 3 & 0xFF
        base = 0xE003 + (s + 8 * k) % 32
        e = [tuple(m.mem[0xE0A0 + 12 * k + 4 * i:0xE0A4 + 12 * k + 4 * i]) for i in range(3)]
        e = [x for x in e if any(x)]
        x, paso, az = m.mem[base + 6], m.mem[base + 3], e[0][3] if e else 0
        if F.objeto(n) == 10:
            paso = m.mem[base + 5]
        q = p.objeto(n, h, x=x, brillo=paso, paso=-1 if paso & 0x80 else 1, t=m.mem[0xE032], f=m.mem[0xE0FC], azar=8 if az == 1 else 0)
        q = [(y & 255, xx & 255, d, c) for y, xx, d, c in q]
        if sorted(q) != sorted(e) and q and e:
            malos.append((hex(n), e, q))
        elif bool(q) != bool(e):
            malos.append((hex(n), e, q))
    return malos


def prepara():
    m = maquina.Maquina()
    m.enciende()
    m.espera(lambda m: m.mem[0xE000] == 3)
    m.toca("espacio")
    m.cuadros(60)
    m.hasta(CUADRO)
    p = pinta.Pantalla().monta(bytes(m.bios[0x1CBF:0x1FBF]))
    p.pantalla(8, 3)
    return m, p


def main(*filas):
    m, p = prepara()
    total = malas = sp = 0
    ej = []
    for f in [int(x) for x in filas] or range(1, 30):
        for c in range(8):
            for q, (n, fase) in enumerate(((7, 0), (3, 0x40), (5, 0x80), (2, 0xC0))):
                coloca(m, f * 8 + c, n, fase, olas=2 * ((f + c + q) % 6))
                dif, a, b = compara(m, p)
                o = objetos(m, p)
                total += 1
                sp += len(o)
                if o and len(ej) < 12:
                    ej.append(o[0])
                if dif:
                    malas += 1
                    if malas < 12:
                        print("celda %02X filas %d fase %02X: %d puntos, lineas %d a %d, columnas %s" % (f * 8 + c, n, fase, len(dif), dif[0] >> 8, dif[-1] >> 8, sorted({(i & 255) >> 3 for i in dif})[:12]))
    print("%d pantallas, %d con puntos distintos; objetos distintos: %d" % (total, malas, sp))
    for x in ej:
        print("  ", x)
    return malas, sp


def partida(cada=16, tope=None):
    """La partida de tools/partida.json, cuadro a cuadro: la pantalla dibujada aqui con lo que dice el estado del juego, contra la suya."""
    import partida as P
    from jugador import Jugador
    j = Jugador().empieza()
    M = j.mem
    p = pinta.Pantalla().monta(bytes(j.bios[0x1CBF:0x1FBF]))
    p.pantalla(8, 3)
    p.olas_vivas = True
    p.pasillo, p.sentido = M[0xE03E], (M[0xE03D] ^ 0x80) - 0x80
    guion = P.guion()["teclas"]
    n = malas = 0
    ej = []
    for t, k in guion:
        j.pulsa(*t)
        for _ in range(k):
            j.hasta(0xB3F6)
            p.nom, p.t, p.olas_vivas, e31 = M[0xE03C] << 8, M[0xE032], not M[0xE063], M[0xE031]
            p.pantalla(M[0xE034], M[0xE039], M[0xE02E])
            if e31:
                p.adelanta(bool(e31 & 0x40))
            j.hasta(CUADRO)
            n += 1
            if n % cada == 0:
                a, b = puntos(j, j.vram, p.nom), puntos(j, p.v, p.nom)
                d = [i for i in range(16 * 256, 184 * 256) if a[i] != b[i]]
                if d:
                    malas += 1
                    if len(ej) < 8:
                        ej.append((n, hex(M[0xE034]), M[0xE039], hex(M[0xE02E]), hex(e31), len(d), d[0] >> 8, d[-1] >> 8))
            if tope and n >= tope:
                break
        if tope and n >= tope:
            break
    print("partida: %d cuadros, %d pantallas cotejadas, %d con puntos distintos" % (n, n // cada, malas))
    for x in ej:
        print("  ", x)
    return malas, n


def recorrido(cada=4):
    """Por donde pasa Harry en la partida guardada, en puntos del plano (el centro del cuerpo)."""
    from jugador import Jugador
    from partida import repite
    j = Jugador().empieza()
    L = []

    def mira(m):
        L.append(((m.celda & 7) * 256 + m.x + 8, m.y - 56 - 12))
    repite(j, mira)
    return L[::cada]


if __name__ == "__main__":
    if sys.argv[1:2] == ["partida"]:
        sys.exit(1 if partida()[0] else 0)
    sys.exit(1 if any(main(*sys.argv[1:])) else 0)
