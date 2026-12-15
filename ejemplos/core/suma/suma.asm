; Suma simple de dos variables: suma = a + b  (programa lineal, sin saltos)
          Cargar      R0, a       ; R0 = a
          Cargar      R1, b       ; R1 = b
          Sumar       R0, R1      ; R0 = R0 + R1
          Almacenar   R0, suma    ; suma = R0
          Parar

.datos
a:    7
b:    5
suma: 0
 