; ==========================================================================
; Pitfall II - Lost Caverns, ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; Direcciones que solo aparecen como VALOR -en un `ld`, no en
; un salto-: son punteros que el codigo se pasa o numeros que
; casualmente coinciden con una direccion. No hay nada que
; trazar en ellas; el equ existe para que el listado ensamble.
; ----------------------------------------------------------------------
l9e7bh:	equ 0x09e7b
laf83h:	equ 0x0af83

; ----------------------------------------------------------------------
; DATOS cabecera: "AB" e INIT en 0x8027; lo demas, a cero
;   0x8000..0x8024  (36 bytes)
DATA_cabecera:
	defb 041h,042h,027h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8000  AB'.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 8010  ................
	defb 000h,000h,000h,000h	; 8020

; ----------------------------------------------------------------------
; DATOS gancho: jp interrupcion: los tres bytes que van a H.KEYI
;   0x8024..0x8027  (3 bytes)
DATA_gancho:
	defb 0c3h,05fh,081h	; 8024

; ======================================================================
; CODIGO 0x8027..0x815e  (311 bytes)
; ======================================================================


arranque:		; INIT. Tambien llega aqui STOP: todo desde cero, con el titulo
	di			;8027
	ld sp,0e3b9h		;8028   ; la pila, debajo del area de la BIOS
	ld hl,08024h		;802b   ; "jp interrupcion", tres bytes
	ld de,0fd9ah		;802e   ; H.KEYI: antes de que la BIOS toque el VDP
	ld bc,00003h		;8031
	ldir		;8034
	call prepara_vdp		;8036   ; VRAM a cero y pantalla apagada
	ex af,af'			;8039   ; los registros de repuesto, en orden
	xor a			;803a   ; el acarreo tambien queda a cero
	ex af,af'			;803b
	ld bc,00f00h		;803c   ; B = 15 listas, C = nada que sumar
	ld de,08ad9h		;803f   ; los dibujos de Harry y de los bichos
	ld hl,03820h		;8042   ; desde el dibujo 4
	call descomprime_b_listas		;8045
	ld b,018h		;8048   ; 24 dibujos: Harry y el oro miran a la izquierda
	ld de,03820h		;804a
	ld hl,03820h		;804d   ; los mismos 24, en su sitio
	call espeja_sprites		;8050
	ld b,006h		;8053   ; otros seis
	ld de,03b20h		;8055   ; se dan la vuelta en su sitio
	ld hl,03b20h		;8058
	call espeja_sprites		;805b
	ld b,008h		;805e   ; y ocho mas: el condor, la anguila, el escorpion y la rana
	ld de,03d20h		;8060   ; los de la derecha se quedan
	ld hl,03e20h		;8063   ; los de la izquierda, 20 dibujos mas alla
	call espeja_sprites		;8066
	ld de,08c3eh		;8069   ; Harry quieto, en la escalera y en el aire, mirando a la derecha
	ld hl,0e2a0h		;806c   ; a la RAM: se recortan al pasar por los huecos
	ld b,002h		;806f   ; dos dibujos
	call listas_a_ram		;8071
	ld a,001h		;8074   ; empieza por el titulo
	ld (0e000h),a		;8076   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
partida_nueva:		; Prepara la partida: letras, dibujos, variables y la primera pantalla
	ld sp,0e3b9h		;8079   ; aqui se vuelve al cortar la demostracion
	call letras_de_la_bios		;807c
	ld hl,0e14fh		;807f   ; un hueco de la RAM
	ld de,00180h		;8082   ; las cifras de la BIOS
	ld bc,00050h		;8085   ; diez letras de ocho bytes
	push hl			;8088
	push bc			;8089
	call vram_a_ram		;808a   ; a E14F
	call carga_dos_fases		;808d   ; esto pisa las cifras: por eso se guardan antes
	pop bc			;8090
	pop hl			;8091
	ld de,001a8h		;8092   ; las cifras pasan a los caracteres 35 a 3E
	call ram_a_vram		;8095
	ld hl,021a8h		;8098   ; sus colores
	ld de,00050h		;809b   ; 80 bytes
	ld a,007h		;809e   ; azul claro sobre transparente
	call llena_vram		;80a0
	ld hl,0e001h		;80a3   ; toda la RAM del juego
	ld b,000h		;80a6   ; 0 son 256
	call borra		;80a8
	ld b,0e0h		;80ab   ; y otros 224: hasta E1E0 sin tocar los dibujos de Harry
	call borra		;80ad
	ld a,000h		;80b0
	ld (0e02eh),a		;80b2   ; cuartos de caracter bajados: 00, 40, 80 o C0
	ld (0e030h),a		;80b5   ; no la lee nadie
	ld (0e031h),a		;80b8   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	ld (0e023h),a		;80bb   ; el estado del VDP; con el bit 7, toca un cuadro del juego
	ld a,004h		;80be   ; los 4.000 puntos con que se empieza
	ld (0e05ah),a		;80c0
	ld a,007h		;80c3   ; siete menos de volumen
	ld (0e115h),a		;80c5   ; lo que se baja el volumen de la melodia
	ld a,010h		;80c8   ; la primera cruz, la de la salida
	ld (0e05eh),a		;80ca   ; la ultima cruz tocada
	call pinta_puntos		;80cd
	ld a,002h		;80d0   ; las olas, hacia delante
	ld (0e03dh),a		;80d2   ; el sentido de las olas
	ld (0e03eh),a		;80d5   ; el dibujo de las olas, de 0 a 10
	ld a,008h		;80d8   ; la segunda fila del plano
	ld (0e034h),a		;80da   ; la celda de arriba de la pantalla
	ld a,018h		;80dd   ; Harry pisa la celda 18
	ld (0e047h),a		;80df   ; la celda cuyo suelo pisa
	ld a,003h		;80e2   ; tres filas de la primera celda
	ld (0e039h),a		;80e4   ; filas que se ven de la primera celda, de 1 a 7
	ld a,038h		;80e7   ; en el suelo
	ld (0e051h),a		;80e9   ; la altura dentro del piso; en 38 pisa el suelo
	ld a,01ch		;80ec   ; se pinta en 1C00 mientras se ve 1800
	ld (0e03ch),a		;80ee   ; la tabla de nombres en la que toca pintar: 18 o 1C
	call cuatro_objetos		;80f1
	ld de,08a7eh		;80f4   ; los colores de "Activision"
	ld hl,03180h		;80f7
	call descomprime		;80fa
	ld de,08a71h		;80fd   ; en las dos tablas de nombres
	ld hl,01ae0h		;8100
	call descomprime		;8103   ; en 1800
	ld de,08a71h		;8106
	ld hl,01ee0h		;8109
	call descomprime		;810c   ; y en 1C00
	ld de,08a95h		;810f   ; y sus dibujos
	ld hl,01180h		;8112
	call descomprime		;8115
	ld hl,08f54h		;8118   ; los sprites fijos
	ld de,0e080h		;811b
	ld bc,00020h		;811e
	ldir		;8121   ; 32 bytes: ocho sprites
	ld de,0e0dch		;8123   ; y Harry, de pie
	ld bc,00010h		;8126
	ldir		;8129   ; y otros 16
	call harry		;812b   ; un cuadro sin que se vea
	call mueve_objetos		;812e
	ld hl,0e080h		;8131   ; los sprites
	ld de,01b00h		;8134   ; 1B00
	ld bc,0007ch		;8137   ; 31 sprites
	call ram_a_vram		;813a
	call pinta_pantalla		;813d   ; la pantalla en 1C00
	call titulo		;8140   ; si es el arranque, el titulo
	call carga_otras_dos		;8143   ; y ahora las dos alturas que el titulo tapaba
	ld hl,02060h		;8146
	ld (0e03fh),hl		;8149   ; no la lee nadie
	ld a,000h		;814c
	ld (0e041h),a		;814e   ; el paso de las piernas
	ld a,001h		;8151   ; la melodia alegre
	ld (0e065h),a		;8153   ; la melodia; con el bit 7, ya sonando
	ld bc,001e2h		;8156   ; registro 1 = E2: encendida, con interrupcion y sprites de 16
	call pon_registro		;8159
	jr $+48		;815c

; ----------------------------------------------------------------------
; DATOS resto_815E: Un pop hl suelto que no ejecuta nadie: el gancho entra un
;   byte despues
;   0x815e..0x815f  (1 bytes)
DATA_resto_815E:
	defb 0e1h	; 815e

; ======================================================================
; CODIGO 0x815f..0x8389  (554 bytes)
; ======================================================================


interrupcion:		; H.KEYI, sesenta veces por segundo. Uno de cada dos avisos da paso a un cuadro del juego; la musica va en todos. Vuelve sin pasar por la BIOS
	in a,(099h)		;815f   ; leerlo calla el aviso
	ld b,a			;8161
	ld a,(0e024h)		;8162   ; cuenta de interrupciones
	inc a			;8165
	ld (0e024h),a		;8166   ; cuenta de interrupciones
	rra			;8169   ; en los impares
	ld a,b			;816a
	jr c,L_816F		;816b   ; uno de cada dos avisos
	and 07fh		;816d   ; si no, fuera el bit 7: no toca cuadro
L_816F:
	ld (0e023h),a		;816f   ; el estado del VDP; con el bit 7, toca un cuadro del juego
	ld (0e057h),a		;8172   ; el estado del VDP; el bit 5, dos sprites se tocan
	call musica		;8175   ; siempre, los sesenta
	call al_psg		;8178
	pop hl			;817b   ; la vuelta a la BIOS se tira
	pop ix		;817c
	pop iy		;817e
	pop af			;8180   ; AF, BC, DE y HL del programa
	pop bc			;8181
	pop de			;8182
	pop hl			;8183
	ex af,af'			;8184   ; los dos juegos de registros que guardo la BIOS
	exx			;8185
	pop af			;8186   ; y los otros
	pop bc			;8187
	pop de			;8188
	pop hl			;8189
	ei			;818a   ; interrupciones otra vez
	ret			;818b   ; y al programa, sin pasar por la BIOS
cuadro:		; Un cuadro del juego, treinta por segundo: cambia de tabla de nombres, corre la pantalla si toca, choques, Harry y los cuatro objetos
	call teclas_especiales		;818c
	ld h,082h		;818f   ; registro 2
	ld a,(0e03ch)		;8191   ; la tabla que se acaba de pintar
	push af			;8194
	rrca			;8195   ; 1C entre 4 es 07, y 18 es 06
	rrca			;8196
	ld c,a			;8197
	pop af			;8198
	xor 004h		;8199
	ld (0e03ch),a		;819b   ; la otra, para el cuadro que viene
	ld l,c			;819e
	call apunta_lectura		;819f   ; se ensena
	ld hl,0e080h		;81a2   ; los sprites
	ld de,01b00h		;81a5
	ld bc,0007ch		;81a8   ; 31 sprites
	call ram_a_vram		;81ab
	ld a,(0e031h)		;81ae   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	or a			;81b1
	jr z,L_81FB		;81b2   ; nada que correr
	ld c,a			;81b4
	ld a,(0e0dch)		;81b5   ; la Y de Harry
	cp 098h		;81b8   ; Harry ya esta bajo?
	jr c,L_81C7		;81ba
	ld a,c			;81bc
	or a			;81bd
	jp p,L_81C7		;81be   ; corriendo hacia abajo
	xor a			;81c1   ; ya no hace falta
	ld (0e031h),a		;81c2   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	jr L_81FB		;81c5
L_81C7:
	ld a,c			;81c7
	and 0c0h		;81c8   ; el sentido
	or 040h		;81ca   ; 40 u C0
	xor 080h		;81cc   ; al reves que Harry
	ld c,a			;81ce
	ld a,002h		;81cf   ; Harry, dos puntos en contra para no moverse del sitio
	bit 7,c		;81d1
	jr z,L_81D7		;81d3   ; 40: hacia arriba
	ld a,0feh		;81d5   ; o el mismo sentido, hacia abajo
L_81D7:
	ld b,a			;81d7
	ld a,(0e0dch)		;81d8   ; la Y de Harry
	add a,b			;81db
	ld (0e0dch),a		;81dc   ; la Y de Harry
	ld (0e0e0h),a		;81df   ; la Y del cuerpo
	add a,010h		;81e2
	ld (0e0e4h),a		;81e4   ; la Y de las piernas
	ld a,c			;81e7
	call corre_pantalla		;81e8   ; los objetos y el fondo, con ella
	ld a,(0e039h)		;81eb   ; filas que se ven de la primera celda, de 1 a 7
	cp 003h		;81ee   ; con tres filas de la primera, justas, se deja de correr
	jr nz,L_81FB		;81f0
	ld a,(0e02eh)		;81f2   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;81f5
	jr nz,L_81FB		;81f6
	ld (0e031h),a		;81f8   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
L_81FB:
	ld b,00ch		;81fb   ; el globo fuera
	ld hl,0e0d0h		;81fd
	call borra		;8200
	ld b,010h		;8203   ; y la orilla y el chorro
	ld hl,0e0ech		;8205   ; la Y de la orilla de arriba
	call borra		;8208
	call pinta_pantalla		;820b   ; el fondo
	call choques		;820e   ; los sprites del cuadro que se ve ya han chocado
	call harry		;8211
	call mueve_objetos		;8214
	ld a,(0e063h)		;8217   ; lo que queda de la parada al morir
	or a			;821a
	jr nz,L_8230		;821b   ; parado al morir, los bichos tampoco se mueven
	ld hl,(0e032h)		;821d   ; cuadros de juego
	inc hl			;8220
	ld (0e032h),hl		;8221   ; cuadros de juego
	ld a,(0e0fch)		;8224   ; el vaiven de los que vuelan, de 0 a 2F
	inc a			;8227
	cp 030h		;8228   ; 48 pasos
	jr nz,L_822D		;822a
	xor a			;822c
L_822D:
	ld (0e0fch),a		;822d   ; el vaiven de los que vuelan, de 0 a 2F
L_8230:
	ld a,(0e116h)		;8230   ; cuadros, tambien durante la parada
	inc a			;8233
	ld (0e116h),a		;8234   ; cuadros, tambien durante la parada
espera_cuadro:		; Hasta el proximo aviso
	ld a,(0e023h)		;8237   ; el estado del VDP; con el bit 7, toca un cuadro del juego
	or a			;823a
	jp m,cuadro		;823b   ; el bit 7 lo pone la interrupcion
	jr espera_cuadro		;823e
corre_pantalla:		; Corre el mundo A cuartos de caracter: 40 hacia arriba, C0 hacia abajo. Al pasar de celda, entra un objeto nuevo
	push af			;8240
	push bc			;8241
	ld c,a			;8242
	ld a,(0e02eh)		;8243   ; cuartos de caracter bajados: 00, 40, 80 o C0
	add a,c			;8246   ; 40 sube el mundo un cuarto de caracter; C0 lo baja
	ld (0e02eh),a		;8247   ; cuartos de caracter bajados: 00, 40, 80 o C0
	ld b,a			;824a
	rlca			;824b   ; de los dos bits altos, puntos
	rlca			;824c
	rlca			;824d
	ld (0e02fh),a		;824e   ; lo mismo en puntos: 0, 2, 4 o 6
	ld a,b			;8251
	jr z,L_8278		;8252   ; una fila entera
	cp 0c0h		;8254
	jr nz,L_8275		;8256
	cp c			;8258   ; solo si iba hacia abajo
	jr nz,L_8275		;8259
	ld a,(0e039h)		;825b   ; filas que se ven de la primera celda, de 1 a 7
	dec a			;825e   ; una fila menos
	ld (0e039h),a		;825f   ; filas que se ven de la primera celda, de 1 a 7
	jr nz,L_8275		;8262   ; se ha ido la celda de arriba
	ld a,007h		;8264
	ld (0e039h),a		;8266   ; filas que se ven de la primera celda, de 1 a 7
	ld a,(0e034h)		;8269   ; la celda de arriba de la pantalla
	add a,008h		;826c   ; la de debajo pasa a ser la primera
	ld (0e034h),a		;826e   ; la celda de arriba de la pantalla
	ld c,a			;8271
	call objeto_por_abajo		;8272   ; y por abajo entra otro objeto
L_8275:
	pop bc			;8275   ; los de quien llama
	pop af			;8276
	ret			;8277
L_8278:
	ld a,c			;8278
	cp 040h		;8279   ; solo si iba hacia arriba
	jr nz,L_8275		;827b
	ld a,(0e039h)		;827d   ; filas que se ven de la primera celda, de 1 a 7
	inc a			;8280   ; una fila mas
	cp 008h		;8281
	ld (0e039h),a		;8283   ; filas que se ven de la primera celda, de 1 a 7
	jr nz,L_8275		;8286
	ld a,001h		;8288   ; entra una celda por arriba
	ld (0e039h),a		;828a   ; filas que se ven de la primera celda, de 1 a 7
	ld a,(0e034h)		;828d   ; la celda de arriba de la pantalla
	sub 008h		;8290
	ld (0e034h),a		;8292   ; la celda de arriba de la pantalla
	ld c,a			;8295
	call objeto_por_arriba		;8296   ; con su objeto
	jr L_8275		;8299
titulo:		; La presentacion, solo al encender o con STOP; se va sola a los ocho segundos y medio, o con cualquier mando
	ld a,(0e000h)		;829b   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	cp 001h		;829e   ; solo en el arranque
	ret nz			;82a0
	ld de,00530h		;82a1   ; las letras, en los tres tercios
	ld hl,00d30h		;82a4
	ld bc,00300h		;82a7
	call copia_vram		;82aa   ; del primer tercio al segundo
	ld de,00530h		;82ad
	ld hl,01530h		;82b0
	ld bc,00300h		;82b3
	call copia_vram		;82b6   ; y al tercero
	ld hl,02530h		;82b9   ; blanco sobre transparente
	ld de,002d0h		;82bc   ; 45 letras
	ld a,0f0h		;82bf
	call llena_vram		;82c1   ; primer tercio
	ld hl,02c48h		;82c4
	ld de,003b8h		;82c7
	ld a,0f0h		;82ca
	call llena_vram		;82cc   ; segundo, con el logotipo
	ld hl,03530h		;82cf
	ld de,002d0h		;82d2
	ld a,0f0h		;82d5
	call llena_vram		;82d7   ; tercero
	ld hl,01800h		;82da   ; en 1800 y con 80 encima de cada letra
	ld de,08389h		;82dd
	ld c,080h		;82e0
	call descomprime_con_c		;82e2
	ld hl,00400h		;82e5   ; "Activision", tambien arriba
	ld de,08a95h		;82e8
	call descomprime		;82eb   ; la A de colores, en el primer tercio
	ld hl,00c00h		;82ee
	ld de,08a95h		;82f1
	call descomprime		;82f4   ; y en el segundo
	ld hl,02400h		;82f7
	ld de,08a7eh		;82fa
	call descomprime		;82fd   ; sus colores
	ld hl,01b00h		;8300   ; los sprites del titulo
	ld de,0840ch		;8303
	call descomprime		;8306   ; dos sprites y el fin
	ld bc,001c2h		;8309   ; registro 1 = C2: encendida y sin interrupcion
	call pon_registro		;830c
	ld hl,00200h		;830f   ; 512 avisos: ocho segundos y medio
L_8312:
	push hl			;8312
	call lee_mandos		;8313   ; un mando lo corta
	ld a,l			;8316
	or a			;8317
	jr z,L_831D		;8318
	pop hl			;831a
	jr L_8326		;831b   ; lo ha cortado
L_831D:
	call espera_vdp		;831d   ; espera al VDP
	pop hl			;8320   ; un aviso menos
	dec hl			;8321
	ld a,h			;8322
	or l			;8323
	jr nz,L_8312		;8324   ; otro aviso
L_8326:
	ld a,0ffh		;8326   ; dieciseis columnas por lado
	ld (0e134h),a		;8328   ; E134 se aprovecha aqui de contador de columnas
L_832B:
	ld a,(0e134h)		;832b   ; la columna
	inc a			;832e
	ld (0e134h),a		;832f   ; una mas
	cp 010h		;8332   ; hasta juntarse en el centro
	jr z,L_8353		;8334
	ld c,a			;8336
	cp 005h		;8337   ; al llegar al logotipo, su sprite se quita
	jr nz,L_834B		;8339
	push bc			;833b
	push de			;833c
	ld de,01b00h		;833d   ; a 1B00
	ld hl,08417h		;8340   ; los mismos sprites, sin el primero
	ld bc,00009h		;8343
	call ram_a_vram		;8346   ; nueve bytes
	pop de			;8349
	pop bc			;834a
L_834B:
	call cortina		;834b
	call espera_vdp		;834e   ; una pareja de columnas por aviso
	jr L_832B		;8351
L_8353:
	ld a,003h		;8353   ; titulo hecho: a esperar una partida
	ld (0e000h),a		;8355   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	ret			;8358
cortina:		; Una columna de cada lado de la pantalla de juego, encima del titulo
	ld hl,01c00h		;8359   ; la pantalla del juego
	ld b,018h		;835c   ; 24 filas
L_835E:
	push hl			;835e
	ld a,c			;835f   ; la columna, por la izquierda
	or l			;8360
	ld l,a			;8361
	call lee_vram		;8362   ; un caracter de 1C00
	ld d,a			;8365
	ld a,h			;8366   ; la misma, en la tabla de 1800
	sub 004h		;8367
	ld h,a			;8369
	ld a,d			;836a
	call pon_vram		;836b   ; a 1800, que es lo que se ve
	pop hl			;836e
	push hl			;836f
	ld a,01fh		;8370   ; y por la derecha
	sub c			;8372
	or l			;8373   ; la columna de la derecha, 1F menos C
	ld l,a			;8374
	call lee_vram		;8375   ; el del otro lado
	ld d,a			;8378
	ld a,h			;8379   ; tambien a 1800
	sub 004h		;837a
	ld h,a			;837c
	ld a,d			;837d
	call pon_vram		;837e   ; tambien a 1800
	pop hl			;8381
	ld de,00020h		;8382
	add hl,de			;8385   ; fila siguiente
	djnz L_835E		;8386
	ret			;8388

; ----------------------------------------------------------------------
; DATOS nom_titulo: La pantalla del titulo, en caracteres (los de 80 en
;   adelante)
;   0x8389..0x840c  (131 bytes)
DATA_nom_titulo:
	defb 09fh,008h,09fh,008h,09fh,008h,08ch,000h,006h,001h,002h,003h,004h,005h,006h,007h	; 8389  ................
	defb 0b7h,008h,007h,070h,072h,065h,073h,065h,06eh,074h,073h,0b5h,008h,00ch,044h,061h	; 8399  ...presents...Da
	defb 076h,069h,064h,020h,043h,072h,061h,06eh,065h,027h,073h,0adh,008h,017h,050h,049h	; 83a9  vid Crane's...PI
	defb 054h,046h,041h,04ch,04ch,020h,049h,049h,009h,020h,04ch,06fh,073h,074h,020h,043h	; 83b9  TFALL II. Lost C
	defb 061h,076h,065h,072h,06eh,073h,0adh,008h,009h,061h,064h,061h,070h,074h,065h,064h	; 83c9  averns...adapted
	defb 020h,062h,079h,0b2h,008h,00fh,052h,06fh,062h,065h,072h,074h,020h,052h,075h,074h	; 83d9   by...Robert Rut
	defb 06bh,06fh,077h,073h,06bh,069h,0ceh,008h,012h,043h,06fh,070h,079h,072h,069h,067h	; 83e9  kowski...Copyrig
	defb 068h,074h,020h,031h,039h,038h,033h,02ch,031h,039h,038h,034h,0dfh,008h,0dfh,008h	; 83f9  ht 1983,1984....
	defb 0a5h,008h,0ffh	; 8409

; ----------------------------------------------------------------------
; DATOS spr_titulo: Los dos sprites del titulo: el punto que retoca la A del
;   logotipo y el de "Activision"
;   0x840c..0x8417  (11 bytes)
DATA_spr_titulo:
	defb 008h,017h,068h,0a0h,001h,0b8h,018h,0a0h,001h,0d0h,0ffh	; 840c  ..h........

; ----------------------------------------------------------------------
; DATOS spr_titulo_fin: Los mismos a mitad de cortina: se va el del logotipo
;   grande
;   0x8417..0x8420  (9 bytes)
DATA_spr_titulo_fin:
	defb 0b8h,000h,000h,000h,0b8h,018h,0a0h,001h,0b8h	; 8417  .........

; ======================================================================
; CODIGO 0x8420..0x849a  (122 bytes)
; ======================================================================


teclas_especiales:		; STOP, ESC y RETURN, y apagar o encender la pantalla
	ld a,0f7h		;8420   ; fila 7 del teclado
	out (0aah),a		;8422   ; por el puerto C del 8255
	in a,(0a9h)		;8424   ; las ocho teclas de la fila
	cpl			;8426   ; a 1, las apretadas
	ld l,a			;8427   ; apretadas, a 1
	ld a,(0e03bh)		;8428   ; la fila 7 del teclado, como estaba
	xor l			;842b
	and l			;842c   ; y que antes no lo estuvieran
	ld h,a			;842d   ; H = recien apretadas
	ld a,l			;842e
	ld (0e03bh),a		;842f   ; la fila 7 del teclado, como estaba
	jr z,L_845B		;8432   ; nada nuevo
	bit 4,h		;8434   ; STOP
	jr z,L_843C		;8436
	di			;8438   ; nada interrumpe el arranque
	jp arranque		;8439   ; de cero
L_843C:
	bit 2,h		;843c   ; ESC
	jr z,L_844A		;843e
	ld a,(0e02dh)		;8440   ; bit 0 pausa, bit 1 sin musica
	xor 001h		;8443
	ld (0e02dh),a		;8445   ; bit 0 pausa, bit 1 sin musica
	jr L_8456		;8448   ; con lo recien apretado basta
L_844A:
	bit 7,h		;844a   ; RETURN
	jr z,L_8456		;844c
	ld a,(0e02dh)		;844e   ; bit 0 pausa, bit 1 sin musica
	xor 002h		;8451
	ld (0e02dh),a		;8453   ; bit 0 pausa, bit 1 sin musica
L_8456:
	ld a,0ffh		;8456   ; se ha tocado algo
	call sin_tocar_nada		;8458
L_845B:
	ld a,(0e02ah)		;845b   ; a cero, pantalla encendida
	or a			;845e
	ld b,040h		;845f   ; bit 6: encendida
	jr z,L_8465		;8461
	ld b,000h		;8463   ; o apagada
L_8465:
	ld h,081h		;8465   ; registro 1
	ld a,(0e02dh)		;8467   ; bit 0 pausa, bit 1 sin musica
	and 001h		;846a   ; en pausa?
	jr nz,en_pausa		;846c
	ld a,0a2h		;846e   ; con interrupcion
	or b			;8470   ; A2 mas el bit 6
	ld l,a			;8471
	jp apunta_lectura		;8472   ; y sigue el cuadro
en_pausa:		; Todo quieto y en silencio, hasta otro ESC. Aqui si corre la cuenta de no tocar nada
	ld a,082h		;8475   ; sin interrupcion
	or b			;8477   ; 82 mas el bit 6
	ld l,a			;8478
	call apunta_lectura		;8479   ; sin interrupcion, se para todo
	call silencio		;847c   ; el PSG a cero
	call espera_vdp		;847f   ; espera un aviso
	xor a			;8482   ; un cuadro mas sin tocar nada
	call sin_tocar_nada		;8483
	jp teclas_especiales		;8486
espera_vdp:		; Hasta el aviso de cuadro, leyendolo del VDP
	in a,(099h)		;8489   ; el bit 7 del estado
	or a			;848b
	ret m			;848c   ; se repite hasta que salta
	jr espera_vdp		;848d
silencio:		; Los once registros del PSG a cero
	ld hl,0e400h		;848f   ; copia del PSG: tono A, bajo
	ld b,00bh		;8492
	call borra		;8494   ; once registros
	jp al_psg		;8497

; ----------------------------------------------------------------------
; DATOS dib_chorro: Dos sprites del chorro de la catarata
;   0x849a..0x84ba  (32 bytes)
DATA_dib_chorro:
	defb 087h,000h,085h,0ffh,001h,00fh,007h,087h,000h,001h,0f0h,0feh,085h,0ffh,087h,000h	; 849a  ................
	defb 087h,0ffh,081h,000h,005h,080h,0e0h,0f8h,0fch,0feh,0feh,087h,0ffh,087h,000h,0ffh	; 84aa  ................

; ----------------------------------------------------------------------
; DATOS dib_espuma_1: La espuma, primer dibujo
;   0x84ba..0x84ea  (48 bytes)
DATA_dib_espuma_1:
	defb 01fh,0c0h,0c0h,0c0h,0c0h,0c8h,0cch,0cch,0cch,0ceh,0ceh,0ceh,0deh,0deh,0ffh,0ffh	; 84ba  ................
	defb 0ffh,000h,006h,006h,006h,006h,006h,046h,066h,066h,066h,076h,07eh,07eh,0ffh,0ffh	; 84ca  .......Ffffv~~..
	defb 0ffh,003h,0d3h,092h,0b6h,086h,08bh,000h,003h,026h,026h,03ch,00ch,08bh,000h,0ffh	; 84da  .........&&<....

; ----------------------------------------------------------------------
; DATOS dib_espuma_2: La espuma, segundo dibujo
;   0x84ea..0x8518  (46 bytes)
DATA_dib_espuma_2:
	defb 01fh,000h,000h,088h,0cch,0cch,0cch,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ceh,0ffh,0ffh	; 84ea  ................
	defb 0ffh,000h,000h,000h,022h,066h,066h,066h,066h,066h,066h,0f6h,0feh,0feh,0ffh,0ffh	; 84fa  ...."ffffff.....
	defb 0ffh,002h,00ah,04ah,0dah,08ch,000h,002h,0c6h,086h,09eh,08ch,000h,0ffh	; 850a  ...J..........

; ----------------------------------------------------------------------
; DATOS tabla_espuma: Los dos dibujos de la espuma
;   0x8518..0x851c  (4 bytes)
DATA_tabla_espuma:
	defw 084bah,084eah	; 8518  -> DATA_dib_espuma_1 DATA_dib_espuma_2

; ----------------------------------------------------------------------
; DATOS car_fase_0: Caracteres de la altura 0: tierra, suelo y las listas de
;   la hierba de la superficie
;   0x851c..0x86ed  (465 bytes)
DATA_car_fase_0:
	defb 087h,0ffh,083h,000h,083h,0ffh,083h,000h,082h,0ffh,000h,000h,084h,000h,082h,0ffh	; 851c  ................
	defb 087h,000h,087h,0ffh,081h,000h,081h,00fh,081h,000h,081h,00fh,081h,000h,081h,0f0h	; 852c  ................
	defb 081h,000h,081h,0f0h,087h,0ffh,087h,000h,0feh,034h,088h,081h,000h,081h,00fh,081h	; 853c  .........4......
	defb 000h,081h,00fh,081h,000h,081h,0f0h,081h,000h,081h,0f0h,08fh,000h,0feh,054h,088h	; 854c  ..............T.
	defb 0feh,0d8h,086h,0feh,041h,086h,097h,0ffh,0feh,06ch,085h,0a7h,000h,0d7h,000h,0ffh	; 855c  ....A....l......
	defb 003h,0ffh,03fh,01fh,007h,083h,000h,083h,0ffh,001h,0efh,00eh,081h,000h,084h,0ffh	; 856c  ..?.............
	defb 002h,07fh,01fh,007h,085h,0ffh,001h,0fch,01eh,086h,0ffh,000h,00fh,085h,0ffh,001h	; 857c  ................
	defb 0e3h,000h,083h,0ffh,001h,0f8h,0e0h,081h,000h,081h,0ffh,000h,0ceh,084h,000h,0fdh	; 858c  ................
	defb 0fdh,082h,0ffh,002h,03fh,01fh,007h,081h,000h,085h,0ffh,001h,0efh,00eh,086h,0ffh	; 859c  ....?...........
	defb 000h,07fh,09dh,0ffh,001h,0f8h,0e0h,083h,0ffh,000h,0ceh,082h,000h,0fdh,08fh,000h	; 85ac  ................
	defb 001h,01fh,007h,085h,000h,001h,0fch,01eh,085h,000h,001h,0ffh,00fh,085h,000h,000h	; 85bc  ................
	defb 0e3h,086h,000h,08fh,000h,0fdh,084h,0ffh,002h,03fh,01fh,007h,0b5h,0ffh,001h,0ceh	; 85cc  .........?......
	defb 000h,0fdh,087h,000h,001h,0efh,00eh,085h,000h,003h,0ffh,07fh,01fh,007h,083h,000h	; 85dc  ................
	defb 081h,0ffh,001h,0fch,01eh,083h,000h,082h,0ffh,000h,00fh,083h,000h,081h,0ffh,000h	; 85ec  ................
	defb 0e3h,084h,000h,001h,0f8h,0e0h,085h,000h,087h,000h,0fdh,086h,0ffh,000h,03fh,0b7h	; 85fc  ..............?.
	defb 0ffh,0fdh,001h,01fh,007h,085h,000h,081h,0ffh,001h,0efh,00eh,083h,000h,082h,0ffh	; 860c  ................
	defb 002h,07fh,01fh,007h,081h,000h,083h,0ffh,001h,0fch,01eh,081h,000h,084h,0ffh,000h	; 861c  ................
	defb 00fh,081h,000h,083h,0ffh,000h,0e3h,082h,000h,081h,0ffh,001h,0f8h,0e0h,083h,000h	; 862c  ................
	defb 000h,0ceh,086h,000h,0fdh,082h,0ffh,001h,03fh,00fh,082h,000h,082h,0ffh,002h,0c7h	; 863c  ........?.......
	defb 081h,001h,081h,000h,084h,0ffh,002h,0c7h,080h,000h,082h,0ffh,004h,0fch,0f0h,080h	; 864c  ................
	defb 000h,000h,083h,0ffh,000h,03ch,082h,000h,0fdh,0a7h,000h,0fdh,084h,0ffh,002h,03fh	; 865c  .....<.........?
	defb 00fh,000h,084h,0ffh,002h,0c7h,081h,001h,086h,0ffh,000h,0c7h,084h,0ffh,002h,0fch	; 866c  ................
	defb 0f0h,080h,085h,0ffh,001h,03ch,000h,0fdh,08fh,000h,000h,080h,096h,000h,0fdh,086h	; 867c  .....<..........
	defb 0ffh,000h,03fh,086h,0ffh,000h,0c7h,08eh,0ffh,000h,0fch,087h,0ffh,0fdh,000h,00fh	; 868c  ..?.............
	defb 086h,000h,001h,081h,001h,085h,000h,002h,0ffh,0c7h,080h,084h,000h,001h,0f0h,080h	; 869c  ................
	defb 085h,000h,000h,03ch,086h,000h,0fdh,0a7h,0ffh,0fdh,002h,0ffh,03fh,00fh,084h,000h	; 86ac  ...<........?...
	defb 003h,0ffh,0c7h,081h,001h,083h,000h,082h,0ffh,001h,0c7h,080h,082h,000h,003h,0ffh	; 86bc  ................
	defb 0fch,0f0h,080h,083h,000h,002h,0ffh,0ffh,03ch,084h,000h,0fdh,087h,0ffh,087h,0ffh	; 86cc  ........<.......
	defb 087h,000h,083h,000h,083h,0ffh,083h,000h,082h,0ffh,000h,000h,084h,000h,082h,0ffh	; 86dc  ................
	defb 0fdh	; 86ec

; ----------------------------------------------------------------------
; DATOS car_fase_1: Caracteres dos puntos mas abajo
;   0x86ed..0x875e  (113 bytes)
DATA_car_fase_1:
	defb 087h,0ffh,085h,000h,081h,0ffh,085h,000h,081h,0ffh,000h,0ffh,085h,000h,000h,0ffh	; 86ed  ................
	defb 087h,000h,087h,0ffh,081h,00fh,081h,000h,081h,00fh,081h,000h,081h,0f0h,081h,000h	; 86fd  ................
	defb 081h,0f0h,081h,000h,087h,0ffh,087h,000h,0feh,074h,088h,081h,0ffh,081h,000h,081h	; 870d  .........t......
	defb 00fh,081h,000h,081h,0ffh,081h,000h,081h,0f0h,081h,000h,081h,00fh,085h,000h,081h	; 871d  ................
	defb 0f0h,085h,000h,0feh,094h,088h,0feh,047h,087h,0feh,068h,086h,097h,0ffh,0feh,09dh	; 872d  .......G..h.....
	defb 085h,0feh,084h,086h,097h,0ffh,0feh,0bah,085h,0ffh,087h,0ffh,087h,0ffh,081h,0ffh	; 873d  ................
	defb 085h,000h,085h,000h,081h,0ffh,085h,000h,081h,0ffh,000h,0ffh,085h,000h,000h,0ffh	; 874d  ................
	defb 0fdh	; 875d

; ----------------------------------------------------------------------
; DATOS car_fase_2: Cuatro puntos mas abajo
;   0x875e..0x87c5  (103 bytes)
DATA_car_fase_2:
	defb 087h,0ffh,087h,000h,087h,000h,082h,0ffh,084h,000h,087h,000h,087h,0ffh,081h,000h	; 875e  ................
	defb 081h,00fh,081h,000h,081h,00fh,081h,000h,081h,0f0h,081h,000h,081h,0f0h,000h,000h	; 876e  ................
	defb 086h,0ffh,087h,000h,0feh,0b4h,088h,083h,0ffh,081h,000h,081h,00fh,083h,0ffh,081h	; 877e  ................
	defb 000h,081h,0f0h,081h,000h,081h,00fh,083h,000h,081h,000h,081h,0f0h,083h,000h,0feh	; 878e  ................
	defb 0d4h,088h,0feh,0b4h,087h,0feh,08bh,086h,097h,0ffh,0feh,0d2h,085h,0feh,09ah,086h	; 879e  ................
	defb 097h,0ffh,0feh,0deh,085h,0ffh,087h,0ffh,087h,0ffh,083h,0ffh,083h,000h,087h,000h	; 87ae  ................
	defb 087h,000h,082h,0ffh,084h,000h,0fdh	; 87be

; ----------------------------------------------------------------------
; DATOS car_fase_3: Seis puntos mas abajo
;   0x87c5..0x8834  (111 bytes)
DATA_car_fase_3:
	defb 081h,000h,085h,0ffh,087h,000h,087h,000h,081h,000h,082h,0ffh,082h,000h,087h,000h	; 87c5  ................
	defb 087h,0ffh,081h,00fh,081h,000h,081h,00fh,081h,000h,081h,0f0h,081h,000h,081h,0f0h	; 87d5  ................
	defb 081h,000h,082h,000h,084h,0ffh,087h,000h,0feh,0f4h,088h,085h,0ffh,081h,000h,085h	; 87e5  ................
	defb 0ffh,081h,000h,081h,00fh,081h,000h,081h,00fh,081h,000h,081h,0f0h,081h,000h,081h	; 87f5  ................
	defb 0f0h,081h,000h,0feh,014h,089h,0feh,01fh,088h,0feh,0b3h,086h,097h,0ffh,0feh,007h	; 8805  ................
	defb 086h,0feh,0b6h,086h,097h,0ffh,0feh,00eh,086h,0ffh,087h,0ffh,081h,000h,085h,0ffh	; 8815  ................
	defb 085h,0ffh,081h,000h,087h,000h,087h,000h,081h,000h,082h,0ffh,082h,000h,0fdh	; 8825  ...............

; ----------------------------------------------------------------------
; DATOS dib_lados: Los dibujos de los lados: ocho de 32 bytes (el ultimo, 31),
;   izquierdo y derecho por altura
;   0x8834..0x8933  (255 bytes)
DATA_dib_lados:
	defb 085h,000h,001h,01fh,0ffh,086h,000h,000h,003h,001h,000h,01fh,087h,0ffh,000h,01fh	; 8834  ................
	defb 084h,000h,083h,0ffh,000h,003h,082h,000h,084h,0ffh,002h,01fh,000h,000h,0fdh,000h	; 8844  ................
	defb 085h,000h,001h,0f8h,0ffh,086h,000h,000h,0c0h,001h,000h,0f8h,087h,0ffh,000h,0f8h	; 8854  ................
	defb 084h,000h,083h,0ffh,000h,0c0h,082h,000h,084h,0ffh,002h,0f8h,000h,000h,0fdh,000h	; 8864  ................
	defb 000h,01fh,086h,0ffh,001h,000h,003h,085h,0ffh,082h,000h,000h,01fh,083h,0ffh,083h	; 8874  ................
	defb 0ffh,000h,01fh,082h,000h,085h,0ffh,001h,003h,000h,086h,0ffh,000h,01fh,0fdh,000h	; 8884  ................
	defb 000h,0f8h,086h,0ffh,001h,000h,0c0h,085h,0ffh,082h,000h,000h,0f8h,083h,0ffh,083h	; 8894  ................
	defb 0ffh,000h,0f8h,082h,000h,085h,0ffh,001h,0c0h,000h,086h,0ffh,000h,0f8h,0fdh,000h	; 88a4  ................
	defb 081h,000h,000h,01fh,084h,0ffh,082h,000h,000h,003h,083h,0ffh,084h,000h,000h,01fh	; 88b4  ................
	defb 087h,0ffh,001h,01fh,000h,000h,003h,086h,000h,001h,0ffh,01fh,085h,000h,0fdh,000h	; 88c4  ................
	defb 081h,000h,000h,0f8h,084h,0ffh,082h,000h,000h,0c0h,083h,0ffh,084h,000h,000h,0f8h	; 88d4  ................
	defb 087h,0ffh,001h,0f8h,000h,000h,0c0h,086h,000h,001h,0ffh,0f8h,085h,000h,0fdh,000h	; 88e4  ................
	defb 083h,000h,000h,01fh,082h,0ffh,084h,000h,000h,003h,081h,0ffh,086h,000h,081h,01fh	; 88f4  ................
	defb 086h,000h,081h,0ffh,000h,003h,084h,000h,082h,0ffh,000h,01fh,083h,000h,0fdh,000h	; 8904  ................
	defb 083h,000h,000h,0f8h,082h,0ffh,084h,000h,000h,0c0h,081h,0ffh,086h,000h,081h,0f8h	; 8914  ................
	defb 086h,000h,081h,0ffh,000h,0c0h,084h,000h,082h,0ffh,000h,0f8h,083h,000h,0fdh	; 8924  ...............

; ----------------------------------------------------------------------
; DATOS col_fase_0: Colores de la altura 0, y los de la superficie
;   0x8933..0x8991  (94 bytes)
DATA_col_fase_0:
	defb 087h,0a0h,087h,0a0h,087h,0a0h,087h,0a0h,087h,000h,087h,060h,087h,060h,087h,060h	; 8933  ...........`.`.`
	defb 087h,060h,087h,0f7h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 8943  .`...`.`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 8953  .`.`.`.`.`.`.`.`
	defb 087h,060h,087h,060h,0feh,082h,089h,09fh,073h,087h,063h,0d7h,0c7h,09fh,073h,087h	; 8963  .`.`....s.c...s.
	defb 063h,0d7h,0c7h,0fdh,09fh,073h,087h,063h,0fch,058h,09fh,073h,087h,063h,0fdh,087h	; 8973  c....s.c.X.s.c..
	defb 0c7h,087h,0a3h,087h,0c6h,087h,0a3h,083h,0a3h,083h,0a0h,087h,0a0h,0fdh	; 8983  ..............

; ----------------------------------------------------------------------
; DATOS col_fase_1: Colores de la altura 1
;   0x8991..0x89db  (74 bytes)
DATA_col_fase_1:
	defb 087h,0a0h,087h,0a0h,087h,0a0h,087h,0a0h,087h,000h,087h,060h,087h,060h,087h,060h	; 8991  ...........`.`.`
	defb 081h,0a0h,085h,060h,087h,0f7h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 89a1  ...`...`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 89b1  .`.`.`.`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,0feh,0ceh,089h,0feh,06ah,089h,0ffh,087h,0c7h,087h	; 89c1  .`.`.`....j.....
	defb 0a3h,087h,0c6h,087h,0a3h,087h,0a3h,087h,0a0h,0fdh	; 89d1  ..........

; ----------------------------------------------------------------------
; DATOS col_fase_2: Colores de la altura 2
;   0x89db..0x8a25  (74 bytes)
DATA_col_fase_2:
	defb 087h,0a0h,087h,0a0h,087h,0a0h,087h,0a0h,087h,000h,087h,060h,087h,060h,087h,060h	; 89db  ...........`.`.`
	defb 083h,0a0h,083h,060h,087h,0f7h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 89eb  ...`...`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 89fb  .`.`.`.`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,0feh,018h,08ah,0feh,06ah,089h,0ffh,087h,0c7h,087h	; 8a0b  .`.`.`....j.....
	defb 0a3h,087h,0c6h,087h,0a3h,087h,0a3h,087h,0a0h,0fdh	; 8a1b  ..........

; ----------------------------------------------------------------------
; DATOS col_fase_3: Colores de la altura 3
;   0x8a25..0x8a71  (76 bytes)
DATA_col_fase_3:
	defb 087h,0a0h,087h,0a0h,087h,0a0h,087h,0a0h,087h,000h,087h,060h,087h,060h,087h,060h	; 8a25  ...........`.`.`
	defb 085h,0a0h,081h,060h,087h,0f7h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 8a35  ...`...`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h,087h,060h	; 8a45  .`.`.`.`.`.`.`.`
	defb 087h,060h,087h,060h,087h,060h,0feh,062h,08ah,0feh,06ah,089h,0ffh,087h,0c7h,087h	; 8a55  .`.`.`.b..j.....
	defb 0a3h,087h,0c6h,087h,0a3h,087h,0a3h,081h,0a3h,085h,0a0h,0fdh	; 8a65  ............

; ----------------------------------------------------------------------
; DATOS nom_activision: Donde va "Activision" en la ultima fila
;   0x8a71..0x8a7e  (13 bytes)
DATA_nom_activision:
	defb 082h,030h,006h,031h,032h,033h,034h,035h,036h,037h,095h,038h,0ffh	; 8a71  .0.1234567.8.

; ----------------------------------------------------------------------
; DATOS col_activision: Sus colores: la raya de arco iris y blanco
;   0x8a7e..0x8a95  (23 bytes)
DATA_col_activision:
	defb 002h,000h,0f6h,0f6h,081h,0fbh,081h,0fch,080h,0f5h,002h,000h,0f6h,0f6h,081h,0fbh	; 8a7e  ................
	defb 081h,0fch,080h,0f5h,0bfh,0f0h,0ffh	; 8a8e

; ----------------------------------------------------------------------
; DATOS dib_activision: Sus nueve caracteres
;   0x8a95..0x8ad9  (68 bytes)
DATA_dib_activision:
	defb 087h,000h,037h,000h,000h,001h,003h,007h,00fh,01ch,038h,000h,0f7h,0f0h,0b3h,036h	; 8a95  ..7.......8....6
	defb 0f6h,036h,033h,000h,0ffh,030h,0b6h,036h,036h,036h,0b6h,000h,0c3h,0c6h,0cdh,0d9h	; 8aa5  .63..0.666......
	defb 0f1h,0e1h,0c1h,000h,0ffh,000h,09eh,0b0h,09ch,086h,0bch,000h,0c0h,000h,0ceh,0dbh	; 8ab5  ................
	defb 0dbh,0dbh,0ceh,000h,000h,000h,066h,076h,07eh,06eh,066h,087h,000h,002h,0f1h,05bh	; 8ac5  ......fv~nf....[
	defb 055h,084h,000h,0ffh	; 8ad5

; ----------------------------------------------------------------------
; DATOS harry_anda_0: Harry, cinco pasos de andar: cabeza, cuerpo y piernas
;   0x8ad9..0x8b20  (71 bytes)
DATA_harry_anda_0:
	defb 086h,000h,000h,001h,084h,000h,000h,008h,086h,000h,002h,060h,060h,0c0h,082h,000h	; 8ad9  ...........``...
	defb 000h,004h,083h,000h,083h,000h,082h,001h,002h,000h,003h,00fh,082h,00dh,002h,005h	; 8ae9  ................
	defb 001h,001h,083h,000h,004h,0e0h,080h,080h,000h,0c0h,082h,0e0h,081h,0f8h,081h,0e0h	; 8af9  ................
	defb 007h,001h,003h,003h,007h,0feh,0f8h,080h,080h,087h,000h,003h,0e0h,0f0h,0f8h,01ch	; 8b09  ................
	defb 083h,00ch,000h,00fh,086h,000h,0ffh	; 8b19

; ----------------------------------------------------------------------
; DATOS harry_anda_1: El segundo
;   0x8b20..0x8b67  (71 bytes)
DATA_harry_anda_1:
	defb 086h,000h,000h,001h,085h,000h,000h,001h,085h,000h,002h,060h,060h,0c0h,084h,000h	; 8b20  ...........``...
	defb 002h,010h,080h,000h,083h,000h,082h,001h,008h,000h,003h,007h,00eh,00dh,007h,003h	; 8b30  ................
	defb 002h,003h,083h,000h,003h,0e0h,080h,080h,000h,083h,0c0h,003h,0e0h,0e0h,040h,0c0h	; 8b40  ..............@.
	defb 008h,003h,003h,001h,001h,003h,007h,01eh,018h,010h,086h,000h,004h,0c0h,0c0h,0e0h	; 8b50  ................
	defb 0f0h,070h,084h,030h,085h,000h,0ffh	; 8b60

; ----------------------------------------------------------------------
; DATOS harry_anda_2: El tercero
;   0x8b67..0x8baf  (72 bytes)
DATA_harry_anda_2:
	defb 086h,000h,000h,001h,085h,000h,000h,001h,085h,000h,002h,060h,060h,0c0h,085h,000h	; 8b67  ...........``...
	defb 001h,080h,000h,083h,000h,082h,001h,008h,000h,001h,003h,003h,007h,007h,003h,002h	; 8b77  ................
	defb 003h,083h,000h,004h,0e0h,080h,080h,000h,0c0h,084h,0e0h,001h,040h,0c0h,081h,003h	; 8b87  ............@...
	defb 082h,001h,004h,00fh,00dh,009h,001h,001h,085h,000h,005h,0c0h,0e0h,0f0h,0f0h,0e0h	; 8b97  ................
	defb 0c0h,082h,080h,000h,0e0h,085h,000h,0ffh	; 8ba7  ........

; ----------------------------------------------------------------------
; DATOS harry_anda_3: El cuarto
;   0x8baf..0x8bf6  (71 bytes)
DATA_harry_anda_3:
	defb 086h,000h,000h,001h,085h,000h,000h,010h,085h,000h,002h,060h,060h,0c0h,082h,000h	; 8baf  ...........``...
	defb 000h,004h,083h,000h,083h,000h,082h,001h,003h,000h,003h,00fh,01fh,082h,01bh,001h	; 8bbf  ................
	defb 00bh,003h,083h,000h,004h,0e0h,080h,080h,000h,0c0h,082h,0e0h,003h,0f8h,0f0h,0c0h	; 8bcf  ................
	defb 0c0h,083h,003h,005h,007h,006h,00ch,018h,018h,01ch,085h,000h,002h,0c0h,0f8h,0fch	; 8bdf  ................
	defb 082h,00ch,000h,00eh,088h,000h,0ffh	; 8bef

; ----------------------------------------------------------------------
; DATOS harry_anda_4: El quinto
;   0x8bf6..0x8c3e  (72 bytes)
DATA_harry_anda_4:
	defb 086h,000h,000h,001h,084h,000h,000h,010h,086h,000h,002h,060h,060h,0c0h,081h,000h	; 8bf6  ...........``...
	defb 000h,001h,084h,000h,083h,000h,082h,001h,008h,000h,007h,01fh,039h,033h,033h,023h	; 8c06  ............933#
	defb 003h,003h,083h,000h,008h,0e0h,080h,080h,000h,0e0h,0e0h,0f0h,0deh,0cch,082h,0c0h	; 8c16  ................
	defb 008h,003h,003h,007h,006h,00eh,01ch,070h,040h,040h,086h,000h,003h,0c0h,0e0h,0f0h	; 8c26  .......p@@......
	defb 038h,082h,018h,000h,01eh,087h,000h,0ffh	; 8c36  8.......

; ----------------------------------------------------------------------
; DATOS harry_quieto: Harry quieto
;   0x8c3e..0x8c7e  (64 bytes)
DATA_harry_quieto:
	defb 086h,000h,000h,003h,085h,000h,000h,001h,085h,000h,002h,0c0h,0c0h,080h,084h,000h	; 8c3e  ................
	defb 002h,008h,080h,000h,083h,000h,082h,003h,008h,000h,003h,007h,00eh,00dh,006h,007h	; 8c4e  ................
	defb 002h,003h,083h,000h,000h,0c0h,082h,000h,000h,080h,082h,0c0h,003h,0d0h,0d0h,040h	; 8c5e  ...............@
	defb 0c0h,081h,003h,087h,001h,085h,000h,086h,0c0h,002h,070h,000h,0c0h,085h,000h,0ffh	; 8c6e  ..........p.....

; ----------------------------------------------------------------------
; DATOS harry_escalera: Harry en la escalera
;   0x8c7e..0x8cb8  (58 bytes)
DATA_harry_escalera:
	defb 086h,000h,002h,001h,000h,001h,08ch,000h,002h,080h,0c0h,080h,085h,000h,085h,000h	; 8c7e  ................
	defb 009h,001h,002h,003h,018h,019h,01fh,00fh,007h,003h,003h,085h,000h,009h,080h,040h	; 8c8e  ...............@
	defb 000h,000h,080h,0e0h,0f0h,0f0h,0e0h,0c0h,007h,007h,00fh,01fh,018h,00ch,006h,006h	; 8c9e  ................
	defb 01eh,087h,000h,08ah,0c0h,000h,0f0h,083h,000h,0ffh	; 8cae  ..........

; ----------------------------------------------------------------------
; DATOS harry_salta: Harry en el aire
;   0x8cb8..0x8cf4  (60 bytes)
DATA_harry_salta:
	defb 087h,000h,000h,003h,084h,000h,000h,060h,086h,000h,004h,0c0h,0c0h,080h,000h,001h	; 8cb8  .......`........
	defb 084h,000h,084h,000h,082h,003h,007h,000h,00fh,03fh,073h,063h,063h,003h,023h,084h	; 8cc8  .........?scc.#.
	defb 000h,000h,0c0h,082h,000h,006h,0c0h,0e0h,062h,0beh,09ch,0c0h,0c0h,003h,003h,0e7h	; 8cd8  ........b.......
	defb 03eh,018h,08bh,000h,003h,0f8h,018h,018h,01eh,08bh,000h,0ffh	; 8ce8  >...........

; ----------------------------------------------------------------------
; DATOS harry_nada_cabeza: La cabeza nadando
;   0x8cf4..0x8cfd  (9 bytes)
DATA_harry_nada_cabeza:
	defb 097h,000h,002h,00ch,00ch,030h,084h,000h,0ffh	; 8cf4  .....0...

; ----------------------------------------------------------------------
; DATOS harry_nada_0: Harry nada, cuatro cuerpos y otro mas
;   0x8cfd..0x8d12  (21 bytes)
DATA_harry_nada_0:
	defb 08ah,000h,004h,001h,007h,00eh,009h,001h,086h,000h,008h,03ch,030h,030h,000h,0ffh	; 8cfd  ...........<00..
	defb 0fch,0e0h,0e0h,0e0h,0ffh	; 8d0d

; ----------------------------------------------------------------------
; DATOS harry_nada_1: El segundo
;   0x8d12..0x8d29  (23 bytes)
DATA_harry_nada_1:
	defb 088h,000h,006h,002h,003h,001h,000h,000h,003h,003h,086h,000h,008h,03ch,030h,030h	; 8d12  .............<00
	defb 080h,0f8h,0feh,0eeh,0e0h,0e0h,0ffh	; 8d22

; ----------------------------------------------------------------------
; DATOS harry_nada_2: El tercero
;   0x8d29..0x8d3a  (17 bytes)
DATA_harry_nada_2:
	defb 087h,000h,082h,001h,08bh,000h,008h,0bch,030h,0b0h,080h,0f0h,0f8h,0fch,0ech,0e6h	; 8d29  ........0.......
	defb 0ffh	; 8d39

; ----------------------------------------------------------------------
; DATOS harry_nada_3: El cuarto
;   0x8d3a..0x8d4b  (17 bytes)
DATA_harry_nada_3:
	defb 08ch,000h,082h,001h,086h,000h,008h,03ch,030h,070h,0c0h,0f0h,0f0h,0f0h,0f0h,0f8h	; 8d3a  .......<0p......
	defb 0ffh	; 8d4a

; ----------------------------------------------------------------------
; DATOS harry_nada_4: El quinto dibujo, que no entra en ningun paso
;   0x8d4b..0x8d62  (23 bytes)
DATA_harry_nada_4:
	defb 089h,000h,005h,003h,007h,00fh,01bh,01bh,01fh,085h,000h,009h,0f0h,0c0h,0c3h,007h	; 8d4b  ................
	defb 0c6h,0feh,0e0h,0e0h,0e0h,0c0h,0ffh	; 8d5b

; ----------------------------------------------------------------------
; DATOS dib_bichos: Los dibujos de los bichos, el oro, la cruz y la orilla
;   0x8d62..0x8eee  (396 bytes)
DATA_dib_bichos:
	defb 01fh,000h,000h,000h,000h,080h,088h,0a2h,0a8h,0aah,02ah,002h,000h,000h,000h,000h	; 8d62  ..........*.....
	defb 000h,000h,000h,000h,000h,008h,088h,028h,0a8h,0a8h,0a0h,000h,000h,000h,000h,000h	; 8d72  .......(........
	defb 000h,01fh,000h,000h,000h,000h,008h,002h,000h,00ah,02ah,0a2h,0a0h,080h,020h,000h	; 8d82  ..........*... .
	defb 000h,000h,000h,000h,000h,000h,080h,000h,000h,080h,0a0h,028h,028h,008h,020h,000h	; 8d92  ...........((. .
	defb 000h,000h,01fh,000h,003h,000h,0c3h,000h,033h,000h,003h,000h,00fh,03fh,0ffh,0ffh	; 8da2  ........3....?..
	defb 0ffh,0ffh,000h,000h,000h,000h,00ch,000h,030h,000h,000h,000h,0fch,0fch,0fch,0fch	; 8db2  ........0.......
	defb 0f0h,0c0h,000h,01fh,000h,000h,003h,000h,033h,000h,00ch,000h,000h,00fh,03fh,0ffh	; 8dc2  ........3.....?.
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,030h,000h,0c0h,000h,000h,0fch,0fch,0fch	; 8dd2  ........0.......
	defb 0fch,0f0h,0c0h,000h,088h,000h,006h,00fh,00ch,0fch,0c0h,0fch,00ch,00fh,088h,000h	; 8de2  ................
	defb 006h,0c0h,0c0h,0fch,00ch,0fch,0c0h,0c0h,086h,000h,000h,0f0h,087h,0ffh,088h,000h	; 8df2  ................
	defb 000h,0f0h,085h,0ffh,087h,000h,001h,003h,07fh,085h,0ffh,084h,000h,002h,001h,007h	; 8e02  ................
	defb 03fh,087h,0ffh,002h,000h,03ch,0c3h,08ch,000h,002h,00fh,030h,0c0h,08ch,000h,002h	; 8e12  ?....<.....0....
	defb 000h,0c3h,03ch,08ch,000h,002h,000h,0cfh,030h,08ch,000h,085h,000h,001h,003h,007h	; 8e22  ..<.....0.......
	defb 097h,000h,01fh,0f3h,03ch,03fh,00fh,000h,000h,0fch,003h,000h,000h,000h,000h,000h	; 8e32  ....<?..........
	defb 000h,000h,000h,000h,0c0h,000h,000h,000h,000h,003h,000h,000h,000h,000h,000h,000h	; 8e42  ................
	defb 000h,000h,000h,083h,000h,001h,03ch,0ffh,08dh,000h,001h,0cch,03fh,089h,000h,01fh	; 8e52  ......<.....?...
	defb 000h,000h,000h,00fh,000h,000h,000h,03ch,03fh,0f3h,0fch,000h,000h,000h,000h,000h	; 8e62  .......<?.......
	defb 000h,000h,000h,000h,000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h	; 8e72  ................
	defb 083h,000h,002h,03ch,0ffh,0ffh,08ch,000h,002h,0cch,03fh,0c3h,088h,000h,084h,000h	; 8e82  ...<......?.....
	defb 00ah,03fh,0f3h,0c0h,0c3h,0c0h,0f0h,0ffh,03fh,00fh,00fh,0c0h,085h,000h,009h,0c0h	; 8e92  .?......?.......
	defb 0c0h,000h,00ch,03ch,0c0h,0c0h,0f3h,00ch,033h,085h,000h,009h,03fh,0f3h,0c0h,0c3h	; 8ea2  ...<....3...?...
	defb 0f0h,0ffh,03fh,00fh,00fh,030h,086h,000h,008h,0c0h,0c0h,00ch,030h,0cch,0c0h,0f0h	; 8eb2  ..?..0......0...
	defb 00fh,0c3h,008h,000h,000h,000h,000h,00fh,03fh,03fh,03ch,00fh,089h,000h,005h,00ch	; 8ec2  ........??<.....
	defb 0ffh,0ffh,030h,030h,00ch,086h,000h,008h,000h,00fh,03fh,03fh,03ch,030h,0f0h,0c0h	; 8ed2  ..00......??<0..
	defb 0c0h,086h,000h,004h,00ch,0ffh,0ffh,030h,0f0h,08ah,000h,0ffh	; 8ee2  .......0....

; ----------------------------------------------------------------------
; DATOS harry_globo_der: Harry colgado, a la derecha: cabeza y brazos
;   0x8eee..0x8f1a  (44 bytes)
DATA_harry_globo_der:
	defb 087h,000h,000h,003h,084h,000h,000h,060h,083h,000h,005h,002h,006h,000h,0c0h,0c0h	; 8eee  .......`........
	defb 080h,086h,000h,084h,000h,082h,003h,007h,000h,00fh,03fh,073h,063h,063h,003h,023h	; 8efe  ..........?scc.#
	defb 084h,000h,005h,0c6h,006h,00ch,00ch,0f8h,0e0h,084h,0c0h,0ffh	; 8f0e  ............

; ----------------------------------------------------------------------
; DATOS harry_globo_izq: Lo mismo a la izquierda
;   0x8f1a..0x8f44  (42 bytes)
DATA_harry_globo_izq:
	defb 082h,000h,005h,040h,060h,000h,003h,003h,001h,08eh,000h,000h,0c0h,084h,000h,000h	; 8f1a  ...@`...........
	defb 006h,085h,000h,005h,063h,060h,030h,030h,01fh,007h,084h,003h,084h,000h,082h,0c0h	; 8f2a  ....c`00........
	defb 007h,000h,0f0h,0fch,0ceh,0c6h,0c6h,0c0h,0c4h,0ffh	; 8f3a  ..........

; ----------------------------------------------------------------------
; DATOS tabla_harry: Los ocho dibujos de Harry
;   0x8f44..0x8f54  (16 bytes)
DATA_tabla_harry:
	defw 08ad9h,08b20h,08b67h,08bafh,08bf6h,08c3eh,08c7eh,08cb8h	; 8f44

; ----------------------------------------------------------------------
; DATOS sprites_de_entrada: Los sprites con que empieza la pantalla
;   0x8f54..0x8f74  (32 bytes)
DATA_sprites_de_entrada:
	defb 0b8h,000h,000h,000h	; 8f54
	defb 0b8h,018h,0a0h,001h	; 8f58
	defb 0b8h,000h,000h,000h	; 8f5c
	defb 0b8h,000h,000h,000h	; 8f60
	defb 000h,000h,000h,000h	; 8f64
	defb 000h,000h,000h,000h	; 8f68
	defb 000h,000h,000h,000h	; 8f6c
	defb 000h,000h,000h,000h	; 8f70

; ----------------------------------------------------------------------
; DATOS harry_de_entrada: Harry al empezar: Y, X, dibujo y color
;   0x8f74..0x8f84  (16 bytes)
DATA_harry_de_entrada:
	defb 050h,038h,028h,00bh	; 8f74
	defb 050h,038h,014h,006h	; 8f78
	defb 060h,038h,000h,00ch	; 8f7c
	defb 0b8h,000h,000h,000h	; 8f80

; ----------------------------------------------------------------------
; DATOS dib_rata: La rata, dos dibujos
;   0x8f84..0x8fb1  (45 bytes)
DATA_dib_rata:
	defb 087h,000h,007h,03ch,0c3h,0c0h,0c0h,0ffh,03fh,03fh,00ch,087h,000h,007h,000h,000h	; 8f84  ...<....??......
	defb 000h,030h,0fch,0ffh,0f0h,030h,087h,000h,007h,00fh,030h,030h,030h,03fh,03fh,03fh	; 8f94  .0...0....000???
	defb 030h,087h,000h,007h,000h,0c0h,000h,030h,0fch,0ffh,0f0h,0c0h,0ffh	; 8fa4  0......0.....

; ----------------------------------------------------------------------
; DATOS piernas_nada_der_0: Las piernas nadando a la derecha
;   0x8fb1..0x8fc2  (17 bytes)
DATA_piernas_nada_der_0:
	defb 007h,003h,03fh,023h,006h,00ch,038h,020h,020h,087h,000h,001h,0c0h,080h,08dh,000h	; 8fb1  ..?#..8  .......
	defb 0ffh	; 8fc1

; ----------------------------------------------------------------------
; DATOS piernas_nada_der_1: El otro dibujo
;   0x8fc2..0x8fd1  (15 bytes)
DATA_piernas_nada_der_1:
	defb 005h,003h,007h,03fh,05ch,010h,020h,089h,000h,001h,0c0h,080h,08dh,000h,0ffh	; 8fc2  ...?\. ........

; ----------------------------------------------------------------------
; DATOS piernas_nada_izq_0: A la izquierda
;   0x8fd1..0x8fe2  (17 bytes)
DATA_piernas_nada_izq_0:
	defb 001h,003h,001h,08dh,000h,007h,0c0h,0fch,0c4h,060h,030h,01ch,004h,004h,087h,000h	; 8fd1  .........`0.....
	defb 0ffh	; 8fe1

; ----------------------------------------------------------------------
; DATOS piernas_nada_izq_1: El otro dibujo
;   0x8fe2..0x8ff1  (15 bytes)
DATA_piernas_nada_izq_1:
	defb 001h,003h,001h,08dh,000h,005h,0c0h,0e0h,0fch,03ah,008h,004h,089h,000h,0ffh	; 8fe2  .........:.....

; ----------------------------------------------------------------------
; DATOS tabla_nada: Los cuerpos nadando; la quinta entrada no la usa el paso,
;   que va de 0 a 3
;   0x8ff1..0x8ffb  (10 bytes)
DATA_tabla_nada:
	defw 08cfdh,08d12h,08d29h,08d3ah,08d4bh	; 8ff1

; ----------------------------------------------------------------------
; DATOS dib_quickclaw_1: Quickclaw, primer dibujo
;   0x8ffb..0x9040  (69 bytes)
DATA_dib_quickclaw_1:
	defb 01fh,000h,000h,008h,01ch,038h,030h,070h,0e1h,0c1h,0c1h,0c1h,073h,01fh,003h,001h	; 8ffb  .....80p....s...
	defb 003h,0cch,0feh,0f3h,0ffh,0ffh,0f3h,0f8h,0fch,0ffh,0ffh,0f8h,0f0h,0f8h,0fch,0feh	; 900b  ................
	defb 0fch,00fh,000h,000h,000h,0c0h,0c0h,080h,060h,030h,0f0h,080h,000h,000h,000h,000h	; 901b  ........`0......
	defb 000h,000h,08fh,000h,004h,00fh,007h,003h,003h,03fh,08ah,000h,004h,03ch,038h,030h	; 902b  .........?...<80
	defb 030h,03fh,08ah,000h,0ffh	; 903b

; ----------------------------------------------------------------------
; DATOS dib_quickclaw_2: Quickclaw, segundo dibujo
;   0x9040..0x9083  (67 bytes)
DATA_dib_quickclaw_2:
	defb 01fh,000h,000h,0c0h,070h,038h,01ch,00ch,00dh,01dh,039h,031h,03bh,01fh,003h,003h	; 9040  ....p8....91;...
	defb 00fh,0cch,0feh,0f3h,0ffh,0ffh,0f3h,0f8h,0fch,0ffh,0ffh,0f8h,0f0h,0f8h,0feh,0cfh	; 9050  ................
	defb 003h,00fh,000h,000h,000h,0c0h,0c0h,080h,060h,030h,0f0h,080h,000h,000h,000h,000h	; 9060  ........`0......
	defb 000h,000h,08fh,000h,004h,01ch,00fh,007h,003h,03fh,08ah,000h,004h,00eh,03ch,038h	; 9070  .........?....<8
	defb 030h,03fh,0ffh	; 9080

; ----------------------------------------------------------------------
; DATOS dib_diamante: El anillo del diamante
;   0x9083..0x90a4  (33 bytes)
DATA_dib_diamante:
	defb 007h,003h,00fh,03ch,030h,030h,030h,03ch,00fh,087h,000h,007h,000h,0c0h,0f0h,030h	; 9083  ...<000<.......0
	defb 030h,030h,0f0h,0c0h,094h,000h,002h,00fh,03fh,00fh,08ch,000h,002h,0c0h,0f0h,0c0h	; 9093  00......?.......
	defb 0ffh	; 90a3

; ----------------------------------------------------------------------
; DATOS dib_rhonda: Rhonda
;   0x90a4..0x90c5  (33 bytes)
DATA_dib_rhonda:
	defb 086h,000h,003h,002h,003h,003h,006h,094h,000h,085h,000h,009h,00fh,00dh,01ch,01ch	; 90a4  ................
	defb 000h,00eh,01eh,016h,01eh,00eh,08fh,000h,084h,006h,002h,007h,004h,007h,097h,000h	; 90b4  ................
	defb 0ffh	; 90c4

; ----------------------------------------------------------------------
; DATOS dib_globo: El globo, su cesta de cuerdas y el cordel
;   0x90c5..0x9113  (78 bytes)
DATA_dib_globo:
	defb 084h,000h,007h,007h,01fh,03fh,000h,000h,03fh,01fh,007h,082h,001h,084h,000h,00ah	; 90c5  .....?..?.......
	defb 0e0h,0f8h,0fch,000h,000h,0fch,0f8h,0e0h,080h,080h,0e0h,087h,000h,001h,03fh,03fh	; 90d5  ..............??
	defb 08dh,000h,001h,0fch,0fch,085h,000h,00fh,001h,002h,004h,008h,008h,008h,004h,002h	; 90e5  ................
	defb 001h,001h,001h,002h,004h,008h,010h,030h,08fh,000h,08fh,000h,00fh,080h,040h,020h	; 90f5  .......0......@ 
	defb 010h,010h,010h,020h,040h,080h,080h,080h,040h,020h,010h,008h,00ch,0ffh	; 9105  ... @...@ ....

; ----------------------------------------------------------------------
; DATOS tabla_celdas: Por cada tipo de celda, sus filas y la rutina que la
;   pinta
;   0x9113..0x9153  (64 bytes)
DATA_tabla_celdas:
	defw 09224h,0b978h	; 9113  -> DATA_filas_entera celda_entera
	defw 092c8h,0b9e6h	; 9117  -> DATA_filas_agujero celda_con_agujero
	defw 09362h,0ba25h	; 911b  -> DATA_filas_escalera celda_con_escalera
	defw 0940fh,0ba8bh	; 911f  -> DATA_filas_tres_huecos celda_tres_huecos
	defw 0955bh,0bc56h	; 9123  -> DATA_filas_abierta celda_sin_techo
	defw 0955bh,0bbc7h	; 9127  -> DATA_filas_abierta celda_abierta
	defw 0948fh,0bc29h	; 912b  -> DATA_filas_repisa celda_con_repisa
	defw 097eah,0bc56h	; 912f  -> DATA_filas_chorro celda_sin_techo
	defw 09519h,0bbe1h	; 9133  -> DATA_filas_bajo_agua celda_bajo_agua
	defw 0953ah,0bbf8h	; 9137  -> DATA_filas_maciza celda_maciza
	defw 0987ch,0badeh	; 913b  -> 0x987c celda_de_catarata
	defw 09894h,0bb04h	; 913f  -> DATA_filas_orilla_izq celda_orilla_izquierda
	defw 0980bh,0baaah	; 9143  -> DATA_filas_agua celda_de_agua
	defw 098bch,0bb7dh	; 9147  -> DATA_filas_orilla_der celda_orilla_derecha
	defw 0980bh,0baaah	; 914b  -> DATA_filas_agua celda_de_agua
	defw 0955bh,0bc56h	; 914f  -> DATA_filas_abierta celda_sin_techo

; ----------------------------------------------------------------------
; DATOS nom_vacia: Dos filas en blanco para la tabla de nombres
;   0x9153..0x9158  (5 bytes)
DATA_nom_vacia:
	defb 09fh,009h,09fh,009h,0ffh	; 9153

; ----------------------------------------------------------------------
; DATOS inicio_lados: Donde empiezan los lados de cada altura, contando desde
;   su propio byte
;   0x9158..0x915c  (4 bytes)
DATA_inicio_lados:
	defb 004h,035h,066h,097h	; 9158

; ----------------------------------------------------------------------
; DATOS lados_pared: Los lados: por cada altura, cinco tiras del izquierdo y
;   cinco del derecho, de cinco caracteres. La primera hace tambien de tira
;   vacia
;   0x915c..0x9224  (200 bytes)
DATA_lados_pared:
	defb 0fdh,0fch,003h,0fdh,000h,002h,014h,015h,004h,0fdh,002h,005h,005h,016h,0fdh,002h,005h,005h,005h,0fdh,002h,019h,018h,017h,0fdh	; 915c  .........................
	defb 0fdh,0fch,003h,0fdh,000h,002h,004h,00bh,00ah,0fdh,002h,00ch,005h,005h,0fdh,002h,005h,005h,005h,0fdh,002h,00dh,00eh,00fh,0fdh	; 9175  .........................
	defb 0fdh,0fch,003h,0fdh,000h,0fdh,0fch,003h,0fdh,000h,002h,014h,015h,016h,0fdh,002h,005h,005h,005h,0fdh,002h,019h,018h,017h,0fdh	; 918e  .........................
	defb 0fdh,0fch,003h,0fdh,000h,0fdh,0fch,003h,0fdh,000h,002h,00ch,00bh,00ah,0fdh,002h,005h,005h,005h,0fdh,002h,00dh,00eh,00fh,0fdh	; 91a7  .........................
	defb 002h,019h,018h,004h,0fdh,0fdh,0fch,003h,0fdh,000h,002h,014h,015h,016h,0fdh,002h,005h,005h,005h,0fdh,002h,005h,005h,017h,0fdh	; 91c0  .........................
	defb 002h,004h,00eh,00fh,0fdh,0fdh,0fch,003h,0fdh,000h,002h,00ch,00bh,00ah,0fdh,002h,005h,005h,005h,0fdh,002h,00dh,005h,005h,0fdh	; 91d9  .........................
	defb 002h,019h,018h,017h,0fdh,0fdh,0fch,003h,0fdh,000h,002h,014h,015h,016h,0fdh,002h,005h,005h,005h,0fdh,002h,005h,005h,005h,0fdh	; 91f2  .........................
	defb 002h,00dh,00eh,00fh,0fdh,0fdh,0fch,003h,0fdh,000h,002h,00ch,00bh,00ah,0fdh,002h,005h,005h,005h,0fdh,002h,005h,005h,005h,0fdh	; 920b  .........................

; ----------------------------------------------------------------------
; DATOS filas_entera: Filas de la celda de techo entero
;   0x9224..0x92c8  (164 bytes)
DATA_filas_entera:
	defb 0fbh,03dh,0e1h,0ffh,0fbh,03fh,0e1h,0ffh,01fh,025h,026h,02eh,028h,029h,02ah,02bh	; 9224  .=...?...%&.()*+
	defb 02ch,02dh,02eh,025h,026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,025h,026h,027h	; 9234  ,-.%&'()*+,-.%&'
	defb 028h,029h,02ah,02bh,02ch,02dh,02eh,025h,026h,0ffh,0fbh,03bh,0e1h,0ffh,0f9h,084h	; 9244  ()*+,-.%&..;....
	defb 095h,0fah,054h,0e1h,004h,002h,035h,036h,03eh,019h,038h,039h,03ah,03bh,03ch,03dh	; 9254  ..T...56>.89:;<=
	defb 03eh,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh,03eh,035h,036h,037h,038h,039h	; 9264  >56789:;<=>56789
	defb 03ah,03bh,03ch,03dh,0fah,06dh,0e1h,004h,002h,03eh,035h,036h,0fdh,0fah,04fh,0e1h	; 9274  :;<=.m...>56..O.
	defb 002h,082h,001h,08bh,001h,001h,01eh,01fh,08bh,001h,0fah,068h,0e1h,002h,082h,001h	; 9284  ...........h....
	defb 0fdh,0fah,054h,0e1h,002h,082h,004h,099h,004h,0fah,06dh,0e1h,002h,082h,004h,0fdh	; 9294  ..T.......m.....
	defb 0fah,04fh,0e1h,002h,082h,001h,099h,001h,0fah,068h,0e1h,002h,082h,001h,0fdh,09fh	; 92a4  .O.......h......
	defb 000h,0fdh,0fah,04fh,0e1h,002h,082h,01dh,099h,01dh,0fah,068h,0e1h,002h,082h,01dh	; 92b4  ...O.......h....
	defb 0fdh,09fh,01bh,0fdh	; 92c4

; ----------------------------------------------------------------------
; DATOS filas_agujero: Filas de la celda con agujero
;   0x92c8..0x9362  (154 bytes)
DATA_filas_agujero:
	defb 0fbh,03dh,0e1h,0ffh,0fbh,03fh,0e1h,0ffh,01fh,025h,026h,027h,028h,029h,02ah,02bh	; 92c8  .=...?...%&'()*+
	defb 02ch,02dh,02eh,025h,026h,027h,02ch,02dh,008h,008h,026h,02dh,02eh,025h,026h,027h	; 92d8  ,-.%&',-..&-.%&'
	defb 028h,029h,02ah,02bh,02ch,02dh,02eh,025h,026h,0ffh,0fbh,03bh,0e1h,0ffh,0f9h,084h	; 92e8  ()*+,-.%&..;....
	defb 095h,0fah,054h,0e1h,004h,002h,035h,036h,037h,019h,038h,039h,03ah,03bh,03ch,03dh	; 92f8  ..T...567.89:;<=
	defb 03eh,035h,036h,037h,03ch,03dh,03fh,03fh,036h,03dh,03eh,035h,036h,037h,038h,039h	; 9308  >567<=??6=>56789
	defb 03ah,03bh,03ch,03dh,0fah,06dh,0e1h,004h,002h,03eh,035h,036h,0fdh,0fah,04fh,0e1h	; 9318  :;<=.m...>56..O.
	defb 002h,082h,001h,08bh,001h,0fbh,041h,0e1h,08bh,001h,0fah,068h,0e1h,002h,082h,001h	; 9328  ......A....h....
	defb 0fdh,08eh,000h,081h,003h,08eh,000h,0fdh,0fah,04fh,0e1h,002h,082h,01dh,08bh,01dh	; 9338  .........O......
	defb 081h,01eh,08bh,01dh,0fah,068h,0e1h,002h,082h,01dh,0fdh,000h,08eh,01bh,081h,01fh	; 9348  .....h..........
	defb 08eh,01bh,0fdh,081h,002h,0fdh,001h,01eh,01fh,0fdh	; 9358  ..........

; ----------------------------------------------------------------------
; DATOS filas_escalera: Filas de la celda con escalera
;   0x9362..0x940f  (173 bytes)
DATA_filas_escalera:
	defb 0fbh,03dh,0e1h,0ffh,0fbh,03fh,0e1h,0ffh,009h,025h,026h,027h,028h,029h,02ah,02bh	; 9362  .=...?...%&'()*+
	defb 02ch,02dh,02eh,009h,025h,026h,027h,02ch,02dh,008h,008h,026h,02dh,02eh,009h,025h	; 9372  ,-..%&',-..&-..%
	defb 026h,027h,028h,029h,02ah,02bh,02ch,02dh,02eh,001h,025h,026h,0ffh,0fbh,03bh,0e1h	; 9382  &'()*+,-..%&..;.
	defb 0ffh,0fah,059h,0e1h,002h,082h,004h,08bh,004h,001h,006h,007h,08bh,004h,0fah,072h	; 9392  ..Y............r
	defb 0e1h,002h,082h,004h,0ffh,0fah,05eh,0e1h,002h,082h,004h,08bh,004h,001h,006h,007h	; 93a2  ......^.........
	defb 08bh,004h,0fah,077h,0e1h,002h,082h,004h,0ffh,0fah,063h,0e1h,002h,082h,004h,08bh	; 93b2  ...w......c.....
	defb 004h,001h,006h,007h,08bh,004h,0fah,07ch,0e1h,002h,082h,004h,0ffh,0fah,054h,0e1h	; 93c2  .......|......T.
	defb 004h,002h,035h,036h,037h,019h,038h,039h,03ah,03bh,03ch,03dh,03eh,035h,036h,037h	; 93d2  ..567.89:;<=>567
	defb 03ch,03dh,010h,011h,036h,03dh,03eh,035h,036h,037h,038h,039h,03ah,03bh,03ch,03dh	; 93e2  <=..6=>56789:;<=
	defb 0fah,06dh,0e1h,004h,002h,03eh,035h,036h,0fdh,0fah,054h,0e1h,002h,082h,004h,08bh	; 93f2  .m...>56..T.....
	defb 004h,001h,010h,011h,08bh,004h,0fah,06dh,0e1h,002h,082h,004h,0fdh	; 9402  .......m.....

; ----------------------------------------------------------------------
; DATOS filas_tres_huecos: Filas de la celda con tres huecos
;   0x940f..0x948f  (128 bytes)
DATA_filas_tres_huecos:
	defb 0fah,04fh,0e1h,002h,082h,001h,086h,001h,081h,004h,082h,001h,0fbh,041h,0e1h,082h	; 940f  .O...........A..
	defb 001h,081h,004h,086h,001h,0fah,068h,0e1h,002h,082h,001h,0ffh,089h,000h,081h,004h	; 941f  ......h.........
	defb 082h,000h,081h,003h,082h,000h,081h,004h,089h,000h,0ffh,009h,025h,026h,027h,028h	; 942f  ............%&'(
	defb 029h,02ah,02bh,02ch,02dh,02eh,081h,004h,007h,02bh,02ch,02dh,008h,008h,026h,027h	; 943f  )*+,-....+,-..&'
	defb 028h,081h,004h,009h,025h,026h,027h,028h,02bh,02ch,02dh,02eh,02dh,02eh,0ffh,0f9h	; 944f  (...%&'(+,-.-...
	defb 08fh,093h,0fah,054h,0e1h,004h,002h,035h,036h,037h,006h,038h,039h,03ah,03bh,03ch	; 945f  ...T...567.89:;<
	defb 03dh,03eh,081h,004h,009h,03bh,03ch,03dh,010h,011h,036h,037h,038h,081h,004h,006h	; 946f  =>...;<=..678...
	defb 035h,036h,037h,038h,03bh,03ch,03dh,0fah,06dh,0e1h,004h,002h,03eh,03dh,03eh,0fdh	; 947f  5678;<=.m...>=>.

; ----------------------------------------------------------------------
; DATOS filas_repisa: Filas de la celda con repisa, a un lado y al otro
;   0x948f..0x9519  (138 bytes)
DATA_filas_repisa:
	defb 0fah,04fh,0e1h,002h,082h,004h,096h,004h,082h,001h,0fah,068h,0e1h,002h,082h,001h	; 948f  .O.........h....
	defb 0ffh,099h,004h,085h,000h,0ffh,099h,004h,005h,02bh,02ch,02dh,026h,027h,028h,0ffh	; 949f  .........+,-&'(.
	defb 0fah,054h,0e1h,002h,082h,004h,096h,004h,0fbh,03bh,0e1h,0ffh,0f9h,084h,095h,002h	; 94af  .T.......;......
	defb 03bh,03ch,03dh,0fah,06dh,0e1h,004h,002h,036h,037h,038h,0fdh,082h,004h,0fah,06dh	; 94bf  ;<=.m...678....m
	defb 0e1h,002h,082h,004h,0fdh,0fah,054h,0e1h,004h,002h,03bh,03ch,03dh,002h,036h,037h	; 94cf  ......T...;<=.67
	defb 038h,0fdh,0fah,054h,0e1h,002h,082h,004h,082h,004h,0fdh,0fah,04fh,0e1h,002h,082h	; 94df  8..T........O...
	defb 001h,082h,001h,096h,004h,0fah,068h,0e1h,002h,082h,004h,0ffh,085h,000h,099h,004h	; 94ef  ......h.........
	defb 0ffh,005h,02bh,02ch,02dh,026h,027h,028h,099h,004h,0ffh,0fbh,03bh,0e1h,096h,004h	; 94ff  ..+,-&'(....;...
	defb 0fah,06dh,0e1h,002h,082h,004h,0ffh,0f9h,084h,095h	; 950f  .m........

; ----------------------------------------------------------------------
; DATOS filas_bajo_agua: Filas de la tierra debajo del agua
;   0x9519..0x953a  (33 bytes)
DATA_filas_bajo_agua:
	defb 0fah,04fh,0e1h,002h,082h,001h,099h,001h,0fah,068h,0e1h,002h,082h,001h,0ffh,09fh	; 9519  .O.......h......
	defb 000h,0ffh,09fh,01bh,0ffh,09fh,005h,0ffh,09fh,005h,0ffh,09fh,005h,0ffh,09fh,01ah	; 9529  ................
	defb 0ffh	; 9539

; ----------------------------------------------------------------------
; DATOS filas_maciza: Filas de tierra maciza
;   0x953a..0x955b  (33 bytes)
DATA_filas_maciza:
	defb 0fah,04fh,0e1h,002h,082h,009h,099h,009h,0fah,068h,0e1h,002h,082h,009h,0ffh,09fh	; 953a  .O.......h......
	defb 01bh,0ffh,09fh,005h,0ffh,09fh,005h,0ffh,09fh,005h,0ffh,09fh,005h,0ffh,09fh,01ah	; 954a  ................
	defb 0ffh	; 955a

; ----------------------------------------------------------------------
; DATOS filas_abierta: Filas del pozo
;   0x955b..0x95b1  (86 bytes)
DATA_filas_abierta:
	defb 0fah,04fh,0e1h,002h,082h,004h,08bh,004h,0fbh,03dh,0e1h,08bh,004h,0fah,068h,0e1h	; 955b  .O.......=....h.
	defb 002h,082h,004h,0ffh,09fh,004h,0ffh,09fh,004h,0ffh,0fah,054h,0e1h,002h,082h,004h	; 956b  ...........T....
	defb 099h,004h,0fah,06dh,0e1h,002h,082h,004h,0ffh,0fah,059h,0e1h,002h,082h,004h,099h	; 957b  ...m......Y.....
	defb 004h,0fah,072h,0e1h,002h,082h,004h,0ffh,0fah,05eh,0e1h,002h,082h,004h,099h,004h	; 958b  ..r......^......
	defb 0fah,077h,0e1h,002h,082h,004h,0ffh,0fah,063h,0e1h,002h,082h,004h,099h,004h,0fah	; 959b  .w......c.......
	defb 07ch,0e1h,002h,082h,004h,0ffh	; 95ab

; ----------------------------------------------------------------------
; DATOS filas_cielo: Filas de la copa de los arboles
;   0x95b1..0x95c6  (21 bytes)
DATA_filas_cielo:
	defb 09fh,01ah,0ffh,09fh,01ah,0ffh,09fh,01ah,0ffh,09fh,01ah,0ffh,09fh,01ah,0ffh,09fh	; 95b1  ................
	defb 01ah,0ffh,09fh,01ah,0ffh	; 95c1

; ----------------------------------------------------------------------
; DATOS filas_selva: Filas de la selva: dos variantes de troncos
;   0x95c6..0x97ea  (548 bytes)
DATA_filas_selva:
	defb 083h,009h,000h,005h,083h,009h,000h,005h,082h,009h,000h,005h,081h,009h,000h,005h	; 95c6  ................
	defb 082h,009h,000h,005h,083h,009h,000h,005h,085h,009h,0fdh,01fh,038h,039h,03ah,03bh	; 95d6  ............89:;
	defb 01ch,03ch,03dh,03ch,03bh,01ch,03dh,03ch,03ch,01ch,03ch,03dh,01ch,03bh,03ch,03bh	; 95e6  .<=<;.=<<.<=.;<;
	defb 01ch,03ch,03dh,03ch,03bh,01ch,03dh,03eh,039h,03eh,03fh,038h,0fdh,01fh,028h,029h	; 95f6  .<=<;.=>9>?8..()
	defb 02ah,02bh,01ah,02ch,02dh,02ch,02bh,01ah,02dh,02ch,02ch,01ah,02ch,02dh,01ah,02bh	; 9606  *+.,-,+.-,,.,-.+
	defb 02ch,02bh,01ah,02ch,02dh,02ch,02bh,01ah,02dh,02eh,029h,02eh,02fh,028h,0ffh,0fbh	; 9616  ,+.,-,+.-.)./(..
	defb 03bh,0e1h,0ffh,083h,009h,000h,005h,083h,009h,000h,005h,082h,009h,000h,005h,081h	; 9626  ;...............
	defb 009h,000h,005h,082h,009h,000h,005h,083h,009h,000h,005h,085h,009h,0ffh,083h,009h	; 9636  ................
	defb 000h,005h,083h,009h,000h,005h,082h,009h,000h,005h,081h,009h,000h,005h,082h,009h	; 9646  ................
	defb 000h,005h,083h,009h,000h,005h,085h,009h,0ffh,083h,009h,000h,005h,083h,009h,000h	; 9656  ................
	defb 005h,082h,009h,000h,005h,081h,009h,000h,005h,082h,009h,000h,005h,083h,009h,000h	; 9666  ................
	defb 005h,085h,009h,0ffh,01fh,020h,021h,022h,023h,024h,020h,022h,021h,022h,024h,021h	; 9676  ..... !"#$ "!"$!
	defb 023h,022h,024h,020h,023h,024h,021h,021h,023h,024h,021h,023h,021h,023h,024h,021h	; 9686  #"$ #$!!#$!#!#$!
	defb 021h,021h,021h,022h,023h,0ffh,01fh,030h,031h,032h,033h,034h,030h,032h,031h,032h	; 9696  !!!"#..012340212
	defb 034h,031h,033h,032h,034h,030h,033h,034h,031h,031h,033h,034h,031h,033h,031h,033h	; 96a6  4132403411341313
	defb 034h,031h,031h,031h,031h,032h,033h,0ffh,081h,004h,0fdh,001h,012h,013h,0fdh,085h	; 96b6  4111123.........
	defb 009h,000h,005h,083h,009h,000h,005h,085h,009h,000h,005h,083h,009h,000h,005h,087h	; 96c6  ................
	defb 009h,0fdh,000h,000h,000h,000h,000h,000h,000h,000h,01fh,038h,039h,03ah,03bh,03ch	; 96d6  ...........89:;<
	defb 03dh,01ch,03ch,03bh,03dh,03ch,01ch,03ah,03eh,03fh,038h,039h,03bh,01ch,03ch,03dh	; 96e6  =.<;=<.:>?89;.<=
	defb 03ch,03bh,01ch,03dh,03ch,03dh,03eh,039h,03eh,03fh,038h,0fdh,0fah,04fh,0e1h,004h	; 96f6  <;.=<=>9>?8..O..
	defb 002h,028h,029h,02ah,019h,02bh,02ch,02dh,01ah,02ch,02bh,02dh,02ch,01ah,02ah,02eh	; 9706  .()*.+,-.,+-,.*.
	defb 02fh,028h,029h,02bh,01ah,02ch,02dh,02ch,02bh,01ah,02dh,02ch,02dh,02eh,029h,0fah	; 9716  /()+.,-,+.-,-.).
	defb 068h,0e1h,004h,002h,02eh,02fh,028h,0ffh,0fbh,03bh,0e1h,0ffh,085h,009h,000h,005h	; 9726  h..../(..;......
	defb 083h,009h,000h,005h,085h,009h,000h,005h,083h,009h,000h,005h,087h,009h,0ffh,0fah	; 9736  ................
	defb 054h,0e1h,002h,082h,009h,082h,009h,000h,005h,083h,009h,000h,005h,085h,009h,000h	; 9746  T...............
	defb 005h,083h,009h,000h,005h,084h,009h,0fah,06dh,0e1h,002h,082h,009h,0ffh,0fah,059h	; 9756  ........m......Y
	defb 0e1h,002h,082h,009h,082h,009h,000h,005h,083h,009h,000h,005h,085h,009h,000h,005h	; 9766  ................
	defb 083h,009h,000h,005h,084h,009h,0fah,072h,0e1h,002h,082h,009h,0ffh,0fah,05eh,0e1h	; 9776  .......r......^.
	defb 004h,002h,020h,021h,022h,019h,023h,022h,023h,024h,020h,022h,021h,022h,024h,021h	; 9786  .. !".#"#$ "!"$!
	defb 023h,020h,021h,021h,023h,024h,021h,023h,021h,023h,024h,021h,021h,021h,022h,023h	; 9796  # !!#$!#!#$!!!"#
	defb 0fah,077h,0e1h,004h,002h,021h,022h,023h,0ffh,0fah,063h,0e1h,004h,002h,030h,031h	; 97a6  .w...!"#..c...01
	defb 032h,019h,033h,032h,033h,034h,030h,032h,031h,032h,034h,031h,033h,030h,031h,031h	; 97b6  2.32340212413011
	defb 033h,034h,031h,033h,031h,033h,034h,031h,031h,031h,032h,033h,0fah,07ch,0e1h,004h	; 97c6  341313411123.|..
	defb 002h,031h,032h,033h,0ffh,0fah,063h,0e1h,002h,082h,01dh,099h,01dh,0fah,07ch,0e1h	; 97d6  .123..c.......|.
	defb 002h,082h,01dh,0fdh	; 97e6

; ----------------------------------------------------------------------
; DATOS filas_chorro: Filas del chorro y su espuma
;   0x97ea..0x980b  (33 bytes)
DATA_filas_chorro:
	defb 09fh,004h,0ffh,09fh,004h,0ffh,09fh,004h,0ffh,09fh,004h,0ffh,000h,004h,081h,009h	; 97ea  ................
	defb 09ch,004h,0ffh,000h,004h,081h,009h,09ch,004h,0ffh,000h,004h,081h,009h,09ch,004h	; 97fa  ................
	defb 0ffh	; 980a

; ----------------------------------------------------------------------
; DATOS filas_agua: Filas del agua
;   0x980b..0x9894  (137 bytes)
DATA_filas_agua:
	defb 0fah,04fh,0e1h,002h,082h,004h,08bh,004h,0fbh,03dh,0e1h,08bh,004h,0fah,068h,0e1h	; 980b  .O.......=....h.
	defb 002h,082h,004h,0ffh,0feh,093h,0e1h,0ffh,0feh,0b5h,0e1h,0ffh,0fah,054h,0e1h,002h	; 981b  .............T..
	defb 082h,009h,099h,009h,0fah,06dh,0e1h,002h,082h,009h,0ffh,0fah,059h,0e1h,002h,082h	; 982b  .....m......Y...
	defb 009h,099h,009h,0fah,072h,0e1h,002h,082h,009h,0ffh,0fah,05eh,0e1h,002h,082h,009h	; 983b  ....r......^....
	defb 099h,009h,0fah,077h,0e1h,002h,082h,009h,0ffh,0fah,063h,0e1h,002h,082h,009h,099h	; 984b  ...w......c.....
	defb 009h,0fah,07ch,0e1h,002h,082h,009h,0ffh,0fah,04fh,0e1h,004h,002h,004h,009h,009h	; 985b  ..|......O......
	defb 08bh,004h,0fbh,03dh,0e1h,08bh,004h,0fah,068h,0e1h,002h,082h,004h,0ffh,0f9h,01fh	; 986b  ...=....h.......
	defb 098h,0fah,04fh,0e1h,002h,082h,009h,099h,009h,0fah,068h,0e1h,002h,082h,009h,0ffh	; 987b  ..O.......h.....
	defb 09fh,009h,0ffh,09fh,009h,0ffh,0f9h,027h,098h	; 988b  .......'.

; ----------------------------------------------------------------------
; DATOS filas_orilla_izq: Filas de la orilla izquierda
;   0x9894..0x98bc  (40 bytes)
DATA_filas_orilla_izq:
	defb 0fah,04fh,0e1h,002h,082h,001h,082h,001h,096h,004h,0fah,068h,0e1h,002h,082h,004h	; 9894  .O.........h....
	defb 0ffh,0feh,093h,0e1h,0ffh,0feh,0b5h,0e1h,0ffh,0fbh,03bh,0e1h,096h,009h,0fah,06dh	; 98a4  ..........;....m
	defb 0e1h,002h,082h,009h,0ffh,0f9h,036h,098h	; 98b4  ......6.

; ----------------------------------------------------------------------
; DATOS filas_orilla_der: Filas de la orilla derecha
;   0x98bc..0x9913  (87 bytes)
DATA_filas_orilla_der:
	defb 0fah,04fh,0e1h,002h,082h,004h,096h,004h,082h,001h,0fah,068h,0e1h,002h,082h,001h	; 98bc  .O.........h....
	defb 0ffh,0feh,093h,0e1h,0ffh,0feh,0b5h,0e1h,0ffh,0fah,059h,0e1h,002h,082h,009h,096h	; 98cc  ..........Y.....
	defb 009h,0fbh,03bh,0e1h,0ffh,0f9h,036h,098h,09fh,009h,0ffh,002h,03ch,03dh,01dh,0fah	; 98dc  ..;...6.....<=..
	defb 06dh,0e1h,004h,002h,01dh,036h,037h,0fdh,082h,009h,0fah,06dh,0e1h,002h,082h,009h	; 98ec  m....67....m....
	defb 0fdh,0fah,054h,0e1h,004h,002h,03ch,03dh,01dh,002h,01dh,036h,037h,0fdh,0fah,054h	; 98fc  ..T...<=...67..T
	defb 0e1h,002h,082h,009h,082h,009h,0fdh	; 990c

; ----------------------------------------------------------------------
; DATOS olas_0: Los seis dibujos de las olas
;   0x9913..0x999e  (139 bytes)
DATA_olas_0:
	defb 01fh,020h,020h,021h,022h,022h,023h,023h,024h,024h,024h,023h,022h,021h,021h,020h	; 9913  .  !""##$$$#"!! 
	defb 020h,020h,020h,021h,022h,022h,023h,023h,024h,024h,024h,023h,022h,021h,021h,020h	; 9923     !""##$$$#"!! 
	defb 020h,0ffh,082h,021h,082h,022h,083h,023h,082h,022h,082h,021h,082h,021h,082h,022h	; 9933   ..!.".#.".!.!."
	defb 083h,023h,082h,022h,082h,021h,0ffh,085h,022h,083h,023h,085h,022h,085h,022h,083h	; 9943  .#.".!..".#.".".
	defb 023h,085h,022h,0ffh,09fh,023h,0ffh,085h,023h,083h,022h,085h,023h,085h,023h,083h	; 9953  #."..#..#.".#.#.
	defb 022h,085h,023h,0ffh,082h,023h,082h,022h,083h,021h,082h,022h,082h,023h,082h,023h	; 9963  ".#..#.".!.".#.#
	defb 082h,022h,083h,021h,082h,022h,082h,023h,0ffh,01fh,024h,024h,023h,022h,022h,021h	; 9973  .".!.".#..$$#""!
	defb 021h,020h,020h,020h,021h,022h,023h,023h,024h,024h,024h,024h,023h,022h,022h,021h	; 9983  !   !"##$$$$#""!
	defb 021h,020h,020h,020h,021h,022h,023h,023h,024h,024h,0ffh	; 9993  !   !"##$$.

; ----------------------------------------------------------------------
; DATOS tabla_olas: Donde esta cada uno
;   0x999e..0x99aa  (12 bytes)
DATA_tabla_olas:
	defw 09913h,09935h,0994ah,0995ah,09967h,0997ch	; 999e

; ----------------------------------------------------------------------
; DATOS dib_fondos: Caracteres de los lados, el agua y la hierba
;   0x99aa..0x9a3b  (145 bytes)
DATA_dib_fondos:
	defb 086h,0ffh,000h,00fh,086h,0ffh,000h,0f0h,08fh,000h,082h,000h,084h,0ffh,083h,000h	; 99aa  ................
	defb 083h,0ffh,084h,000h,082h,0ffh,085h,000h,081h,0ffh,086h,000h,000h,0ffh,085h,0ffh	; 99ba  ................
	defb 001h,03fh,00fh,085h,0ffh,001h,0fch,080h,082h,0ffh,004h,0feh,0f8h,0c0h,000h,000h	; 99ca  .?..............
	defb 081h,0ffh,000h,0f0h,084h,000h,081h,0ffh,000h,00fh,084h,000h,083h,0ffh,001h,0feh	; 99da  ................
	defb 070h,081h,000h,082h,0ffh,000h,087h,083h,000h,084h,0ffh,000h,00fh,081h,000h,086h	; 99ea  p...............
	defb 0ffh,000h,00fh,085h,0ffh,001h,0f0h,000h,087h,0ffh,0a7h,0ffh,0d7h,000h,0fch,0e0h	; 99fa  ................
	defb 08fh,0ffh,001h,0ffh,00fh,085h,000h,001h,0ffh,0f0h,085h,000h,0fch,0ffh,0fch,0e1h	; 9a0a  ................
	defb 08fh,0ffh,082h,0ffh,000h,00fh,083h,000h,082h,0ffh,000h,0f0h,083h,000h,0fch,0ffh	; 9a1a  ................
	defb 0fch,0e1h,08fh,0ffh,084h,0ffh,000h,00fh,081h,000h,084h,0ffh,000h,0f0h,081h,000h	; 9a2a  ................
	defb 0ffh	; 9a3a

; ----------------------------------------------------------------------
; DATOS col_fondos: Sus colores
;   0x9a3b..0x9a5c  (33 bytes)
DATA_col_fondos:
	defb 09fh,067h,0a7h,070h,0d7h,060h,0a7h,070h,0d7h,000h,0fch,0e0h,081h,0a0h,09dh,067h	; 9a3b  .g.p.`.p.......g
	defb 0fch,0ffh,0fch,0e1h,083h,0a0h,09bh,067h,0fch,0ffh,0fch,0e1h,085h,0a0h,099h,067h	; 9a4b  .......g.......g
	defb 0ffh	; 9a5b

; ----------------------------------------------------------------------
; DATOS plano: EL PLANO: 32 filas de 8 celdas. Cifra alta, el objeto; cifra
;   baja, el techo de la celda, que es el suelo de la de encima
;   0x9a5c..0x9b5c  (256 bytes)
DATA_plano:
	defb 007h,007h,007h,007h,007h,007h,007h,007h	; 9a5c  ........
	defb 004h,004h,004h,004h,004h,004h,004h,004h	; 9a64  ........
	defb 01fh,094h,0a4h,0b4h,004h,0c4h,004h,03fh	; 9a6c  .......?
	defb 050h,040h,001h,001h,001h,002h,001h,000h	; 9a74  P@......
	defb 0c2h,008h,00bh,02ch,007h,005h,0b5h,005h	; 9a7c  ...,....
	defb 092h,0b5h,009h,009h,08ch,08dh,008h,022h	; 9a84  ......."
	defb 030h,0b2h,005h,005h,02ah,009h,025h,012h	; 9a8c  0...*.%.
	defb 020h,0b2h,005h,065h,009h,025h,002h,0c0h	; 9a94   ..e.%..
	defb 0a0h,0a2h,005h,0b2h,005h,020h,020h,092h	; 9a9c  .....  .
	defb 092h,090h,006h,012h,096h,0b2h,000h,003h	; 9aa4  ........
	defb 0a0h,0a2h,005h,0c2h,005h,0b2h,006h,003h	; 9aac  ........
	defb 092h,090h,005h,002h,096h,000h,096h,003h	; 9ab4  ........
	defb 0a0h,0a2h,005h,0b2h,005h,025h,025h,093h	; 9abc  .....%%.
	defb 092h,090h,006h,092h,096h,0a2h,000h,033h	; 9ac4  .......3
	defb 0a0h,0a2h,006h,0a3h,005h,0b2h,006h,093h	; 9acc  ........
	defb 012h,030h,005h,093h,096h,000h,095h,003h	; 9ad4  .0......
	defb 002h,070h,005h,033h,005h,025h,022h,093h	; 9adc  .p.3.%".
	defb 002h,030h,006h,092h,096h,0a2h,000h,003h	; 9ae4  .0......
	defb 0a0h,0a2h,005h,092h,005h,0a2h,006h,033h	; 9aec  .......3
	defb 092h,090h,005h,092h,096h,000h,096h,003h	; 9af4  ........
	defb 0a0h,0a2h,005h,092h,005h,025h,035h,093h	; 9afc  .....%5.
	defb 090h,092h,006h,0a2h,096h,0a0h,000h,003h	; 9b04  ........
	defb 0a2h,0a0h,005h,093h,005h,002h,006h,003h	; 9b0c  ........
	defb 002h,030h,005h,0a3h,096h,000h,006h,003h	; 9b14  .0......
	defb 092h,090h,005h,023h,005h,025h,005h,023h	; 9b1c  ...#.%.#
	defb 0a0h,0a2h,006h,092h,096h,032h,096h,0c3h	; 9b24  .....2..
	defb 092h,090h,005h,092h,005h,002h,095h,093h	; 9b2c  ........
	defb 0a0h,0a2h,005h,092h,096h,000h,095h,033h	; 9b34  .......3
	defb 022h,0b0h,015h,092h,005h,015h,0b5h,0c3h	; 9b3c  ".......
	defb 001h,001h,001h,001h,006h,001h,001h,093h	; 9b44  ........
	defb 00eh,08ch,00ch,00ch,00ch,08ch,00ch,08eh	; 9b4c  ........
	defb 009h,009h,009h,009h,009h,009h,009h,009h	; 9b54  ........

; ----------------------------------------------------------------------
; DATOS paredes: Por cada fila, un bit por columna: pared a su derecha
;   0x9b5c..0x9b7c  (32 bytes)
DATA_paredes:
	defb 001h,001h,001h,001h,0c1h,077h,07dh,079h	; 9b5c  .....w}y
	defb 04dh,07dh,075h,073h,04dh,07dh,077h,075h	; 9b64  M}usM}wu
	defb 0adh,07dh,075h,073h,049h,07dh,075h,073h	; 9b6c  .}usI}us
	defb 04dh,07fh,077h,073h,011h,001h,001h,001h	; 9b74  M.ws....

; ======================================================================
; CODIGO 0x9b7c..0x9e7d  (769 bytes)
; ======================================================================


lee_mandos:		; Mando 1 y teclado juntos en L: 1 arriba, 2 derecha, 4 abajo, 8 izquierda, 40 salto recien apretado. En la demostracion se los inventa
	ld a,00fh		;9b7c   ; registro 15 del PSG
	out (0a0h),a		;9b7e
	ld a,0afh		;9b80   ; mando 1, y el KANA apagado
	out (0a1h),a		;9b82
	ld a,00eh		;9b84   ; el registro 14, donde se lee el mando
	out (0a0h),a		;9b86
	in a,(0a2h)		;9b88
	cpl			;9b8a   ; apretado, a 1
	ld de,0a533h		;9b8b
	ld h,000h		;9b8e   ; de indice
	ld b,a			;9b90   ; los botones
	and 00fh		;9b91   ; las cuatro direcciones
	ld l,a			;9b93
	add hl,de			;9b94
	ld a,(hl)			;9b95   ; para el mando vale la cifra alta
	rra			;9b96   ; a la cifra baja
	rra			;9b97
	rra			;9b98
	rra			;9b99
	ld c,a			;9b9a   ; los botones, a los bits 6 y 7
	ld a,b			;9b9b
	add a,a			;9b9c
	add a,a			;9b9d   ; los botones quedan en 6 y 7
	ld b,a			;9b9e
	ld a,0f8h		;9b9f   ; fila 8 del teclado: flechas, SPACE y HOME
	out (0aah),a		;9ba1
	in a,(0a9h)		;9ba3
	cpl			;9ba5   ; apretadas, a 1
	rrca			;9ba6   ; SPACE al bit 6 y HOME al 7
	rrca			;9ba7   ; H, para luego
	ld h,a			;9ba8
	or b			;9ba9   ; junto con los botones
	ld b,a			;9baa
	ld a,h			;9bab   ; de los bits 4 a 7
	rra			;9bac
	rra			;9bad
	and 00fh		;9bae
	ld l,a			;9bb0   ; las flechas, de indice
	ld h,000h		;9bb1
	add hl,de			;9bb3
	ld d,a			;9bb4   ; D = las flechas tal cual, para saber si se toca algo
	ld a,(hl)			;9bb5   ; la cifra baja, para el teclado
	or c			;9bb6   ; mando y teclado a la vez
	and 00fh		;9bb7
	ld e,a			;9bb9
	ex de,hl			;9bba   ; H = las flechas, L = las direcciones
	ld a,(0e04bh)		;9bbb   ; los botones, como estaban
	xor b			;9bbe   ; el boton solo cuenta al apretarlo
	and b			;9bbf
	and 040h		;9bc0   ; el 1; el 2 y HOME se leen, pero no hacen nada
	or l			;9bc2
	ld l,a			;9bc3
	ld a,b			;9bc4
	ld (0e04bh),a		;9bc5   ; los botones, como estaban
	ld a,(0e000h)		;9bc8   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	cp 003h		;9bcb   ; jugando o con el titulo, ya esta
	ret c			;9bcd   ; en esos dos modos no hace falta mas
	ld b,a			;9bce
	ld a,h			;9bcf   ; nada apretado?
	jr nc,espera_o_demo		;9bd0   ; salta siempre: las dos que siguen no se ejecutan
	or l			;9bd2   ; un resto: contaria los cuadros sin tocar nada tambien en la partida
	jp sin_tocar_nada		;9bd3
espera_o_demo:		; Sin tocar nada tras el titulo: cuenta 125 pasos y empieza la demostracion
	or l			;9bd6   ; algo apretado?
	jr nz,corta_la_demo		;9bd7
	ld a,b			;9bd9
	cp 080h		;9bda   ; ya en la demostracion?
	jr z,mandos_de_la_demo		;9bdc
	ld a,(0e032h)		;9bde   ; cuadros de juego
	and 003h		;9be1   ; cada cuatro cuadros
	ret nz			;9be3
	inc b			;9be4   ; al llegar a 80, la demostracion
	ld a,b			;9be5
	ld (0e000h),a		;9be6   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	ret			;9be9   ; aun no toca
mandos_de_la_demo:		; A la derecha; en la celda 2B, tambien abajo; en 2C, nada hasta coger un oro
	ld l,000h		;9bea   ; nada
	ld a,(0e050h)		;9bec   ; el estado de Harry, un bit por cosa
	and 002h		;9bef   ; cayendo, no aprieta nada
	ret nz			;9bf1
	ld a,(0e047h)		;9bf2   ; la celda cuyo suelo pisa
	cp 02ch		;9bf5   ; la celda de la catarata
	ret z			;9bf7   ; en el agua: que salga sola
	ld a,(0e05fh)		;9bf8   ; tesoros cogidos: oro y rata
	ld l,002h		;9bfb
	or a			;9bfd
	ret nz			;9bfe   ; con un oro ya cogido, siempre a la derecha
	ld a,(0e047h)		;9bff   ; la celda cuyo suelo pisa
	cp 02bh		;9c02   ; si no, hasta la celda del agujero con escalera
	ret nz			;9c04
	ld l,006h		;9c05   ; hacia la derecha y abajo
	ret			;9c07   ; L = derecha y abajo
corta_la_demo:		; Un mando apretado: a jugar
	ld a,b			;9c08
	cp 080h		;9c09
	jr z,L_9C12		;9c0b
	xor a			;9c0d   ; en la espera: se empieza la partida que hay en pantalla
	ld (0e000h),a		;9c0e   ; modo 0
	ret			;9c11   ; a jugar con lo que hay
L_9C12:
	ld hl,08182h		;9c12   ; registro 1 = 82: apagada
	call apunta_lectura		;9c15
	xor a			;9c18
	ld (0e000h),a		;9c19   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	jp partida_nueva		;9c1c   ; desde la demostracion, otra partida
sin_tocar_nada:		; A = 0, un cuadro mas; si no, a cero. A los 32.768 apaga la pantalla
	or a			;9c1f
	jr nz,L_9C36		;9c20   ; algo apretado: a cero
	push hl			;9c22
	ld hl,(0e02bh)		;9c23   ; cuadros sin tocar nada
	bit 7,h		;9c26   ; 32.768 cuadros?
	inc hl			;9c28   ; un cuadro mas
	jr z,L_9C31		;9c29
	ld a,h			;9c2b
	ld (0e02ah),a		;9c2c   ; distinto de cero: la pantalla se apaga
	pop hl			;9c2f
	ret			;9c30
L_9C31:
	ld (0e02bh),hl		;9c31   ; cuadros sin tocar nada
	pop hl			;9c34
	ret			;9c35
L_9C36:
	xor a			;9c36
	ld (0e02ah),a		;9c37   ; encendida
	ld (0e02bh),a		;9c3a   ; cuadros sin tocar nada
	ld (0e02ch),a		;9c3d   ; cuadros sin tocar nada, byte alto
	ret			;9c40   ; encendida y a cero
harry:		; Un cuadro de Harry: mandos (o la fiesta del final), caidas, salto, escalera, agua, globo y andar
	ld hl,0e060h		;9c41   ; los tres que hay que rescatar: Quickclaw, Rhonda y el diamante
	ld b,003h		;9c44   ; tres
	xor a			;9c46
L_9C47:
	cp (hl)			;9c47
	jr z,L_9C79		;9c48   ; falta uno: sigue el juego
	inc hl			;9c4a
	djnz L_9C47		;9c4b
	ld l,000h		;9c4d   ; los tres: la fiesta, sin mandos
	ld a,(0e050h)		;9c4f   ; el estado de Harry, un bit por cosa
	and 004h		;9c52   ; en el aire, que acabe el salto
	jr nz,L_9C7C		;9c54
	ld a,(0e029h)		;9c56   ; saltos de la fiesta del final
	cp 020h		;9c59   ; 32 saltos
	jr z,L_9C73		;9c5b   ; y quieto para siempre
	inc a			;9c5d
	ld (0e029h),a		;9c5e   ; saltos de la fiesta del final
	ld l,040h		;9c61   ; aprieta el salto
	and 001h		;9c63   ; uno a cada lado
	ld a,002h		;9c65   ; a la derecha
	jr nz,L_9C6B		;9c67
	ld a,0feh		;9c69   ; o a la izquierda
L_9C6B:
	ld (0e042h),a		;9c6b   ; hacia donde mira y a que paso: 2, FE...
	ld (0e043h),a		;9c6e   ; el paso en X que lleva
	jr L_9C7C		;9c71   ; el paso, y a moverse
L_9C73:
	xor a			;9c73   ; la cuenta para apagar la pantalla
	call sin_tocar_nada		;9c74
	jr L_9C7C		;9c77
L_9C79:
	call lee_mandos		;9c79   ; L = los mandos
L_9C7C:
	ld a,(0e050h)		;9c7c   ; el estado de Harry, un bit por cosa
	ld h,a			;9c7f   ; H = el estado, para todo el cuadro
	call vuelve_a_la_cruz		;9c80   ; muerto?
	call cuenta_la_caida		;9c83   ; cuantos pisos cae
	call caida		;9c86   ; cayendo?
	ld a,(0e047h)		;9c89   ; la celda cuyo suelo pisa
	push af			;9c8c   ; el plano, donde pisa
	call tipo_de_celda		;9c8d   ; que hay en esa celda
	and 00fh		;9c90   ; sin el objeto
	ld (0e044h),a		;9c92   ; el tipo del suelo que pisa
	pop af			;9c95
	sub 008h		;9c96   ; una fila menos: el techo
	call tipo_de_celda		;9c98   ; que hay en esa celda
	ld (0e045h),a		;9c9b   ; el tipo del techo que tiene
	ld bc,(0e042h)		;9c9e   ; hacia donde mira y a que paso: 2, FE...
	ld a,(0e056h)		;9ca2   ; la rata va empujando a Harry
	or a			;9ca5   ; empujado por la rata no manda el
	jr nz,L_9CC9		;9ca6
	bit 2,h		;9ca8   ; salta?
	jr nz,L_9CC9		;9caa   ; en el salto tampoco se cambia de paso
	call nadar		;9cac   ; en el agua?
	call escalera		;9caf   ; en la escalera?
	xor a			;9cb2   ; solo vale mientras cae
	ld (0e064h),a		;9cb3   ; ha saltado al pozo desde una repisa
	ld a,l			;9cb6
	ld b,0feh		;9cb7   ; dos puntos a la izquierda
	and 00ah		;9cb9   ; izquierda o derecha?
	jp z,quieto		;9cbb   ; ni izquierda ni derecha
	bit 3,a		;9cbe   ; a la izquierda?
	jr nz,L_9CC4		;9cc0
	ld b,002h		;9cc2   ; o dos a la derecha
L_9CC4:
	bit 1,h		;9cc4   ; cae?
	jr nz,L_9CC9		;9cc6   ; cayendo no se cambia de sentido
	ld c,b			;9cc8
L_9CC9:
	bit 7,h		;9cc9   ; en el globo?
	jp nz,globo		;9ccb
	call salto		;9cce   ; si salta, no vuelve aqui
	ld a,005h		;9cd1   ; la pose de quieto
	bit 1,h		;9cd3   ; cae?
	jr nz,pon_dibujo		;9cd5
	ld a,(0e032h)		;9cd7   ; cuadros de juego
	and 001h		;9cda   ; las piernas, un cuadro si y otro no
	jr nz,mueve_en_x		;9cdc
	ld a,(0e041h)		;9cde   ; el paso de las piernas
	inc a			;9ce1
	cp 005h		;9ce2   ; cinco pasos
	jr c,L_9CE7		;9ce4
	xor a			;9ce6
L_9CE7:
	ld (0e041h),a		;9ce7   ; el paso de las piernas
pon_dibujo:		; A = paso: de frente a la derecha, el dibujo se sube a 3FA0; a la izquierda ya esta en los sprites
	ld e,a			;9cea
	ld a,h			;9ceb
	and 018h		;9cec   ; en la escalera o por el agujero?
	jr z,L_9CF8		;9cee
	ld a,(0e051h)		;9cf0   ; la altura dentro del piso; en 38 pisa el suelo
	cp 026h		;9cf3   ; con medio cuerpo dentro del suelo
	jp c,harry_recortado		;9cf5
L_9CF8:
	ld a,e			;9cf8
	bit 7,c		;9cf9   ; a la izquierda los dibujos ya estan en la VRAM
	jr nz,L_9D15		;9cfb
	push bc			;9cfd
	push hl			;9cfe
	ld hl,08f44h		;9cff   ; donde esta cada dibujo
	ld d,000h		;9d02   ; dos bytes por dibujo
	add hl,de			;9d04   ; dos veces: palabras
	add hl,de			;9d05
	ld e,(hl)			;9d06   ; DE = el dibujo
	inc hl			;9d07
	ld d,(hl)			;9d08
	ld hl,03fa0h		;9d09   ; el dibujo F4 y los dos que siguen
	call descomprime		;9d0c   ; los tres sprites seguidos
L_9D0F:
	pop hl			;9d0f
	pop bc			;9d10
	ld a,0f4h		;9d11   ; cabeza F4, cuerpo F8 y piernas FC
	jr L_9D1C		;9d13
L_9D15:
	add a,a			;9d15   ; doce por paso
	add a,a			;9d16
	ld d,a			;9d17   ; el doble mas
	add a,a			;9d18
	add a,d			;9d19   ; por tres: doce
	add a,004h		;9d1a   ; desde el dibujo 4
L_9D1C:
	ld (0e0deh),a		;9d1c   ; dibujo de la cabeza
	add a,004h		;9d1f   ; los tres van seguidos
	ld (0e0e2h),a		;9d21   ; dibujo del cuerpo
	add a,004h		;9d24
L_9D26:
	ld (0e0e6h),a		;9d26   ; dibujo de las piernas
colores_de_harry:		; Cabeza, cuerpo y piernas
	ld a,00bh		;9d29   ; amarillo claro: cara y manos
	ld (0e0dfh),a		;9d2b   ; color de la cabeza
	inc a			;9d2e   ; verde: las piernas
	ld (0e0e7h),a		;9d2f   ; color de las piernas
	ld a,004h		;9d32   ; azul oscuro: el cuerpo
	ld (0e0e3h),a		;9d34   ; color del cuerpo
mueve_en_x:		; Suma el paso, mira los bordes de la pantalla y llama a lo que haga el suelo
	ld a,(0e0ddh)		;9d37   ; la X de Harry
	add a,b			;9d3a   ; el paso
	cp 0e8h		;9d3b   ; se sale por la derecha?
	jr nc,borde_derecho		;9d3d
	cp 009h		;9d3f   ; o por la izquierda?
	jr c,borde_izquierdo		;9d41
L_9D43:
	call pon_x		;9d43
	bit 7,h		;9d46   ; en el globo?
	ld e,a			;9d48
	ld ix,0e0d0h		;9d49   ; colgado, el globo va con el
	call nz,tres_x		;9d4d
	ld a,h			;9d50
	ld (0e050h),a		;9d51   ; el estado de Harry, un bit por cosa
	and 04eh		;9d54   ; cayendo, saltando, nadando o muerto, el suelo da igual
	ret nz			;9d56
	ld (0e042h),bc		;9d57   ; hacia donde mira y a que paso: 2, FE...
	push hl			;9d5b
	ld hl,0a209h		;9d5c   ; la rutina de lo que pisa
	ld a,(0e047h)		;9d5f   ; la celda cuyo suelo pisa
	call tipo_de_celda		;9d62   ; que hay en esa celda
	and 00fh		;9d65
	add a,a			;9d67
	ld e,a			;9d68   ; dos bytes por tipo
	ld d,000h		;9d69
	add hl,de			;9d6b   ; la direccion de la rutina
	ld e,(hl)			;9d6c
	inc hl			;9d6d
	ld d,(hl)			;9d6e
	ex de,hl			;9d6f   ; HL = la rutina
	ld de,(0e0dch)		;9d70   ; D = X, E = Y
	push hl			;9d74   ; IX = la rutina
	pop ix		;9d75
	pop hl			;9d77   ; HL vuelve a ser el estado y los mandos
	call segun_el_suelo		;9d78   ; para que vuelva aqui
	ld a,h			;9d7b   ; el suelo ha podido cambiar el estado
	ld (0e050h),a		;9d7c   ; el estado de Harry, un bit por cosa
	ret			;9d7f
segun_el_suelo:		; Salta a la rutina del tipo de suelo
	jp (ix)		;9d80
quieto:		; Sin izquierda ni derecha
	ld a,(0e042h)		;9d82   ; hacia donde mira y a que paso: 2, FE...
	ld c,a			;9d85   ; mira a donde miraba, sin moverse
	ld b,000h		;9d86
	bit 7,h		;9d88   ; en el globo?
	jp nz,globo		;9d8a
	call salto		;9d8d
	ld a,005h		;9d90   ; quieto
	jp pon_dibujo		;9d92
borde_derecho:		; A la celda de la derecha, si no hay pared
	ld d,a			;9d95
	ld a,(0e047h)		;9d96   ; la celda cuyo suelo pisa
	cp 034h		;9d99   ; el lago de debajo de la catarata
	jr nz,L_9DA6		;9d9b
	ld a,(0e051h)		;9d9d   ; la altura dentro del piso; en 38 pisa el suelo
	cp 034h		;9da0   ; por arriba, hasta donde hay orilla
	jr nc,L_9DB9		;9da2
	ld a,022h		;9da4   ; como si estuviera en la 22, que no tiene pared
L_9DA6:
	sub 008h		;9da6   ; las paredes son las del techo del piso
	call pared_a_la_derecha		;9da8   ; acarreo si hay pared
	ld a,d			;9dab
	ld de,00109h		;9dac   ; una columna mas, y X = 9
	bit 6,h		;9daf   ; muerto, atraviesa las paredes
	jr nz,cambia_de_columna		;9db1
	bit 1,h		;9db3   ; cae?
	jr nz,rebota		;9db5
	jr nc,L_9DD5		;9db7   ; sin pared, pasa
L_9DB9:
	ld a,(0e0ddh)		;9db9   ; con pared, no se mueve
L_9DBC:
	jr L_9D43		;9dbc
borde_izquierdo:		; A la celda de la izquierda, si no hay pared
	ld d,a			;9dbe
	ld a,(0e047h)		;9dbf   ; la celda cuyo suelo pisa
	sub 008h		;9dc2   ; la fila de encima
	call pared_a_la_izquierda		;9dc4   ; acarreo si hay pared
	ld a,d			;9dc7
	ld de,0ffe7h		;9dc8   ; una columna menos, y X = E7
	bit 6,h		;9dcb   ; muerto, atraviesa las paredes
	jr nz,cambia_de_columna		;9dcd
	bit 1,h		;9dcf   ; cae?
	jr nz,rebota		;9dd1
	jr c,L_9DB9		;9dd3
L_9DD5:
	bit 7,h		;9dd5   ; el globo no cambia de columna
	jr nz,L_9DB9		;9dd7
cambia_de_columna:		; Harry y la pantalla entera pasan a la otra columna; pantalla apagada mientras se pinta
	ld a,(0e034h)		;9dd9   ; la celda de arriba de la pantalla
	ld l,a			;9ddc   ; las otras cinco cifras no cambian
	add a,d			;9ddd   ; la columna, sin salir de la fila
	and 007h		;9dde
	ld d,a			;9de0   ; la columna nueva
	ld a,l			;9de1
	and 0f8h		;9de2   ; la fila
	or d			;9de4
	ld (0e034h),a		;9de5   ; la pantalla se va con el
	ld a,(0e047h)		;9de8   ; la celda cuyo suelo pisa
	and 0f8h		;9deb
	or d			;9ded
	ld (0e047h),a		;9dee   ; la celda cuyo suelo pisa
	ld a,e			;9df1   ; la X nueva
	push af			;9df2
	call cuatro_objetos		;9df3   ; los cuatro objetos nuevos
	xor a			;9df6
	ld (0e056h),a		;9df7   ; la rata va empujando a Harry
	push hl			;9dfa
	ld hl,081a2h		;9dfb   ; registro 1 = A2: apagada mientras se pinta la columna nueva
	call apunta_lectura		;9dfe   ; por si el juego la muestra a medias
	pop hl			;9e01
	pop af			;9e02
	jr L_9DBC		;9e03
rebota:		; Cayendo contra una pared: media vuelta
	ld a,b			;9e05
	neg		;9e06   ; el paso, al reves
	ld b,a			;9e08
	ld c,a			;9e09
	ld (0e042h),bc		;9e0a   ; ya va hacia el otro lado
	jr L_9DB9		;9e0e
harry_recortado:		; Al pasar por un hueco solo se ven las lineas que quedan fuera del suelo
	push bc			;9e10
	push hl			;9e11
	ld hl,0e1e0h		;9e12   ; a la izquierda, de pie
	bit 0,e		;9e15   ; dibujo impar o par
	ld de,00060h		;9e17   ; 60 bytes por postura
	jr nz,L_9E1D		;9e1a
	add hl,de			;9e1c
L_9E1D:
	bit 7,c		;9e1d
	jr nz,L_9E23		;9e1f   ; mirando a la derecha, los otros dos
	add hl,de			;9e21
	add hl,de			;9e22
L_9E23:
	push hl			;9e23   ; el dibujo
	ld hl,l9e7bh		;9e24   ; B y C = lo que se ve de cada trozo a esta altura
	ld e,a			;9e27   ; el alto, de par en par
	add hl,de			;9e28
	ld b,(hl)			;9e29   ; B, los dos primeros trozos
	inc hl			;9e2a
	ld c,(hl)			;9e2b   ; C, el tercero
	ld hl,03fa0h		;9e2c   ; el dibujo F4
	call apunta_vram		;9e2f   ; listo para escribir
	pop hl			;9e32
	call sube_dos_trozos		;9e33   ; cabeza
	call sube_dos_trozos		;9e36   ; cuerpo, lo mismo
	ld b,c			;9e39   ; piernas
	call sube_dos_trozos		;9e3a
	jp L_9D0F		;9e3d   ; y a poner los numeros de dibujo
sube_dos_trozos:		; Un sprite: su mitad izquierda y su mitad derecha
	push bc			;9e40
	ld a,b			;9e41
	and 00fh		;9e42   ; lineas de la mitad derecha
	ld c,a			;9e44
	ld a,b			;9e45   ; lineas de la izquierda
	rra			;9e46   ; la cifra alta
	rra			;9e47
	rra			;9e48
	rra			;9e49
	and 00fh		;9e4a
	ld b,a			;9e4c
	call sube_trozo		;9e4d   ; la mitad izquierda
	call sube_trozo		;9e50   ; y la derecha
	pop bc			;9e53
	ret			;9e54
sube_trozo:		; C lineas del dibujo y el resto en blanco, hasta 16
	push bc			;9e55
	ld b,010h		;9e56   ; 16 lineas por trozo
	ld a,c			;9e58
	or a			;9e59   ; de este no se ve nada
	jr z,L_9E68		;9e5a
L_9E5C:
	ld a,(hl)			;9e5c   ; los que se ven
	out (098h),a		;9e5d   ; de la RAM al dibujo
	inc hl			;9e5f
	dec c			;9e60
	jr z,L_9E67		;9e61   ; se acabo lo que habia
	djnz L_9E5C		;9e63
L_9E65:
	pop bc			;9e65   ; las 16: hecho
	ret			;9e66
L_9E67:
	dec b			;9e67
L_9E68:
	ld a,b			;9e68   ; las que quedan
	pop bc			;9e69   ; lo que queda de 16
	push bc			;9e6a
	ld c,a			;9e6b
	ld a,b			;9e6c
	or a			;9e6d
	jr z,L_9E79		;9e6e   ; no queda nada por saltar
	xor a			;9e70   ; lo que tapa el suelo, en blanco
L_9E71:
	out (098h),a		;9e71   ; un byte en blanco
	inc hl			;9e73
	dec c			;9e74
	jr z,L_9E65		;9e75
	djnz L_9E71		;9e77   ; hasta completar los 16
L_9E79:
	ld b,c			;9e79   ; y luego, el dibujo
	inc c			;9e7a   ; vuelve con lo que habia que pintar
L_9E7B:
	jr L_9E5C		;9e7b

; ----------------------------------------------------------------------
; DATOS recortes: Cuantas lineas de cada trozo se ven, segun la altura dentro
;   del hueco
;   0x9e7d..0x9ea1  (36 bytes)
DATA_recortes:
	defb 000h,01bh	; 9e7d
	defb 000h,039h	; 9e7f
	defb 000h,057h	; 9e81
	defb 000h,075h	; 9e83
	defb 000h,093h	; 9e85
	defb 000h,0b1h	; 9e87
	defb 01fh,0b0h	; 9e89
	defb 03dh,090h	; 9e8b
	defb 05bh,070h	; 9e8d
	defb 079h,050h	; 9e8f
	defb 097h,030h	; 9e91
	defb 0b5h,010h	; 9e93
	defb 0c4h,000h	; 9e95
	defb 0a4h,000h	; 9e97
	defb 084h,000h	; 9e99
	defb 064h,000h	; 9e9b
	defb 044h,000h	; 9e9d
	defb 024h,000h	; 9e9f

; ======================================================================
; CODIGO 0x9ea1..0xa168  (711 bytes)
; ======================================================================


nadar:		; En el agua: a tres puntos por paso, abajo bucea, y sube solo
	bit 5,h		;9ea1   ; nada?
	ret z			;9ea3
	ld a,(0e052h)		;9ea4   ; entrando en el agua (positivo) o saliendo (negativo)
	or a			;9ea7
	jp m,L_9FEA		;9ea8   ; ya fuera, subiendo a la orilla
	ld b,000h		;9eab
	jp nz,L_9FCE		;9ead   ; cayendo dentro
	ld a,(0e032h)		;9eb0   ; cuadros de juego
	and 003h		;9eb3
	jp nz,L_9F4A		;9eb5   ; las teclas, uno de cada cuadro cuadros
	ld a,l			;9eb8
	and 00ah		;9eb9
	jr z,L_9ECA		;9ebb   ; quieto a los lados?
	ld b,0fdh		;9ebd   ; tres puntos a la izquierda
	and 008h		;9ebf   ; hacia la izquierda
	jr nz,L_9EC5		;9ec1
	ld b,003h		;9ec3   ; o a la derecha
L_9EC5:
	ld c,b			;9ec5
	ld a,c			;9ec6
	ld (0e042h),a		;9ec7   ; hacia donde mira y a que paso: 2, FE...
L_9ECA:
	ld a,(0e054h)		;9eca   ; lo hondo que bucea
	or a			;9ecd
	jr nz,L_9ED6		;9ece   ; ya buceando
	ld a,l			;9ed0   ; abajo?
	and 004h		;9ed1
	jr z,L_9EFE		;9ed3   ; no: a flotar
	xor a			;9ed5
L_9ED6:
	ld e,0ffh		;9ed6   ; sube
	bit 2,l		;9ed8   ; abajo?
	jr z,L_9EDE		;9eda
	ld e,001h		;9edc
L_9EDE:
	ld d,a			;9ede   ; baja mientras se aprieta
	ld a,(0e047h)		;9edf   ; la celda cuyo suelo pisa
	cp 034h		;9ee2   ; en el lago hondo se baja a la fila siguiente
	jr z,L_9EF3		;9ee4
	ld a,(0e051h)		;9ee6   ; la altura dentro del piso; en 38 pisa el suelo
	cp 038h		;9ee9   ; en los demas, hasta el fondo
	jr nz,L_9EF3		;9eeb
	bit 7,e		;9eed
	jr nz,L_9EF3		;9eef   ; en el fondo, ni sube ni baja
	ld e,000h		;9ef1
L_9EF3:
	ld a,d			;9ef3
	add a,e			;9ef4   ; cuanto ha bajado; a cero, flota otra vez
	ld (0e054h),a		;9ef5   ; lo hondo que bucea
	ld a,e			;9ef8
	call sube_o_baja		;9ef9   ; un paso de dos puntos
	jr L_9F4A		;9efc
L_9EFE:
	ld a,(0e053h)		;9efe   ; el vaiven del agua
	inc a			;9f01
	cp 00ah		;9f02   ; diez pasos de vaiven
	jr nz,L_9F07		;9f04
	xor a			;9f06
L_9F07:
	ld (0e053h),a		;9f07   ; el vaiven en el agua
	jr z,L_9F19		;9f0a   ; en el primero y en el sexto, quieto
	cp 005h		;9f0c
	jr z,L_9F19		;9f0e
	ld a,001h		;9f10   ; cuatro hacia abajo
	jr nc,L_9F16		;9f12
	ld a,0ffh		;9f14   ; y cuatro hacia arriba
L_9F16:
	call sube_o_baja		;9f16   ; sube o baja
L_9F19:
	ld a,(0e047h)		;9f19   ; la celda cuyo suelo pisa
	cp 0ffh		;9f1c   ; la ultima celda, con su escalera
	jp z,sale_por_la_escalera		;9f1e
L_9F21:
	ld a,(0e045h)		;9f21   ; el tipo del techo que tiene
	ld d,a			;9f24
	and 009h		;9f25   ; el techo es una orilla? (B o D)
	cp 009h		;9f27
	jr nz,L_9F4A		;9f29
	bit 1,d		;9f2b   ; a que lado
	ld e,030h		;9f2d   ; la izquierda, en 30
	jr nz,L_9F33		;9f2f
	ld e,0c0h		;9f31   ; la derecha, en C0
L_9F33:
	ld a,(0e0ddh)		;9f33   ; la X de Harry
	and 0fch		;9f36   ; cerca, de cuatro en cuatro
	cp e			;9f38   ; aun no ha llegado a ella
	jr nz,L_9F4A		;9f39
	ld a,d			;9f3b
	and 006h		;9f3c
	xor 006h		;9f3e   ; B a la izquierda, D a la derecha
	and b			;9f40   ; nadando hacia ella
	jr z,L_9F4A		;9f41
	sra b		;9f43   ; la mitad del paso
	ld a,0ffh		;9f45   ; saliendo del agua
	ld (0e052h),a		;9f47   ; entrando en el agua (positivo) o saliendo (negativo)
L_9F4A:
	ld a,(0e047h)		;9f4a   ; la celda cuyo suelo pisa
	cp 02ch		;9f4d   ; la catarata empuja siempre hacia abajo
	jr nz,L_9F5A		;9f4f
	bit 1,h		;9f51   ; si ya cae, se deja
	jr nz,L_9F5A		;9f53
	ld a,00eh		;9f55   ; catorce pasos hacia abajo
	ld (0e052h),a		;9f57   ; entrando en el agua (positivo) o saliendo (negativo)
L_9F5A:
	push hl			;9f5a
	ld a,(0e041h)		;9f5b   ; el paso de las piernas
	ld h,a			;9f5e
	ld a,(0e032h)		;9f5f   ; cuadros de juego
	and 003h		;9f62   ; una brazada cada cuatro cuadros
	jr nz,L_9F67		;9f64
	inc h			;9f66
L_9F67:
	ld a,h			;9f67
	cp 004h		;9f68   ; cuatro cuerpos
	jr c,L_9F6D		;9f6a
	xor a			;9f6c
L_9F6D:
	ld (0e041h),a		;9f6d   ; el paso de las piernas
	add a,a			;9f70   ; mirando a la izquierda?
	bit 7,c		;9f71
	jr nz,L_9FA7		;9f73
	ld e,a			;9f75
	ld d,000h		;9f76
	ld hl,08ff1h		;9f78   ; los cuerpos a la derecha
	add hl,de			;9f7b   ; dos bytes por dibujo
	ld e,(hl)			;9f7c
	inc hl			;9f7d
	ld d,(hl)			;9f7e
	ld hl,03fc0h		;9f7f   ; el dibujo F8
	push bc			;9f82
	call descomprime		;9f83   ; el cuerpo
	ld de,08fb1h		;9f86   ; las piernas, cada cuatro cuadros
	ld a,(0e032h)		;9f89   ; cuadros de juego
	and 004h		;9f8c
	jr nz,L_9F93		;9f8e
	ld de,08fc2h		;9f90
L_9F93:
	call descomprime		;9f93   ; las piernas
	ld de,08cf4h		;9f96   ; la cabeza
	ld hl,03fa0h		;9f99
	call descomprime		;9f9c   ; la cabeza
	pop bc			;9f9f
	pop hl			;9fa0
	pop de			;9fa1   ; la vuelta a harry se tira
	ld a,0f4h		;9fa2   ; los tres numeros, desde F4
	jp L_9D1C		;9fa4
L_9FA7:
	add a,a			;9fa7   ; cuatro por dibujo
	add a,068h		;9fa8   ; desde el dibujo 68
	ld (0e0e2h),a		;9faa   ; dibujo del cuerpo
	ld a,064h		;9fad   ; la cabeza ya esta
	ld (0e0deh),a		;9faf   ; dibujo de la cabeza
	ld a,(0e032h)		;9fb2   ; cuadros de juego
	and 004h		;9fb5
	ld de,08fd1h		;9fb7   ; solo las piernas se cambian
	jr nz,L_9FBF		;9fba
	ld de,08fe2h		;9fbc
L_9FBF:
	ld hl,03fe0h		;9fbf   ; el dibujo FC
	push bc			;9fc2
	call descomprime		;9fc3   ; las piernas
	pop bc			;9fc6
	pop hl			;9fc7
	pop de			;9fc8
	ld a,0fch		;9fc9
	jp L_9D26		;9fcb
L_9FCE:
	ld a,001h		;9fce   ; entrando, dos puntos abajo
	call sube_o_baja		;9fd0   ; un paso hacia abajo
	ld a,(0e051h)		;9fd3   ; la altura dentro del piso; en 38 pisa el suelo
	cp 018h		;9fd6   ; a media altura, a nadar
	jr nz,L_9FE4		;9fd8
	xor a			;9fda
	ld (0e052h),a		;9fdb   ; ya flota
	ld (0e054h),a		;9fde   ; lo hondo que bucea
	ld (0e053h),a		;9fe1   ; el vaiven en el agua
L_9FE4:
	ld a,007h		;9fe4
L_9FE6:
	pop de			;9fe6   ; la vuelta a harry se tira
	jp pon_dibujo		;9fe7
L_9FEA:
	ld a,(0e051h)		;9fea   ; la altura dentro del piso; en 38 pisa el suelo
	cp 038h		;9fed   ; llega a la orilla?
	jr z,L_9FFA		;9fef
	ld a,0ffh		;9ff1   ; dos puntos arriba
	call sube_o_baja		;9ff3   ; un paso hacia arriba
	ld a,007h		;9ff6
	jr L_9FE6		;9ff8
L_9FFA:
	res 5,h		;9ffa   ; ya no nada
	ld b,000h		;9ffc
	ret			;9ffe
sale_por_la_escalera:		; En la ultima celda, arriba por el centro: a la escalera
	ld a,l			;9fff   ; arriba
	rra			;a000
	jp nc,L_9F21		;a001
	and 00ah		;a004   ; sin ir a los lados
	jp nz,L_9F21		;a006
	ld a,(0e0ddh)		;a009   ; la X de Harry
	cp 070h		;a00c   ; por el centro, de 70 a 87
	jp c,L_9F21		;a00e   ; a la izquierda del 70, no
	cp 088h		;a011   ; ni desde el 88
	jp nc,L_9F21		;a013
	ld a,(0e051h)		;a016   ; lo que le falta para el techo
	neg		;a019
	sra a		;a01b   ; a pasos de dos
	call sube_o_baja		;a01d   ; un tiron
	res 5,h		;a020   ; ya no nada
	ld a,(0e047h)		;a022   ; y a la escalera del piso de encima
	sub 008h		;a025
	call tipo_de_celda		;a027   ; que hay en esa celda
	ld (0e045h),a		;a02a   ; el tipo del techo que tiene
	jp coge_escalera		;a02d   ; y ya cuelga de la escalera
pon_x:		; La X de los tres sprites de Harry
	ld (0e0ddh),a		;a030   ; la X de Harry
	ld (0e0e1h),a		;a033   ; la X del cuerpo
	ld (0e0e5h),a		;a036   ; la X de las piernas
	ret			;a039
fuera_de_la_escalera:		; Ya no esta en la escalera
	res 3,h		;a03a   ; suelta la escalera
	ld b,000h		;a03c
	ret			;a03e
baja_de_la_escalera:		; Los pasos de salir de la escalera hacia un lado
	and 01fh		;a03f   ; los pasos que faltan
	ld b,a			;a041
	ld a,(0e0ddh)		;a042   ; la X de Harry
	ld e,a			;a045
	ld a,(0e042h)		;a046   ; hacia donde mira y a que paso: 2, FE...
	ld d,a			;a049
	ld a,(0e032h)		;a04a   ; un cuadro si y otro no
	rra			;a04d
	jr c,L_A072		;a04e
	ld a,(0e04dh)		;a050   ; dos o tres puntos por paso
	bit 7,d		;a053
	jr z,L_A059		;a055   ; a la derecha, sumando
	neg		;a057   ; a la izquierda, restando
L_A059:
	add a,e			;a059   ; suma o resta
	call pon_x		;a05a
	ld a,001h		;a05d
	bit 6,c		;a05f   ; arriba o abajo, segun el peldano que dejo
	jr nz,L_A065		;a061
	ld a,0ffh		;a063   ; abajo
L_A065:
	bit 5,c		;a065
	call z,sube_o_baja		;a067   ; dos puntos
	dec c			;a06a   ; un paso menos
	dec b			;a06b
	ld a,c			;a06c
	jr z,fuera_de_la_escalera		;a06d   ; no quedan: suelta
	ld (0e04ch),a		;a06f   ; sigue saliendo
L_A072:
	ld c,d			;a072
	ld a,007h		;a073   ; quieto
	jr L_A0D1		;a075
escalera:		; Subir y bajar, y soltarse por los lados
	bit 3,h		;a077   ; en la escalera?
	jp z,coge_escalera		;a079   ; no esta en la escalera
	ld b,000h		;a07c
	ld a,(0e04ch)		;a07e   ; el peldano; con el bit 7, saliendo de la escalera
	ld c,a			;a081
	bit 7,a		;a082
	jr nz,baja_de_la_escalera		;a084   ; saliendo hacia un lado
	ld a,(0e032h)		;a086   ; cuadros de juego
	and 003h		;a089   ; un peldano cada cuatro cuadros
	jr nz,L_A097		;a08b
	bit 0,l		;a08d   ; arriba?
	jr z,L_A092		;a08f
	dec b			;a091   ; hacia arriba
L_A092:
	bit 2,l		;a092   ; abajo?
	jr z,L_A097		;a094
	inc b			;a096   ; o hacia abajo
L_A097:
	ld a,c			;a097
	cp 00eh		;a098   ; el ultimo peldano antes de otro piso
	call z,tope_de_arriba		;a09a
	cp 00bh		;a09d   ; el primero del suelo
	call z,tope_de_abajo		;a09f
	cp 009h		;a0a2   ; desde el 9 se puede soltar
	call nc,suelta_escalera		;a0a4
	add a,b			;a0a7   ; el peldano nuevo
	jr nz,L_A0AC		;a0a8
	ld a,00eh		;a0aa   ; del 1 se pasa al 14
L_A0AC:
	cp 00fh		;a0ac
	jr nz,L_A0B2		;a0ae
	ld a,001h		;a0b0   ; y del 14 al 1
L_A0B2:
	ld (0e04ch),a		;a0b2   ; el peldano; con el bit 7, saliendo de la escalera
	rra			;a0b5
	rr c		;a0b6
	ld a,b			;a0b8   ; cuatro puntos por peldano
	add a,a			;a0b9
	call sube_o_baja		;a0ba   ; arriba o abajo, segun B
	ld a,(0e051h)		;a0bd   ; la altura dentro del piso; en 38 pisa el suelo
	cp 008h		;a0c0   ; la cabeza en el techo?
	jr nz,L_A0CF		;a0c2
	ld b,0ffh		;a0c4   ; como si fuera hacia arriba
	call tope_de_arriba		;a0c6
	ld a,b			;a0c9   ; si no puede seguir, quieto
	or a			;a0ca
	ld a,005h		;a0cb
	jr z,L_A0D1		;a0cd
L_A0CF:
	ld a,006h		;a0cf   ; el dibujo de la escalera
L_A0D1:
	ld b,000h		;a0d1
	pop de			;a0d3   ; la vuelta a harry se tira
	jp pon_dibujo		;a0d4
tope_de_arriba:		; Sin otra escalera encima, no se sube mas
	ld a,(0e047h)		;a0d7   ; la celda cuyo suelo pisa
	sub 010h		;a0da   ; dos filas menos: el techo de encima
	call tipo_de_celda		;a0dc   ; que hay en esa celda
	and 006h		;a0df   ; tipo 2 o 3: hay otra escalera
	cp 002h		;a0e1
	ld a,c			;a0e3
	ret z			;a0e4
	bit 7,b		;a0e5   ; bajando no importa
	ret z			;a0e7
	res 0,l		;a0e8   ; no sigue
	ld b,000h		;a0ea   ; la escalera acaba aqui: ni apretando
	ret			;a0ec
tope_de_abajo:		; Sin otra escalera debajo, se baja al suelo
	ld a,(0e044h)		;a0ed   ; el tipo del suelo que pisa
	and 006h		;a0f0   ; el suelo que pisa: sigue la escalera?
	cp 002h		;a0f2
	ld a,c			;a0f4
	ret z			;a0f5
	ld a,b			;a0f6
	cp 001h		;a0f7   ; bajando?
	ld a,c			;a0f9
	ret nz			;a0fa
	res 3,h		;a0fb   ; pie en el suelo
	ret			;a0fd
coge_escalera:		; Arriba o abajo, en el centro de la pantalla: a la escalera
	ld a,l			;a0fe
	and 005h		;a0ff   ; arriba o abajo?
	ret z			;a101
	ld b,a			;a102
	ld a,(0e0ddh)		;a103   ; la X de Harry
	cp 068h		;a106   ; solo por el centro, de 68 a 87
	ret c			;a108   ; a la izquierda de 68, no
	cp 088h		;a109
	ret nc			;a10b   ; desde 88, tampoco
	bit 2,b		;a10c   ; abajo?
	ld a,(0e042h)		;a10e   ; hacia donde mira y a que paso: 2, FE...
	ld c,a			;a111
	ld de,0050eh		;a112   ; peldano 14 y dibujo 5
	ld b,004h		;a115   ; dos pasos hacia abajo
	ld a,(0e044h)		;a117   ; el tipo del suelo que pisa
	jr nz,L_A125		;a11a
	ld bc,0fe00h		;a11c   ; hacia arriba, uno, y mirando a la izquierda
	ld de,0060bh		;a11f   ; peldano 11 y dibujo 6
	ld a,(0e045h)		;a122   ; el tipo del techo que tiene
L_A125:
	and 00eh		;a125
	cp 002h		;a127   ; tipo 2 o 3: con escalera
	ret nz			;a129   ; sin escalera
	ld a,b			;a12a
	call sube_o_baja		;a12b   ; el tiron
	ld a,078h		;a12e   ; centrado
	call pon_x		;a130
	ld a,e			;a133
	ld (0e04ch),a		;a134   ; el peldano por el que empieza
	set 3,h		;a137   ; en la escalera
	ld a,d			;a139
	jp L_A0D1		;a13a   ; a poner el dibujo
suelta_escalera:		; Izquierda o derecha a la altura del suelo: a salir de la escalera
	ld a,l			;a13d
	and 00ah		;a13e   ; hay que ir de lado
	ld a,c			;a140
	ret z			;a141   ; no aprieta a los lados
	ld a,l			;a142
	and 005h		;a143   ; y no arriba ni abajo
	ld a,c			;a145
	ret nz			;a146   ; aprieta arriba o abajo
	push hl			;a147
	ld hl,0a156h		;a148   ; desde el 9: dos bytes por peldano
	ld a,c			;a14b
	add a,a			;a14c
	ld d,000h		;a14d
	ld e,a			;a14f
	add hl,de			;a150
	ld e,(hl)			;a151
	inc hl			;a152
	ld d,(hl)			;a153
	pop hl			;a154
	ld (0e04ch),de		;a155   ; cuantos pasos, y de cuantos puntos
	ld a,001h		;a159   ; hacia donde mira al salir
	bit 1,l		;a15b   ; derecha?
	jr nz,L_A161		;a15d
	ld a,0ffh		;a15f
L_A161:
	ld (0e042h),a		;a161   ; hacia donde mira y a que paso: 2, FE...
	ld b,000h		;a164
	ld a,e			;a166
	ret			;a167

; ----------------------------------------------------------------------
; DATOS pasos_de_salida: Desde los peldanos 9 a 14: cuantos pasos y de cuantos
;   puntos para salir de la escalera
;   0xa168..0xa174  (12 bytes)
DATA_pasos_de_salida:
	defb 0c6h,002h	; a168
	defb 0c4h,003h	; a16a
	defb 0c2h,006h	; a16c
	defb 0e2h,006h	; a16e
	defb 082h,006h	; a170
	defb 084h,003h	; a172

; ======================================================================
; CODIGO 0xa174..0xa209  (149 bytes)
; ======================================================================


suelo_entero:		; Suelo: nada
	ret			;a174
suelo_con_agujero:		; Agujero en el centro
	call mira_agujero		;a175   ; si esta en el centro, cae
	ret			;a178
suelo_con_escalera:		; Agujero con escalera
	call mira_agujero		;a179   ; si esta en el centro, cae
	ret			;a17c
suelo_con_tres_huecos:		; Agujero con escalera y dos huecos mas
	ld a,h			;a17d
	and 0a0h		;a17e   ; nadando o en el globo, no
	ret nz			;a180
	call mira_agujero		;a181
	ld a,d			;a184
	cp 04ah		;a185   ; el hueco de la izquierda, de 4A a 56
	ret c			;a187   ; a la izquierda del hueco
	cp 0a7h		;a188
	ret nc			;a18a   ; a la derecha del segundo
	cp 09ah		;a18b   ; y el de la derecha, de 9A a A6
	jr nc,cae		;a18d   ; dentro del segundo
	cp 057h		;a18f
	ret nc			;a191   ; entre los dos
suelo_abierto:		; Sin suelo
	res 5,h		;a192   ; al caer, deja de nadar
cae:		; Empieza a caer
	bit 7,h		;a194   ; colgado del globo no se cae
	ret nz			;a196
	xor a			;a197
	ld (0e048h),a		;a198   ; no la lee nadie
	set 1,h		;a19b   ; cae
	ret			;a19d
suelo_del_pozo:		; Sin suelo; mira si debajo sigue el pozo
	ld a,(0e047h)		;a19e   ; la celda cuyo suelo pisa
	add a,008h		;a1a1   ; el suelo del piso de debajo
	call tipo_de_celda		;a1a3   ; que hay en esa celda
	inc a			;a1a6   ; tipos 5 y 6: el pozo sigue
	and 00eh		;a1a7
	cp 006h		;a1a9
	jr z,cae		;a1ab   ; en el pozo, conserva el impulso
	xor a			;a1ad   ; si no, no hace falta apretar para llegar
	ld (0e064h),a		;a1ae   ; ha saltado al pozo desde una repisa
	jr cae		;a1b1
al_agua:		; Se mete en el agua
	ld a,h			;a1b3
	and 0a0h		;a1b4   ; nadando o en el globo, no
	ret nz			;a1b6
	set 5,h		;a1b7   ; nada
	ld a,00ch		;a1b9   ; doce pasos de entrada
	ld (0e052h),a		;a1bb   ; entrando en el agua (positivo) o saliendo (negativo)
	xor a			;a1be
	ld (0e053h),a		;a1bf   ; el vaiven en el agua
	ld (0e054h),a		;a1c2   ; lo hondo que bucea
	ret			;a1c5
suelo_con_repisa:		; Una repisa pegada a la pared; el resto, hueco
	ld a,h			;a1c6
	and 0a0h		;a1c7
	ret nz			;a1c9
	ld a,(0e051h)		;a1ca   ; la altura dentro del piso; en 38 pisa el suelo
	cp 038h		;a1cd   ; de pie en el suelo?
	jr nz,cae		;a1cf
	ld a,(0e047h)		;a1d1   ; la celda cuyo suelo pisa
	sub 008h		;a1d4
	call pared_a_la_derecha		;a1d6   ; la repisa esta en el lado de la pared
	ld a,d			;a1d9
	jr c,L_A1E1		;a1da
	cp 0c6h		;a1dc   ; a la derecha, desde C6
	ret nc			;a1de
	jr cae		;a1df
L_A1E1:
	cp 029h		;a1e1   ; a la izquierda, hasta 28
	ret c			;a1e3
	jr cae		;a1e4
mira_agujero:		; Entre 70 y 7F, al agujero, salvo en la escalera
	ld a,h			;a1e6
	and 0a0h		;a1e7   ; nadando o en el globo, no
	ret nz			;a1e9
	bit 3,h		;a1ea   ; en la escalera?
	ret nz			;a1ec
	ld a,d			;a1ed   ; la X
	cp 070h		;a1ee   ; por debajo de 70, suelo
	ret c			;a1f0
	cp 080h		;a1f1   ; y desde 80, tambien
	ret nc			;a1f3
	xor a			;a1f4
	ld (0e048h),a		;a1f5   ; no lo lee nadie
	set 1,h		;a1f8   ; cae
	set 4,h		;a1fa   ; por el agujero
	ret			;a1fc
agua_con_orilla_izquierda:		; Hasta 29, tierra
	ld a,029h		;a1fd   ; hasta 29, tierra
	cp d			;a1ff   ; mas a la derecha, agua
	jr c,al_agua		;a200
	ret			;a202
agua_con_orilla_derecha:		; Desde C5, tierra
	ld a,0c5h		;a203   ; desde C5, tierra
	cp d			;a205   ; mas a la izquierda, agua
	jr nc,al_agua		;a206
	ret			;a208

; ----------------------------------------------------------------------
; DATOS tabla_suelos: Lo que hace cada tipo de suelo, del 0 al 14. Falta el
;   15, que solo sale en la fila de los arboles
;   0xa209..0xa227  (30 bytes)
DATA_tabla_suelos:
	defw 0a174h,0a175h,0a179h,0a17dh,0a1b3h	; a209
	defw 0a19eh,0a1c6h,0a192h,0a174h,0a174h	; a213
	defw 0a1b3h,0a1fdh,0a1b3h,0a203h,0a1b3h	; a21d

; ======================================================================
; CODIGO 0xa227..0xa408  (481 bytes)
; ======================================================================


caida:		; Un paso de caida, a dos puntos por cuadro
	bit 1,h		;a227   ; cae?
	ret z			;a229
	ld a,(0e064h)		;a22a   ; ha saltado al pozo desde una repisa
	or a			;a22d
	ld d,a			;a22e   ; D = si salto al pozo desde una repisa
	jr nz,L_A241		;a22f   ; entonces sigue el impulso, sin mandos
	ld a,(0e044h)		;a231   ; el tipo del suelo que pisa
	cp 003h		;a234   ; en el piso de tres huecos
	jr nz,L_A241		;a236
	ld a,(0e032h)		;a238   ; cuadros de juego
	and 03fh		;a23b   ; solo una vez de cada 64 cuadros
	ld a,00ah		;a23d   ; izquierda y derecha valen
	jr z,L_A242		;a23f
L_A241:
	xor a			;a241   ; si no, cayendo no hay mandos
L_A242:
	and l			;a242
	ld l,a			;a243
	ld a,(0e051h)		;a244   ; la altura dentro del piso; en 38 pisa el suelo
	cp 036h		;a247   ; a dos puntos del suelo
	jr nz,L_A261		;a249
	res 1,h		;a24b   ; ya no cae
	res 4,h		;a24d   ; ya no va por el agujero
	ld a,(0e044h)		;a24f   ; un piso del pozo, con repisa
	cp 006h		;a252   ; el 6
	jr nz,L_A25A		;a254
	ld a,d			;a256   ; si salto al pozo apretando, esta caida no se apunta: no cuesta
	or a			;a257
	jr nz,L_A261		;a258
L_A25A:
	ld a,001h		;a25a   ; ha caido un piso
	set 0,h		;a25c   ; cae varios pisos
	ld (0e049h),a		;a25e   ; pisos que lleva cayendo
L_A261:
	ld a,001h		;a261   ; dos puntos abajo
	call sube_o_baja		;a263   ; sube_o_baja con A = 1
	ld a,d			;a266
	or a			;a267   ; cayendo sin mas, ya esta
	ret z			;a268
	ld a,(0e042h)		;a269   ; hacia donde mira y a que paso: 2, FE...
	ld c,a			;a26c
	ld a,(0e032h)		;a26d   ; por el pozo, de lado: uno y dos puntos, por turnos
	and 001h		;a270
	inc a			;a272
	bit 7,c		;a273   ; hacia donde mira
	jr z,L_A279		;a275
	neg		;a277   ; hacia la izquierda
L_A279:
	ld c,a			;a279
	ld b,a			;a27a
	ld (0e043h),a		;a27b   ; el paso en X que lleva
	ld a,007h		;a27e   ; la pose del aire
	pop de			;a280   ; la vuelta a harry se tira
	jp pon_dibujo		;a281
sube_o_baja:		; A pasos de dos puntos: Harry en la pantalla y en el piso; cerca de los bordes pide correr la pantalla
	or a			;a284
	ret z			;a285
	push bc			;a286
	add a,a			;a287   ; de pasos a puntos
	ld b,a			;a288
	ld a,(0e0dch)		;a289   ; la Y de Harry
	add a,b			;a28c   ; la Y nueva
	ld (0e0dch),a		;a28d   ; la Y de Harry
	ld (0e0e0h),a		;a290   ; la Y del cuerpo
	add a,010h		;a293   ; las piernas, 16 mas abajo
	ld (0e0e4h),a		;a295   ; la Y de las piernas
	ld c,a			;a298
	ld a,(0e050h)		;a299   ; el estado de Harry, un bit por cosa
	and 040h		;a29c   ; muerto, se corre siempre
	jr nz,L_A2AE		;a29e
	ld a,(0e034h)		;a2a0   ; la celda de arriba de la pantalla
	cp 0dch		;a2a3   ; la pantalla mas honda no baja mas
	jr z,L_A2AE		;a2a5
	ld a,(0e044h)		;a2a7   ; el tipo del suelo que pisa
	cp 009h		;a2aa   ; sobre la tierra maciza, tampoco
	jr z,L_A2BF		;a2ac
L_A2AE:
	ld a,c			;a2ae
	cp 094h		;a2af   ; demasiado abajo en la pantalla
	ld c,002h		;a2b1   ; que corra hacia arriba
	jr nc,L_A2BB		;a2b3
	ld c,0feh		;a2b5
	cp 038h		;a2b7   ; demasiado arriba
	jr nc,L_A2BF		;a2b9
L_A2BB:
	ld a,c			;a2bb
	ld (0e031h),a		;a2bc   ; se correra en los cuadros que siguen
L_A2BF:
	ld a,(0e051h)		;a2bf   ; la altura dentro del piso; en 38 pisa el suelo
	add a,b			;a2c2   ; la altura en el piso
	jr z,L_A2DD		;a2c3
	jp m,L_A2DD		;a2c5
	cp 039h		;a2c8   ; 56 puntos por piso
	jr c,L_A2D8		;a2ca
	sub 038h		;a2cc   ; lo que pasa, al de debajo
	push af			;a2ce
	ld a,(0e047h)		;a2cf   ; la celda cuyo suelo pisa
	add a,008h		;a2d2   ; una fila mas
L_A2D4:
	ld (0e047h),a		;a2d4   ; la celda cuyo suelo pisa
	pop af			;a2d7
L_A2D8:
	ld (0e051h),a		;a2d8   ; la altura dentro del piso; en 38 pisa el suelo
	pop bc			;a2db
	ret			;a2dc
L_A2DD:
	add a,038h		;a2dd   ; 56 puntos mas, y el piso de encima
	push af			;a2df
	ld a,(0e047h)		;a2e0   ; la celda cuyo suelo pisa
	sub 008h		;a2e3   ; una fila menos
	jr L_A2D4		;a2e5
cuenta_la_caida:		; Quita 100 puntos por piso caido y corre la pantalla
	ld a,h			;a2e7
	and 022h		;a2e8   ; cayendo aun, o nadando
	jr nz,L_A323		;a2ea
	bit 0,h		;a2ec   ; ni ha empezado a caer
	ret z			;a2ee
	ld a,(0e047h)		;a2ef   ; la celda cuyo suelo pisa
	and 007h		;a2f2
	cp 004h		;a2f4   ; en la columna 4, la del pozo, no cuesta
	jr z,L_A323		;a2f6
	ld a,(0e049h)		;a2f8   ; pisos que lleva cayendo
	inc a			;a2fb
	cp 006h		;a2fc   ; seis pasos por piso
	jr z,L_A317		;a2fe
	ld (0e049h),a		;a300   ; pisos que lleva cayendo
	cp 002h		;a303   ; en el segundo, el ruido
	jr nz,L_A30E		;a305
	ld d,a			;a307
	ld a,004h		;a308
	ld (0e066h),a		;a30a   ; el ruido de la caida
	ld a,d			;a30d
L_A30E:
	rrca			;a30e   ; impares y pares, un cuarto cada vez
	and 080h		;a30f   ; 80 o 0
	or 040h		;a311   ; mas 40: la pantalla sube
	call corre_pantalla		;a313
	ret			;a316
L_A317:
	push bc			;a317
	ld bc,00100h		;a318   ; 100 puntos menos
	push hl			;a31b
	call quita_puntos		;a31c
	pop hl			;a31f
	pop bc			;a320
	jr L_A336		;a321
L_A323:
	ld a,(0e049h)		;a323   ; pisos que lleva cayendo
	or a			;a326
	jr z,L_A336		;a327   ; no ha caido ningun piso
	cp 001h		;a329
	jr z,L_A336		;a32b   ; ni ha corrido la pantalla
	and 001h		;a32d
	jr nz,L_A336		;a32f   ; si es impar, un cuarto en contra para cuadrarla
	ld a,0c0h		;a331
	call corre_pantalla		;a333   ; un cuarto hacia abajo
L_A336:
	xor a			;a336
	ld (0e049h),a		;a337   ; pisos que lleva cayendo
	res 0,h		;a33a   ; ya no cae varios pisos
	ret			;a33c
salto:		; Un paso del salto, de 26
	ld a,(0e04ah)		;a33d   ; el paso del salto, de 0 a 25
	bit 2,h		;a340   ; salta?
	jr nz,L_A358		;a342
	bit 6,l		;a344   ; recien apretado
	ret z			;a346
	ld a,(0e044h)		;a347   ; el tipo del suelo que pisa
	cp 006h		;a34a   ; en el pozo con repisa
	ld a,001h		;a34c
	ld (0e066h),a		;a34e   ; el ruido del salto, y la marca de saltar al pozo
	jr nz,L_A356		;a351
	ld (0e064h),a		;a353   ; al caer seguira de lado
L_A356:
	set 2,h		;a356   ; salta
L_A358:
	ld d,a			;a358
	cp 003h		;a359   ; en el cuarto paso
	jr nz,L_A373		;a35b
	ld a,b			;a35d   ; si salto parado
	or a			;a35e   ; solo si va derecho
	jr nz,L_A373		;a35f
	ld a,l			;a361
	and 00ah		;a362
	jr z,L_A373		;a364   ; y ahora aprieta a un lado, sale andando
	ld c,0feh		;a366   ; a la izquierda
	and 008h		;a368
	jr nz,L_A36E		;a36a
	ld c,002h		;a36c   ; a la derecha
L_A36E:
	ld b,c			;a36e
	ld (0e042h),bc		;a36f   ; y con ese paso sale
L_A373:
	inc d			;a373   ; un paso mas
	ld a,(0e047h)		;a374   ; la celda cuyo suelo pisa
	ld (0e139h),a		;a377   ; el tercio de la pantalla de la fila de arriba
	and 007h		;a37a   ; en la columna 4
	cp 004h		;a37c
	jr nz,L_A38E		;a37e
	ld a,(0e044h)		;a380   ; el tipo del suelo que pisa
	cp 006h		;a383   ; sobre el hueco
	jr nz,L_A38E		;a385
	ld a,b			;a387   ; yendo de lado?
	or b			;a388
	ld (0e139h),a		;a389   ; el tercio de la pantalla de la fila de arriba
	jr z,L_A38F		;a38c   ; y si no, dos pasos por cuadro
L_A38E:
	inc d			;a38e
L_A38F:
	ld a,d			;a38f
	cp 01ah		;a390   ; 26 pasos
	jr nc,L_A3E2		;a392
	push hl			;a394
	ld hl,0a408h		;a395
	ld (0e04ah),a		;a398   ; el paso de ahora
	srl a		;a39b   ; un valor cada dos pasos
	jr z,L_A3A0		;a39d
	dec a			;a39f
L_A3A0:
	ld e,a			;a3a0   ; el ultimo valor sirve para los tres ultimos
	ld d,000h		;a3a1
	add hl,de			;a3a3
	ld a,(hl)			;a3a4
	call sube_o_baja		;a3a5   ; un punto arriba, nada o un punto abajo, por dos
	pop hl			;a3a8
	pop de			;a3a9   ; la vuelta a harry se tira
	ld a,(0e139h)		;a3aa   ; el tercio de la pantalla de la fila de arriba
	or a			;a3ad
	ld a,007h		;a3ae   ; la pose del aire
	jp nz,pon_dibujo		;a3b0   ; yendo de lado, la del aire
	push bc			;a3b3
	push hl			;a3b4
	ld hl,03fa0h		;a3b5   ; el dibujo F4: los brazos en alto
	bit 7,c		;a3b8
	jr nz,L_A3CB		;a3ba
	ld de,08eeeh		;a3bc   ; cabeza y cuerpo, a la derecha
	call descomprime		;a3bf   ; cabeza y brazos
	ld de,08ce5h		;a3c2   ; y las piernas
	call descomprime		;a3c5   ; piernas
	jp L_9D0F		;a3c8
L_A3CB:
	ld de,08f1ah		;a3cb   ; cabeza y cuerpo, a la izquierda
	call descomprime		;a3ce   ; cabeza y brazos
	pop hl			;a3d1
	ld a,0f4h		;a3d2
	ld (0e0deh),a		;a3d4   ; dibujo de la cabeza
	ld a,0f8h		;a3d7
	ld (0e0e2h),a		;a3d9   ; dibujo del cuerpo
	ld a,060h		;a3dc   ; las piernas ya estan en la VRAM
	pop bc			;a3de
	jp L_9D26		;a3df
L_A3E2:
	xor a			;a3e2
	ld (0e04ah),a		;a3e3   ; el salto ha acabado
	res 2,h		;a3e6   ; ya no salta
	pop de			;a3e8
	ld a,(0e043h)		;a3e9   ; el paso en X que lleva
	or a			;a3ec
	jr z,L_A3FE		;a3ed   ; si iba parado, al suelo
	ld a,(0e044h)		;a3ef   ; el tipo del suelo que pisa
	cp 006h		;a3f2   ; un hueco delante: sigue con la pose del aire
	jr z,L_A403		;a3f4   ; el pozo con repisa
	cp 00bh		;a3f6
	jr z,L_A403		;a3f8   ; la orilla izquierda
	cp 00dh		;a3fa
	jr z,L_A403		;a3fc   ; la orilla derecha
L_A3FE:
	ld a,005h		;a3fe   ; quieto
	jp pon_dibujo		;a400   ; de pie
L_A403:
	ld a,007h		;a403   ; la del aire
	jp pon_dibujo		;a405

; ----------------------------------------------------------------------
; DATOS curva_del_salto: Lo que sube o baja en cada pareja de pasos
;   0xa408..0xa414  (12 bytes)
DATA_curva_del_salto:
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,001h,001h,001h	; a408  ............

; ======================================================================
; CODIGO 0xa414..0xa533  (287 bytes)
; ======================================================================


espeja_sprites:		; B dibujos de la VRAM, dados la vuelta
	push hl			;a414
	ld l,b			;a415   ; 32 bytes por dibujo
	ld h,000h		;a416
	add hl,hl			;a418   ; numero de dibujos por 32
	add hl,hl			;a419
	add hl,hl			;a41a
	add hl,hl			;a41b
	add hl,hl			;a41c   ; por 32
	push hl			;a41d
	push bc			;a41e
	ld b,h			;a41f
	ld c,l			;a420
	ld hl,0e000h		;a421   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	call vram_a_ram		;a424   ; a la RAM, desde E000
	pop bc			;a427
	ld de,0e000h		;a428   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	ld hl,0e010h		;a42b   ; HL = la otra mitad
L_A42E:
	ld c,010h		;a42e   ; 16 lineas
	push bc			;a430
L_A431:
	ld b,008h		;a431   ; de derecha a izquierda, y las dos mitades se cambian
	ld a,(de)			;a433
L_A434:
	rra			;a434
	rl (hl)		;a435   ; lo que sale de una entra en la otra
	djnz L_A434		;a437
	rra			;a439   ; nueve giros: A queda con la otra mitad
	ld (de),a			;a43a
	inc de			;a43b
	inc hl			;a43c
	dec c			;a43d
	jr nz,L_A431		;a43e
	ld bc,00010h		;a440   ; al dibujo siguiente
	add hl,bc			;a443
	ex de,hl			;a444
	add hl,bc			;a445
	ex de,hl			;a446
	pop bc			;a447
	djnz L_A42E		;a448
	pop bc			;a44a
	pop de			;a44b
	ld hl,0e000h		;a44c   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	call ram_a_vram		;a44f   ; de vuelta a la VRAM
	ret			;a452
globo:		; Colgado del globo: sube solo; abajo no lo para
	push bc			;a453
	ld a,(0e031h)		;a454   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	or a			;a457
	jr z,L_A46A		;a458
	jp m,L_A46A		;a45a   ; corriendo hacia abajo: sigue
	ld a,(0e0dch)		;a45d   ; la Y de Harry
	cp 068h		;a460   ; colgado y alto en la pantalla
	ld a,0c0h		;a462   ; que baje el mundo
	jr c,L_A467		;a464
	xor a			;a466
L_A467:
	ld (0e031h),a		;a467   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
L_A46A:
	xor a			;a46a
	ld (0e064h),a		;a46b   ; ha saltado al pozo desde una repisa
	ld a,(0e0ddh)		;a46e   ; la X de Harry
	add a,b			;a471   ; la X nueva
	ld e,a			;a472
	ld d,0ech		;a473   ; el cordel hacia un lado
	bit 7,c		;a475
	jr nz,L_A47B		;a477
	ld d,0f0h		;a479   ; o hacia el otro
L_A47B:
	ld a,l			;a47b
	and 005h		;a47c   ; arriba o abajo?
	jr z,L_A482		;a47e
	rra			;a480   ; arriba: 0, sube en todos los cuadros
	dec a			;a481
L_A482:
	inc a			;a482   ; nada: 1, uno de cada dos; abajo: 2, tambien la mitad, a tirones
	ld b,a			;a483
	ld a,(0e032h)		;a484   ; cuadros de juego
	and b			;a487
	push af			;a488
	ld a,(0e034h)		;a489   ; la celda de arriba de la pantalla
	cp 03ch		;a48c   ; la pantalla mas honda
	jr nz,L_A49F		;a48e
	ld a,(0e039h)		;a490   ; filas que se ven de la primera celda, de 1 a 7
	cp 005h		;a493   ; y cinco filas a la vista: sube el, no el mundo
	jr nz,L_A49F		;a495   ; en otro caso, el mundo
	pop af			;a497
	ld a,0ffh		;a498
	call z,sube_o_baja		;a49a   ; sube el solo
	jr L_A4A3		;a49d
L_A49F:
	pop af			;a49f
	call z,sube_el_globo		;a4a0   ; sube con el mundo
L_A4A3:
	ld a,(0e0dch)		;a4a3   ; la Y de Harry
	sub 01dh		;a4a6   ; el globo, 29 puntos por encima de Harry
	ld ix,0e0d0h		;a4a8
	call pinta_globo		;a4ac
	ld a,(0e047h)		;a4af   ; la celda cuyo suelo pisa
	cp 04ch		;a4b2   ; el piso 9, columna 4: el final del pozo
	jr nz,L_A4CB		;a4b4
	ld a,(0e051h)		;a4b6   ; la altura dentro del piso; en 38 pisa el suelo
	cp 01ch		;a4b9   ; a media altura
	jr nz,L_A4CB		;a4bb
	res 7,h		;a4bd   ; se suelta
	set 1,h		;a4bf   ; y cae
	ld a,003h		;a4c1   ; el ruido del globo
	ld (0e066h),a		;a4c3   ; el efecto; con el bit 7, ya sonando
	ld a,002h		;a4c6   ; la melodia de andar
	ld (0e065h),a		;a4c8   ; la melodia; con el bit 7, ya sonando
L_A4CB:
	bit 7,c		;a4cb
	jr nz,L_A4E7		;a4cd
	push hl			;a4cf
	push de			;a4d0
	ld hl,03fa0h		;a4d1   ; los brazos en alto
	ld de,08eeeh		;a4d4
	call descomprime		;a4d7   ; cabeza y brazos
	ld hl,03fe0h		;a4da   ; el dibujo FC: las piernas
	ld de,08c6fh		;a4dd   ; las piernas de quieto
	call descomprime		;a4e0
	pop de			;a4e3
	jp L_9D0F		;a4e4   ; mirando a la derecha
L_A4E7:
	push hl			;a4e7
	push de			;a4e8
	ld hl,03fa0h		;a4e9   ; los brazos en alto, a la izquierda
	ld de,08f1ah		;a4ec
	call descomprime		;a4ef   ; cabeza y brazos
	pop de			;a4f2
	pop hl			;a4f3
	ld a,0f4h		;a4f4
	ld (0e0deh),a		;a4f6   ; dibujo de la cabeza
	ld a,0f8h		;a4f9
	ld (0e0e2h),a		;a4fb   ; dibujo del cuerpo
	ld a,048h		;a4fe   ; las piernas, el dibujo 48
	pop bc			;a500
	jp L_9D26		;a501
sube_el_globo:		; Un paso hacia arriba corriendo la pantalla
	ld a,(0e031h)		;a504   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	or a			;a507   ; corriendo la pantalla?
	jr z,L_A517		;a508
	ld a,(0e039h)		;a50a   ; filas que se ven de la primera celda, de 1 a 7
	cp 003h		;a50d   ; a tres filas justas
	jr nz,L_A517		;a50f
	ld a,(0e02eh)		;a511   ; cuartos de caracter bajados: 00, 40, 80 o C0
	cp 0c0h		;a514   ; y a un cuarto de llegar, espera
	ret z			;a516
L_A517:
	push de			;a517
	ld a,(0e051h)		;a518   ; dos puntos mas arriba en el piso
	sub 002h		;a51b
	jr nz,L_A529		;a51d   ; queda piso
	ld a,(0e047h)		;a51f   ; la celda cuyo suelo pisa
	sub 008h		;a522   ; al piso de encima
	ld (0e047h),a		;a524   ; la celda cuyo suelo pisa
	ld a,038h		;a527   ; por abajo
L_A529:
	ld (0e051h),a		;a529   ; la altura dentro del piso; en 38 pisa el suelo
	ld a,040h		;a52c   ; el mundo baja un cuarto
	call corre_pantalla		;a52e   ; hacia arriba
	pop de			;a531
	ret			;a532

; ----------------------------------------------------------------------
; DATOS tabla_mandos: De los cuatro bits del mando (cifra alta) y de las
;   flechas (cifra baja) a 1 arriba, 2 derecha, 4 abajo, 8 izquierda
;   0xa533..0xa543  (16 bytes)
DATA_tabla_mandos:
	defb 000h,018h,041h,048h,084h,09ch,0c5h,0ddh,022h,03ah,063h,07bh,0a6h,0beh,0e7h,0ffh	; a533  ..AH....":c{....

; ======================================================================
; CODIGO 0xa543..0xa61d  (218 bytes)
; ======================================================================


cuatro_objetos:		; Los objetos de las cuatro celdas a la vista
	exx			;a543   ; los registros de antes se guardan al otro lado
	ld hl,0e003h		;a544   ; el primer sitio de los cuatro
	ld (0e001h),hl		;a547   ; en que sitio de los cuatro empieza la lista de objetos
	ld a,(0e034h)		;a54a   ; la celda de arriba de la pantalla
	sub 018h		;a54d   ; una celda mas arriba de la segunda
	ld c,a			;a54f
	ld b,004h		;a550   ; cuatro celdas
L_A552:
	call objeto_por_abajo		;a552   ; el objeto de cada una
	ld a,c			;a555
	add a,008h		;a556
	ld c,a			;a558
	djnz L_A552		;a559
	exx			;a55b
	ret			;a55c
objeto_por_abajo:		; El objeto que entra por abajo
	push bc			;a55d
	push hl			;a55e
	ld hl,(0e001h)		;a55f   ; en que sitio de los cuatro empieza la lista de objetos
	ld a,l			;a562   ; en el cuarto sitio?
	cp 01bh		;a563
	jr nz,L_A569		;a565
	ld a,0fbh		;a567   ; vuelta al primero
L_A569:
	add a,008h		;a569
	ld (0e001h),a		;a56b   ; en que sitio de los cuatro empieza la lista de objetos
	ld a,c			;a56e
	add a,018h		;a56f   ; la celda que entra es la cuarta de abajo
	jr L_A586		;a571
objeto_por_arriba:		; El objeto que entra por arriba
	push bc			;a573
	push hl			;a574
	ld hl,(0e001h)		;a575   ; en que sitio de los cuatro empieza la lista de objetos
	ld a,l			;a578   ; en el primero?
	cp 003h		;a579
	jr nz,L_A57F		;a57b
	ld a,023h		;a57d   ; vuelta al cuarto
L_A57F:
	sub 008h		;a57f
	ld (0e001h),a		;a581   ; en que sitio de los cuatro empieza la lista de objetos
	ld l,a			;a584
	ld a,c			;a585
L_A586:
	push af			;a586
	ex de,hl			;a587   ; DE = su sitio
	call tipo_de_celda		;a588   ; que hay en esa celda
	rra			;a58b   ; la cifra del objeto, por dos
	rra			;a58c
	rra			;a58d
	and 01eh		;a58e
	ld b,000h		;a590   ; la rutina de su clase
	ld c,a			;a592   ; la tabla
	ld hl,0a61dh		;a593
	add hl,bc			;a596
	ldi		;a597   ; el byte bajo
	ldi		;a599   ; y el alto
	pop af			;a59b
	ld (de),a			;a59c   ; la celda
	inc de			;a59d
	ld a,077h		;a59e   ; 77: recien llegado
	ld (de),a			;a5a0
	xor a			;a5a1
	ld b,004h		;a5a2   ; y lo demas a cero
L_A5A4:
	inc de			;a5a4   ; paso, dibujo, L, X e Y
	ld (de),a			;a5a5
	djnz L_A5A4		;a5a6
	pop hl			;a5a8
	pop bc			;a5a9
	ret			;a5aa
mueve_objetos:		; Los cuatro objetos: cada uno, por su rutina
	ld hl,0e0a0h		;a5ab   ; los sprites de los objetos
	push hl			;a5ae
	pop ix		;a5af
	ld b,030h		;a5b1   ; cuatro por tres sprites de cuatro bytes
	call borra		;a5b3
	ld hl,(0e001h)		;a5b6   ; en que sitio de los cuatro empieza la lista de objetos
	ld a,(0e039h)		;a5b9   ; filas que se ven de la primera celda, de 1 a 7
	xor 007h		;a5bc   ; filas que ya se han ido por arriba
	add a,a			;a5be   ; ocho puntos cada una
	add a,a			;a5bf   ; ocho puntos por fila
	add a,a			;a5c0
	ld c,a			;a5c1
	ld a,(0e02eh)		;a5c2   ; cuartos de caracter bajados: 00, 40, 80 o C0
	rlca			;a5c5   ; mas los cuartos
	rlca			;a5c6
	xor 003h		;a5c7   ; cuantos cuartos faltan para la fila entera
	add a,a			;a5c9   ; dos puntos por cuarto
	add a,c			;a5ca
	neg		;a5cb   ; C = altura de la primera celda en la pantalla
	add a,010h		;a5cd
	ld c,a			;a5cf
	ld b,004h		;a5d0   ; cuatro objetos
L_A5D2:
	ld e,(hl)			;a5d2   ; DE = su rutina
	inc hl			;a5d3
	ld d,(hl)			;a5d4
	inc hl			;a5d5
	ld a,c			;a5d6
	add a,028h		;a5d7   ; fuera de la pantalla?
	cp 0b0h		;a5d9
	jr nc,L_A5F8		;a5db   ; por debajo de B0 no se pinta
	push bc			;a5dd
	push hl			;a5de   ; guarda donde estaban sus datos
	push ix		;a5df
	call carga_y_salta		;a5e1   ; su rutina
	pop ix		;a5e4   ; IX vuelve a sus sprites
	ld a,l			;a5e6   ; L cambia de sitio para no perderlo
	pop hl			;a5e7
	push hl			;a5e8
	inc hl			;a5e9   ; el paso, a donde estaba
	ld (hl),c			;a5ea
	inc hl			;a5eb
	ld (hl),d			;a5ec
	inc hl			;a5ed   ; y lo demas
	ld (hl),a			;a5ee
	inc hl			;a5ef
	ld (hl),e			;a5f0
	inc hl			;a5f1   ; la Y del primer sprite
	ld a,(ix+000h)		;a5f2   ; su Y, para los choques
	ld (hl),a			;a5f5
	pop hl			;a5f6
	pop bc			;a5f7
L_A5F8:
	ld a,038h		;a5f8   ; cada celda, 56 puntos mas abajo
	add a,c			;a5fa
	ld c,a			;a5fb
	ld de,0000ch		;a5fc   ; tres sprites por objeto
	add ix,de		;a5ff
	ld a,l			;a601
	cp 01dh		;a602   ; el ultimo sitio?
	jr nz,L_A608		;a604
	ld a,0fdh		;a606   ; vuelta al primero
L_A608:
	add a,006h		;a608   ; el siguiente
	ld l,a			;a60a   ; otra celda
	djnz L_A5D2		;a60b
	ret			;a60d
carga_y_salta:		; Los datos del objeto a los registros y a su rutina
	push de			;a60e   ; la direccion de la rutina, a la pila
	ld a,c			;a60f
	ld b,(hl)			;a610   ; B = la celda
	inc hl			;a611
	ld c,(hl)			;a612   ; C = el paso
	inc hl			;a613
	ld d,(hl)			;a614   ; D y E, los dos campos que siguen
	inc hl			;a615
	ld e,(hl)			;a616
	inc hl			;a617
	ld h,(hl)			;a618
	ld l,e			;a619
	ld e,h			;a61a   ; E = la X
	ld h,a			;a61b   ; H = la altura de su celda
	ret			;a61c   ; salta a la rutina

; ----------------------------------------------------------------------
; DATOS tabla_objetos: La rutina de cada clase de objeto, de 0 a 12
;   0xa61d..0xa637  (26 bytes)
DATA_tabla_objetos:
	defw 0a637h,0a63ah,0a89ch,0a8a0h,0a92ah,0a8ddh,0a9c0h,0aa2ch,0a9ffh,0a687h,0a76dh,0a7e9h,0a84bh	; a61d

; ======================================================================
; CODIGO 0xa637..0xaa75  (1086 bytes)
; ======================================================================


sin_objeto:		; Nada
	ld e,000h		;a637   ; sin sprites
	ret			;a639
cruz:		; La cruz roja, quieta
	ld a,h			;a63a
	add a,03ah		;a63b   ; 3A mas abajo que su celda
	ld (ix+000h),a		;a63d   ; la Y del primer sprite
	ld e,03ah		;a640   ; y en X = 3A
	ld (ix+001h),e		;a642   ; la X del primer sprite
	ld (ix+002h),08ch		;a645   ; el dibujo del primer sprite
	ld (ix+003h),006h		;a649   ; el color del primer sprite
	ret			;a64d
altura_de_vuelo:		; El vaiven: A dibujo, de 0 a 7 puntos abajo y arriba
	push af			;a64e
	ld a,c			;a64f
	cp 077h		;a650   ; recien llegado?
	call z,entra_por		;a652   ; pone C y la X de entrada
	pop af			;a655
	push bc			;a656
	ld c,a			;a657
	ld a,(0e0fch)		;a658   ; el vaiven de los que vuelan, de 0 a 2F
	push hl			;a65b
	cp 018h		;a65c   ; dos vueltas de 24 pasos
	jr c,L_A662		;a65e
	sub 018h		;a660
L_A662:
	cp 00ch		;a662   ; la segunda mitad, al reves
	jr c,L_A670		;a664
	neg		;a666   ; 23 menos lo andado
	add a,017h		;a668   ; 23 menos A
	cp 006h		;a66a
	jr c,L_A674		;a66c
	jr L_A678		;a66e
L_A670:
	cp 006h		;a670
	jr c,L_A678		;a672   ; a mitad de camino, el otro dibujo
L_A674:
	inc c			;a674   ; cuatro numeros de dibujo mas
	inc c			;a675
	inc c			;a676
	inc c			;a677
L_A678:
	add a,a			;a678   ; la curva, en AA75
	add a,075h		;a679   ; mas AA75
	ld l,a			;a67b
	ld a,0aah		;a67c
	adc a,000h		;a67e
	ld h,a			;a680
	ld a,(hl)			;a681
	pop hl			;a682
	add a,h			;a683   ; la altura de la celda, mas la de la curva
	ld h,c			;a684   ; H = el dibujo
	pop bc			;a685
	ret			;a686
murcielago:		; De izquierda a derecha, dos puntos por cuadro; en la columna 4, dos pisos por debajo de Harry, es el globo
	ld a,c			;a687
	cp 066h		;a688   ; ya se ha cogido el globo
	ret z			;a68a
	cp 055h		;a68b   ; es el globo
	jp z,vuela_el_globo		;a68d
	ld a,07ch		;a690   ; el primer dibujo
	call altura_de_vuelo		;a692
	ld d,a			;a695
	add a,024h		;a696   ; su altura
	cp 0c0h		;a698   ; por debajo de la pantalla no se pinta
	ret nc			;a69a
	ld (ix+000h),a		;a69b   ; la Y del primer sprite
	ld (ix+004h),a		;a69e   ; la Y del segundo
	ld (ix+002h),h		;a6a1   ; el dibujo del primer sprite
	ld (ix+006h),h		;a6a4   ; el dibujo del segundo
	ld a,(0e063h)		;a6a7   ; lo que queda de la parada al morir
	or a			;a6aa
	jr nz,L_A6AF		;a6ab
	inc e			;a6ad   ; dos puntos a la derecha
	inc e			;a6ae
L_A6AF:
	ld (ix+001h),e		;a6af   ; la X del primer sprite
	call z,sera_globo		;a6b2
	inc e			;a6b5   ; los dos sprites, a un punto uno de otro
	ld (ix+005h),e		;a6b6   ; la X del segundo
	dec e			;a6b9
	jr nz,L_A6CD		;a6ba   ; en el borde
	ld a,(0e032h)		;a6bc   ; cuadros de juego
	and 00fh		;a6bf   ; espera ahi hasta el paso 16
	jr z,L_A6CD		;a6c1
	ld e,0feh		;a6c3
	xor a			;a6c5   ; y mientras, sin dibujo
	ld (ix+002h),a		;a6c6   ; el dibujo del primer sprite
	ld (ix+006h),a		;a6c9   ; el dibujo del segundo
	ret			;a6cc
L_A6CD:
	ld a,b			;a6cd
	cp 012h		;a6ce   ; por encima de la fila 2: los de la superficie
	jr c,L_A6DB		;a6d0
	ld (ix+003h),003h		;a6d2   ; debajo, uno verde claro y otro gris
	ld (ix+007h),00eh		;a6d6   ; el color del segundo
	ret			;a6da
L_A6DB:
	ld a,001h		;a6db   ; en la superficie, negros
	ld (ix+003h),a		;a6dd   ; el color del primer sprite
	ld (ix+007h),a		;a6e0   ; el color del segundo
	ret			;a6e3
cambia_el_paso:		; Media vuelta
	push af			;a6e4
	ld a,c			;a6e5
	neg		;a6e6   ; el paso cambia de signo
	ld c,a			;a6e8
	pop af			;a6e9
	ret			;a6ea
entra_por:		; De donde sale, segun lo que haga Harry
	ld c,020h		;a6eb   ; entra por 20
	ld a,(0e050h)		;a6ed   ; el estado de Harry, un bit por cosa
	bit 1,a		;a6f0
	jr z,L_A6F6		;a6f2   ; si Harry cae, por 42
	ld c,042h		;a6f4
L_A6F6:
	bit 7,a		;a6f6
	jr z,L_A6FC		;a6f8   ; si va en globo, por 60
	ld c,060h		;a6fa
L_A6FC:
	and 008h		;a6fc
	jr z,L_A702		;a6fe   ; si esta en la escalera, por A0
	ld c,0a0h		;a700
L_A702:
	ld d,c			;a702
	ld e,d			;a703
	ld a,d			;a704
	ret			;a705
sera_globo:		; En la columna 4, y a dos pisos: el globo
	ld a,b			;a706   ; la columna 4?
	and 007h		;a707
	cp 004h		;a709
	ret nz			;a70b
	ld a,(0e047h)		;a70c   ; la celda cuyo suelo pisa
	sub 010h		;a70f   ; dos pisos por encima de Harry?
	cp b			;a711
	ret nz			;a712
	ld a,(0e050h)		;a713   ; el estado de Harry, un bit por cosa
	and 083h		;a716   ; andando, sin caer ni colgado?
	ret nz			;a718
	push de			;a719
	ld de,090c5h		;a71a   ; el dibujo del globo
	call carga_dibujo		;a71d
	pop de			;a720   ; la vuelta al murcielago se tira
	pop bc			;a721
	ld c,055h		;a722   ; 55: es el globo
	ld a,d			;a724
	jr L_A73D		;a725
vuela_el_globo:		; El globo, antes de cogerlo
	ld a,(0e050h)		;a727   ; el estado de Harry, un bit por cosa
	rlca			;a72a   ; va Harry en el?
	jr nc,L_A730		;a72b
	ld c,066h		;a72d   ; 66: ya no sale mas de esta celda
	ret			;a72f
L_A730:
	call altura_de_vuelo		;a730   ; con el mismo vaiven
	ld d,a			;a733
	ld a,(0e063h)		;a734   ; lo que queda de la parada al morir
	or a			;a737
	ld a,d			;a738
	jr nz,L_A73D		;a739
	inc e			;a73b   ; dos puntos, como el murcielago
	inc e			;a73c
L_A73D:
	add a,03ah		;a73d   ; un poco mas abajo
	ld d,0ech		;a73f   ; el cordel, derecho
pinta_globo:		; Los tres sprites del globo
	ld (ix+000h),a		;a741   ; la Y del primer sprite
	ld (ix+004h),a		;a744   ; la Y del segundo
	add a,010h		;a747   ; la cuerda, debajo
	ld (ix+008h),a		;a749   ; la Y del tercero
	ld (ix+002h),0e4h		;a74c   ; el dibujo del primer sprite
	ld (ix+006h),0e8h		;a750   ; el dibujo del segundo
	ld (ix+00ah),d		;a754   ; el dibujo del tercero
	ld (ix+003h),004h		;a757   ; azul oscuro
	ld (ix+007h),009h		;a75b   ; rojo claro
	ld (ix+00bh),00fh		;a75f   ; blanco
tres_x:		; La misma X para los tres
	ld (ix+001h),e		;a763   ; la X del primer sprite
	ld (ix+005h),e		;a766   ; la X del segundo
	ld (ix+009h),e		;a769   ; la X del tercero
	ret			;a76c
condor:		; Sube y baja 14 puntos mientras va de lado a lado
	ld a,c			;a76d
	cp 077h		;a76e
	call z,condor_entra		;a770   ; si es nuevo, por donde entra
	ld a,0a4h		;a773   ; el dibujo de bajar
	push bc			;a775
	ld c,a			;a776
	ld a,(0e0fch)		;a777   ; el vaiven de los que vuelan, de 0 a 2F
	push hl			;a77a
	cp 018h		;a77b
	jr c,L_A789		;a77d
	neg		;a77f   ; la segunda mitad, al reves
	add a,02fh		;a781   ; 47 menos lo andado
	cp 00ch		;a783
	jr c,L_A78D		;a785   ; en el centro del vaiven, el otro dibujo
	jr L_A793		;a787
L_A789:
	cp 00ch		;a789
	jr c,L_A793		;a78b
L_A78D:
	ld b,a			;a78d
	ld a,c			;a78e
	add a,008h		;a78f   ; las alas al otro lado
	ld c,a			;a791
	ld a,b			;a792
L_A793:
	add a,075h		;a793   ; la curva
	ld l,a			;a795   ; mas AA75
	ld a,0aah		;a796
	adc a,000h		;a798
	ld h,a			;a79a
	ld a,(hl)			;a79b
	pop hl			;a79c
	add a,a			;a79d   ; el doble que el murcielago: 14 puntos
	add a,h			;a79e
	add a,027h		;a79f
	ld (ix+000h),a		;a7a1   ; la Y del primer sprite
	ld (ix+004h),a		;a7a4   ; la Y del segundo
	ld a,c			;a7a7
	bit 7,l		;a7a8   ; el paso negativo, a la izquierda
	jr z,L_A7AE		;a7aa
	add a,020h		;a7ac   ; los dibujos que miran al otro lado
L_A7AE:
	ld (ix+002h),a		;a7ae   ; el dibujo del primer sprite
	add a,004h		;a7b1   ; dos sprites
	ld (ix+006h),a		;a7b3   ; el dibujo del segundo
	pop bc			;a7b6
	ld a,(0e063h)		;a7b7   ; lo que queda de la parada al morir
	or a			;a7ba
	jr nz,L_A7C0		;a7bb
	ld a,l			;a7bd
	add a,e			;a7be   ; el paso
	ld e,a			;a7bf
L_A7C0:
	ld (ix+001h),e		;a7c0   ; los dos sprites, uno encima de otro
	ld (ix+005h),e		;a7c3   ; la X del segundo
	jr nz,L_A7CE		;a7c6
	bit 7,c		;a7c8   ; en el borde, media vuelta
	jr nz,L_A7CE		;a7ca
	ld l,002h		;a7cc
L_A7CE:
	ld (ix+003h),00fh		;a7ce   ; blanco
	ld (ix+007h),008h		;a7d2   ; y rojo
	ret			;a7d6
condor_entra:		; Por la derecha y hacia la izquierda: desde FE, o desde D0 si Harry esta en la mitad derecha
	ld a,(0e0ddh)		;a7d7   ; la X de Harry
	ld e,0feh		;a7da
	and 080h		;a7dc   ; Harry en la mitad derecha?
	jr z,L_A7E2		;a7de
	ld e,0d0h		;a7e0   ; mas adentro
L_A7E2:
	ld a,001h		;a7e2
	ld c,a			;a7e4   ; el paso inicial
	ld d,a			;a7e5
	ld l,0feh		;a7e6   ; yendo a la izquierda
	ret			;a7e8
escorpion:		; Un punto por cuadro, hacia Harry si esta en su piso
	ld a,039h		;a7e9   ; pegado al suelo
	add a,h			;a7eb
	cp 0b8h		;a7ec   ; fuera de la pantalla
	ret nc			;a7ee
	ld (ix+000h),a		;a7ef   ; la Y del primer sprite
	ld a,c			;a7f2
	cp 077h		;a7f3
	call z,escorpion_nuevo		;a7f5   ; si es nuevo, al centro
	ld a,(0e063h)		;a7f8   ; lo que queda de la parada al morir
	or a			;a7fb
	jr nz,L_A829		;a7fc
	ld a,(0e047h)		;a7fe   ; la celda cuyo suelo pisa
	sub 008h		;a801   ; en su mismo piso?
	cp b			;a803
	jr nz,L_A81E		;a804
	ld a,(0e051h)		;a806   ; la altura dentro del piso; en 38 pisa el suelo
	cp 009h		;a809   ; y con los pies en el?
	jr c,L_A81E		;a80b
	ld a,(0e050h)		;a80d   ; el estado de Harry, un bit por cosa
	and 006h		;a810   ; sin saltar ni caer
	jr nz,L_A81E		;a812
	ld c,0ffh		;a814   ; a la izquierda
	ld a,(0e0ddh)		;a816   ; la X de Harry
	cp e			;a819   ; donde esta Harry
	jr c,L_A81E		;a81a
	ld c,001h		;a81c   ; o a la derecha
L_A81E:
	ld a,e			;a81e
	add a,c			;a81f   ; un punto
	ld e,a			;a820
	call z,cambia_el_paso		;a821   ; media vuelta en los bordes
	cp 0f0h		;a824
	call z,cambia_el_paso		;a826
L_A829:
	ld (ix+001h),e		;a829   ; la X del primer sprite
	ld a,(0e032h)		;a82c   ; cuadros de juego
	ld b,0b4h		;a82f
	and 003h		;a831   ; uno de cada cuatro cuadros, el otro dibujo
	jr nz,L_A837		;a833   ; las patas
	ld b,0b8h		;a835
L_A837:
	ld a,b			;a837
	bit 7,c		;a838
	jr z,L_A83E		;a83a
	add a,020h		;a83c   ; mirando al otro lado
L_A83E:
	ld (ix+002h),a		;a83e   ; el dibujo del primer sprite
	ld (ix+003h),00fh		;a841   ; el color del primer sprite
	ret			;a845
escorpion_nuevo:		; Empieza en el centro
	ld c,0ffh		;a846   ; empieza en el centro
	ld e,068h		;a848
	ret			;a84a
rana:		; Salta de un lado al otro del agujero, siempre igual
	ld a,(0e032h)		;a84b   ; cuadros de juego
	ld b,a			;a84e
	and 03fh		;a84f   ; 32 cuadros de salto y 32 parada
	cp 020h		;a851
	jr c,L_A856		;a853   ; en el suelo
	xor a			;a855
L_A856:
	cp 010h		;a856
	jr c,L_A85C		;a858
	xor 01fh		;a85a   ; la segunda mitad, bajando
L_A85C:
	xor 00fh		;a85c   ; sube 15 puntos y los baja
	add a,h			;a85e
	add a,030h		;a85f
	ld (ix+000h),a		;a861   ; la Y del primer sprite
	ld a,b			;a864   ; la X, de 69 a 88
	and 03fh		;a865
	cp 020h		;a867
	jr c,L_A86D		;a869   ; parada en un lado
	ld a,01fh		;a86b
L_A86D:
	bit 6,b		;a86d   ; un salto a cada lado
	jr nz,L_A873		;a86f
	xor 01fh		;a871   ; el lado contrario
L_A873:
	add a,069h		;a873
	ld (ix+001h),a		;a875   ; la X del primer sprite
	ld e,a			;a878
	ld a,0bch		;a879   ; en el aire, estirada
	bit 5,b		;a87b
	jr nz,L_A881		;a87d
	add a,004h		;a87f   ; en el suelo, sentada
L_A881:
	ld d,a			;a881
	ld a,b			;a882
	and 030h		;a883
	cp 030h		;a885   ; al acabar el salto ya mira al otro lado
	jr nz,L_A88D		;a887
	ld a,b			;a889   ; se da la vuelta al caer
	xor 040h		;a88a
	ld b,a			;a88c
L_A88D:
	ld a,d			;a88d
	bit 6,b		;a88e
	jr nz,L_A894		;a890   ; los dibujos a la izquierda
	add a,020h		;a892
L_A894:
	ld (ix+002h),a		;a894   ; el dibujo del primer sprite
	ld (ix+003h),002h		;a897   ; verde
	ret			;a89b
oro_izquierda:		; El oro, a la izquierda
	ld e,030h		;a89c   ; a la izquierda, en 30
	jr L_A8A2		;a89e
oro_derecha:		; El oro, a la derecha
	ld e,0c0h		;a8a0   ; a la derecha, en C0
L_A8A2:
	ld a,(0e05fh)		;a8a2   ; tesoros cogidos: oro y rata
	or a			;a8a5   ; nada cogido aun
	jr z,L_A8B6		;a8a6
	push hl			;a8a8   ; busca en la lista de lo cogido
	push bc			;a8a9
	ld c,a			;a8aa
	ld a,b			;a8ab
	ld b,000h		;a8ac
	ld hl,0e117h		;a8ae   ; la lista de lo cogido
	cpir		;a8b1   ; esta su celda?
	pop bc			;a8b3
	pop hl			;a8b4
	ret z			;a8b5   ; cogido: no se pinta
L_A8B6:
	ld (ix+001h),e		;a8b6   ; la X del primer sprite
	ld a,b			;a8b9
	add a,008h		;a8ba   ; el suelo que tiene debajo
	call tipo_de_celda		;a8bc   ; que hay en esa celda
	and 00fh		;a8bf
	cp 009h		;a8c1   ; en la tierra maciza, cuatro puntos mas abajo
	ld a,034h		;a8c3
	jr nz,L_A8C9		;a8c5
	ld a,038h		;a8c7
L_A8C9:
	add a,h			;a8c9   ; mas la de su celda
	ld (ix+000h),a		;a8ca   ; la Y del primer sprite
	inc c			;a8cd   ; brilla: cambia en cada cuadro
	ld a,c			;a8ce
	and 001h		;a8cf
	add a,a			;a8d1   ; cambia de dibujo con el paso
	add a,a			;a8d2
	add a,084h		;a8d3
	ld (ix+002h),a		;a8d5   ; el dibujo del primer sprite
	ld (ix+003h),00fh		;a8d8   ; blanco
	ret			;a8dc
quickclaw:		; El gato, si no se ha cogido
	ld a,(0e060h)		;a8dd   ; Quickclaw, cogido
	or a			;a8e0   ; cogido: no se pinta
	ret nz			;a8e1
	ld e,031h		;a8e2   ; el cuerpo va en dos sprites y la cola en el tercero
	ld (ix+009h),e		;a8e4   ; la X del tercero
	ld e,040h		;a8e7
	ld (ix+005h),e		;a8e9   ; la X del segundo
	ld e,030h		;a8ec
	ld (ix+001h),e		;a8ee   ; la X del primer sprite
	ld a,02eh		;a8f1
	add a,h			;a8f3
	ld (ix+000h),a		;a8f4   ; la Y del primer sprite
	ld (ix+004h),a		;a8f7   ; la Y del segundo
	add a,010h		;a8fa
	ld (ix+008h),a		;a8fc   ; la Y del tercero
	ld (ix+003h),00bh		;a8ff   ; los tres, amarillo claro
	ld (ix+007h),00bh		;a903   ; el color del segundo
	ld (ix+00bh),00bh		;a907   ; el color del tercero
	push de			;a90b
	ld de,08ffbh		;a90c   ; un dibujo
	ld a,(0e032h)		;a90f   ; cuadros de juego
	and 002h		;a912   ; cada dos cuadros
	jr nz,L_A919		;a914
	ld de,09040h		;a916   ; o el otro
L_A919:
	call carga_dibujo		;a919   ; a la VRAM, si no estaba
	pop de			;a91c
	ld (ix+002h),0e4h		;a91d   ; el dibujo del primer sprite
	ld (ix+006h),0e8h		;a921   ; el dibujo del segundo
	ld (ix+00ah),0ech		;a925   ; el dibujo del tercero
	ret			;a929
rata:		; La rata: empuja a Harry si le viene de frente
	ld a,(0e05fh)		;a92a   ; tesoros cogidos: oro y rata
	or a			;a92d   ; nada cogido aun
	jr z,L_A93E		;a92e
	push hl			;a930   ; busca en la lista de lo cogido
	push bc			;a931
	ld c,a			;a932
	ld a,b			;a933
	ld b,000h		;a934
	ld hl,0e117h		;a936
	cpir		;a939   ; la lista de lo cogido
	pop bc			;a93b
	pop hl			;a93c
	ret z			;a93d   ; cogida: no se pinta
L_A93E:
	ld a,c			;a93e
	cp 077h		;a93f   ; recien llegada?
	jr nz,L_A94E		;a941
	ld e,033h		;a943   ; en X = 33
	ld c,e			;a945
	push de			;a946
	ld de,08f84h		;a947   ; el dibujo de la rata
	call carga_dibujo		;a94a   ; a la VRAM, si no estaba
	pop de			;a94d
L_A94E:
	ld (ix+001h),e		;a94e   ; la X del primer sprite
	ld a,031h		;a951
	add a,h			;a953
	ld (ix+000h),a		;a954   ; la Y del primer sprite
	ld (ix+003h),00eh		;a957   ; gris
	ld a,(0e063h)		;a95b   ; lo que queda de la parada al morir
	or a			;a95e
	jr nz,L_A9BA		;a95f
	ld a,(0e047h)		;a961   ; la celda cuyo suelo pisa
	cp 021h		;a964   ; Harry en su piso?
	ld a,0e4h		;a966
	jr nz,L_A9BC		;a968   ; quieta
	ld a,e			;a96a
	cp 0c1h		;a96b   ; en el tope, en C1
	jr nz,L_A976		;a96d
	ld a,(0e0ddh)		;a96f   ; la X de Harry
	cp e			;a972   ; y Harry no la ha pasado: quieta
	jr c,L_A9BA		;a973
	ld a,e			;a975
L_A976:
	add a,002h		;a976   ; dos puntos a la derecha
	ld e,a			;a978
	ld a,(0e056h)		;a979   ; la rata va empujando a Harry
	or a			;a97c
	jr nz,L_A997		;a97d   ; ya va empujando
	ld a,(0e0ddh)		;a97f   ; la X de Harry
	ld b,a			;a982
	sub e			;a983
	cp 006h		;a984   ; a menos de seis puntos detras de el?
	jr nc,L_A9B1		;a986
	ld a,b			;a988
	sub 006h		;a989   ; se pega a el
	ld e,a			;a98b
	ld a,002h		;a98c   ; y lo lleva a dos puntos por cuadro
	ld (0e042h),a		;a98e   ; hacia donde mira y a que paso: 2, FE...
	ld (0e043h),a		;a991   ; el paso en X que lleva
	ld (0e056h),a		;a994   ; la rata va empujando a Harry
L_A997:
	ld a,e			;a997
	cp 0e1h		;a998   ; hasta E1
	jr nz,L_A9B1		;a99a
	ld a,(0e050h)		;a99c   ; el estado de Harry, un bit por cosa
	or 004h		;a99f   ; y ahi lo tira de un salto
	ld (0e050h),a		;a9a1   ; el estado de Harry, un bit por cosa
	ld a,001h		;a9a4
	ld (0e04ah),a		;a9a6   ; el paso del salto, de 0 a 25
	ld (0e056h),a		;a9a9   ; la rata va empujando a Harry
	ld a,003h		;a9ac   ; a tres puntos por cuadro
	ld (0e043h),a		;a9ae   ; el paso en X que lleva
L_A9B1:
	ld a,(0e032h)		;a9b1   ; cuadros de juego
	and 004h		;a9b4   ; las patas, cada cuatro cuadros
	ld a,0e4h		;a9b6
	jr nz,L_A9BC		;a9b8
L_A9BA:
	ld a,0e8h		;a9ba
L_A9BC:
	ld (ix+002h),a		;a9bc   ; el dibujo del primer sprite
	ret			;a9bf
rhonda:		; Rhonda, si no se ha cogido
	ld a,(0e061h)		;a9c0   ; Rhonda, cogida
	or a			;a9c3
	ret nz			;a9c4   ; cogida: no se pinta
	ld a,030h		;a9c5
	add a,h			;a9c7
	ld (ix+000h),a		;a9c8   ; la Y del primer sprite
	ld (ix+004h),a		;a9cb   ; la Y del segundo
	add a,010h		;a9ce
	ld (ix+008h),a		;a9d0   ; la Y del tercero
	push de			;a9d3
	ld de,090a4h		;a9d4   ; el dibujo de Rhonda
	call carga_dibujo		;a9d7   ; a la VRAM, si no estaba
	pop de			;a9da
	ld e,040h		;a9db   ; en X = 40
	ld (ix+001h),e		;a9dd   ; la X del primer sprite
	ld (ix+005h),e		;a9e0   ; la X del segundo
	ld (ix+009h),e		;a9e3   ; la X del tercero
	ld (ix+003h),00bh		;a9e6   ; amarillo claro
	ld (ix+007h),006h		;a9ea   ; rojo oscuro
	ld (ix+00bh),002h		;a9ee   ; verde
	ld (ix+002h),0e4h		;a9f2   ; el dibujo del primer sprite
	ld (ix+006h),0e8h		;a9f6   ; el dibujo del segundo
	ld (ix+00ah),0ech		;a9fa   ; el dibujo del tercero
	ret			;a9fe
anguila:		; Un punto por cuadro; blanca o negra al azar
	ld a,098h		;a9ff   ; los dos dibujos de la anguila
	call altura_de_vuelo		;aa01   ; con el vaiven de los que vuelan
	add a,026h		;aa04
	ld (ix+000h),a		;aa06   ; la Y del primer sprite
	ld (ix+002h),h		;aa09   ; el dibujo del primer sprite
	ld a,(0e063h)		;aa0c   ; lo que queda de la parada al morir
	or a			;aa0f
	jr nz,L_AA1D		;aa10
	inc e			;aa12   ; un punto a la derecha
	ld a,(0e032h)		;aa13   ; cuadros de juego
	and 001h		;aa16   ; un cuadro de cada dos
	jr nz,L_AA1D		;aa18
	ld a,r		;aa1a   ; el azar: el registro de refresco
	ld d,a			;aa1c
L_AA1D:
	ld (ix+001h),e		;aa1d   ; la X del primer sprite
	ld a,001h		;aa20
	bit 3,d		;aa22   ; el bit 3 decide
	jr nz,L_AA28		;aa24   ; negra
	ld a,00fh		;aa26   ; o blanca
L_AA28:
	ld (ix+003h),a		;aa28   ; el color del primer sprite
	ret			;aa2b
diamante:		; El diamante, si no se ha cogido
	ld a,(0e062h)		;aa2c   ; el diamante, cogido
	or a			;aa2f
	ret nz			;aa30   ; cogido: no se pinta
	ld a,030h		;aa31
	add a,h			;aa33
	ld (ix+004h),a		;aa34   ; la Y del segundo
	add a,010h		;aa37
	ld (ix+000h),a		;aa39   ; la Y del primer sprite
	push de			;aa3c
	ld de,09083h		;aa3d   ; el del anillo
	call carga_dibujo		;aa40   ; a la VRAM, si no estaba
	pop de			;aa43
	ld e,040h		;aa44   ; en X = 40
	ld (ix+001h),e		;aa46   ; la X del primer sprite
	ld (ix+005h),e		;aa49   ; la X del segundo
	ld (ix+003h),00fh		;aa4c   ; blanco
	ld (ix+007h),00bh		;aa50   ; amarillo claro
	ld (ix+002h),0e4h		;aa54   ; el dibujo del primer sprite
	ld (ix+006h),0e8h		;aa58   ; el dibujo del segundo
	ret			;aa5c
carga_dibujo:		; El dibujo de DE a 3F20, si no estaba ya
	ld a,(0e055h)		;aa5d   ; que dibujo hay cargado en 3F20
	cp e			;aa60   ; si ya esta en la VRAM, nada
	ret z			;aa61
	push hl			;aa62
	ld hl,03f20h		;aa63   ; el dibujo E4
	ld a,e			;aa66
	ld (0e055h),a		;aa67   ; que dibujo hay cargado en 3F20
	call descomprime		;aa6a   ; 32 bytes por sprite
	pop hl			;aa6d
	ret			;aa6e
borra:		; B bytes de RAM a cero
	xor a			;aa6f
llena:		; B bytes de RAM con A
	ld (hl),a			;aa70
	inc hl			;aa71
	djnz llena		;aa72   ; hasta B
	ret			;aa74

; ----------------------------------------------------------------------
; DATOS curva_de_vuelo: El vaiven: de 0 a 7 en 24 pasos
;   0xaa75..0xaa8d  (24 bytes)
DATA_curva_de_vuelo:
	defb 000h,000h,000h,001h,001h,001h,002h,002h,002h,003h,003h,003h	; aa75  ............
	defb 004h,004h,004h,005h,005h,005h,006h,006h,006h,007h,007h,007h	; aa81  ............

; ======================================================================
; CODIGO 0xaa8d..0xac68  (475 bytes)
; ======================================================================


choques:		; Si el VDP dice que dos sprites se tocan, a quien
	nop			;aa8d   ; un nop suelto
	ld a,(0e050h)		;aa8e   ; el estado de Harry, un bit por cosa
	and 040h		;aa91
	ret nz			;aa93   ; muerto, ya no le toca nada
	ld a,(0e057h)		;aa94   ; el estado del VDP; el bit 5, dos sprites se tocan
	and 020h		;aa97   ; el choque lo da el VDP: bit 5 de su estado
	ret z			;aa99
	ld de,(0e0dch)		;aa9a   ; la Y de Harry
	ld a,010h		;aa9e   ; el centro de Harry, 10 mas abajo
	add a,e			;aaa0
	ld e,a			;aaa1
	ld a,(0e050h)		;aaa2   ; el estado de Harry, un bit por cosa
	and 082h		;aaa5   ; cayendo o en el globo?
	jr nz,L_AAE7		;aaa7
	ld a,(0e047h)		;aaa9   ; la celda cuyo suelo pisa
	and 007h		;aaac
	cp 004h		;aaae   ; solo en la columna del pozo
	jr nz,L_AAE7		;aab0
	ld a,(0e044h)		;aab2   ; el tipo del suelo que pisa
	cp 006h		;aab5   ; y sobre el hueco
	jr nz,L_AAE7		;aab7
	ld a,e			;aab9
	sub 012h		;aaba   ; las manos, 18 mas arriba
	ld e,a			;aabc
	call busca_choque		;aabd
	ret nc			;aac0   ; nada cerca
	call hay_globo		;aac1
	ret nz			;aac4   ; no es el globo
	ld a,(0e050h)		;aac5   ; el estado de Harry, un bit por cosa
	or 080h		;aac8   ; colgado
	and 0fbh		;aaca   ; y el salto, cortado
	ld (0e050h),a		;aacc   ; el estado de Harry, un bit por cosa
	ld a,004h		;aacf   ; la melodia del globo
	ld (0e065h),a		;aad1   ; la melodia; con el bit 7, ya sonando
	ld a,(0e031h)		;aad4   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	cp 040h		;aad7   ; corriendo hacia arriba?
	jr z,L_AAE1		;aad9
	ld a,(0e0dch)		;aadb   ; la Y de Harry
	cp 060h		;aade   ; alto en la pantalla?
	ret nc			;aae0
L_AAE1:
	ld a,0c0h		;aae1   ; que corra hacia abajo
	ld (0e031h),a		;aae3   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	ret			;aae6
L_AAE7:
	call busca_choque		;aae7
	jr c,toca_objeto		;aaea   ; hay algo cerca
	call hay_globo		;aaec
	ret z			;aaef   ; el propio globo
	ld a,(0e050h)		;aaf0   ; el estado de Harry, un bit por cosa
	bit 7,a		;aaf3
	ret z			;aaf5   ; y no va en el
	and 07fh		;aaf6   ; un choque lejos de todos: el globo ha dado contra otro
	or 002h		;aaf8   ; a caer
	ld (0e050h),a		;aafa   ; el estado de Harry, un bit por cosa
	ld a,002h		;aafd   ; la melodia de andar
	ld (0e065h),a		;aaff   ; la melodia; con el bit 7, ya sonando
	ld a,003h		;ab02   ; el ruido del globo
	ld (0e066h),a		;ab04   ; el efecto; con el bit 7, ya sonando
	ret			;ab07
toca_objeto:		; Segun lo que sea: cruz, tesoro o bicho
	ld b,(hl)			;ab08   ; B = la X del objeto
	ld de,0fffch		;ab09   ; cuatro bytes atras, su celda
	add hl,de			;ab0c
	ld a,(hl)			;ab0d
	ld d,a			;ab0e   ; D = la celda
	call tipo_de_celda		;ab0f   ; que hay en esa celda
	rra			;ab12   ; la cifra del objeto
	rra			;ab13
	rra			;ab14
	rra			;ab15
	and 00fh		;ab16   ; la clase
	ld e,a			;ab18   ; E = su clase
	ret z			;ab19
	bit 3,a		;ab1a   ; de 8 en adelante, bichos
	jr nz,muere		;ab1c   ; un bicho
	cp 001h		;ab1e   ; de 1 a 7; la cruz?
	jr nz,L_AB31		;ab20
	ld a,(0e05eh)		;ab22   ; la ultima cruz tocada
	cp d			;ab25
	ret z			;ab26   ; la misma de antes
	ld a,d			;ab27
	ld (0e05eh),a		;ab28   ; la nueva
	ld a,005h		;ab2b   ; su ruido
	ld (0e066h),a		;ab2d   ; el efecto; con el bit 7, ya sonando
	ret			;ab30
L_AB31:
	cp 005h		;ab31   ; 5, 6 y 7: Quickclaw, Rhonda y el diamante
	jr nc,L_AB6E		;ab33
	cp 004h		;ab35   ; el oro
	jr nz,L_AB45		;ab37
	ld a,(0e056h)		;ab39   ; la rata va empujando a Harry
	or a			;ab3c
	ret nz			;ab3d   ; mientras empuja, la rata no se deja
	ld a,(0e0ddh)		;ab3e   ; la X de Harry
	cp b			;ab41
	ret nc			;ab42   ; hay que llegarle por la izquierda
	ld a,004h		;ab43
L_AB45:
	ld hl,0e117h		;ab45
	ld a,(0e05fh)		;ab48   ; cuantos hay ya
	ld c,a			;ab4b
	ld b,000h		;ab4c   ; su sitio en la lista
	inc a			;ab4e
	add hl,bc			;ab4f   ; al final de la lista
	ld (hl),d			;ab50   ; esta celda ya no tiene tesoro
	ld (0e05fh),a		;ab51   ; tesoros cogidos: oro y rata
suma_tesoro:		; Sus puntos, el efecto y la melodia alegre
	ld hl,0ac66h		;ab54   ; AC66 y la clase
	ld c,e			;ab57
	add hl,bc			;ab58
	ld c,(hl)			;ab59   ; cuantos miles
	call suma_puntos		;ab5a
	ld a,002h		;ab5d   ; el ruido de tesoro
	ld (0e066h),a		;ab5f   ; el efecto; con el bit 7, ya sonando
	ld a,(0e065h)		;ab62   ; la melodia; con el bit 7, ya sonando
	cp 081h		;ab65   ; la alegre, ya sonando?
	ret z			;ab67   ; que siga
	ld a,001h		;ab68   ; la alegre
	ld (0e065h),a		;ab6a   ; la melodia; con el bit 7, ya sonando
	ret			;ab6d
L_AB6E:
	ld hl,0e05bh		;ab6e   ; E060, E061 o E062
	ld c,a			;ab71
	ld b,000h		;ab72
	add hl,bc			;ab74   ; y se marca
	ld (hl),a			;ab75   ; distinto de cero: cogido
	jr suma_tesoro		;ab76
muere:		; Lo toca un bicho
	ld a,005h		;ab78   ; la melodia del final, que es un silencio
	ld (0e065h),a		;ab7a   ; la melodia; con el bit 7, ya sonando
	ld a,(0e050h)		;ab7d   ; el estado de Harry, un bit por cosa
	or 040h		;ab80   ; muerto
	ld (0e050h),a		;ab82   ; el estado de Harry, un bit por cosa
	ld a,04fh		;ab85   ; 79 cuadros parado
	ld (0e063h),a		;ab87   ; lo que queda de la parada al morir
	ret			;ab8a
vuelve_a_la_cruz:		; 79 cuadros parado y de vuelta por el aire hasta la ultima cruz, nueve puntos por cuadro
	bit 6,h		;ab8b   ; muerto, de vuelta?
	ret z			;ab8d
	ld a,(0e042h)		;ab8e   ; hacia donde mira y a que paso: 2, FE...
	ld c,a			;ab91   ; C = hacia donde mira
	ld a,(0e063h)		;ab92   ; lo que queda de la parada al morir
	or a			;ab95
	jp nz,L_AC22		;ab96   ; aun parado
	push hl			;ab99
	ld bc,00009h		;ab9a   ; nueve puntos por cuadro
	call quita_puntos		;ab9d
	pop hl			;aba0
	ld a,(0e051h)		;aba1   ; la altura dentro del piso; en 38 pisa el suelo
	cp 030h		;aba4   ; en la mitad de arriba del piso, el techo
	ld b,008h		;aba6   ; en la de abajo, el suelo
	jr c,L_ABAC		;aba8
	ld b,000h		;abaa
L_ABAC:
	ld a,(0e047h)		;abac   ; la celda cuyo suelo pisa
	ld d,a			;abaf
	sub b			;abb0
	call tipo_de_celda		;abb1   ; que hay en esa celda
	and 00fh		;abb4
	cp 003h		;abb6   ; tres huecos?
	jr nz,L_ABCE		;abb8
	ld a,(0e0ddh)		;abba   ; la X
	cp 04ah		;abbd   ; encima del de la izquierda?
	jr c,L_ABCD		;abbf   ; a la izquierda de los dos
	cp 0a7h		;abc1
	jr nc,L_ABCD		;abc3
	cp 09ah		;abc5   ; o del de la derecha?
	jr nc,L_ABD4		;abc7   ; por el hueco de la derecha
	cp 057h		;abc9
	jr c,L_ABD4		;abcb   ; por el de la izquierda
L_ABCD:
	xor a			;abcd   ; fuera de los huecos, tierra
L_ABCE:
	and 00ch		;abce   ; de 0 a 3 hay suelo
	ld a,010h		;abd0   ; atraviesa tierra: se recorta como en un agujero
	jr z,L_ABD5		;abd2
L_ABD4:
	xor a			;abd4
L_ABD5:
	ld b,a			;abd5
	ld a,h			;abd6
	and 0e7h		;abd7   ; el bit 4 y el 3 se rehacen
	or b			;abd9
	ld h,a			;abda
	ld a,(0e05eh)		;abdb   ; la ultima cruz tocada
	add a,008h		;abde   ; la fila del suelo de la cruz
	ld b,a			;abe0
	and 0f8h		;abe1   ; sin la columna
	ld e,a			;abe3
	ld a,d			;abe4
	and 0f8h		;abe5
	sub e			;abe7   ; ya en esa fila?
	jr z,L_AC48		;abe8
	ld a,001h		;abea   ; hacia abajo
	jr c,L_ABF0		;abec
	ld a,0ffh		;abee   ; o hacia arriba
L_ABF0:
	call sube_o_baja		;abf0
L_ABF3:
	ld a,b			;abf3   ; la columna de la cruz
	and 007h		;abf4
	ld b,a			;abf6
	ld a,d			;abf7
	and 007h		;abf8
	cp b			;abfa   ; ya en esa columna?
	jr z,L_AC11		;abfb
L_ABFD:
	ld a,002h		;abfd   ; hacia la derecha
	jr c,L_AC03		;abff
	ld a,0feh		;ac01   ; o hacia la izquierda
L_AC03:
	ld b,a			;ac03
	ld a,(0e116h)		;ac04   ; cuadros, tambien durante la parada
	and 008h		;ac07   ; parpadea: ocho cuadros si y ocho no
	jr nz,L_AC36		;ac09
	ld a,005h		;ac0b
	pop de			;ac0d   ; la vuelta a harry se tira
	jp pon_dibujo		;ac0e
L_AC11:
	ld a,(0e0ddh)		;ac11   ; la X de Harry
	and 0feh		;ac14   ; en la columna: hasta X = 38
	sub 038h		;ac16
	jr nz,L_ABFD		;ac18
	ld a,039h		;ac1a   ; justo en la cruz
	call pon_x		;ac1c   ; los tres sprites
	xor a			;ac1f
	jr L_AC03		;ac20
L_AC22:
	dec a			;ac22   ; un cuadro menos de parada
	ld (0e063h),a		;ac23   ; lo que queda de la parada al morir
	jr nz,L_AC2D		;ac26
	ld a,003h		;ac28   ; la melodia de volver
	ld (0e065h),a		;ac2a   ; la melodia; con el bit 7, ya sonando
L_AC2D:
	ld b,000h		;ac2d
	ld a,(0e116h)		;ac2f   ; cuadros, tambien durante la parada
	and 008h		;ac32   ; parpadea tambien aqui
	jr nz,L_AC44		;ac34
L_AC36:
	xor a			;ac36   ; sin color: no se ve
	ld (0e0dfh),a		;ac37   ; color de la cabeza
	ld (0e0e3h),a		;ac3a   ; color del cuerpo
	ld (0e0e7h),a		;ac3d   ; color de las piernas
	pop de			;ac40
	jp mueve_en_x		;ac41   ; Harry no se pinta
L_AC44:
	pop de			;ac44
	jp colores_de_harry		;ac45   ; Harry, con sus colores
L_AC48:
	ld a,(0e051h)		;ac48   ; la altura dentro del piso; en 38 pisa el suelo
	cp 038h		;ac4b   ; hasta el suelo
	ld a,001h		;ac4d
	jr nz,L_ABF0		;ac4f   ; sigue bajando
	ld a,d			;ac51
	and 007h		;ac52
	ld d,a			;ac54
	ld a,b			;ac55
	and 007h		;ac56   ; la misma columna?
	cp d			;ac58
	jr nz,L_ABF3		;ac59
	ld a,(0e0ddh)		;ac5b   ; la X de Harry
	cp 039h		;ac5e   ; encima de la cruz
	jr nz,L_ABF3		;ac60
	xor a			;ac62   ; a jugar: ni muerto ni nada
	ld h,a			;ac63
	ld (0e043h),a		;ac64   ; el paso en X que lleva
	ret			;ac67

; ----------------------------------------------------------------------
; DATOS valores: Miles de puntos (BCD) de las clases 2 a 7: oro, oro, rata,
;   Quickclaw, Rhonda y diamante
;   0xac68..0xac6e  (6 bytes)
DATA_valores:
	defb 005h,005h,015h,010h,010h,020h	; ac68

; ======================================================================
; CODIGO 0xac6e..0xad6b  (253 bytes)
; ======================================================================


esta_cerca:		; Acarreo si Harry esta a menos de 16 puntos de un objeto
	ld a,d			;ac6e
	sub (hl)			;ac6f   ; la X de Harry menos la suya
	add a,010h		;ac70
	cp 020h		;ac72   ; menos de 16 puntos a cada lado
	ret nc			;ac74   ; lejos en X
	inc hl			;ac75
	ld a,(hl)			;ac76
	dec hl			;ac77
	sub e			;ac78   ; la Y
	add a,020h		;ac79
	cp 030h		;ac7b   ; de 32 por encima a 16 por debajo
	ret nc			;ac7d   ; lejos en Y
	push af			;ac7e   ; la distancia, que quiza valga
	push hl			;ac7f
	dec hl			;ac80   ; su celda, cuatro bytes atras
	dec hl			;ac81   ; a su celda
	dec hl			;ac82
	dec hl			;ac83
	ld a,(hl)			;ac84
	call tipo_de_celda		;ac85   ; que hay en esa celda
	and 0f0h		;ac88   ; la cifra del objeto
	jr z,L_AC9E		;ac8a   ; sin objeto: no cuenta
	cp 080h		;ac8c   ; la anguila es mas estrecha
	jr z,L_AC93		;ac8e
	pop hl			;ac90
	pop af			;ac91
	ret			;ac92
L_AC93:
	pop hl			;ac93
	pop af			;ac94
	inc hl			;ac95
	ld a,(hl)			;ac96
	dec hl			;ac97
	sub e			;ac98   ; de 12 por encima a 8 por debajo
	add a,00ch		;ac99
	cp 014h		;ac9b
	ret			;ac9d   ; acarreo si vale
L_AC9E:
	pop hl			;ac9e
	pop af			;ac9f
	or a			;aca0   ; sin objeto: sin acarreo
	ret			;aca1
busca_choque:		; El primero de los cuatro que esta cerca
	ld hl,0e001h		;aca2   ; en que sitio de los cuatro empieza la lista de objetos
	ld b,004h		;aca5   ; cuatro objetos
L_ACA7:
	ld a,l			;aca7
	add a,008h		;aca8   ; ocho bytes cada uno
	ld l,a			;acaa
	call esta_cerca		;acab
	ret c			;acae   ; el primero vale
	djnz L_ACA7		;acaf
	ret			;acb1
hay_globo:		; Z si alguno es el globo
	ld hl,0e006h		;acb2   ; el paso del primer objeto; 55 es el globo
	ld de,00008h		;acb5
	ld a,055h		;acb8   ; 55 es el globo
	ld b,004h		;acba
L_ACBC:
	cp (hl)			;acbc
	ret z			;acbd
	add hl,de			;acbe
	djnz L_ACBC		;acbf
	ret			;acc1
efectos:		; Un paso del efecto que suene
	ld a,(0e066h)		;acc2   ; el efecto; con el bit 7, ya sonando
	or a			;acc5
	ret z			;acc6   ; ninguno
	jp m,L_ACD9		;acc7   ; ya empezado
	or 080h		;acca   ; empieza
	ld (0e066h),a		;accc   ; el efecto; con el bit 7, ya sonando
	push af			;accf
	ld b,006h		;acd0   ; seis bytes de trabajo a cero
	ld hl,0e067h		;acd2
	call borra		;acd5
	pop af			;acd8
L_ACD9:
	add a,a			;acd9   ; dos bytes por efecto
	ld e,a			;acda
	ld d,000h		;acdb
	ld hl,0ad69h		;acdd   ; la tabla del efecto 1, menos dos
	add hl,de			;ace0   ; BC = la rutina
	ld c,(hl)			;ace1
	inc hl			;ace2
	ld b,(hl)			;ace3
	push bc			;ace4   ; la rutina, a la pila
	ld hl,0e067h		;ace5   ; HL = el contador del efecto
	ret			;ace8   ; y salta a ella
fx_salto:		; Cuatro notas que suben
	ld a,(hl)			;ace9
	inc (hl)			;acea
	cp 00fh		;aceb   ; 16 tics
	jr z,fin_del_efecto		;aced
	ld hl,0ad75h		;acef
	and 00ch		;acf2   ; cuatro tics por nota
	rrca			;acf4
	ld e,a			;acf5   ; dos bytes por nota
	add hl,de			;acf6   ; tono, byte bajo
	ld a,(hl)			;acf7
	ld (0e404h),a		;acf8   ; tono C, bajo
	inc hl			;acfb
	ld a,(hl)			;acfc   ; y alto
	ld (0e405h),a		;acfd   ; tono C, alto
	ld a,00ch		;ad00   ; volumen 12
	ld (0e40ah),a		;ad02   ; volumen C
	ret			;ad05
fx_tesoro:		; Una nota que se apaga
	ld a,(hl)			;ad06
	inc (hl)			;ad07
	cp 01fh		;ad08   ; 32 tics
	jr z,fin_del_efecto		;ad0a
	and 01eh		;ad0c   ; un punto menos cada dos tics
	rrca			;ad0e
	xor 00fh		;ad0f
	ld (0e40ah),a		;ad11   ; volumen C
	ld a,0a0h		;ad14   ; el tono 0A0
	ld (0e404h),a		;ad16   ; tono C, bajo
	xor a			;ad19
	ld (0e405h),a		;ad1a   ; tono C, alto
	ret			;ad1d
fx_globo:		; Ruido que se apaga
	ld a,(hl)			;ad1e
	inc (hl)			;ad1f
	cp 00fh		;ad20   ; 16 tics
	jr z,fin_del_efecto		;ad22
	xor 00fh		;ad24   ; un punto menos por tic
	ld (0e40ah),a		;ad26   ; volumen C
	ld a,09ch		;ad29   ; el mezclador, con ruido en la voz C
	ld (0e407h),a		;ad2b   ; mezclador
	ld a,01fh		;ad2e   ; el ruido mas grave
	ld (0e406h),a		;ad30   ; ruido
	ret			;ad33
fx_caida:		; Una nota grave que se apaga
	ld a,(hl)			;ad34
	inc (hl)			;ad35
	cp 00fh		;ad36   ; 16 tics
	jr z,fin_del_efecto		;ad38
	xor 00fh		;ad3a   ; un punto menos por tic
	ld (0e40ah),a		;ad3c   ; volumen C
	ld a,0ffh		;ad3f   ; el tono 3FF
	ld (0e404h),a		;ad41   ; tono C, bajo
	ld a,003h		;ad44
	ld (0e405h),a		;ad46   ; tono C, alto
	ret			;ad49
fin_del_efecto:		; En silencio
	xor a			;ad4a
	ld (0e40ah),a		;ad4b   ; volumen C
	xor a			;ad4e
	ld (0e066h),a		;ad4f   ; el efecto; con el bit 7, ya sonando
	ret			;ad52
fx_cruz:		; Una nota aguda que se apaga
	ld a,(hl)			;ad53
	inc (hl)			;ad54
	cp 01fh		;ad55   ; 32 tics
	jr z,fin_del_efecto		;ad57
	and 01eh		;ad59   ; un punto menos cada dos tics
	rrca			;ad5b
	xor 00fh		;ad5c
	ld (0e40ah),a		;ad5e   ; volumen C
	ld a,050h		;ad61   ; el tono 050
	ld (0e404h),a		;ad63   ; tono C, bajo
	xor a			;ad66
	ld (0e405h),a		;ad67   ; tono C, alto
	ret			;ad6a

; ----------------------------------------------------------------------
; DATOS tabla_efectos: Los cinco efectos
;   0xad6b..0xad75  (10 bytes)
DATA_tabla_efectos:
	defw 0ace9h,0ad06h,0ad1eh,0ad34h,0ad53h	; ad6b

; ----------------------------------------------------------------------
; DATOS notas_del_salto: Los cuatro tonos del salto
;   0xad75..0xad7d  (8 bytes)
DATA_notas_del_salto:
	defw 00176h,0010ah,000d6h,000a0h	; ad75

; ======================================================================
; CODIGO 0xad7d..0xaf89  (524 bytes)
; ======================================================================


empieza_melodia:		; Las tres voces de la melodia, desde el principio
	ld de,0e06dh		;ad7d
	ld c,000h		;ad80   ; la voz A
L_AD82:
	ld a,(hl)			;ad82   ; donde empieza su lista
	inc hl			;ad83   ; HL = la lista
	ld b,(hl)			;ad84
	inc hl			;ad85
	push hl			;ad86
	ld h,b			;ad87
	ld l,a			;ad88
	ex de,hl			;ad89
	push hl			;ad8a
	push bc			;ad8b
	call empieza_voz		;ad8c   ; su primera nota
	pop bc			;ad8f
	pop hl			;ad90
	ld de,00005h		;ad91   ; cinco bytes por voz
	add hl,de			;ad94
	ex de,hl			;ad95
	pop hl			;ad96
	inc c			;ad97
	ld a,c			;ad98   ; tres voces
	cp 003h		;ad99   ; tres
	jr nz,L_AD82		;ad9b
	ret			;ad9d
empieza_voz:		; La primera nota de una voz
	ld a,(de)			;ad9e   ; cuantos semitonos mas arriba, por dos
	inc de			;ad9f
	ld (hl),d			;ada0   ; por donde va, primero el byte alto
	inc hl			;ada1   ; y despues el byte bajo
	ld (hl),e			;ada2
	inc hl			;ada3
	ld b,a			;ada4
	ld a,(de)			;ada5
	cp 01eh		;ada6   ; 1E: ligada a la anterior
	jr nz,L_ADAC		;ada8
	inc de			;adaa
	ld a,(de)			;adab
L_ADAC:
	ld c,a			;adac   ; C = la nota
	rlca			;adad   ; la duracion, en los tres bits de arriba
	rlca			;adae
	rlca			;adaf
	and 007h		;adb0   ; de 0 a 7
	call duracion		;adb2   ; en tics
	ld (hl),a			;adb5
	ld a,c			;adb6
	add a,a			;adb7   ; el semitono, en palabras
	and 03fh		;adb8
	inc hl			;adba
	ld (hl),a			;adbb
	inc hl			;adbc
	ld (hl),b			;adbd   ; y los semitonos
	ret			;adbe
musica:		; En cada interrupcion: la melodia, el redoble y los efectos. Fuera de la partida, nada
	ld a,(0e000h)		;adbf   ; modo: 0 jugando, 1 titulo, 3 a 7F espera, 80 demostracion
	or a			;adc2
	ret nz			;adc3   ; en el titulo, la espera y la demostracion, silencio
	ld a,(0e065h)		;adc4   ; la melodia; con el bit 7, ya sonando
	or a			;adc7
	jp m,L_ADE8		;adc8   ; ya sonando
	ld hl,laf83h		;adcb   ; seis bytes por melodia, desde AF89
	ld b,a			;adce   ; por seis
	add a,a			;adcf
	add a,b			;add0
	add a,a			;add1
	ld e,a			;add2
	xor a			;add3
	ld (0e07dh),a		;add4   ; el golpe de redoble
	ld (0e07eh),a		;add7   ; lo que falta para otro golpe
	ld (0e07fh),a		;adda   ; por donde va el ritmo
	ld d,a			;addd
	ld a,b			;adde
	or 080h		;addf   ; ya sonando
	ld (0e065h),a		;ade1   ; la melodia; con el bit 7, ya sonando
	add hl,de			;ade4
	call empieza_melodia		;ade5   ; las tres voces
L_ADE8:
	ld hl,0e06dh		;ade8
	ld c,000h		;adeb
L_ADED:
	push hl			;aded
	push bc			;adee
	call voz		;adef   ; un tic de la voz
	pop bc			;adf2
	pop hl			;adf3   ; cinco bytes por voz
	ld de,00005h		;adf4   ; cinco bytes mas alla
	add hl,de			;adf7
	inc c			;adf8
	ld a,c			;adf9   ; tres voces
	cp 003h		;adfa
	jr nz,L_ADED		;adfc
	ld a,0b8h		;adfe   ; tonos en las tres, sin ruido
	ld (0e407h),a		;ae00   ; mezclador
	call redoble		;ae03
	jp efectos		;ae06   ; el efecto va el ultimo: manda el en la voz C
redoble:		; El acompanamiento de la voz C
	ld hl,0e07ch		;ae09   ; volumen del redoble
	ld a,(hl)			;ae0c
	and 007h		;ae0d   ; el volumen del redoble
	jr z,L_AE12		;ae0f
	dec a			;ae11   ; un punto menos por tic
L_AE12:
	ld (hl),a			;ae12
	inc hl			;ae13
	jr z,L_AE25		;ae14
	xor 00fh		;ae16   ; lo que sigue prepara un ruido que nadie usa
	ld b,a			;ae18
	ld a,(hl)			;ae19
	and 0f0h		;ae1a
	jp z,L_AE25		;ae1c
	add a,010h		;ae1f
	or b			;ae21
	ld (0e025h),a		;ae22   ; el ruido del redoble, que no lee nadie
L_AE25:
	ld b,(hl)			;ae25
	inc hl			;ae26   ; un tic menos
	dec (hl)			;ae27
	jp p,L_AE6B		;ae28   ; aun no toca golpe
	ld a,(0e065h)		;ae2b   ; la melodia; con el bit 7, ya sonando
	and 07fh		;ae2e   ; la melodia, sin la marca
	ex de,hl			;ae30
	ld b,000h		;ae31
	ld c,a			;ae33
	ld hl,0afa6h		;ae34   ; los tics por golpe
	add hl,bc			;ae37   ; lo que dura un golpe de esta melodia
	ld a,(hl)			;ae38
	ld (de),a			;ae39
	inc de			;ae3a
	ld a,(de)			;ae3b
	dec a			;ae3c
L_AE3D:
	and 00fh		;ae3d   ; 16 golpes
	ld (de),a			;ae3f   ; por donde va
	ld hl,0afcah		;ae40   ; el ritmo de la melodia
	add hl,bc			;ae43   ; donde empieza su ritmo
	add a,(hl)			;ae44
	ld c,a			;ae45
	ld hl,0afcfh		;ae46   ; mas lo andado
	add hl,bc			;ae49   ; el golpe
	ld a,(hl)			;ae4a
	cp 0ffh		;ae4b   ; FF: vuelta al primero
	jr z,L_AE3D		;ae4d
	ld b,a			;ae4f
	dec de			;ae50
	dec de			;ae51   ; el golpe que toca
	ld (de),a			;ae52   ; para los tics que siguen
	and 0f0h		;ae53   ; la cifra alta: caja o bombo
	jr z,L_AEA5		;ae55   ; cero: silencio
	ld c,a			;ae57
	and 020h		;ae58   ; el bit 5, la caja
	ld a,008h		;ae5a   ; el bombo, ocho tics
	jr z,L_AE60		;ae5c
	ld a,005h		;ae5e   ; la caja, cinco
L_AE60:
	ld (0e07ch),a		;ae60   ; volumen del redoble
	xor 00fh		;ae63
	or c			;ae65
	add a,010h		;ae66
	ld (0e025h),a		;ae68   ; el ruido del redoble, que no lee nadie
L_AE6B:
	ld a,(0e07ch)		;ae6b   ; volumen del redoble
	or a			;ae6e
	ret z			;ae6f   ; callado
	ld a,b			;ae70
	or a			;ae71
	ret z			;ae72
	ld a,(0e066h)		;ae73   ; el efecto; con el bit 7, ya sonando
	or a			;ae76   ; con un efecto, no suena
	ret nz			;ae77
	ld a,(0e02dh)		;ae78   ; bit 0 pausa, bit 1 sin musica
	and 002h		;ae7b   ; sin musica, tampoco
	ret nz			;ae7d
	bit 5,b		;ae7e   ; la caja lleva ruido
	ld a,b			;ae80
	jr z,L_AE8E		;ae81
	ld a,028h		;ae83   ; el ruido 8
	ld (0e406h),a		;ae85   ; ruido
	ld a,098h		;ae88   ; el mezclador, con ruido en la voz C
	ld (0e407h),a		;ae8a   ; mezclador
	ret			;ae8d
L_AE8E:
	and 00fh		;ae8e   ; el byte alto del tono: 0 o 2
	ld (0e401h),a		;ae90   ; tono A, alto
	ld a,01bh		;ae93   ; bombo grave, 21B
	jr nz,L_AE99		;ae95
	ld a,084h		;ae97   ; o el otro, 084
L_AE99:
	ld (0e400h),a		;ae99   ; copia del PSG: tono A, bajo
	ld a,(0e07ch)		;ae9c   ; volumen del redoble
	and 00fh		;ae9f   ; el volumen
	ld (0e40ah),a		;aea1   ; volumen C
	ret			;aea4
L_AEA5:
	ld a,(0e066h)		;aea5   ; el efecto; con el bit 7, ya sonando
	or a			;aea8
	ret nz			;aea9   ; manda el efecto
	ld (0e40ah),a		;aeaa   ; volumen C
	ret			;aead
duracion:		; De los tres bits de la nota a tics
	push hl			;aeae
	push de			;aeaf   ; ocho por melodia
	ld hl,0afabh		;aeb0
	ld d,000h		;aeb3
	ld e,a			;aeb5
	ld a,(0e065h)		;aeb6   ; la melodia, de 1 a 5
	and 007h		;aeb9   ; menos una
	dec a			;aebb   ; ocho duraciones por melodia
	add a,a			;aebc
	add a,a			;aebd
	add a,a			;aebe
	add a,e			;aebf   ; la que toca
	ld e,a			;aec0
	add hl,de			;aec1   ; A = los tics
	ld a,(hl)			;aec2
	pop de			;aec3
	pop hl			;aec4
	ret			;aec5
voz:		; Un tic de una voz
	ld d,(hl)			;aec6   ; DE = por donde va
	inc hl			;aec7
	ld e,(hl)			;aec8
	inc hl			;aec9
	dec (hl)			;aeca   ; un tic menos
	jr z,L_AF18		;aecb   ; el ultimo de la nota
	jp p,L_AEF4		;aecd   ; sigue la misma
	ld a,(de)			;aed0   ; la nota siguiente
	inc de			;aed1
	cp 01eh		;aed2   ; 1E: ligada
	jr nz,L_AED7		;aed4
	inc de			;aed6
L_AED7:
	ld a,(de)			;aed7   ; la nota
	cp 01eh		;aed8
	jr nz,L_AEDF		;aeda
	inc de			;aedc
	ld a,(de)			;aedd
	dec de			;aede
L_AEDF:
	ld b,a			;aedf
	rlca			;aee0   ; los tres bits de la duracion
	rlca			;aee1
	rlca			;aee2
	and 007h		;aee3   ; de 0 a 7
	call duracion		;aee5   ; en tics
	ld (hl),a			;aee8
	ld a,b			;aee9
	and 01fh		;aeea   ; la nota
	cp 01dh		;aeec   ; 1D: fin de la melodia
	jr z,L_AF22		;aeee
	add a,a			;aef0   ; en palabras
	inc hl			;aef1
	ld (hl),a			;aef2
	dec hl			;aef3
L_AEF4:
	inc hl			;aef4
	ld a,(hl)			;aef5
	cp 03eh		;aef6   ; 1F: silencio
	jr z,L_AF14		;aef8
	inc hl			;aefa
	ld b,(hl)			;aefb   ; B = los semitonos de mas
	dec hl			;aefc
	call pon_tono		;aefd
	ld a,(0e02dh)		;af00   ; bit 0 pausa, bit 1 sin musica
	and 002h		;af03   ; sin musica
	jr nz,L_AF14		;af05
	ld a,(0e115h)		;af07   ; lo que se baja el volumen de la melodia
	add a,c			;af0a   ; siete menos de volumen
L_AF0B:
	call pon_volumen		;af0b
	dec hl			;af0e   ; guarda por donde va
	dec hl			;af0f
	ld (hl),e			;af10
	dec hl			;af11   ; byte alto
	ld (hl),d			;af12   ; y el byte bajo
	ret			;af13
L_AF14:
	ld a,00fh		;af14   ; callado
	jr L_AF0B		;af16
L_AF18:
	ld a,(de)			;af18
	cp 01eh		;af19   ; ligada a la siguiente: no se corta
	jr z,L_AEF4		;af1b
	inc hl			;af1d
	ld a,00fh		;af1e   ; un tic callado entre nota y nota
	jr L_AF0B		;af20
L_AF22:
	inc de			;af22
	ld a,(0e029h)		;af23   ; saltos de la fiesta del final
	or a			;af26
	jr z,L_AF31		;af27
	cp 020h		;af29   ; acabada la fiesta
	jr nz,L_AF31		;af2b
	ld a,005h		;af2d   ; el silencio
	jr L_AF32		;af2f
L_AF31:
	ld a,(de)			;af31   ; la melodia que sigue
L_AF32:
	ld (0e065h),a		;af32   ; la melodia; con el bit 7, ya sonando
	ld a,00fh		;af35
	jr L_AF0B		;af37
pon_tono:		; El tono de la nota, al PSG
	push af			;af39
	push hl			;af3a
	push de			;af3b
	add a,b			;af3c   ; la nota y lo que sube la voz
	ld e,a			;af3d
	ld a,c			;af3e
	cp 002h		;af3f   ; la voz C
	jr nz,L_AF49		;af41
	ld a,(0e066h)		;af43   ; el efecto; con el bit 7, ya sonando
	or a			;af46
	jr nz,L_AF5D		;af47   ; calla con un efecto
L_AF49:
	ld hl,0b22bh		;af49   ; los tonos, dos bytes por semitono
	ld d,000h		;af4c
	add hl,de			;af4e   ; la nota, mas lo que sube la voz
	ex de,hl			;af4f
	ld a,c			;af50
	add a,a			;af51   ; dos registros por voz
	add a,000h		;af52
	ld l,a			;af54
	ld h,0e4h		;af55   ; a la copia del PSG
	ld a,(de)			;af57   ; byte bajo
	inc de			;af58   ; el byte bajo
	ld (hl),a			;af59
	inc hl			;af5a
	ld a,(de)			;af5b   ; byte alto
	ld (hl),a			;af5c   ; y el alto
L_AF5D:
	pop de			;af5d
	pop hl			;af5e
	pop af			;af5f
	ret			;af60
pon_volumen:		; El volumen, al PSG
	and 00fh		;af61
	xor 00fh		;af63   ; E40F al reves: 15 menos lo que se baja
	push hl			;af65
	push af			;af66
	ld a,008h		;af67   ; los volumenes, desde el registro 8
	add a,c			;af69   ; E408, E409 o E40A
	ld l,a			;af6a
	ld h,0e4h		;af6b
	pop af			;af6d
	ld (hl),a			;af6e   ; el volumen de la voz
	pop hl			;af6f
	ret			;af70
al_psg:		; Los once registros, de la copia al PSG
	ld hl,0e40ah		;af71   ; del 10 al 0
	ld a,(0e407h)		;af74   ; mezclador
	or 080h		;af77   ; los puertos del PSG, como los quiere el MSX
	ld (0e407h),a		;af79   ; mezclador
	ld b,00bh		;af7c
L_AF7E:
	ld a,b			;af7e   ; de atras adelante
	dec a			;af7f
	out (0a0h),a		;af80   ; el registro
	ld a,(hl)			;af82
L_AF83:
	out (0a1h),a		;af83   ; su valor
	dec hl			;af85
	djnz L_AF7E		;af86
	ret			;af88

; ----------------------------------------------------------------------
; DATOS tabla_melodias: Las tres voces de cada una de las cinco melodias
;   0xaf89..0xafa7  (30 bytes)
DATA_tabla_melodias:
	defw 0b003h,0b0cfh,0b16dh	; af89  -> DATA_melodia_1_a DATA_melodia_1_b DATA_melodia_1_c
	defw 0b030h,0b108h,0b1a0h	; af8f  -> DATA_melodia_2_a DATA_melodia_2_b DATA_melodia_2_c
	defw 0b047h,0b115h,0b1c9h	; af95  -> DATA_melodia_3_a DATA_melodia_3_b DATA_melodia_3_c
	defw 0b06ch,0b12ah,0b1e8h	; af9b  -> DATA_melodia_4_a DATA_melodia_4_b DATA_melodia_4_c
	defw 0afffh,0afffh,0afffh	; afa1  -> DATA_melodia_5 DATA_melodia_5 DATA_melodia_5

; ----------------------------------------------------------------------
; DATOS tiempos: Tics por golpe de redoble de las melodias 1 a 4
;   0xafa7..0xafab  (4 bytes)
DATA_tiempos:
	defb 005h,006h,006h,006h	; afa7

; ----------------------------------------------------------------------
; DATOS duraciones: Las ocho duraciones de cada melodia, en tics
;   0xafab..0xafcb  (32 bytes)
DATA_duraciones:
	defb 005h,00bh,011h,017h,023h,02fh,047h,05fh	; afab  ....#/G_
	defb 006h,00dh,014h,01bh,029h,037h,053h,06fh	; afb3  ....)7So
	defb 006h,00dh,014h,01bh,029h,037h,053h,06fh	; afbb  ....)7So
	defb 006h,00dh,014h,01bh,029h,037h,053h,06fh	; afc3  ....)7So

; ----------------------------------------------------------------------
; DATOS inicio_ritmos: Donde empieza el ritmo de cada melodia
;   0xafcb..0xafcf  (4 bytes)
DATA_inicio_ritmos:
	defb 000h,000h,020h,010h	; afcb

; ----------------------------------------------------------------------
; DATOS ritmos: Los golpes: E4 caja, C0 y C2 bombo, 00 nada y FF vuelta
;   0xafcf..0xafff  (48 bytes)
DATA_ritmos:
	defb 0e4h,0e4h,0e4h,0e4h,000h,0c0h,000h,0c2h,0e4h,0e4h,000h,0c0h,0e4h,0e4h,000h,0c2h	; afcf  ................
	defb 000h,000h,000h,0ffh,000h,0e4h,000h,0c0h,000h,0c2h,000h,0e4h,000h,0c0h,000h,0c2h	; afdf  ................
	defb 000h,000h,000h,0c2h,000h,000h,000h,0c0h,000h,000h,000h,0e4h,000h,000h,000h,0e4h	; afef  ................

; ----------------------------------------------------------------------
; DATOS melodia_5: El silencio del final
;   0xafff..0xb003  (4 bytes)
DATA_melodia_5:
	defb 000h,0ffh,01dh,005h	; afff

; ----------------------------------------------------------------------
; DATOS melodia_1_a: La melodia alegre, voz A
;   0xb003..0xb030  (45 bytes)
DATA_melodia_1_a:
	defb 02ch,0ffh,063h,043h,005h,067h,07fh,0e0h,0a1h,0a2h,0e7h,063h,043h,005h,067h,07fh	; b003  ,.cC.g.....cC.g.
	defb 0a0h,0a5h,01eh,0a7h,027h,09fh,03fh,010h,00fh,010h,00fh,030h,06fh,063h,03fh,010h	; b013  ....'.?....0oc?.
	defb 00fh,010h,00fh,030h,06fh,063h,0ach,08eh,02fh,0cfh,07fh,01dh,002h	; b023  ...0oc../....

; ----------------------------------------------------------------------
; DATOS melodia_2_a: La de andar, voz A
;   0xb030..0xb047  (23 bytes)
DATA_melodia_2_a:
	defb 028h,0e9h,0e5h,03fh,02ah,03fh,02ah,03fh,02bh,03fh,02bh,03fh,02ch,027h,024h,0a0h	; b030  (..?*?*?+?+?,'$.
	defb 0e9h,0e5h,0aah,0a7h,0e9h,01dh,002h	; b040

; ----------------------------------------------------------------------
; DATOS melodia_3_a: La de volver a la cruz, voz A
;   0xb047..0xb06c  (37 bytes)
DATA_melodia_3_a:
	defb 00ch,067h,062h,067h,062h,067h,062h,067h,062h,03fh,003h,005h,067h,03fh,003h,005h	; b047  .gbgbgbgb?..g?..
	defb 067h,042h,01fh,022h,024h,0a5h,067h,062h,067h,062h,067h,062h,067h,062h,063h,060h	; b057  gB."$.gbgbgbgbc`
	defb 065h,062h,0e7h,01dh,002h	; b067

; ----------------------------------------------------------------------
; DATOS melodia_4_a: La del globo, voz A
;   0xb06c..0xb0cf  (99 bytes)
DATA_melodia_4_a:
	defb 002h,027h,03fh,02eh,027h,03fh,02eh,027h,03fh,02eh,027h,03fh,02eh,027h,03fh,02eh	; b06c  .'?.'?.'?.'?.'?.
	defb 027h,03fh,02eh,022h,03fh,029h,022h,03fh,029h,022h,03fh,029h,022h,03fh,029h,022h	; b07c  '?."?)"?)"?)"?)"
	defb 03fh,029h,022h,03fh,029h,022h,03fh,029h,022h,03fh,029h,027h,03fh,02eh,027h,03fh	; b08c  ?)"?)"?)"?)'?.'?
	defb 02eh,027h,03fh,02eh,027h,03fh,02eh,027h,03fh,02eh,027h,03fh,02eh,027h,03fh,02eh	; b09c  .'?.'?.'?.'?.'?.
	defb 027h,03fh,02eh,020h,03fh,027h,020h,03fh,027h,020h,03fh,027h,020h,03fh,027h,027h	; b0ac  '?. ?' ?' ?' ?''
	defb 03fh,02eh,027h,03fh,02eh,022h,03fh,029h,022h,03fh,029h,027h,03fh,02eh,027h,03fh	; b0bc  ?.'?."?)"?)'?.'?
	defb 02eh,01dh,004h	; b0cc

; ----------------------------------------------------------------------
; DATOS melodia_1_b: La alegre, voz B
;   0xb0cf..0xb108  (57 bytes)
DATA_melodia_1_b:
	defb 006h,06ah,065h,06ah,065h,06ah,065h,06ah,065h,03fh,007h,009h,06ah,03fh,007h,009h	; b0cf  .jejejeje?..j?..
	defb 06ah,045h,01fh,025h,027h,0a9h,06ah,065h,06ah,065h,06ah,065h,06ah,065h,067h,063h	; b0df  jE.%'.jejejejegc
	defb 069h,065h,01eh,0aah,02ah,09fh,026h,025h,023h,026h,065h,06ah,026h,025h,023h,020h	; b0ef  ie..*.&%#&ej&%# 
	defb 065h,06ah,0afh,08ch,02ah,0cah,07fh,01dh,002h	; b0ff  ej..*....

; ----------------------------------------------------------------------
; DATOS melodia_2_b: La de andar, voz B
;   0xb108..0xb115  (13 bytes)
DATA_melodia_2_b:
	defb 022h,0e8h,0e0h,0a1h,0a2h,0e3h,0e8h,0e0h,0a1h,0a3h,0e8h,01dh,002h	; b108  "............

; ----------------------------------------------------------------------
; DATOS melodia_3_b: La de volver a la cruz, voz B
;   0xb115..0xb12a  (21 bytes)
DATA_melodia_3_b:
	defb 028h,0ffh,065h,025h,027h,068h,07fh,0e1h,0a3h,0a0h,0ffh,065h,025h,027h,068h,07fh	; b115  (.e%'h.....e%'h.
	defb 0a1h,0a7h,0e8h,01dh,002h	; b125

; ----------------------------------------------------------------------
; DATOS melodia_4_b: La del globo, voz B
;   0xb12a..0xb16d  (67 bytes)
DATA_melodia_4_b:
	defb 014h,08ah,025h,02ah,02eh,0aeh,02eh,02eh,031h,02eh,02eh,02eh,02ah,02eh,01eh,0b1h	; b12a  ..%*....1...*...
	defb 071h,089h,029h,029h,029h,0b1h,02ch,031h,031h,031h,02ch,031h,029h,031h,01eh,0aah	; b13a  q.))).,111,1)1..
	defb 06ah,08ah,025h,02ah,02eh,0aeh,02eh,02eh,031h,02eh,02eh,02eh,02ah,02eh,01eh,0afh	; b14a  j.%*....1...*...
	defb 06fh,08fh,027h,027h,02fh,0aeh,02ah,02ah,029h,025h,025h,020h,025h,029h,01eh,0a2h	; b15a  o.''/.**)%% %)..
	defb 062h,01dh,004h	; b16a

; ----------------------------------------------------------------------
; DATOS melodia_1_c: La alegre, voz C
;   0xb16d..0xb1a0  (51 bytes)
DATA_melodia_1_c:
	defb 028h,065h,045h,000h,025h,01eh,08ch,0cch,045h,005h,0aah,069h,065h,0e7h,065h,045h	; b16d  (eE.%...E..ie.eE
	defb 000h,025h,01eh,08ch,0cch,045h,000h,06ah,049h,005h,06ch,060h,01eh,0a5h,025h,025h	; b17d  .%...E.jI.l`..%%
	defb 029h,02ch,0adh,02ch,025h,029h,02ch,0afh,02ch,025h,029h,02ch,0b1h,093h,035h,0d5h	; b18d  ),.,%),.,%),..5.
	defb 07fh,01dh,002h	; b19d

; ----------------------------------------------------------------------
; DATOS melodia_2_c: La de andar, voz C
;   0xb1a0..0xb1c9  (41 bytes)
DATA_melodia_2_c:
	defb 00ch,067h,062h,067h,062h,067h,062h,067h,062h,03fh,004h,006h,067h,03fh,004h,006h	; b1a0  .gbgbgbgb?..g?..
	defb 067h,042h,01fh,022h,024h,0a6h,067h,062h,067h,062h,067h,062h,067h,062h,064h,060h	; b1b0  gB."$.gbgbgbgbd`
	defb 066h,062h,027h,022h,024h,026h,0a7h,01dh,002h	; b1c0  fb'"$&...

; ----------------------------------------------------------------------
; DATOS melodia_3_c: La de volver a la cruz, voz C
;   0xb1c9..0xb1e8  (31 bytes)
DATA_melodia_3_c:
	defb 028h,065h,025h,020h,025h,01eh,08ch,0cch,025h,025h,0aah,068h,065h,0e7h,065h,025h	; b1c9  (e% %...%%.he.e%
	defb 020h,025h,01eh,08ch,0cch,025h,020h,06ah,028h,025h,06ch,060h,0e5h,01dh,002h	; b1d9   %...% j(%l`...

; ----------------------------------------------------------------------
; DATOS melodia_4_c: La del globo, voz C
;   0xb1e8..0xb22b  (67 bytes)
DATA_melodia_4_c:
	defb 022h,087h,026h,027h,02ah,0afh,02eh,02fh,031h,02fh,02eh,02fh,027h,02ah,01eh,0aeh	; b1e8  ".&'*../1/./'*..
	defb 06eh,088h,027h,028h,02ah,0aeh,02dh,02eh,02fh,02eh,02dh,02eh,028h,02eh,01eh,0a7h	; b1f8  n.'(*.-./.-.(...
	defb 067h,087h,026h,027h,02ah,0afh,02eh,02fh,031h,02fh,02eh,02fh,027h,02ah,01eh,0ach	; b208  g.&'*../1/./'*..
	defb 06ch,08ch,025h,028h,02ch,0aah,028h,027h,025h,023h,022h,020h,022h,025h,01eh,0a3h	; b218  l.%(,.('%#" "%..
	defb 063h,01dh,004h	; b228

; ----------------------------------------------------------------------
; DATOS tonos: Los tonos, de semitono en semitono
;   0xb22b..0xb283  (88 bytes)
DATA_tonos:
	defw 003f9h,003c0h,0038ah,00357h,00327h,002fah,002cfh,002a7h,00281h,0025dh,0023bh,0021dh	; b22b
	defw 001fch,001e0h,001c5h,001ach,00194h,0017dh,00168h,00153h,00140h,0012eh,0011dh,0010dh	; b243
	defw 000feh,000f0h,000e2h,000d6h,000cah,000beh,000b4h,000aah,000a0h,00097h,0008fh,00087h	; b25b
	defw 0007fh,00078h,00071h,0006bh,00065h,0005fh,0005ah,00055h	; b273

; ======================================================================
; CODIGO 0xb283..0xb334  (177 bytes)
; ======================================================================


carga_dos_fases:		; Letras y caracteres de las dos primeras alturas
	ld hl,00530h		;b283   ; las letras, 80 caracteres mas alla: para los tres tercios del titulo
	ld de,00130h		;b286
	ld bc,00300h		;b289
	call copia_vram		;b28c   ; 768 bytes
	ld hl,00000h		;b28f   ; altura 0
	ld de,0851ch		;b292
	call en_los_tres_tercios		;b295   ; tres veces la misma
	ld hl,00200h		;b298   ; altura 1
	ld de,086edh		;b29b
	call en_los_tres_tercios		;b29e
	ld hl,02000h		;b2a1   ; colores de la altura 0
	ld de,08933h		;b2a4
	call en_los_tres_tercios		;b2a7
	ld hl,02200h		;b2aa   ; colores de la altura 1
	ld de,08991h		;b2ad
	call en_los_tres_tercios		;b2b0
	ld hl,01c00h		;b2b3   ; la tabla de nombres en blanco
	ld de,09153h		;b2b6
	call descomprime		;b2b9
	ld hl,010e0h		;b2bc   ; los lados, el agua y la hierba, altura 0
	ld de,099aah		;b2bf
	call descomprime		;b2c2
	ld hl,030e0h		;b2c5   ; sus colores
	ld de,09a3bh		;b2c8
	call descomprime		;b2cb
	ld hl,01300h		;b2ce   ; altura 1: los mismos, dos lineas mas abajo
	ld bc,0b3c8h		;b2d1
	ld de,01100h		;b2d4   ; a partir de la altura 0
	call baja_dos_puntos		;b2d7
	ld hl,03300h		;b2da   ; y sus colores
	ld bc,0b3d9h		;b2dd
	ld de,03100h		;b2e0   ; a partir de la altura 0
	call baja_dos_puntos		;b2e3
	ld b,010h		;b2e6   ; la escalera, en el tercer tercio
	call escaleras		;b2e8
	jr copia_fondos		;b2eb
carga_otras_dos:		; Los de las otras dos
	ld hl,00400h		;b2ed   ; altura 2
	ld de,0875eh		;b2f0
	call en_los_tres_tercios		;b2f3
	ld hl,00600h		;b2f6   ; altura 3
	ld de,087c5h		;b2f9
	call en_los_tres_tercios		;b2fc
	ld hl,02400h		;b2ff   ; colores de la altura 2
	ld de,089dbh		;b302
	call en_los_tres_tercios		;b305
	ld hl,02600h		;b308   ; colores de la altura 3
	ld de,08a25h		;b30b
	call en_los_tres_tercios		;b30e
	call lados_de_dos_fases		;b311
copia_fondos:		; Los caracteres de los fondos, al primer y segundo tercio
	ld a,009h		;b314   ; las cuatro alturas: 09, 0B, 0D y 0F
L_B316:
	push af			;b316
	call copia_fondo		;b317
	pop af			;b31a   ; la direccion alta crece
	add a,002h		;b31b   ; dos paginas mas alla
	cp 011h		;b31d
	jr nz,L_B316		;b31f
	ret			;b321
en_los_tres_tercios:		; La misma lista en los tres tercios
	ld b,003h		;b322   ; tres tercios
L_B324:
	push bc			;b324
	push de			;b325
	push hl			;b326
	call descomprime		;b327   ; la lista entera
	pop hl			;b32a
	pop de			;b32b
	pop bc			;b32c
	ld a,h			;b32d   ; ocho paginas mas alla
	add a,008h		;b32e   ; el tercio siguiente
	ld h,a			;b330
	djnz L_B324		;b331
	ret			;b333

; ----------------------------------------------------------------------
; DATOS resto_B334: ld bc,07FF: otra entrada de la copia, que no llama nadie
;   0xb334..0xb337  (3 bytes)
DATA_resto_B334:
	defb 001h,0ffh,007h	; b334

; ======================================================================
; CODIGO 0xb337..0xb355  (30 bytes)
; ======================================================================


copia_vram:		; BC bytes de la VRAM (DE) a la VRAM (HL)
	ex de,hl			;b337   ; lee de DE
	call lee_vram		;b338   ; lee uno
	ex de,hl			;b33b
	call pon_vram		;b33c   ; y escribe en HL
	inc de			;b33f
	inc hl			;b340
	dec bc			;b341
	ld a,b			;b342   ; hasta BC = 0
	or c			;b343
	jr nz,copia_vram		;b344
	ret			;b346
baja_dos_puntos:		; Los caracteres de los lados, dos lineas mas abajo
	ld a,(bc)			;b347
	cp 033h		;b348   ; 33: fin
	ret z			;b34a
	inc bc			;b34b
	push bc			;b34c
	ld b,001h		;b34d   ; de uno en uno
	call baja_un_caracter		;b34f   ; los dos trozos
	pop bc			;b352
	jr baja_dos_puntos		;b353

; ----------------------------------------------------------------------
; DATOS resto_B355: ld b,0B: otra entrada, que no llama nadie
;   0xb355..0xb357  (2 bytes)
DATA_resto_B355:
	defb 006h,00bh	; b355

; ======================================================================
; CODIGO 0xb357..0xb3c8  (113 bytes)
; ======================================================================


baja_un_caracter:		; Un caracter, repartido en dos
	push bc			;b357
	call pon_vram		;b358   ; dos lineas de lo que entra por arriba
	inc hl			;b35b
	call pon_vram		;b35c
	inc hl			;b35f
	ld b,006h		;b360   ; seis del propio caracter
	call copia_corta		;b362   ; seis lineas
	push hl			;b365
	push de			;b366
	ld bc,00078h		;b367   ; 78 mas alla, su pareja de debajo
	add hl,bc			;b36a
	ld b,002h		;b36b   ; las dos lineas que no cabian
	call copia_corta		;b36d   ; dos lineas
	ld bc,00078h		;b370
	ex de,hl			;b373
	add hl,bc			;b374
	ex de,hl			;b375
	ld b,006h		;b376   ; y seis de las suyas
	call copia_corta		;b378   ; seis lineas
	pop de			;b37b
	pop hl			;b37c
	pop bc			;b37d
	inc de			;b37e   ; el caracter siguiente
	inc de			;b37f
	djnz baja_un_caracter		;b380
	ret			;b382
copia_corta:		; B bytes de VRAM a VRAM
	push af			;b383
L_B384:
	ex de,hl			;b384
	call lee_vram		;b385   ; lee
	ex de,hl			;b388
	call pon_vram		;b389   ; escribe
	inc de			;b38c
	inc hl			;b38d
	djnz L_B384		;b38e
	pop af			;b390
	ret			;b391
lados_de_dos_fases:		; Los lados de las otras dos alturas
	ld hl,01500h		;b392   ; altura 2, a partir de la 1
	ld bc,0b3c8h		;b395
	ld de,01300h		;b398
	call baja_dos_puntos		;b39b
	ld hl,03500h		;b39e   ; sus colores
	ld bc,0b3d9h		;b3a1
	ld de,03300h		;b3a4
	call baja_dos_puntos		;b3a7
	ld hl,01700h		;b3aa   ; altura 3, a partir de la 2
	ld bc,0b3c8h		;b3ad
	ld de,01500h		;b3b0
	call baja_dos_puntos		;b3b3
	ld hl,03700h		;b3b6   ; sus colores
	ld bc,0b3d9h		;b3b9
	ld de,03500h		;b3bc
	call baja_dos_puntos		;b3bf
	ld b,010h		;b3c2   ; y la escalera
	call escaleras		;b3c4
	ret			;b3c7

; ----------------------------------------------------------------------
; DATOS orlas: Lo que entra por arriba al bajar los lados: 17 bytes de dibujo
;   y 17 de color, con 33 de fin
;   0xb3c8..0xb3ea  (34 bytes)
DATA_orlas:
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,0ffh,033h	; b3c8  ................3
	defb 070h,070h,070h,070h,070h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,033h	; b3d9  ppppp...........3

; ======================================================================
; CODIGO 0xb3ea..0xb4ee  (260 bytes)
; ======================================================================


pon_vram:		; A en la VRAM (HL)
	call apunta_vram		;b3ea   ; listo para escribir
	out (098h),a		;b3ed
	ret			;b3ef
lee_vram:		; A = la VRAM (HL)
	call apunta_lectura		;b3f0
	in a,(098h)		;b3f3   ; el puerto de datos adelanta solo
	ret			;b3f5
pinta_pantalla:		; Las cuatro celdas a la vista, y lo que el corrimiento vaya a necesitar
	ld a,(0e039h)		;b3f6   ; filas que se ven de la primera celda, de 1 a 7
	ld b,a			;b3f9
	ld a,007h		;b3fa   ; siete filas por celda
	ld h,a			;b3fc
	sub b			;b3fd   ; C = las que ya se han ido por arriba
	ld c,a			;b3fe
	ld a,(0e034h)		;b3ff   ; la celda de arriba de la pantalla
	call pinta_y_baja		;b402   ; lo que se ve de la primera
	ld bc,00700h		;b405   ; la segunda y la tercera, enteras
	call pinta_y_baja		;b408   ; la segunda
	call pinta_y_baja		;b40b   ; la tercera
	ld e,a			;b40e
	ld a,01ch		;b40f   ; hasta la fila 23
	sub h			;b411
	ret z			;b412   ; no cabe nada de la cuarta
	ld b,a			;b413
	ld a,e			;b414
	call pinta_y_baja		;b415   ; lo que cabe de la cuarta
	ld a,(0e031h)		;b418   ; lo que le queda por correr a la pantalla, con el sentido en el bit 7
	or a			;b41b   ; quieta: nada que preparar
	ret z			;b41c
	ld d,a			;b41d
	ld a,(0e039h)		;b41e   ; corriendo: los caracteres de la superficie, antes de que hagan falta
	cp 001h		;b421   ; una fila a la vista: entra otra celda por arriba
	jp z,L_B4A6		;b423
	cp 006h		;b426   ; o por abajo
	jr z,L_B4A2		;b428
	cp 004h		;b42a   ; hacia la mitad, tampoco hace falta en otro caso
	ret nz			;b42c
	ld a,(0e034h)		;b42d   ; la celda de arriba de la pantalla
	and 0f8h		;b430   ; la celda de arriba
	ld c,a			;b432
	cp 008h		;b433   ; en la fila 1: la superficie en el segundo tercio
	jr z,L_B449		;b435
	cp 010h		;b437   ; en la 2: en el primero
	ret nz			;b439
	ld c,000h		;b43a
	ld a,008h		;b43c
	bit 6,d		;b43e   ; subiendo o bajando
	jr nz,L_B451		;b440
	call escalera_en_a		;b442   ; bajando, la escalera
	call fondo_de_altura		;b445   ; y el fondo normal
	ret			;b448
L_B449:
	bit 6,d		;b449
	jr nz,L_B455		;b44b
	call fondo_de_altura		;b44d   ; bajando, el fondo normal
	ret			;b450
L_B451:
	call adelanta_superficie		;b451   ; hacia arriba, la hierba
	ret			;b454
L_B455:
	call adelanta_superficie		;b455   ; lo mismo
	ret			;b458
adelanta_superficie:		; Los caracteres de la hierba para la altura que viene
	ld hl,0b4eeh		;b459   ; la tierra de debajo de la hierba
	ld b,040h		;b45c   ; la mitad de arriba
	call sube_dos_listas		;b45e
	set 5,h		;b461   ; los colores
	ld de,00040h		;b463   ; 64 bytes
	push hl			;b466
	push de			;b467
	ld a,0c7h		;b468   ; rojo claro sobre azul claro
	call llena_vram		;b46a   ; los 64
	pop de			;b46d
	pop hl			;b46e
	ld a,(0e02eh)		;b46f   ; en la altura 0 no hay segunda mitad
	or a			;b472
	ret z			;b473
	ld a,0c7h		;b474
	set 7,l		;b476   ; la pareja de 80
	call llena_vram		;b478   ; la otra mitad
	ret			;b47b
sube_dos_listas:		; Una pareja de listas, segun la altura
	ld a,(0e02fh)		;b47c   ; lo mismo en puntos: 0, 2, 4 o 6
	ld d,a			;b47f
	add a,a			;b480
	ld e,a			;b481   ; dos palabras por altura
	ld a,d			;b482
	ld d,000h		;b483
	add hl,de			;b485
	ld e,(hl)			;b486
	inc hl			;b487
	ld d,(hl)			;b488
	inc hl			;b489
	push hl			;b48a
	add a,c			;b48b   ; la pagina de caracteres
	ld l,b			;b48c
	ld h,a			;b48d
	inc h			;b48e
	push hl			;b48f
	call descomprime		;b490   ; la primera lista
	pop de			;b493
	pop hl			;b494
	ld a,(hl)			;b495
	inc hl			;b496
	ld h,(hl)			;b497   ; la otra lista
	ld l,a			;b498
	ex de,hl			;b499
	push hl			;b49a
	set 7,l		;b49b   ; la segunda, 80 mas alla
	call descomprime		;b49d
	pop hl			;b4a0
	ret			;b4a1
L_B4A2:
	ld c,008h		;b4a2   ; el segundo tercio
	jr L_B4A8		;b4a4
L_B4A6:
	ld c,000h		;b4a6   ; el primero
L_B4A8:
	ld a,(0e034h)		;b4a8   ; la celda de arriba de la pantalla
	and 0f8h		;b4ab
	cp 010h		;b4ad   ; en la fila 2
	ret nz			;b4af
	bit 6,d		;b4b0   ; y bajando
	ret z			;b4b2
	ld hl,0b4feh		;b4b3   ; las listas de la tierra
	ld b,000h		;b4b6
	call sube_dos_listas		;b4b8   ; las dos listas
	set 5,h		;b4bb   ; sus colores
	ld de,08977h		;b4bd
	call descomprime		;b4c0   ; sus colores
	ret			;b4c3
fila_de_superficie:		; Los caracteres y colores de la superficie
	push bc			;b4c4
	ld b,a			;b4c5
	ld a,(0e02fh)		;b4c6   ; la altura
	ld c,a			;b4c9
	add a,b			;b4ca   ; la pagina
	ld d,a			;b4cb
	ld e,0d0h		;b4cc   ; el caracter 1A
	push bc			;b4ce
	push de			;b4cf
	call sube_de_tabla		;b4d0   ; los dibujos
	pop de			;b4d3
	pop bc			;b4d4
	ld a,c			;b4d5
	add a,008h		;b4d6   ; ocho bytes mas alla, los colores
	ld c,a			;b4d8
	set 5,d		;b4d9   ; pagina de colores
	call sube_de_tabla		;b4db
	pop bc			;b4de
	ret			;b4df
sube_de_tabla:		; La lista C de la tabla de la superficie
	ld hl,0b9d6h		;b4e0
sube_lista_c:		; La lista que diga la entrada C de HL
	ld b,000h		;b4e3
	add hl,bc			;b4e5   ; la direccion de la lista
	ld a,(hl)			;b4e6   ; su direccion
	inc hl			;b4e7
	ld h,(hl)			;b4e8
	ld l,a			;b4e9
	ex de,hl			;b4ea
	jp descomprime		;b4eb   ; a la VRAM

; ----------------------------------------------------------------------
; DATOS tabla_hierba: Las listas de la superficie, dos por altura
;   0xb4ee..0xb4fe  (16 bytes)
DATA_tabla_hierba:
	defw 0856ch,0859ch,0859dh,085bah	; b4ee
	defw 085d2h,085deh,08607h,0860eh	; b4f6

; ----------------------------------------------------------------------
; DATOS tabla_tierra: Las de la tierra de debajo
;   0xb4fe..0xb50e  (16 bytes)
DATA_tabla_tierra:
	defw 08641h,08665h,08668h,08684h	; b4fe
	defw 0868bh,0869ah,086b3h,086b6h	; b506

; ======================================================================
; CODIGO 0xb50e..0xb57c  (110 bytes)
; ======================================================================


fondo_de_altura:		; Los caracteres de fondo de la altura actual
	ld a,(0e02eh)		;b50e   ; la altura, en paginas
	rlca			;b511
	rlca			;b512
	rlca			;b513
	add a,c			;b514
	inc a			;b515   ; mas uno
copia_fondo:		; Caracteres y colores de fondo, a otro tercio
	ld h,a			;b516
	ld e,028h		;b517   ; desde el caracter 5
	ld l,e			;b519
	add a,008h		;b51a   ; de donde se copia: un tercio mas abajo
	ld d,a			;b51c
	push hl			;b51d
	push de			;b51e
	call copia_doble		;b51f   ; dibujos
	pop de			;b522
	pop hl			;b523
	set 5,d		;b524   ; y colores
	set 5,h		;b526   ; los colores, 2000 mas alla
	call copia_doble		;b528
	ret			;b52b
copia_doble:		; Un tramo y su pareja de 80
	ld bc,00058h		;b52c   ; once caracteres
copia_doble_bc:		; Lo mismo, BC bytes
	push bc			;b52f
	push hl			;b530
	call copia_vram		;b531   ; del tercio de abajo a este
	pop hl			;b534
	pop bc			;b535
	ld a,h			;b536
	and 006h		;b537   ; el primero de cada altura no tiene pareja
	jr nz,L_B53D		;b539
	or l			;b53b
	ret nz			;b53c
L_B53D:
	set 7,l		;b53d   ; 80 mas alla
	ld e,l			;b53f
	call copia_vram		;b540   ; y la pareja
	ret			;b543
escaleras:		; Los caracteres de la escalera, en las cuatro alturas
	xor a			;b544   ; cuatro alturas
L_B545:
	push af			;b545
	call escalera_en_b		;b546
	pop af			;b549
	add a,002h		;b54a   ; dos paginas por altura
	cp 008h		;b54c
	jr nz,L_B545		;b54e
	ret			;b550
escalera_en_b:		; La escalera, en B
	push bc			;b551
	jr L_B559		;b552
escalera_en_a:		; La escalera de la altura actual, en A
	push bc			;b554
	ld b,a			;b555   ; B = el tercio
	ld a,(0e02fh)		;b556   ; lo mismo en puntos: 0, 2, 4 o 6
L_B559:
	ld c,a			;b559
	add a,b			;b55a   ; la pagina
	ld d,a			;b55b
	ld e,0d0h		;b55c   ; el caracter 1A
	ld hl,0b604h		;b55e   ; la lista de esta altura
	push de			;b561   ; donde van
	push bc			;b562
	call sube_lista_c		;b563   ; los dibujos
	pop bc			;b566
	pop hl			;b567
	ld de,0b58fh		;b568
	ld a,c			;b56b
	cp 006h		;b56c   ; la altura 3 lleva otros colores
	jr nz,L_B573		;b56e
	ld de,0b57ch		;b570
L_B573:
	set 5,h		;b573   ; pagina de colores
	ld l,000h		;b575
	call descomprime		;b577   ; los colores
	pop bc			;b57a
	ret			;b57b

; ----------------------------------------------------------------------
; DATOS dib_escalera: Los colores y los dibujos de la escalera, en cuatro
;   alturas
;   0xb57c..0xb604  (136 bytes)
DATA_dib_escalera:
	defb 09fh,0a0h,0fch,0b0h,087h,060h,08dh,06ah,089h,067h,085h,060h,081h,0a0h,085h,060h	; b57c  .....`.j.g.`...`
	defb 081h,0a0h,0ffh,09fh,0a0h,0fch,0b0h,087h,060h,08dh,06ah,089h,067h,083h,060h,083h	; b58c  ........`.j.g.`.
	defb 0a0h,083h,060h,083h,0a0h,0fch,0ffh,0fch,001h,0fdh,087h,000h,08fh,0ffh,08bh,000h	; b59c  ..`.............
	defb 083h,0ffh,083h,000h,083h,0ffh,0ffh,081h,0ffh,085h,000h,081h,000h,085h,0ffh,081h	; b5ac  ................
	defb 000h,087h,0ffh,085h,000h,081h,00fh,083h,000h,081h,0ffh,081h,0f0h,083h,000h,081h	; b5bc  ................
	defb 0ffh,0ffh,083h,0ffh,083h,000h,083h,000h,083h,0ffh,083h,000h,087h,0ffh,085h,000h	; b5cc  ................
	defb 081h,00fh,085h,000h,081h,0f0h,083h,000h,0ffh,085h,0ffh,081h,000h,085h,000h,081h	; b5dc  ................
	defb 0ffh,085h,000h,087h,0ffh,081h,000h,081h,00fh,081h,000h,081h,00fh,081h,000h,081h	; b5ec  ................
	defb 0f0h,081h,000h,081h,0f0h,081h,000h,0ffh	; b5fc  ........

; ----------------------------------------------------------------------
; DATOS tabla_escalera: Donde estan
;   0xb604..0xb60c  (8 bytes)
DATA_tabla_escalera:
	defw 0b5a6h,0b5b3h,0b5ceh,0b5e5h	; b604

; ======================================================================
; CODIGO 0xb60c..0xb91f  (787 bytes)
; ======================================================================


salta_fila:		; DE, a la fila siguiente de la lista
	ld a,(de)			;b60c
	cp 0ffh		;b60d   ; FF: fin de la fila
	inc de			;b60f
	ret z			;b610
	cp 0f9h		;b611   ; F9: salto
	jr z,L_B631		;b613
	cp 0fah		;b615   ; FA: trozo opcional, con dos bytes mas y su numero
	jr nz,L_B61C		;b617
	inc de			;b619
	jr L_B624		;b61a
L_B61C:
	cp 0fbh		;b61c   ; FB y FE: con dos bytes de direccion
	jr z,L_B624		;b61e
	cp 0feh		;b620
	jr nz,L_B625		;b622
L_B624:
	inc de			;b624
L_B625:
	bit 7,a		;b625   ; una repeticion, un byte
	inc de			;b627   ; los que ocupan mas de un byte
	jr nz,salta_fila		;b628
	add a,e			;b62a   ; los que van tal cual
	ld e,a			;b62b
	jr nc,salta_fila		;b62c
	inc d			;b62e   ; pasa de pagina
	jr salta_fila		;b62f
L_B631:
	ex de,hl			;b631
	ld a,(hl)			;b632   ; a donde salta
	inc hl			;b633
	ld h,(hl)			;b634
	ld l,a			;b635
	ex de,hl			;b636
	jr salta_fila		;b637
pinta_celda:		; La celda A, con lo que tiene encima, por la rutina de su tipo
	push hl			;b639
	push af			;b63a
	ld (0e038h),a		;b63b   ; la celda
	sub 008h		;b63e
	call tipo_de_celda		;b640   ; su vecina de encima
	ld (0e037h),a		;b643   ; el tipo de la celda de encima
	pop af			;b646
	push af			;b647
	dec a			;b648
	call tipo_de_celda		;b649   ; y la de la izquierda
	ld (0e036h),a		;b64c   ; el tipo de la celda de la izquierda, que no lee nadie
	pop af			;b64f
	push af			;b650
	call tipo_de_celda		;b651   ; que hay en esa celda
	ld (0e035h),a		;b654   ; el tipo de esta celda
	ld hl,09113h		;b657   ; la tabla de los tipos
	and 00fh		;b65a   ; sin el objeto
	add a,a			;b65c   ; cuatro bytes por tipo
	add a,a			;b65d   ; por cuatro
	ld e,a			;b65e
	ld d,000h		;b65f
	add hl,de			;b661
	ld e,(hl)			;b662   ; DE = sus filas
	inc hl			;b663   ; lo que se dibuja
	ld d,(hl)			;b664
	inc hl			;b665
	ld a,(hl)			;b666
	inc hl			;b667   ; y con que
	ld h,(hl)			;b668
	ld l,a			;b669
	push hl			;b66a   ; IX = su rutina
	pop ix		;b66b
	pop af			;b66d
	pop hl			;b66e
	jp (ix)		;b66f   ; a pintarla
tipo_de_celda:		; El byte del plano de la celda A
	push hl			;b671   ; 9A5C y la celda
	ld hl,09a5ch		;b672
	add a,l			;b675
	ld l,a			;b676   ; pasa de pagina
	jr nc,L_B67A		;b677
	inc h			;b679
L_B67A:
	ld a,(hl)			;b67a
	pop hl			;b67b
	ret			;b67c
pinta_y_baja:		; Pinta la celda A y pasa a la de debajo
	push af			;b67d
	call pinta_celda		;b67e   ; la celda A
	pop af			;b681
	add a,008h		;b682   ; la fila de debajo del plano
	push af			;b684
	ld a,b			;b685   ; tantas filas mas abajo en la pantalla
	add a,h			;b686
	ld h,a			;b687
	pop af			;b688
	ret			;b689
sitio_de_la_celda:		; HL = donde va en la tabla de nombres
	push af			;b68a
	push bc			;b68b
	push de			;b68c
	push hl			;b68d
	exx			;b68e   ; los registros de llamada quedan al otro lado
	pop hl			;b68f
	ld a,h			;b690   ; la fila de la pantalla, desde 5
	sub 005h		;b691
	ld l,a			;b693
	ld h,000h		;b694
	ld a,(0e03ch)		;b696   ; la tabla en la que se pinta
	add hl,hl			;b699   ; 32 caracteres por fila
	add hl,hl			;b69a   ; por 32
	add hl,hl			;b69b
	add hl,hl			;b69c
	add hl,hl			;b69d
	add a,h			;b69e   ; la parte alta
	ld h,a			;b69f
	ld (0e04eh),hl		;b6a0   ; donde empieza la celda en la tabla de nombres
	pop de			;b6a3
	pop bc			;b6a4
	pop af			;b6a5
	ret			;b6a6
L_B6A7:
	ld a,(0e038h)		;b6a7   ; la celda que se pinta
	and 001h		;b6aa   ; en las columnas pares no hay orilla a la derecha
	jp z,L_B817		;b6ac
	ld bc,0050ah		;b6af   ; cinco caracteres, diez mas alla: la rampa
	push de			;b6b2
	call suma_a_dibujos		;b6b3
	ld a,(0e02eh)		;b6b6   ; cuartos de caracter bajados: 00, 40, 80 o C0
	pop bc			;b6b9
	cp 080h		;b6ba   ; en la altura 2
	jp nz,L_B6C3		;b6bc
	inc bc			;b6bf
	ld a,009h		;b6c0   ; la esquina
	ld (bc),a			;b6c2
L_B6C3:
	ld b,000h		;b6c3
	jp L_B7E8		;b6c5
L_B6C8:
	ld a,(0e038h)		;b6c8   ; la celda que se pinta
	and 001h		;b6cb   ; en las impares no hay orilla a la izquierda
	jp nz,L_B7B7		;b6cd
	ld bc,005f6h		;b6d0   ; cinco caracteres, diez menos
	call suma_a_dibujos		;b6d3
	push de			;b6d6
	push hl			;b6d7
	ld a,(0e139h)		;b6d8   ; el tercio
	or 020h		;b6db
	ld h,a			;b6dd
	ld l,050h		;b6de   ; los colores de la rampa
	call lee_vram		;b6e0
	cp 067h		;b6e3   ; 67: ya es tierra
	call nz,colores_de_rampa		;b6e5   ; solo si no estan
	pop hl			;b6e8
	pop de			;b6e9
	ld b,000h		;b6ea
	ld a,(0e02eh)		;b6ec   ; cuartos de caracter bajados: 00, 40, 80 o C0
	cp 080h		;b6ef   ; en la altura 2
	jp nz,L_B787		;b6f1
	dec de			;b6f4   ; dos caracteres atras
	dec de			;b6f5
	ld a,01dh		;b6f6   ; la esquina
	ld (de),a			;b6f8
	inc de			;b6f9
	inc de			;b6fa
	jp L_B787		;b6fb
L_B6FE:
	ld a,(0e038h)		;b6fe   ; la celda que se pinta
	and 001h		;b701   ; en las pares, nada a la derecha
	jp z,L_B817		;b703
	ld bc,0050ah		;b706   ; cinco caracteres
	push de			;b709
	call suma_a_dibujos		;b70a
	ld a,(0e02eh)		;b70d   ; cuartos de caracter bajados: 00, 40, 80 o C0
	pop bc			;b710
	cp 080h		;b711   ; en la altura 2
	jp nz,L_B71A		;b713
	inc bc			;b716
	ld a,01dh		;b717   ; la esquina
	ld (bc),a			;b719
L_B71A:
	ld b,000h		;b71a
	jp L_B7E8		;b71c
lados:		; Las diez tiras de los lados: pared, tierra o nada
	push de			;b71f
	push hl			;b720
	push bc			;b721
	push hl			;b722
	call tercio_de_la_celda		;b723   ; en que tercio cae la celda
	ld a,h			;b726   ; y sus diez caracteres de mas
	and 01fh		;b727
	ld (0e139h),a		;b729   ; el tercio de la pantalla de la fila de arriba
	pop hl			;b72c
	ld a,h			;b72d
	and 003h		;b72e   ; si empieza en el ultimo tercio, no pasa a otro
	cp 002h		;b730
	jr z,L_B738		;b732
	ld de,000a0h		;b734   ; cinco filas mas abajo
	add hl,de			;b737
L_B738:
	call tercio_de_la_celda		;b738   ; en que tercio acaba
	ld a,h			;b73b
	and 01fh		;b73c
	ld (0e13ah),a		;b73e   ; el tercio de la fila de abajo
	ld a,00ah		;b741   ; cinco tiras por lado
	ld de,0e14fh		;b743
L_B746:
	ld bc,00005h		;b746   ; de cinco caracteres
	ld hl,0915ch		;b749   ; vacias
	ldir		;b74c
	dec a			;b74e   ; otra tira
	jr nz,L_B746		;b74f
	ld hl,09158h		;b751   ; una entrada por altura
	ld a,(0e02eh)		;b754   ; cuartos de caracter bajados: 00, 40, 80 o C0
	rlca			;b757   ; de 00, 40, 80 y C0 a 0, 1, 2 y 3
	rlca			;b758
	ld c,a			;b759
	add hl,bc			;b75a
	ld c,(hl)			;b75b   ; lo que hay que sumar
	add hl,bc			;b75c
	push hl			;b75d
	ld de,0e14fh		;b75e   ; el lado izquierdo
	ld c,019h		;b761   ; cinco tiras de cinco
	ld a,(0e037h)		;b763   ; el tipo de la celda de encima
	and 00fh		;b766   ; encima, la fila de los arboles
	cp 00fh		;b768
	jp z,L_B6C8		;b76a
	and 00eh		;b76d   ; encima, tierra maciza
	cp 008h		;b76f
	jr z,L_B781		;b771
	ld a,(0e038h)		;b773   ; la celda que se pinta
	cp 010h		;b776   ; la primera columna de la superficie
	jr z,L_B781		;b778
	sub 008h		;b77a
	call pared_a_la_izquierda		;b77c   ; con pared en el piso de encima
	jr c,L_B789		;b77f
L_B781:
	ld c,005h		;b781   ; sin ella, la primera tira se queda vacia
	add hl,bc			;b783   ; se salta una tira
	ex de,hl			;b784
	add hl,bc			;b785
	ex de,hl			;b786   ; y la deja en blanco
L_B787:
	ld c,014h		;b787   ; y quedan cuatro
L_B789:
	ld a,(0e035h)		;b789   ; el tipo de esta celda
	and 00fh		;b78c   ; el tipo de esta celda
	cp 00eh		;b78e   ; la orilla del final, por abajo
	jp z,L_B81B		;b790
	cp 00fh		;b793   ; la salida a la superficie
	jp z,L_B840		;b795
	and 00eh		;b798   ; tierra maciza: sin lados
	cp 008h		;b79a
	jr z,L_B7A6		;b79c
	ld a,(0e038h)		;b79e   ; la celda que se pinta
	call pared_a_la_izquierda		;b7a1   ; con pared en este piso
	jr c,L_B7AC		;b7a4
L_B7A6:
	ld a,c			;b7a6   ; sin ella, solo la primera tira
	sub 014h		;b7a7   ; cuatro tiras menos
	ld c,a			;b7a9
	jr z,L_B7B7		;b7aa
L_B7AC:
	ld a,0a0h		;b7ac   ; los colores del lado izquierdo, desde A0
	call copia_lado		;b7ae   ; copia las tiras y pone su color
	ld de,0a0f8h		;b7b1   ; y sus dibujos
L_B7B4:
	call dibujo_del_lado		;b7b4   ; el dibujo, que cambia con la altura
L_B7B7:
	pop hl			;b7b7
	ld bc,00019h		;b7b8   ; las tiras del lado derecho
	add hl,bc			;b7bb
	ld de,0e168h		;b7bc
	ld a,(0e037h)		;b7bf   ; el tipo de la celda de encima
	and 00fh		;b7c2   ; encima, los arboles
	cp 00fh		;b7c4
	jp z,L_B6FE		;b7c6
	cp 00eh		;b7c9   ; encima, el rio de abajo
	jp z,L_B6A7		;b7cb
	and 00eh		;b7ce   ; encima, tierra maciza
	cp 008h		;b7d0
	jr z,L_B7E2		;b7d2
	ld a,(0e038h)		;b7d4   ; la celda que se pinta
	cp 017h		;b7d7   ; la ultima columna de la superficie
	jr z,L_B7E2		;b7d9
	sub 008h		;b7db
	call pared_a_la_derecha		;b7dd   ; con pared encima
	jr c,L_B7EA		;b7e0
L_B7E2:
	ld c,005h		;b7e2   ; la primera tira, vacia
	add hl,bc			;b7e4   ; se salta una tira
	ex de,hl			;b7e5
	add hl,bc			;b7e6
	ex de,hl			;b7e7   ; y la deja en blanco
L_B7E8:
	ld c,014h		;b7e8   ; quedan cuatro
L_B7EA:
	ld a,(0e035h)		;b7ea   ; el tipo de esta celda
	and 00fh		;b7ed   ; la orilla del final
	cp 00eh		;b7ef
	jr z,L_B82E		;b7f1
	cp 00fh		;b7f3   ; la salida
	jp z,L_B857		;b7f5
	and 00eh		;b7f8   ; tierra maciza: sin lados
	cp 008h		;b7fa
	jr z,L_B806		;b7fc
	ld a,(0e038h)		;b7fe   ; la celda que se pinta
	call pared_a_la_derecha		;b801   ; con pared en este piso
	jr c,L_B80C		;b804
L_B806:
	ld a,c			;b806   ; solo la primera tira
	sub 014h		;b807   ; cuatro tiras menos
	ld c,a			;b809
	jr z,L_B817		;b80a
L_B80C:
	ld a,050h		;b80c   ; los colores del lado derecho, desde 50
	call copia_lado		;b80e   ; copia las tiras y pone su color
	ld de,0501fh		;b811   ; y sus dibujos
L_B814:
	call dibujo_del_lado		;b814   ; el dibujo, que cambia con la altura
L_B817:
	pop bc			;b817
	pop hl			;b818
	pop de			;b819
	ret			;b81a
L_B81B:
	ld a,(0e038h)		;b81b   ; la celda que se pinta
	bit 1,a		;b81e   ; en las columnas 2, 3, 6 y 7, nada
	jp nz,L_B7B7		;b820
	ld bc,050f6h		;b823   ; la rampa hacia el agua
	call lado_con_rampa		;b826   ; una tira de pared y cuatro de rampa
	ld de,050f8h		;b829
	jr L_B7B4		;b82c   ; y su dibujo
L_B82E:
	ld a,(0e038h)		;b82e   ; la celda que se pinta
	bit 1,a		;b831   ; solo en las columnas 2, 3, 6 y 7
	jr z,L_B817		;b833
	ld bc,0a00ah		;b835   ; al otro lado
	call lado_con_rampa		;b838   ; una tira de pared y cuatro de rampa
	ld de,0a01fh		;b83b
	jr L_B814		;b83e
L_B840:
	ld a,(0e038h)		;b840   ; la celda que se pinta
	bit 1,a		;b843   ; en las columnas 2, 3, 6 y 7, nada
	jp nz,L_B7B7		;b845
	ld bc,050f6h		;b848   ; solo la rampa
	call lado_de_rampa		;b84b   ; las cuatro de rampa
	ld de,050f8h		;b84e
	call dibujo_del_lado		;b851
	jp L_B7B7		;b854
L_B857:
	ld a,(0e038h)		;b857   ; la celda que se pinta
	bit 1,a		;b85a   ; solo en las columnas 2, 3, 6 y 7
	jp z,L_B817		;b85c
	ld bc,0a00ah		;b85f   ; al otro lado
	call lado_de_rampa		;b862   ; las cuatro de rampa
	ld de,0a01fh		;b865
	call dibujo_del_lado		;b868
	jp L_B817		;b86b
lado_con_rampa:		; Cinco caracteres y los de la rampa
	push bc			;b86e
	ld bc,00005h		;b86f   ; una tira entera
	ldir		;b872
	pop bc			;b874
lado_de_rampa:		; Los de la rampa
	push de			;b875
	ld a,b			;b876
	push af			;b877
	ld b,014h		;b878   ; cuatro de rampa
	call suma_a_dibujos		;b87a
	pop af			;b87d
	jr L_B883		;b87e
copia_lado:		; Los caracteres del lado y su color
	push de			;b880
	ldir		;b881   ; las tiras de pared
L_B883:
	ld c,a			;b883
	ld a,(0e035h)		;b884   ; el tipo de esta celda
	ld d,c			;b887
	ld e,060h		;b888   ; color de roca en el aire
	pop hl			;b88a
	and 00fh		;b88b
	cp 009h		;b88d   ; de 9 en adelante, tierra maciza
	jr c,L_B89F		;b88f
	ld e,067h		;b891   ; color de tierra
	ld bc,00009h		;b893   ; en las dos primeras tiras
	ld a,004h		;b896   ; el caracter 4
	cpir		;b898
	dec hl			;b89a
	jr nz,L_B89F		;b89b
	ld (hl),009h		;b89d   ; se cambia por el 9
L_B89F:
	ld a,(0e034h)		;b89f   ; la celda de arriba de la pantalla
	cp 03ch		;b8a2   ; la pantalla mas honda: los colores ya estan
	jr nz,L_B8AA		;b8a4
	ld a,e			;b8a6   ; y es tierra
	cp 067h		;b8a7
	ret z			;b8a9
L_B8AA:
	ld a,(0e139h)		;b8aa   ; el tercio de arriba
	push de			;b8ad
	call color_del_lado		;b8ae   ; el tercio donde empieza
	pop de			;b8b1
	ld a,(0e13ah)		;b8b2   ; y el de abajo
color_del_lado:		; El color de los lados en un tercio
	or 020h		;b8b5   ; la pagina de colores
	ld h,a			;b8b7
	ld a,d			;b8b8
	add a,018h		;b8b9   ; se mira tres caracteres mas alla
	ld l,a			;b8bb
	call lee_vram		;b8bc   ; que color tiene
	ld l,d			;b8bf
	ld d,a			;b8c0   ; D = lo que hay
	ld a,(0e035h)		;b8c1   ; el tipo de esta celda
	and 00fh		;b8c4
	cp 00fh		;b8c6   ; la rampa lleva sus propios colores
	jr z,colores_de_rampa		;b8c8
	ld a,d			;b8ca
	cp e			;b8cb   ; ya estaban
	ret z			;b8cc
	ld a,e			;b8cd
	ld de,00030h		;b8ce   ; 48 bytes, seis caracteres
	call llena_vram		;b8d1
	ret			;b8d4
colores_de_rampa:		; Tierra y agua
	ld a,d			;b8d5
	cp 063h		;b8d6   ; 63: ya estaban
	ret z			;b8d8
	ld de,0b91fh		;b8d9
	call descomprime		;b8dc   ; 32 caracteres
	ret			;b8df
dibujo_del_lado:		; El dibujo de los lados, en los dos tercios
	push de			;b8e0
	ld a,(0e139h)		;b8e1   ; en el tercio de arriba
	call dibujo_en_tercio		;b8e4
	pop de			;b8e7
	ld a,(0e13ah)		;b8e8   ; y en el de abajo
dibujo_en_tercio:		; En uno, si no lo tenia
	ld b,000h		;b8eb
	ld c,a			;b8ed
	ld hl,0e0fdh		;b8ee   ; lo que hay cargado en cada tercio y lado
	bit 7,d		;b8f1   ; 80 en adelante, el otro lado
	jr z,L_B8F6		;b8f3
	inc c			;b8f5
L_B8F6:
	add hl,bc			;b8f6
	ld c,a			;b8f7
	ld a,e			;b8f8   ; ya esta
	cp (hl)			;b8f9
	ld (hl),a			;b8fa   ; apunta el que va a tener
	ret z			;b8fb
	ld hl,08834h		;b8fc   ; ocho dibujos de lados
	ld e,d			;b8ff
	ld d,c			;b900
	and 020h		;b901   ; izquierdo o derecho
	ld c,a			;b903
	ld a,(0e02eh)		;b904   ; y la altura
	add a,c			;b907
	ld c,a			;b908   ; mas la altura
	add hl,bc			;b909
	ex de,hl			;b90a
	call descomprime		;b90b   ; 32 bytes
	ret			;b90e
suma_a_dibujos:		; Copia sumando C a los caracteres de dibujo
	ld a,(hl)			;b90f
	cp 00ah		;b910   ; de 0 a 9 no son dibujos de lado
	jr c,L_B919		;b912
	cp 0f0h		;b914   ; ni de F0 en adelante
	jr nc,L_B919		;b916   ; a F0 y mas, tampoco
	add a,c			;b918   ; a los demas se les suma
L_B919:
	ld (de),a			;b919
	inc hl			;b91a
	inc de			;b91b
	djnz suma_a_dibujos		;b91c
	ret			;b91e

; ----------------------------------------------------------------------
; DATOS col_rampa: Colores de la rampa
;   0xb91f..0xb924  (5 bytes)
DATA_col_rampa:
	defb 097h,067h,097h,063h,0ffh	; b91f

; ----------------------------------------------------------------------
; DATOS resto_B924: Ocho bytes detras del fin de la lista
;   0xb924..0xb92c  (8 bytes)
DATA_resto_B924:
	defb 003h,001h,000h,000h,000h,000h,000h,000h	; b924  ........

; ======================================================================
; CODIGO 0xb92c..0xb95a  (46 bytes)
; ======================================================================


pared_a_la_izquierda:		; Acarreo si hay pared a la izquierda de la celda A
	push de			;b92c
	ld d,a			;b92d
	dec a			;b92e   ; la columna anterior, sin salir de la fila
	and 007h		;b92f
	ld e,a			;b931
	ld a,d			;b932   ; de 0 a 7
	and 0f8h		;b933
	or e			;b935   ; la misma fila
	pop de			;b936
pared_a_la_derecha:		; Acarreo si hay pared a la derecha de la celda A
	push hl			;b937
	push bc			;b938
	push de			;b939
	ld b,a			;b93a
	rrca			;b93b   ; la fila
	rrca			;b93c
	rrca			;b93d
	and 01fh		;b93e
	ld hl,09b5ch		;b940
	ld d,000h		;b943
	ld e,a			;b945   ; un byte por fila del plano
	add hl,de			;b946
	ld c,(hl)			;b947
	ld hl,0b95ah		;b948
	ld a,b			;b94b
	and 007h		;b94c   ; un bit por columna
	ld e,a			;b94e
	add hl,de			;b94f   ; la mascara
	ld a,(hl)			;b950
	and c			;b951   ; cero: sin pared
	pop de			;b952
	pop bc			;b953
	pop hl			;b954   ; pasa
	ret z			;b955
	scf			;b956   ; con pared, acarreo
	ld a,0ffh		;b957
	ret			;b959

; ----------------------------------------------------------------------
; DATOS bits: Un bit por columna
;   0xb95a..0xb962  (8 bytes)
DATA_bits:
	defb 080h,040h,020h,010h,008h,004h,002h,001h	; b95a  .@ .....

; ======================================================================
; CODIGO 0xb962..0xb9d6  (116 bytes)
; ======================================================================


pinta_filas:		; Salta C filas y pinta B
	push hl			;b962
	push bc			;b963
	ld a,c			;b964
	or a			;b965   ; empieza por la primera
	jr z,L_B96E		;b966
L_B968:
	call salta_fila		;b968   ; las que ya no se ven
	dec c			;b96b
	jr nz,L_B968		;b96c
L_B96E:
	ld a,(0e02eh)		;b96e   ; la altura, encima de cada caracter
	ld c,a			;b971
	call descomprime_b_listas		;b972   ; las que se ven
	pop bc			;b975
	pop hl			;b976
	ret			;b977
celda_entera:		; Techo entero
	call sitio_de_la_celda		;b978
	push hl			;b97b
	ld hl,09255h		;b97c   ; con la fila de arriba a medias
	ld a,(0e02eh)		;b97f   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;b982
	jr nz,L_B988		;b983
	ld hl,09295h		;b985   ; o entera
L_B988:
	ld (0e13bh),hl		;b988   ; la primera fila de la celda
	ld hl,092a4h		;b98b   ; el suelo de tierra
	ld a,(0e038h)		;b98e   ; la celda que se pinta
	and 0f8h		;b991   ; la fila de la superficie?
	cp 018h		;b993
	jr nz,L_B99D		;b995
	call celda_en_superficie		;b997   ; sus caracteres
	ld hl,092b6h		;b99a   ; con hierba
L_B99D:
	ld (0e13dh),hl		;b99d   ; el suelo de la celda
	ld a,l			;b9a0
	add a,00fh		;b9a1   ; la fila de debajo, 15 bytes mas alla
	ld l,a			;b9a3
	jr nc,L_B9A7		;b9a4
	inc h			;b9a6
L_B9A7:
	ld (0e13fh),hl		;b9a7   ; la fila de debajo del suelo
	ld hl,09281h		;b9aa   ; si viene una escalera de arriba
	ld a,(0e037h)		;b9ad   ; el tipo de la celda de encima
	and 006h		;b9b0   ; tipo 2 o 3 encima
	cp 002h		;b9b2
	jr nz,L_B9B9		;b9b4
	ld (0e13dh),hl		;b9b6   ; el suelo de la celda
L_B9B9:
	pop hl			;b9b9
	call lados		;b9ba   ; los lados
	call pinta_filas		;b9bd   ; y las filas
	exx			;b9c0
	ret			;b9c1
celda_en_superficie:		; La fila de la superficie lleva otros caracteres
	push de			;b9c2
	ld hl,(0e04eh)		;b9c3   ; una fila mas abajo
	ld de,00020h		;b9c6   ; 32 caracteres
	add hl,de			;b9c9
	ld a,h			;b9ca   ; a que tercio cae
	and 001h		;b9cb   ; el primer tercio o el segundo
	add a,007h		;b9cd
	and 008h		;b9cf
	call fila_de_superficie		;b9d1   ; a los dos tercios que tocan
	pop de			;b9d4
	ret			;b9d5

; ----------------------------------------------------------------------
; DATOS tabla_superficie: Dibujos y colores de la superficie, por alturas
;   0xb9d6..0xb9e6  (16 bytes)
DATA_tabla_superficie:
	defw 086d8h,08747h,087b4h,0881fh	; b9d6
	defw 08982h,089ceh,08a18h,08a62h	; b9de

; ======================================================================
; CODIGO 0xb9e6..0xbaf8  (274 bytes)
; ======================================================================


celda_con_agujero:		; Techo con agujero
	call sitio_de_la_celda		;b9e6
	push hl			;b9e9
	call escalera_de_arriba		;b9ea
	ld hl,092f9h		;b9ed   ; la primera fila, a medias
	ld a,(0e02eh)		;b9f0   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;b9f3
	jr nz,L_B9F9		;b9f4
	ld hl,09295h		;b9f6   ; o entera
L_B9F9:
	ld (0e13bh),hl		;b9f9   ; la primera fila de la celda
	ld hl,09325h		;b9fc   ; el agujero en la tierra
	ld a,(0e038h)		;b9ff   ; la celda que se pinta
	and 0f8h		;ba02   ; en la superficie?
	cp 018h		;ba04
	jr nz,L_BA0E		;ba06
	call celda_en_superficie		;ba08
	ld hl,09340h		;ba0b   ; el agujero en la hierba
L_BA0E:
	ld (0e13dh),hl		;ba0e   ; el suelo de la celda
	ld a,l			;ba11
	add a,014h		;ba12   ; la fila de debajo, 20 mas alla
	ld l,a			;ba14
	ld a,h			;ba15   ; pasa de pagina
	adc a,000h		;ba16
	ld h,a			;ba18
	ld (0e13fh),hl		;ba19   ; la fila de debajo del suelo
	pop hl			;ba1c
	call lados		;ba1d   ; los lados
	call pinta_filas		;ba20   ; y las filas
	exx			;ba23
	ret			;ba24
celda_con_escalera:		; Techo con agujero y escalera
	call sitio_de_la_celda		;ba25
	push hl			;ba28
	call escalera_de_arriba		;ba29
	ld hl,093cfh		;ba2c   ; con escalera, a medias
	ld a,(0e02eh)		;ba2f   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;ba32
	jr nz,L_BA38		;ba33
	ld hl,093fbh		;ba35   ; o entera
L_BA38:
	ld (0e13bh),hl		;ba38   ; la primera fila de la celda
	ld hl,09325h		;ba3b   ; el agujero en la tierra
	ld a,(0e038h)		;ba3e   ; la celda que se pinta
	and 0f8h		;ba41
	cp 018h		;ba43
	jr nz,L_BA4D		;ba45
	call celda_en_superficie		;ba47
	ld hl,09340h		;ba4a   ; el agujero en la hierba
L_BA4D:
	ld (0e13dh),hl		;ba4d   ; el suelo de la celda
	ld a,l			;ba50
	add a,014h		;ba51   ; la fila de debajo, 20 mas alla
	ld l,a			;ba53
	ld a,h			;ba54   ; pasa de pagina
	adc a,000h		;ba55
	ld h,a			;ba57
	ld (0e13fh),hl		;ba58   ; la fila de debajo del suelo
	pop hl			;ba5b
	push hl			;ba5c
	call lados		;ba5d   ; los lados
	call pinta_filas		;ba60   ; y las filas
	pop hl			;ba63
	call escalera_debajo		;ba64   ; y si hace falta, la escalera de debajo
	exx			;ba67
	ret			;ba68
escalera_debajo:		; Los caracteres de la escalera, si no estan
	ld a,(0e038h)		;ba69   ; la celda que se pinta
	and 0f8h		;ba6c
	cp 018h		;ba6e   ; la superficie lleva los suyos
	ret z			;ba70
	ld a,h			;ba71
	and 003h		;ba72   ; el tercio
	add a,a			;ba74   ; el tercio
	add a,a			;ba75
	add a,a			;ba76
	ld b,a			;ba77
	ld a,(0e02fh)		;ba78   ; y la altura
	add a,b			;ba7b
	add a,020h		;ba7c
	ld h,a			;ba7e
	ld l,0f0h		;ba7f   ; los colores de la escalera
	call lee_vram		;ba81
	cp 060h		;ba84   ; 60: ya estan
	ld a,b			;ba86
	jp nz,escalera_en_a		;ba87   ; si no estan, se cargan
	ret			;ba8a
celda_tres_huecos:		; Techo con tres huecos y escalera
	call sitio_de_la_celda		;ba8b
	push hl			;ba8e
	call escalera_de_arriba		;ba8f
	ld hl,09461h		;ba92   ; los tres huecos, a medias
	ld a,(0e02eh)		;ba95   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;ba98
	jr nz,L_BA9E		;ba99
	ld hl,093fbh		;ba9b   ; o entera
L_BA9E:
	ld (0e13bh),hl		;ba9e   ; la primera fila de la celda
	pop hl			;baa1
	call lados		;baa2   ; los lados
	call pinta_filas		;baa5   ; y las filas
	exx			;baa8
	ret			;baa9
celda_de_agua:		; Agua, y la salida de abajo
	call sitio_de_la_celda		;baaa
	push hl			;baad
	push de			;baae
	push bc			;baaf
	cp 0f7h		;bab0   ; la celda de la salida?
	ld hl,096beh		;bab2   ; agua sin escalera
	jr nz,L_BABA		;bab5
	ld hl,096c1h		;bab7   ; o con ella
L_BABA:
	ld (0e13dh),hl		;baba   ; cambia el fondo de la fila
	call olas		;babd
	pop bc			;bac0
	pop de			;bac1
	ld a,(0e038h)		;bac2   ; la celda que se pinta
	cp 02ch		;bac5   ; debajo de la catarata
	jr nz,L_BAD5		;bac7
	ld hl,00909h		;bac9   ; un trozo sin olas
	ld (0e195h),hl		;bacc   ; dos caracteres del agua
	ld (0e1b7h),hl		;bacf   ; dos caracteres de la segunda fila
	ld de,09863h		;bad2   ; y estas filas
L_BAD5:
	pop hl			;bad5
	call lados		;bad6   ; los lados
	call pinta_filas		;bad9   ; y las filas
	exx			;badc
	ret			;badd
celda_de_catarata:		; El agua que cae
	call sitio_de_la_celda		;bade
	push hl			;bae1
	push de			;bae2
	push bc			;bae3
	ld hl,0e193h		;bae4   ; la fila de olas se hace en la RAM
	ld de,0baf8h		;bae7   ; agua cayendo
	call una_lista_a_ram		;baea
	pop bc			;baed
	pop de			;baee
	pop hl			;baef
	call lados		;baf0   ; los lados
	call pinta_filas		;baf3   ; y las filas
	exx			;baf6
	ret			;baf7

; ----------------------------------------------------------------------
; DATOS fila_de_catarata: La fila de agua que cae
;   0xbaf8..0xbb04  (12 bytes)
DATA_fila_de_catarata:
	defb 000h,01fh,09fh,009h,001h,0fdh,01fh,09fh,009h,000h,0fdh,0ffh	; baf8  ............

; ======================================================================
; CODIGO 0xbb04..0xbbbc  (184 bytes)
; ======================================================================


celda_orilla_izquierda:		; Agua con tierra a la izquierda
	call sitio_de_la_celda		;bb04
	push hl			;bb07
	push de			;bb08
	push bc			;bb09
	call olas		;bb0a   ; las olas de este cuadro
	ld hl,0e194h		;bb0d   ; la tierra, al principio de las olas
	ld de,0bbbch		;bb10
	call una_lista_a_ram		;bb13   ; seis en blanco
	ld hl,0e1b6h		;bb16   ; y en la segunda fila
	call una_lista_a_ram		;bb19   ; y seis de tierra
	pop bc			;bb1c
	pop de			;bb1d
	ld hl,098fdh		;bb1e   ; a medias
	ld a,(0e02eh)		;bb21   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;bb24
	jr nz,L_BB2A		;bb25
	ld hl,0990ah		;bb27   ; o entera
L_BB2A:
	ld (0e13bh),hl		;bb2a   ; la primera fila de la celda
	xor a			;bb2d   ; los dos sprites, a la izquierda del todo
	ld (0e0edh),a		;bb2e   ; su X
	ld a,020h		;bb31
	ld (0e0f1h),a		;bb33   ; su X
	pop hl			;bb36
	call sprites_de_orilla		;bb37   ; donde caen los sprites
	call lados		;bb3a   ; los lados
	call pinta_filas		;bb3d   ; y las filas
	exx			;bb40
	ret			;bb41
sprites_de_orilla:		; Los dos sprites de la orilla
	push bc			;bb42
	ld a,h			;bb43   ; el tercio y la fila
	and 003h		;bb44
	or l			;bb46   ; de direccion de nombres a puntos
	rrca			;bb47
	rrca			;bb48
	ld c,a			;bb49
	ld a,(0e02eh)		;bb4a   ; cuartos de caracter bajados: 00, 40, 80 o C0
	rlca			;bb4d
	rlca			;bb4e
	rlca			;bb4f
	or c			;bb50
	add a,00dh		;bb51   ; 13 mas abajo
	ld b,a			;bb53
	ld a,c			;bb54
	cp 010h		;bb55   ; la primera celda de la pantalla
	ld a,b			;bb57
	jr nz,L_BB63		;bb58
	ld a,(0e039h)		;bb5a   ; lo que ya se ha ido
	sub 007h		;bb5d
	add a,a			;bb5f
	add a,a			;bb60
	add a,a			;bb61   ; ocho puntos por fila
	add a,b			;bb62
L_BB63:
	ld (0e0ech),a		;bb63   ; los dos, a la misma altura
	ld (0e0f0h),a		;bb66   ; la Y del otro trozo de orilla
	ld a,007h		;bb69   ; azul claro, como el agua
	ld (0e0efh),a		;bb6b   ; su color
	ld (0e0f3h),a		;bb6e   ; su color
	ld a,090h		;bb71   ; la rampa de la orilla
	ld (0e0eeh),a		;bb73   ; su dibujo
	ld a,094h		;bb76
	ld (0e0f2h),a		;bb78   ; su dibujo
	pop bc			;bb7b
	ret			;bb7c
celda_orilla_derecha:		; Agua con tierra a la derecha
	call sitio_de_la_celda		;bb7d
	push hl			;bb80
	push de			;bb81
	push bc			;bb82
	call olas		;bb83   ; las olas de este cuadro
	ld hl,0e1aeh		;bb86   ; la tierra, al final de las olas
	ld de,0bbbch		;bb89
	call una_lista_a_ram		;bb8c   ; seis en blanco
	ld hl,0e1d0h		;bb8f
	call una_lista_a_ram		;bb92   ; y seis de tierra
	pop bc			;bb95
	pop de			;bb96
	ld hl,098e7h		;bb97   ; a medias
	ld a,(0e02eh)		;bb9a   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;bb9d
	jr nz,L_BBA3		;bb9e
	ld hl,098f4h		;bba0   ; o entera
L_BBA3:
	ld (0e13bh),hl		;bba3   ; los dos sprites, a la derecha del todo
	ld a,0d0h		;bba6
	ld (0e0edh),a		;bba8   ; su X
	ld a,0f0h		;bbab
	ld (0e0f1h),a		;bbad   ; su X
	pop hl			;bbb0
	call sprites_de_orilla		;bbb1   ; donde caen los sprites
	call lados		;bbb4   ; los lados
	call pinta_filas		;bbb7   ; y las filas
	exx			;bbba
	ret			;bbbb

; ----------------------------------------------------------------------
; DATOS fila_de_orilla: Los caracteres de la orilla
;   0xbbbc..0xbbc7  (11 bytes)
DATA_fila_de_orilla:
	defb 085h,000h,0ffh,005h,02ch,02dh,01ch,01ch,026h,027h,0ffh	; bbbc  ....,-..&'.

; ======================================================================
; CODIGO 0xbbc7..0xbdd9  (530 bytes)
; ======================================================================


celda_abierta:		; Sin techo: el pozo
	call sitio_de_la_celda		;bbc7
	cp 025h		;bbca   ; el pozo junto a la catarata
	push hl			;bbcc
	ld hl,096beh		;bbcd   ; vacio
	jr nz,L_BBD5		;bbd0
	ld hl,096c1h		;bbd2   ; con su fondo
L_BBD5:
	ld (0e13dh),hl		;bbd5   ; el suelo de la celda
	pop hl			;bbd8
	call lados		;bbd9   ; los lados
	call pinta_filas		;bbdc   ; y las filas
	exx			;bbdf
	ret			;bbe0
celda_bajo_agua:		; Tierra debajo del agua
	call sitio_de_la_celda		;bbe1
	push hl			;bbe4
	call lados		;bbe5   ; los lados
	call pinta_filas		;bbe8   ; y las filas
	pop hl			;bbeb
	push hl			;bbec
	call escalera_debajo		;bbed   ; la escalera, si no esta
	pop hl			;bbf0
	ld a,06ah		;bbf1   ; rojo oscuro sobre amarillo: tierra
	call color_de_tierra		;bbf3
	exx			;bbf6
	ret			;bbf7
celda_maciza:		; Tierra maciza
	call sitio_de_la_celda		;bbf8
	push hl			;bbfb
	call lados		;bbfc   ; los lados
	call pinta_filas		;bbff   ; y las filas
	pop hl			;bc02
	push hl			;bc03
	call escalera_debajo		;bc04   ; la escalera, si no esta
	pop hl			;bc07
	ld a,067h		;bc08   ; rojo oscuro sobre azul claro
	call color_de_tierra		;bc0a
	exx			;bc0d
	ret			;bc0e
color_de_tierra:		; El color de la tierra
	push af			;bc0f
	ld de,00020h		;bc10   ; una fila mas abajo
	add hl,de			;bc13
	ld a,h			;bc14
	and 003h		;bc15   ; en el ultimo tercio, no
	cp 003h		;bc17   ; no hay cuarto tercio
	jr z,L_BC27		;bc19
	call tercio_de_la_celda		;bc1b   ; la pagina de colores
	ld l,0d8h		;bc1e   ; el caracter 1B
	ld de,00008h		;bc20
	pop af			;bc23
	jp llena_vram		;bc24
L_BC27:
	pop af			;bc27
	ret			;bc28
celda_con_repisa:		; Techo con repisa a un lado
	call sitio_de_la_celda		;bc29
	sub 008h		;bc2c
	call pared_a_la_derecha		;bc2e   ; hay pared en el piso de encima?
	push hl			;bc31
	ld hl,094beh		;bc32   ; la repisa a la izquierda
	jr nc,L_BC3D		;bc35
	ld de,094eah		;bc37   ; las filas de la repisa a la derecha
	ld hl,094d4h		;bc3a
L_BC3D:
	ld a,(0e02eh)		;bc3d   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;bc40   ; a medias
	jr nz,L_BC4A		;bc41
	ld a,l			;bc43
	add a,00dh		;bc44   ; o entera, 13 bytes mas alla
	ld l,a			;bc46   ; pasa de pagina
	jr nc,L_BC4A		;bc47
	inc h			;bc49
L_BC4A:
	ld (0e13bh),hl		;bc4a   ; la primera fila de la celda
	pop hl			;bc4d
	call lados		;bc4e   ; los lados
	call pinta_filas		;bc51   ; y las filas
	exx			;bc54
	ret			;bc55
celda_sin_techo:		; Selva, cielo o el chorro
	call sitio_de_la_celda		;bc56
	ld a,(0e038h)		;bc59   ; la celda que se pinta
	cp 010h		;bc5c   ; la primera fila del plano
	jr c,L_BC97		;bc5e   ; la copa de los arboles
	cp 018h		;bc60   ; mas abajo de la superficie: el pozo
	jr nc,L_BC9C		;bc62
	push hl			;bc64
	and 007h		;bc65   ; la columna
	ld de,096c5h		;bc67   ; dos troncos separados
	jr z,L_BC7A		;bc6a
	cp 007h		;bc6c   ; en la 0 y la 7
	jr z,L_BC7A		;bc6e
	ld de,095c6h		;bc70   ; en las impares
	and 001h		;bc73   ; cuatro troncos juntos
	jr nz,L_BC7A		;bc75
	ld de,096c5h		;bc77
L_BC7A:
	ld hl,0001bh		;bc7a   ; la primera fila, a medias
	ld a,(0e02eh)		;bc7d   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;bc80
	jr nz,L_BC85		;bc81
	ld l,000h		;bc83   ; o entera
L_BC85:
	add hl,de			;bc85
	ld (0e13bh),hl		;bc86   ; la primera fila de la celda
	ld hl,0003dh		;bc89   ; el resto, 3D bytes mas alla
	add hl,de			;bc8c
	ex de,hl			;bc8d
	pop hl			;bc8e
	call lados		;bc8f   ; los lados
L_BC92:
	call pinta_filas		;bc92   ; y las filas
	exx			;bc95
	ret			;bc96
L_BC97:
	ld de,095b1h		;bc97
	jr L_BC92		;bc9a
L_BC9C:
	push bc			;bc9c
	push hl			;bc9d
	push de			;bc9e
	ld a,c			;bc9f   ; filas que ya no se ven
	add a,a			;bca0   ; ocho puntos por fila
	add a,a			;bca1
	add a,a			;bca2
	ld b,a			;bca3   ; la fila, en puntos
	ld a,h			;bca4   ; de direccion de nombres a puntos
	and 003h		;bca5
	or l			;bca7
	rrca			;bca8
	rrca			;bca9
	ld c,a			;bcaa
	ld a,(0e02fh)		;bcab   ; lo mismo en puntos: 0, 2, 4 o 6
	or c			;bcae
	sub b			;bcaf   ; lo que se ha ido por arriba
	add a,008h		;bcb0
	ld (0e0f4h),a		;bcb2   ; el chorro, arriba
	add a,008h		;bcb5
	ld (0e0f8h),a		;bcb7   ; el chorro, abajo
	add a,008h		;bcba
	ld (0e0ech),a		;bcbc   ; la espuma, a la izquierda
	add a,01eh		;bcbf   ; 1E mas abajo
	ld (0e0f0h),a		;bcc1   ; la Y del otro trozo de orilla
	ld a,007h		;bcc4   ; azul claro
	ld (0e0f7h),a		;bcc6   ; su color
	ld (0e0fbh),a		;bcc9   ; su color
	ld a,008h		;bccc   ; en X = 8
	ld (0e0edh),a		;bcce   ; su X
	ld (0e0f9h),a		;bcd1   ; su X
	ld (0e0f1h),a		;bcd4   ; su X
	ld a,0e4h		;bcd7
	ld (0e0f6h),a		;bcd9   ; su dibujo
	ld a,0e8h		;bcdc
	ld (0e0fah),a		;bcde   ; su dibujo
	ld a,0f0h		;bce1
	ld (0e0eeh),a		;bce3   ; su dibujo
	ld a,00fh		;bce6   ; la espuma, blanca
	ld (0e0efh),a		;bce8   ; su color
	ld (0e0f3h),a		;bceb   ; su color
	ld a,0ech		;bcee
	ld (0e0f2h),a		;bcf0   ; su dibujo
	ld a,(0e032h)		;bcf3   ; cuadros de juego
	and 002h		;bcf6   ; cambia cada dos cuadros
	ld e,a			;bcf8
	ld d,000h		;bcf9
	ld hl,08518h		;bcfb   ; los dos dibujos de la espuma
	add hl,de			;bcfe   ; cuatro bytes, dos dibujos
	ld e,(hl)			;bcff
	inc hl			;bd00
	ld d,(hl)			;bd01
	ld hl,03f60h		;bd02   ; el dibujo EC
	call descomprime		;bd05   ; la espuma
	ld de,0849ah		;bd08   ; y el del chorro
	call carga_dibujo		;bd0b   ; el chorro
	pop de			;bd0e
	pop hl			;bd0f
	pop bc			;bd10
	jp L_BC92		;bd11
escalera_de_arriba:		; Si la escalera sigue en la fila de arriba
	ld hl,0935bh		;bd14   ; sin escalera
	ld a,(0e02eh)		;bd17   ; cuartos de caracter bajados: 00, 40, 80 o C0
	or a			;bd1a   ; en la altura 0 no asoma
	jr z,L_BD29		;bd1b
	ld a,(0e037h)		;bd1d   ; el tipo de la celda de encima
	and 006h		;bd20
	cp 002h		;bd22   ; tipo 2 o 3 encima: su escalera baja hasta aqui
	jr nz,L_BD29		;bd24
	ld hl,0935eh		;bd26
L_BD29:
	ld (0e141h),hl		;bd29   ; la escalera de la primera fila
	ret			;bd2c
olas:		; Las dos filas de olas y sus colores
	ld a,(0e03eh)		;bd2d   ; el dibujo de las olas, de 0 a 10
	ld e,a			;bd30
	ld a,(0e063h)		;bd31   ; lo que queda de la parada al morir
	or a			;bd34   ; parado al morir, el agua tambien
	jr nz,L_BD54		;bd35
	ld a,(0e032h)		;bd37   ; cuadros de juego
	and 003h		;bd3a   ; cada cuatro cuadros
	jr nz,L_BD54		;bd3c
	ld a,(0e03dh)		;bd3e   ; el sentido de las olas
	add a,e			;bd41
	ld (0e03eh),a		;bd42   ; el dibujo de las olas, de 0 a 10
	ld e,a			;bd45
	ld d,002h		;bd46   ; en 0, hacia delante
	jr z,L_BD50		;bd48
	cp 00ah		;bd4a   ; en 10, hacia atras
	jr nz,L_BD54		;bd4c
	ld d,0feh		;bd4e
L_BD50:
	ld a,d			;bd50
	ld (0e03dh),a		;bd51   ; el sentido de las olas
L_BD54:
	ld hl,0999eh		;bd54   ; el dibujo que toca
	ld d,000h		;bd57   ; dos bytes por dibujo
	add hl,de			;bd59
	ld e,(hl)			;bd5a   ; DE = el dibujo
	inc hl			;bd5b
	ld d,(hl)			;bd5c
	ld hl,0e193h		;bd5d
	ld a,01fh		;bd60   ; 32 caracteres
	ld (hl),a			;bd62
	inc hl			;bd63
	ld (0e1b5h),a		;bd64   ; cuantos caracteres
	push de			;bd67
	call una_lista_a_ram		;bd68   ; la fila de arriba
	ld a,(0e02eh)		;bd6b   ; con la altura 0
	pop de			;bd6e   ; otra vez el mismo
	inc hl			;bd6f
	inc hl			;bd70
	ld bc,00110h		;bd71   ; en las otras, los caracteres de 10 en adelante
	or a			;bd74
	jr nz,L_BD7B		;bd75
	ld de,098e4h		;bd77   ; la segunda fila, tierra
	ld c,a			;bd7a
L_BD7B:
	call una_lista_a_ram_con_c		;bd7b   ; y la de abajo
	ld a,0fdh		;bd7e   ; FD: fin de la fila
	ld (hl),a			;bd80
	ld (0e1b4h),a		;bd81   ; el fin de la fila de olas
	ld hl,(0e04eh)		;bd84   ; donde empieza la celda en la tabla de nombres
	ld de,00040h		;bd87   ; dos filas mas abajo
	add hl,de			;bd8a   ; el tercio
	ld a,h			;bd8b
	and 003h		;bd8c
	cp 003h		;bd8e   ; el ultimo tercio se queda en el de en medio
	jr nz,L_BD93		;bd90
	dec a			;bd92
L_BD93:
	add a,a			;bd93   ; ocho paginas por tercio
	add a,a			;bd94
	add a,a			;bd95
	ld b,a			;bd96
	add a,020h		;bd97   ; los colores de la escalera
	ld h,a			;bd99
	ld l,0f0h		;bd9a
	call lee_vram		;bd9c   ; lee el color
	cp 060h		;bd9f   ; 60: ya estan
	ld a,b			;bda1
	call nz,escalera_en_a		;bda2
	ld hl,(0e04eh)		;bda5   ; donde empieza la celda en la tabla de nombres
	call tercio_de_la_celda		;bda8
	inc h			;bdab   ; una pagina mas alla: el agua
	ld l,000h		;bdac
	call lee_vram		;bdae
	cp 070h		;bdb1   ; 70: ya es agua
	ret z			;bdb3
	push hl			;bdb4
	ld de,00028h		;bdb5   ; cinco caracteres
	push de			;bdb8
	ld a,070h		;bdb9   ; azul claro sobre transparente
	call llena_vram		;bdbb   ; los cinco
	pop de			;bdbe
	pop hl			;bdbf
	push hl			;bdc0
	push de			;bdc1
	ld a,070h		;bdc2   ; y su pareja
	set 7,l		;bdc4
	call llena_vram		;bdc6   ; y su pareja
	pop bc			;bdc9
	pop hl			;bdca
	ld a,h			;bdcb   ; los dibujos, sin el bit de color
	and 00fh		;bdcc
	ld h,a			;bdce
	and 007h		;bdcf   ; de los que hay en el ultimo tercio
	or 010h		;bdd1
	ld d,a			;bdd3
	ld e,l			;bdd4   ; el mismo caracter
	call copia_doble_bc		;bdd5   ; los dibujos del agua
	ret			;bdd8

; ----------------------------------------------------------------------
; DATOS resto_BDD9: ld hl,(E04E): otra entrada, que no llama nadie
;   0xbdd9..0xbddc  (3 bytes)
DATA_resto_BDD9:
	defb 02ah,04eh,0e0h	; bdd9

; ======================================================================
; CODIGO 0xbddc..0xbe1d  (65 bytes)
; ======================================================================


tercio_de_la_celda:		; H = la pagina de los colores del tercio donde cae HL
	ld a,(0e02fh)		;bddc   ; lo mismo en puntos: 0, 2, 4 o 6
	ld b,a			;bddf
	ld a,h			;bde0
	and 003h		;bde1   ; el tercio, en paginas
	add a,a			;bde3   ; ocho paginas por tercio
	add a,a			;bde4
	add a,a			;bde5
	or b			;bde6   ; y la altura
	add a,020h		;bde7   ; la tabla de colores
	ld h,a			;bde9
	ret			;bdea
prepara_vdp:		; SCREEN 2 a cero y los demas registros
	call apaga_pantalla		;bdeb   ; apagada, para escribir sin prisas
	ld hl,00000h		;bdee   ; los 16 KB
	ld de,04000h		;bdf1
	ld a,000h		;bdf4   ; a cero
	call llena_vram		;bdf6
	call registros_2_a_7		;bdf9   ; y a preparar lo demas
apaga_pantalla:		; R#1 = 82, R#0 = 02, y silencio
	ld bc,00182h		;bdfc   ; registro 1 = 82: apagada, sin interrupcion
	call pon_registro		;bdff
	ld bc,00002h		;be02   ; registro 0 = 02: caracteres con color propio
	call pon_registro		;be05
	jp silencio		;be08
registros_2_a_7:		; Los registros del 2 al 7
	ld de,0be1dh		;be0b
	ld b,002h		;be0e   ; desde el registro 2
L_BE10:
	ld a,(de)			;be10   ; la tabla de registros
	inc de			;be11
	ld c,a			;be12
	call pon_registro		;be13
	inc b			;be16
	ld a,b			;be17   ; hasta el 7
	cp 008h		;be18
	jr nz,L_BE10		;be1a   ; los seis
	ret			;be1c

; ----------------------------------------------------------------------
; DATOS registros: Los valores de los registros 2 a 7: nombres en 1800,
;   colores en 2000, patrones en 0000, sprites en 1B00 y 3800, borde
;   transparente
;   0xbe1d..0xbe23  (6 bytes)
DATA_registros:
	defb 006h,0ffh,003h,036h,007h,000h	; be1d

; ======================================================================
; CODIGO 0xbe23..0xbfe4  (449 bytes)
; ======================================================================


vram_a_ram:		; BC bytes de la VRAM (DE) a la RAM (HL)
	ex de,hl			;be23   ; HL = la VRAM
	call apunta_lectura		;be24
	ex de,hl			;be27
L_BE28:
	in a,(098h)		;be28   ; un byte
	ld (hl),a			;be2a   ; a la RAM
	inc hl			;be2b
	inc de			;be2c
	dec bc			;be2d
	ld a,c			;be2e
	or b			;be2f   ; hasta BC = 0
	jr nz,L_BE28		;be30
	ret			;be32
ram_a_vram:		; BC bytes de la memoria (HL) a la VRAM (DE)
	ex de,hl			;be33   ; HL = la VRAM
	call apunta_vram		;be34   ; listo para escribir
	ex de,hl			;be37
L_BE38:
	ld a,(hl)			;be38   ; un byte
	out (098h),a		;be39   ; a la VRAM
	inc hl			;be3b
	inc de			;be3c
	dec bc			;be3d
	ld a,c			;be3e   ; hasta BC = 0
	or b			;be3f
	jr nz,L_BE38		;be40
	ret			;be42
letras_de_la_bios:		; Las 96 letras del ordenador, a la VRAM
	ld hl,01cbfh		;be43   ; 1BBF + 100: la letra del espacio en la BIOS
	ld de,00100h		;be46   ; a los caracteres 20 a 7F
	ld bc,00300h		;be49
	jr ram_a_vram		;be4c
llena_vram:		; DE bytes de la VRAM desde HL, con A
	call apunta_vram		;be4e   ; listo para escribir
	push bc			;be51
	ld b,e			;be52   ; el byte bajo de la cuenta
	dec b			;be53
	inc b			;be54   ; E = 0 son 256
	jr z,L_BE5C		;be55
L_BE57:
	out (098h),a		;be57
	inc hl			;be59
	djnz L_BE57		;be5a
L_BE5C:
	dec d			;be5c   ; otra tanda de 256
	jp p,L_BE57		;be5d
	pop bc			;be60
	ret			;be61
pinta_puntos:		; Los puntos en las dos tablas de nombres
	ld de,0e058h		;be62   ; la primera cifra
	ld hl,01828h		;be65   ; en la tabla de 1800
	push de			;be68
	call pinta_seis_cifras		;be69
	pop de			;be6c
	ld hl,01c28h		;be6d   ; y en la de 1C00
pinta_seis_cifras:		; Seis cifras en HL, sin ceros delante
	ld bc,00600h		;be70   ; seis cifras, C = 0 mientras sean ceros
L_BE73:
	ld a,(de)			;be73
	or a			;be74
	jr z,L_BE82		;be75   ; un cero
	ld c,a			;be77
L_BE78:
	add a,035h		;be78   ; los caracteres 35 a 3E son las cifras
L_BE7A:
	call pon_vram		;be7a   ; la pone
	inc hl			;be7d   ; la siguiente
	inc de			;be7e
	djnz L_BE73		;be7f
	ret			;be81
L_BE82:
	or c			;be82   ; ya ha salido alguna?
	jr nz,L_BE8C		;be83
	ld a,b			;be85
	cp 001h		;be86   ; la ultima se pinta siempre
	ld a,009h		;be88   ; las de delante, en blanco
	jr nz,L_BE7A		;be8a
L_BE8C:
	xor a			;be8c
	jr L_BE78		;be8d
suma_puntos:		; Suma C miles (dos cifras BCD)
	ld a,c			;be8f
	rlca			;be90   ; la cifra alta
	rlca			;be91
	rlca			;be92
	rlca			;be93   ; a la cifra baja
	and 00fh		;be94
	ld b,a			;be96
	ld a,c			;be97   ; la cifra baja
	and 00fh		;be98
	ld c,a			;be9a
	ld hl,0e05ah		;be9b   ; los miles
	call suma_cifra		;be9e   ; las unidades de millar
	ld c,b			;bea1   ; las decenas de millar, con lo que se lleve
	call suma_cifra		;bea2
	ld c,000h		;bea5
	call suma_cifra		;bea7   ; las centenas de millar
	call pinta_puntos		;beaa
	ret			;bead
suma_cifra:		; Suma C a una cifra
	ld a,c			;beae
	adc a,(hl)			;beaf   ; con lo que venga de la anterior
	daa			;beb0   ; en decimal
	ld c,a			;beb1
	and 00fh		;beb2
	ld (hl),a			;beb4   ; una cifra por byte
	ld a,c			;beb5
	add a,0f0h		;beb6   ; acarreo si pasa de 9
	dec hl			;beb8
	ret			;beb9
quita_puntos:		; Quita B centenas y C unidades; no baja de cero
	ld hl,0e05dh		;beba   ; desde las unidades
	or a			;bebd   ; sin nada que restar aun
	call quita_cifra_y_cero		;bebe   ; unidades y decenas
	ld c,b			;bec1   ; centenas y millares
	call quita_cifra_y_cero		;bec2
	ld c,000h		;bec5   ; y las dos ultimas
	call quita_cifra_y_cero		;bec7
	jr nc,pinta_puntos		;beca
	ld b,006h		;becc   ; menos que cero: las seis a cero
	inc hl			;bece
	call borra		;becf
	jr pinta_puntos		;bed2
quita_cifra_y_cero:		; Quita C, y lo que se lleve de la siguiente
	call quita_cifra		;bed4
	ld c,000h		;bed7   ; la cifra de al lado, solo lo que se lleve
quita_cifra:		; Quita C a una cifra
	ld a,(hl)			;bed9
	sbc a,c			;beda   ; con lo que se lleve la anterior
	daa			;bedb   ; en decimal
	ld c,a			;bedc
	and 00fh		;bedd
	ld (hl),a			;bedf   ; una cifra por byte
	ld a,c			;bee0
	add a,0f0h		;bee1   ; acarreo si baja de cero
	dec hl			;bee3
	ret			;bee4
L_BEE5:
	push hl			;bee5
	ex de,hl			;bee6
	ld e,(hl)			;bee7   ; el trozo de la RAM
	inc hl			;bee8
	ld d,(hl)			;bee9
	inc hl			;beea   ; cuantos bytes hay de repuesto
	ld a,(de)			;beeb   ; su primer byte
	cp 0fdh		;beec   ; FD: esta vacio
	ld a,(hl)			;beee
	inc hl			;beef   ; siguen los bytes de repuesto
	jr z,L_BEFA		;bef0
	add a,l			;bef2   ; si no, se saltan
	ld l,a			;bef3
	jr nc,L_BEF7		;bef4
	inc h			;bef6
L_BEF7:
	ex (sp),hl			;bef7   ; la vuelta, detras de ellos
	jr L_BF6D		;bef8
L_BEFA:
	ex de,hl			;befa
	pop hl			;befb
	jr L_BF11		;befc
descomprime:		; La lista de DE a la VRAM HL
	ld c,000h		;befe
descomprime_con_c:		; Lo mismo, con C encima de cada byte
	ld b,001h		;bf00
descomprime_b_listas:		; B listas seguidas. Codigos: 00-7F bytes tal cual, 80-F8 repite, F9 salta, FA trozo opcional, FB y FE llaman, FC adelanta, FD vuelve, FF fin
	xor a			;bf02
	ld (0e134h),a		;bf03   ; aun no hay llamadas
	ld (0e135h),sp		;bf06   ; la pila, para salir desde dentro de una llamada
	call apunta_vram		;bf0a   ; la VRAM, lista
	ld a,b			;bf0d
L_BF0E:
	ld (0e137h),a		;bf0e   ; listas que faltan
L_BF11:
	ld a,(de)			;bf11
	inc de			;bf12
	cp 0ffh		;bf13   ; fin de la lista
	jr z,L_BF51		;bf15
	cp 0fdh		;bf17   ; vuelve
	jr z,L_BF76		;bf19
	cp 0fch		;bf1b   ; adelanta
	jr z,L_BF83		;bf1d
	cp 0fbh		;bf1f   ; llama por puntero
	jr z,L_BF5C		;bf21
	cp 0fah		;bf23   ; trozo opcional
	jr z,L_BEE5		;bf25
	cp 0feh		;bf27   ; llama
	jr z,L_BF5C		;bf29
	cp 0f9h		;bf2b   ; salta
	jr z,L_BF8F		;bf2d
	bit 7,a		;bf2f   ; repite
	jr nz,L_BF43		;bf31
	inc a			;bf33   ; de 1 a 128 bytes tal cual
	ld b,a			;bf34   ; cuantos
	add a,l			;bf35   ; HL tambien adelanta, por si hay que recolocar
	ld l,a			;bf36
	jr nc,L_BF3A		;bf37
	inc h			;bf39
L_BF3A:
	ld a,(de)			;bf3a
	or c			;bf3b   ; con lo que haya que poner encima
	out (098h),a		;bf3c   ; el puerto adelanta solo
	inc de			;bf3e
	djnz L_BF3A		;bf3f
	jr L_BF11		;bf41
L_BF43:
	and 07fh		;bf43
	inc a			;bf45   ; las veces, menos una
	ld b,a			;bf46
	ld a,(de)			;bf47
	or c			;bf48   ; con lo que haya que poner encima
L_BF49:
	out (098h),a		;bf49   ; el mismo byte
	inc hl			;bf4b
	djnz L_BF49		;bf4c
	inc de			;bf4e
	jr L_BF11		;bf4f
L_BF51:
	ld a,(0e137h)		;bf51   ; listas que faltan
	dec a			;bf54   ; una lista menos
	jr nz,L_BF0E		;bf55   ; la que sigue empieza donde acaba esta
	ld sp,(0e135h)		;bf57   ; fuera, aunque haya llamadas a medias
	ret			;bf5b
L_BF5C:
	push hl			;bf5c   ; la vuelta, a la pila
	ex de,hl			;bf5d   ; DE = a donde se llama
	ld e,(hl)			;bf5e
	inc hl			;bf5f
	ld d,(hl)			;bf60
	inc hl			;bf61
	ex (sp),hl			;bf62   ; la vuelta, en la pila, y HL como estaba
	cp 0feh		;bf63   ; directa
	jr z,L_BF6D		;bf65
	push hl			;bf67   ; FB: otro paso, por el puntero
	ex de,hl			;bf68   ; el puntero
	ld e,(hl)			;bf69
	inc hl			;bf6a
	ld d,(hl)			;bf6b   ; y lo que hay en el
	pop hl			;bf6c
L_BF6D:
	ld a,(0e134h)		;bf6d   ; llamadas dentro de la lista
	inc a			;bf70   ; una llamada mas adentro
	ld (0e134h),a		;bf71   ; llamadas dentro de la lista
	jr L_BF11		;bf74
L_BF76:
	ld a,(0e134h)		;bf76   ; llamadas dentro de la lista
	or a			;bf79   ; fuera de toda llamada, tambien es el fin
	jr z,L_BF51		;bf7a
	dec a			;bf7c   ; una menos
	ld (0e134h),a		;bf7d   ; llamadas dentro de la lista
	pop de			;bf80   ; donde se quedo
	jr L_BF11		;bf81
L_BF83:
	ld a,(de)			;bf83
	add a,l			;bf84   ; tantos caracteres mas alla
	ld l,a			;bf85
	inc de			;bf86
	jr nc,L_BF8A		;bf87
	inc h			;bf89
L_BF8A:
	call apunta_vram		;bf8a   ; la VRAM, otra vez en su sitio
	jr L_BF11		;bf8d
L_BF8F:
	ex de,hl			;bf8f
	ld a,(hl)			;bf90   ; la direccion nueva
	inc hl			;bf91   ; DE = la direccion nueva
	ld h,(hl)			;bf92
	ld l,a			;bf93
	ex de,hl			;bf94
	jp L_BF11		;bf95
una_lista_a_ram:		; Una lista a la RAM HL
	ld b,001h		;bf98
listas_a_ram:		; B listas a la RAM HL
	ld c,000h		;bf9a
una_lista_a_ram_con_c:		; Una lista a la RAM, con C encima
	push bc			;bf9c
L_BF9D:
	ld a,(de)			;bf9d
	inc de			;bf9e
	cp 0ffh		;bf9f   ; FF: fin de la lista
	jr z,L_BFBF		;bfa1
	bit 7,a		;bfa3   ; repite
	jr nz,L_BFB2		;bfa5
	inc a			;bfa7   ; tal cual
	ld b,a			;bfa8
L_BFA9:
	ld a,(de)			;bfa9
	or c			;bfaa   ; con C encima
	ld (hl),a			;bfab   ; uno a uno
	inc hl			;bfac
	inc de			;bfad
	djnz L_BFA9		;bfae
	jr L_BF9D		;bfb0
L_BFB2:
	and 07fh		;bfb2
	inc a			;bfb4   ; las veces, menos una
	ld b,a			;bfb5
	ld a,(de)			;bfb6
	or c			;bfb7
L_BFB8:
	ld (hl),a			;bfb8   ; el mismo
	inc hl			;bfb9
	djnz L_BFB8		;bfba
	inc de			;bfbc
	jr L_BF9D		;bfbd
L_BFBF:
	pop bc			;bfbf
	djnz listas_a_ram		;bfc0   ; la lista que sigue
	ret			;bfc2
apunta_vram:		; La VRAM lista para escribir en HL
	di			;bfc3
	push af			;bfc4
	ld a,l			;bfc5
	out (099h),a		;bfc6   ; el byte bajo
	ld a,h			;bfc8
	or 040h		;bfc9   ; bit 6: para escribir
	out (099h),a		;bfcb
	pop af			;bfcd
	ei			;bfce
	ret			;bfcf
apunta_lectura:		; La VRAM lista para leer en HL; tambien pone un registro: H = 80 + n, L = valor
	di			;bfd0
	ld a,l			;bfd1
	out (099h),a		;bfd2   ; el byte bajo
	ld a,h			;bfd4
	out (099h),a		;bfd5   ; sin el bit 6: para leer
	ei			;bfd7
	ret			;bfd8
pon_registro:		; C al registro B del VDP
	di			;bfd9
	ld a,c			;bfda
	out (099h),a		;bfdb   ; el valor
	ld a,b			;bfdd
	or 080h		;bfde   ; bit 7: es un registro
	out (099h),a		;bfe0
	ei			;bfe2
	ret			;bfe3

; ----------------------------------------------------------------------
; DATOS relleno: Lo que sobra: catorce 88, dos 99 y doce ceros
;   0xbfe4..0xc000  (28 bytes)
DATA_relleno:
	defb 088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,088h,099h,099h	; bfe4  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bff4  ............
