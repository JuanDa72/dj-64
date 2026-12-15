; Algoritmo de Euclides (MCD) por modulo.
; Convencion fija: R0 = a, R1 = b.  Se repite  a,b <- b, (a mod b)
; hasta que b = 0. Entonces el MCD es a (siempre queda en R0).
inicio:   Cargar      R0, a
          Cargar      R1, b

bucle:    CmpInm      R1, 0          ; ¿b == 0?
          SaltarSiCero fin           ; si b == 0, terminamos: el MCD es a (R0)

          ; --- residuo = a mod b  =  a - (a / b) * b ---
          Copiar      R2, R0         ; R2 = a
          Div         R2, R1         ; R2 = a / b   (division entera)
          Mult        R2, R1         ; R2 = (a/b)*b
          Copiar      R3, R0         ; R3 = a   (copia fresca)
          Restar      R3, R2         ; R3 = a - (a/b)*b  = a mod b

          ; --- a <- b ;  b <- residuo ---
          Copiar      R0, R1         ; a = b
          Copiar      R1, R3         ; b = residuo
          Saltar      bucle

fin:      Almacenar   R0, resultado  ; el MCD siempre esta en R0
          Parar

.datos
a:          152
b:          489
resultado:  0
