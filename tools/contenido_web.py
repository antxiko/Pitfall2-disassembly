#!/usr/bin/env python3
"""EL CONTENIDO de la web de este juego: lo unico que es de este juego. Las cifras las comprueba tests/test_web.py."""

NOMBRE = 'Pitfall II - Lost Caverns'
EDITOR = 'Activision'
ANIO = 1985
REPOSITORIO = 'https://github.com/antxiko/Pitfall2-disassembly'
SHA1 = '78079266711e60420480e4d95a39f0d7d974ad32'
TAM = 16384
CODIGO = 9081
DATOS = 7303
RUTINAS = 530
INSTRUCCIONES = 4794
COMENTARIOS = 2344


def densidad(idioma):
    """El porcentaje comentado, con la coma o el punto de cada idioma."""
    d = "%.1f" % (100.0 * COMENTARIOS / INSTRUCCIONES)
    return d.replace(".", ",") if idioma == "es" else d


PIE_LEGAL = {'es': '<em>Pitfall II - Lost Caverns</em> es un juego de Activision de 1984, editado en Jap&oacute;n por Pony Canyon para MSX. '
       'Todos los derechos sobre el juego siguen siendo de sus titulares. Este trabajo es de preservaci&oacute;n, estudio y '
       'documentaci&oacute;n, y la imagen del original no se distribuye.',
 'en': '<em>Pitfall II - Lost Caverns</em> is a 1984 Activision game for the MSX. All rights in the game remain with their '
       'holders. This is preservation, study and documentation work, and the image of the original is not distributed.'}

PORTADA = {'es': {'titulo': 'Pitfall II - Lost Caverns - desensamblado comentado',
        'claim': 'Veintisiete pisos de cavernas y ni una vida que perder. Aqu&iacute; est&aacute; <b>el mapa entero en una sola '
                 'imagen</b> y <b>la partida perfecta: 199.000 puntos</b>, el m&aacute;ximo, en doce minutos y medio. Y sus '
                 'secretos: <b>una rata que solo se deja coger por un lado</b>, <b>un globo que antes era un '
                 'murci&eacute;lago</b> y un diamante al que se llega tir&aacute;ndose a un pozo.',
        'ficha': ['Activision - <b>(c) 1983, 1984</b>',
                  'editado por <b>Pony Canyon, 1985</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Volcado <b>78079266...</b>'],
        'aviso': '<b>Aqu&iacute; no hay capturas de otro emulador.</b> Cada imagen sale de <b>leer la ROM</b> o de '
                 '<b>ejecutarla</b> en un emulador nuestro, y las partidas est&aacute;n jugadas con las teclas.'},
 'en': {'titulo': 'Pitfall II - Lost Caverns - commented disassembly',
        'claim': 'Twenty-seven floors of caverns and not a life to lose. Here is <b>the whole map in a single picture</b> and '
                 '<b>the perfect game: 199,000 points</b>, the maximum, in twelve and a half minutes. And its secrets: <b>a rat '
                 'you can only catch from one side</b>, <b>a balloon that used to be a bat</b> and a diamond you reach by '
                 'throwing yourself down a shaft.',
        'ficha': ['Activision - <b>(c) 1983, 1984</b>',
                  'published by <b>Pony Canyon, 1985</b>',
                  '<b>16 KB</b>',
                  '<b>MSX</b>',
                  'Dump <b>78079266...</b>'],
        'aviso': '<b>There are no screenshots from another emulator here.</b> Every picture comes from <b>reading the ROM</b> or '
                 '<b>running it</b> on an emulator of ours, and the games are played with the keys.'}}

PAGINAS = [[('THE-GAME.html',
   'EL-JUEGO.html',
   'The game',
   'El juego',
   'the controls, swimming, the balloon and what dying costs',
   'los controles, nadar, el globo y lo que cuesta morir'),
  ('THE-MAP.html',
   'EL-MAPA.html',
   'The map',
   'El mapa',
   'the whole caverns, with everything in them',
   'las cavernas enteras, con todo lo que hay'),
  ('THE-TREASURES.html',
   'LOS-TESOROS.html',
   'The treasures',
   'Los tesoros',
   'what each is worth, and the perfect game',
   'lo que vale cada uno, y la partida perfecta'),
  ('THE-CREATURES.html',
   'LOS-BICHOS.html',
   'The creatures',
   'Los bichos',
   'bats, condors, scorpions, frogs and eels',
   'murci&eacute;lagos, c&oacute;ndores, escorpiones, ranas y anguilas'),
  ('THE-PICTURES.html',
   'LOS-DIBUJOS.html',
   'The pictures',
   'Los dibujos',
   'Harry, the treasures and the floors',
   'Harry, los tesoros y los suelos'),
  ('THE-SOUND.html',
   'EL-SONIDO.html',
   'The sound',
   'El sonido',
   'four tunes, one of them a waltz, and five effects',
   'cuatro m&uacute;sicas, una de ellas un vals, y cinco efectos'),
  ('THE-TEXTS.html',
   'LOS-TEXTOS.html',
   'The texts',
   'Los textos',
   'what the title says, and who signs it',
   'lo que dice el t&iacute;tulo, y qui&eacute;n lo firma')],
 [('SECRETS-AND-BUGS.html',
   'SECRETOS-Y-FALLOS.html',
   'Secrets and bugs',
   'Secretos y fallos',
   'the rat, the balloon, the bugs and the other dumps',
   'la rata, el globo, los fallos y los otros volcados')],
 [('UNDER-THE-HOOD.html',
   'POR-DENTRO.html',
   'Under the hood',
   'Por dentro',
   'rebuilding the ROM, a screen that scrolls when it cannot and the memory',
   'rehacer la ROM, una pantalla que corre sin poder y la memoria')]]

VIEJAS = {}

LOGOTIPO = 'titulo.png'
