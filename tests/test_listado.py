"""Lo que se comprueba leyendo la ROM y el listado, sin ejecutar el juego. Sin numpy ni PIL."""
import hashlib
import json
import os
import re
import sys
import unittest

RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(RAIZ, "tools"))
import formatos as F  # noqa: E402


def lee(*r):
    with open(os.path.join(RAIZ, *r), encoding="utf-8") as f:
        return f.read()


class Listado(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.asm, cls.notas = lee("src", "pitfall2.asm"), lee("src", "pitfall2.notes")
        cls.traza = json.loads(lee("work", "pitfall2.trace.json"))
        cls.ins = {}
        for ln in cls.asm.splitlines():
            m = re.match(r"\t(?!def)([^;]*);([0-9a-f]{4})\b(.*)", ln)
            if m:
                cls.ins[int(m.group(2), 16)] = (m.group(1).strip(), m.group(3).strip())

    def test_la_rom(self):
        self.assertEqual(hashlib.sha256(F.CARTUCHO).hexdigest(), "f95d781d37bcacc2c9e25b180def1ba5169b8e4cb68c4a730ec8f4965337ec71")

    def test_cobertura(self):
        cod = sum(b - a for k, a, b in self.traza["blocks"] if k == "c")
        self.assertEqual((cod, 0x4000 - cod, len(self.ins)), (9081, 7303, 4794))
        con = sum(1 for _, c in self.ins.values() if ";" in c)
        self.assertGreater(con / len(self.ins), 0.48)

    def test_datos_sin_huecos_ni_pisados(self):
        v = [0] * 0x4000
        for k, a, b in self.traza["blocks"]:
            if k == "c":
                for i in range(a, b):
                    v[i - 0x8000] += 1
        for a, b in re.findall(r"^D 0x(\w+) 0x(\w+)", self.notas, re.M):
            for i in range(int(a, 16), int(b, 16)):
                v[i - 0x8000] += 1
        self.assertEqual([hex(i + 0x8000) for i, n in enumerate(v) if n != 1], [])

    def test_rutinas_con_nombre(self):
        for t, _ in self.ins.values():
            self.assertNotRegex(t, r"^call .*L_")

    def test_quien_firma(self):
        t = F.B(0x8389, 0x83)
        for x in (b"presents", b"David Crane's", b"PITFALL II\x09 Lost Caverns", b"adapted by", b"Robert Rutkowski", b"Copyright 1983,1984"):
            self.assertIn(x, t)
        for x in (b"PONY", b"Pony", b"CANYON", b"Canyon", b"ACTIVISION", b"Activision"):
            self.assertNotIn(x, F.CARTUCHO)

    def test_variables_que_no_lee_nadie(self):
        for v in ("e025", "e030", "e036", "e03f", "e048"):
            usos = [t for t, _ in self.ins.values() if "0%sh" % v in t]
            self.assertTrue(usos and all(t.startswith("ld (0%sh)" % v) for t in usos), (v, usos))

    def test_restos_que_no_llama_nadie(self):
        for a in ("b334", "b355", "bdd9", "815e", "b924", "bfe4"):
            self.assertFalse([t for t, _ in self.ins.values() if "0%sh" % a in t])
        for x in (F.W(a) for a in range(0x8000, 0xBFFF)):              # ni una palabra suelta en ningun sitio que no sea por casualidad
            self.assertNotIn(x, (0xBDD9, 0xB355))


class Plano(unittest.TestCase):
    def test_lo_que_hay(self):
        n = {F.OBJETOS[k]: len(F.donde(k)) for k in range(1, 13)}
        self.assertEqual(len(F.donde(F.ORO)), 28)
        self.assertEqual([F.donde(k) for k in (4, 5, 6, 7)], [[0x19], [0x18], [0x3B], [0x81]])
        self.assertEqual(F.donde(1), [0x10, 0x37, 0x4B, 0x78, 0xE2, 0xE5])
        self.assertEqual([n[k] for k in ("anguila", "murcielago", "condor", "escorpion", "rana")], [5, 50, 26, 12, 6])

    def test_maximo(self):
        self.assertEqual([F.puntos(k) for k in range(2, 8)], [5000, 5000, 15000, 10000, 10000, 20000])
        self.assertEqual(F.maximo(), 199000)

    def test_empieza_con_4000(self):
        self.assertEqual(F.B(0x80BE, 5), bytes([0x3E, 4, 0x32, 0x5A, 0xE0]))

    def test_solo_hay_una_caverna(self):
        """El plano son 256 celdas y ninguna otra instruccion apunta a otro: 9A5C solo sale en tipo_de_celda."""
        asm = lee("src", "pitfall2.asm")
        self.assertEqual(len(re.findall(r"^\tld \w\w,09a5ch", asm, re.M)), 1)
        self.assertEqual(F.PAREDES - F.PLANO, 256)

    def test_una_casilla_por_tipo(self):
        self.assertEqual({F.tipo(n) for n in range(0x18, 0x100)}, set(range(15)) - {4})
        self.assertEqual([hex(n) for n in range(256) if F.tipo(n) == 15], ["0x10", "0x17"])

    def test_melodias(self):
        """Cada voz acaba en 1D y el numero de la melodia que sigue."""
        sigue = []
        for m in range(5):
            s = set()
            for v in range(3):
                p = F.W(0xAF89 + 6 * m + 2 * v) + 1
                while F.B(p)[0] != 0x1D:
                    p += 1
                s.add(F.B(p + 1)[0])
            sigue.append(s)
        self.assertEqual(sigue, [{2}, {2}, {2}, {4}, {5}])

    def test_la_partida_guardada(self):
        g = json.loads(lee("tools", "partida.json"))
        self.assertEqual(sum(n for _, n in g["teclas"]), 22114)
        self.assertLessEqual({k for t, _ in g["teclas"] for k in t}, {"arriba", "abajo", "izquierda", "derecha", "espacio"})


if __name__ == "__main__":
    unittest.main()
