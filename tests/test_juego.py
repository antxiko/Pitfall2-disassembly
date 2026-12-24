"""Lo que se comprueba ejecutando el cartucho en nuestra maquina (hacen falta la BIOS y gcc; sin ellos, falla)."""
import itertools
import os
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import coteja  # noqa: E402
import formatos as F  # noqa: E402
import maquina as M  # noqa: E402
import partida as P  # noqa: E402
import pinta  # noqa: E402
import sonidos  # noqa: E402
from jugador import A, B, CUADRO, D, I, S, Jugador  # noqa: E402

_e = {}


def jugador():
    if "j" not in _e:
        j = _e["j"] = Jugador()
        j.espera(lambda m: m.mem[0xE000] == 3)
        _e["tres"] = j.guarda()
        j.empieza()
        _e["cero"] = j.guarda()
    j = _e["j"]
    j.recupera(_e["cero"])
    j.pulsa()
    return j


def en(cuadro):
    """La partida perfecta hasta ese cuadro."""
    j = jugador()
    P.repite(j, None, 0, cuadro)
    j.pulsa()
    return j


def volumenes(j, cuadros):
    j.sonidos()
    j.cuadros(cuadros)
    return sum(1 for _, r, v in j.sonidos() if 8 <= r <= 10 and v)


class Dibujo(unittest.TestCase):
    def test_todas_las_pantallas(self):
        """928 pantallas y los objetos de cada una, contra la VRAM del cartucho."""
        self.assertEqual(coteja.main(), (0, 0))

    def test_la_partida_entera(self):
        self.assertEqual(coteja.partida(), (0, 22114))

    def test_titulo(self):
        j = M.Maquina()
        j.enciende()
        j.cuadros(150)
        self.assertEqual(j.mem[0xE000], 1)
        p = pinta.Pantalla().titulo(bytes(j.bios[0x1CBF:0x1FBF]))
        a, b = coteja.puntos(j, j.vram, 0x1800), coteja.puntos(j, p.v, 0x1800)
        self.assertEqual(sum(x != y for x, y in zip(a, b)), 0)
        self.assertEqual([tuple(j.vram[0x1B00 + 4 * k:0x1B04 + 4 * k]) for k in range(2)], p.sprites)
        _e.clear()


class Partida(unittest.TestCase):
    def test_partida_perfecta(self):
        """Solo con las teclas guardadas: 199.000 puntos, los 29 tesoros y los tres rescates; ni un punto perdido por el camino."""
        j, L = jugador(), []
        P.repite(j, lambda m: L.append(m.puntos))
        self.assertEqual((j.puntos, j.mem[M.COGIDOS]), (199000, 29))
        self.assertTrue(all(j.mem[a] for a in (0xE060, 0xE061, 0xE062)))
        self.assertEqual(L, sorted(L))
        j.pulsa()
        # la fiesta: 32 saltos y quieto, sin mandos; al rato, silencio
        n = 0
        while j.mem[0xE029] < 32:
            j.hasta(CUADRO)
            n += 1
        self.assertEqual(n, 404)
        for _ in range(1200):
            j.hasta(CUADRO)
        x = j.x
        j.pulsa(D)
        for _ in range(60):
            j.hasta(CUADRO)
        self.assertEqual((j.x, j.puntos, volumenes(j, 60)), (x, 199000, 0))
        # y solo STOP lo saca de ahi
        j.pulsa("stop")
        j.cuadros(6)
        j.pulsa()
        j.cuadros(200)
        self.assertEqual(j.mem[0xE000], 1)

    def test_rio_y_escalera_de_salida(self):
        """Del rio de abajo solo se sale por la escalera de la derecha (0x9FFF)."""
        j = en(7600)
        p = j.puntos
        j.busca(lambda m: m.est == 0x20 and m.b(0xE052) == 0 and m.celda >= 0xF8, lambda m: abs(m.y - 31 * 56 - 0x18) + abs(m.x - 0x78), [(D,), (I,), (), (D, S), (I, S)])
        j.nada(0xFF, 0x78, holgura=6)
        j.busca(lambda m: m.est & 8, lambda m: 0, [(A,), (), (D,), (I,)])
        self.assertEqual((j.celda, j.puntos), (0xF7, p))


class Reglas(unittest.TestCase):
    def test_morir(self):
        """79 cuadros parado y nueve puntos menos por cada cuadro de vuelta."""
        j = en(3560)
        p = j.puntos
        while not j.est & 0x40:
            j.paso(D)
        parado = vuelta = 0
        while j.est & 0x40:
            parado += j.mem[0xE063] != 0
            vuelta += j.mem[0xE063] == 0
            j.paso()
        self.assertEqual((j.celda, j.x, j.mem[M.CRUZ]), (0x3F, 0x39, 0x37))
        self.assertIn(parado, (78, 79))
        self.assertEqual((p - j.puntos) % 9, 0)
        self.assertLess(abs((p - j.puntos) // 9 - vuelta), 3)

    def test_no_se_baja_de_cero(self):
        """La demostracion muere siempre en el mismo escorpion; a la tercera se queda a cero y sigue."""
        j = jugador()
        j.recupera(_e["tres"])
        j.espera(lambda m: m.mem[0xE000] == 0x80)
        L = []
        for _ in range(4500):
            j.hasta(CUADRO)
            if j.est & 0x40 and (not L or not L[-1][2]):
                L.append((j.celda, j.puntos, True))
            elif not j.est & 0x40 and L and L[-1][2]:
                L.append((j.celda, j.puntos, False))
        self.assertEqual([x[0] for x in L][:4], [0x2E, 0x18, 0x2E, 0x18])
        self.assertEqual([x[1] for x in L][:4], [9000, 2898, 2898, 0])

    def test_caer_cuesta_cien(self):
        j = en(1213)
        while j.puntos == 9000 and j.est != 0x40:
            j.paso(I)
        self.assertEqual((j.puntos, j.celda), (8900, 0x2E))

    def test_la_rata_empuja_por_la_derecha(self):
        j = jugador()
        j.ve(0x1A, 0x50)
        j.al_agua(0x2A)
        j.sal_del_agua(0x22, 0x28)
        while not j.mem[0xE056]:
            j.paso(I)
        self.assertEqual(j.celda, 0x21)
        j.paso(I, n=100)
        self.assertEqual((j.celda & 7, j.puntos, j.mem[M.COGIDOS]), (2, 4000, 0))

    def test_velocidades(self):
        """Dos puntos por cuadro andando; un cuadro del juego cada dos avisos del VDP."""
        j = jugador()
        j.paso(D, n=4)
        x, c = j.x, j.cuadro
        j.paso(D, n=40)
        self.assertEqual((j.x - x, j.cuadro - c), (80, 80))

    def test_salto(self):
        """Andando: 12 cuadros en el aire, 26 puntos de largo y 6 de alto."""
        j = jugador()
        j.paso(D, n=4)
        x, L = j.x, []
        j.paso(D, S)
        while j.est & 4:
            L.append(j.mem[M.Y])
            j.paso(D)
        self.assertEqual((len(L), 0x50 - min(L), j.x - x), (12, 6, 26))


class Teclas(unittest.TestCase):
    def test_pausa(self):
        j = jugador()
        j.toca(A)
        j.toca("esc")
        a = j.mem[0xE032]
        j.cuadros(100)
        self.assertEqual((j.mem[0xE032], volumenes(j, 30), j.vr[1]), (a, 0, 0xC2))
        # en la pausa si corre la cuenta: a los 32.768 avisos, la pantalla se apaga
        j.pw(0xE02B, 0x7FFE)                                           # se adelanta la cuenta
        j.cuadros(10)
        self.assertEqual(j.vr[1], 0x82)
        j.toca("esc")
        j.cuadros(4)
        self.assertEqual(j.vr[1], 0xE2)

    def test_jugando_no_se_apaga_nunca(self):
        """La cuenta de no tocar nada esta escrita, pero un salto que se cumple siempre (0x9BD0) la deja sin correr."""
        j = jugador()
        j.toca(A)
        j.pw(0xE02B, 0x7FF0)
        j.cuadros(600)
        self.assertEqual((j.mem[0xE000], j.w(0xE02B), j.vr[1]), (0, 0x7FF0, 0xE2))
        self.assertFalse(j.visto[0x9BD2] or j.visto[0x9BD3])

    def test_return_quita_la_musica(self):
        j = jugador()
        j.toca(A)
        self.assertGreater(volumenes(j, 60), 50)
        j.toca("return")
        j.cuadros(8)
        self.assertEqual(volumenes(j, 60), 0)
        j.pulsa(S)
        self.assertGreater(volumenes(j, 10), 5)                        # los efectos siguen

    def test_mando_y_teclado(self):
        for con in (lambda j: j.pulsa(D), lambda j: j.mando("derecha")):
            j = jugador()
            x = j.x
            con(j)
            j.cuadros(40)
            j.mando()
            self.assertGreater(j.x, x + 20)

    def test_el_segundo_boton_no_hace_nada(self):
        j = jugador()
        j.toca(A)
        j.mando("boton2")
        j.cuadros(10)
        e = j.est
        j.mando("boton1")
        j.cuadros(10)
        self.assertEqual((e, j.est), (0, 4))
        j.mando()


class Musica(unittest.TestCase):
    def test_melodias(self):
        self.assertEqual([(len(c), s) for c, s in (sonidos.melodia(n) for n in (1, 2, 3, 4))], [(1152, 2), (896, 2), (896, 2), (1344, 4)])

    def test_lo_mismo_que_en_el_juego(self):
        """1.100 tics de la melodia alegre: lo que manda el cartucho andando por la superficie, registro a registro."""
        c, _ = sonidos.melodia(1)
        j = jugador()
        j.sonidos()
        while not j.mem[0xE065] & 0x80:
            j.sonidos()
            j.pulsa(A)
            j.cuadros(1)
        j.pulsa()
        L = [[(r, v) for r, v in e] for e in c]
        j.cuadros(400)
        s = [(r, v) for _, r, v in j.sonidos()]
        i = next(k for k in range(0, 33) if s[k][0] == 10)
        T = [s[k:k + 11] for k in range(i, len(s) - 11, 11)]
        k0 = next(k for k in range(4) if T[:40] == L[k:k + 40])
        self.assertEqual(T[:390], L[k0:k0 + 390])

    def test_cuando_cambia(self):
        """En la partida perfecta: la alegre con cada tesoro, la de andar despues, la del globo colgado."""
        j, L = jugador(), []
        P.repite(j, lambda m: L.append((m.mem[0xE065] & 0x7F, bool(m.est & 0x80))), 0, 9300)
        self.assertEqual({m for m, g in L[100:] if g}, {4})
        self.assertEqual({k for k, _ in itertools.groupby(m for m, _ in L[10:])}, {1, 2, 4})


if __name__ == "__main__":
    unittest.main()
