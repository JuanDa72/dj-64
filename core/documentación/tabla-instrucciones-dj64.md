# Tabla Maestra de Especificación de Instrucciones: Computador DJ-64

Este documento contiene la especificación completa y formal de las 41 instrucciones de la arquitectura **DJ-64**, detallando su codificación binaria, representación en hexadecimal, distribución de operandos y mapeo exacto de los **64 bits** de la palabra de instrucción.

---

## 1. Estructura General de la Palabra (64 Bits)

Toda instrucción en el computador **DJ-64** tiene una longitud fija de **64 bits**, numerados del **bit 63 (más significativo, extrema izquierda)** al **bit 0 (menos significativo, extrema derecha)**.

```
[ Bit 63 .............................................................. Bit 0 ]
```

### Clasificación por Selección de Familia (Bits 63..61)
Los primeros 3 bits de la palabra (bits 63, 62 y 61) definen el formato/familia de la instrucción:

| Selector Binario (63..61) | Formato | Descripción |
| :---: | :---: | :--- |
| `000` | **F1** | Instrucciones de control de sistema sin operandos. |
| `001` | **F2** | Operaciones entre un Registro General y una Dirección de Memoria RAM ($R, M$). |
| `010` | **F3** | Operaciones entre un Registro General y un Valor Inmediato ($R, V$). |
| `011` | **F4** | Saltos condicionales/incondicionales y llamadas a subrutina a una Dirección ($M$). |
| `100` | **F5** | Operaciones de ALU y transferencia entre dos Registros Generales ($R, R'$). |

---

## 2. Codificación Binaria de Registros (3 Bits)

La arquitectura dispone de **8 Registros Generales de 64 bits** ($R0$ a $R7$). Se codifican utilizando **3 bits**:

| Registro | Código Binario (3 bits) | Hexadecimal |
| :---: | :---: | :---: |
| **R0** | `000` | `0x0` |
| **R1** | `001` | `0x1` |
| **R2** | `010` | `0x2` |
| **R3** | `011` | `0x3` |
| **R4** | `100` | `0x4` |
| **R5** | `101` | `0x5` |
| **R6** | `110` | `0x6` |
| **R7** | `111` | `0x7` |

---

## 3. Resumen de Plantillas de Distribución de Bits por Formato

* **Formato F1 (Sin Operandos):**
  * `OpCode`: Bits 63..56 (8 bits)
  * `Relleno`: Bits 55..0 (56 bits de ceros `0`)

* **Formato F2 ($R, M$) y Formato F3 ($R, V$):**
  * `OpCode`: Bits 63..56 (8 bits)
  * `Relleno`: Bits 55..35 (21 bits de ceros `0`)
  * `Registro R`: Bits 34..32 (3 bits)
  * `Memoria M / Inmediato V`: Bits 31..0 (32 bits)

* **Formato F4 (Saltos $M$):**
  * `OpCode`: Bits 63..56 (8 bits)
  * `Relleno`: Bits 55..32 (24 bits de ceros `0`)
  * `Dirección M`: Bits 31..0 (32 bits)

* **Formato F5 (Entre Registros $R, R'$):**
  * `OpCode`: Bits 63..56 (8 bits)
  * `Relleno`: Bits 55..6 (50 bits de ceros `0`)
  * `Registro Destino R`: Bits 5..3 (3 bits)
  * `Registro Origen R'`: Bits 2..0 (3 bits)

---

## 4. Tabla Maestra de las 41 Instrucciones

### 4.1. Formato F1: Sin Operandos (OpCodes `0x00` a `0x18`)

| Mnemónico | OpCode Hex | OpCode Binario (63..56) | Parámetros Adicionales (Bits) | Relleno con Ceros | Mapeo de Bits en Palabra (64 Bits) |
| :--- | :---: | :---: | :--- | :---: | :--- |
| **Parar** | `0x00` | `0000 0000` | Ninguno (0 bits) | 56 bits (55..0) | `[OpCode: 63..56] [Ceros: 55..0]` |
| **Nop** | `0x08` | `0000 1000` | Ninguno (0 bits) | 56 bits (55..0) | `[OpCode: 63..56] [Ceros: 55..0]` |
| **Ret** | `0x10` | `0001 0000` | Ninguno (0 bits) | 56 bits (55..0) | `[OpCode: 63..56] [Ceros: 55..0]` |
| **IRet** | `0x18` | `0001 1000` | Ninguno (0 bits) | 56 bits (55..0) | `[OpCode: 63..56] [Ceros: 55..0]` |

---

### 4.2. Formato F2: Registro y Memoria (OpCodes `0x20` a `0x30`)

| Mnemónico | OpCode Hex | OpCode Binario (63..56) | Registro $R$ (Bits) | Dirección $M$ (Bits) | Relleno Ceros | Mapeo de Bits en Palabra (64 Bits) |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Cargar** | `0x20` | `0010 0000` | $R$ en 34..32 (3 bits) | $M$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [M: 31..0]` |
| **Almacenar** | `0x28` | `0010 1000` | $R$ en 34..32 (3 bits) | $M$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [M: 31..0]` |
| **Lea** | `0x30` | `0011 0000` | $R$ en 34..32 (3 bits) | $M$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [M: 31..0]` |

---

### 4.3. Formato F3: Registro e Inmediato (OpCodes `0x40` a `0x58`)

| Mnemónico | OpCode Hex | OpCode Binario (63..56) | Registro $R$ (Bits) | Valor Inmediato $V$ (Bits) | Relleno Ceros | Mapeo de Bits en Palabra (64 Bits) |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **CargarValor** | `0x40` | `0100 0000` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |
| **SumarInm** | `0x44` | `0100 0100` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |
| **RestarInm** | `0x48` | `0100 1000` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |
| **DespInm** | `0x4C` | `0100 1100` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |
| **AndInm** | `0x50` | `0101 0000` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |
| **OrInm** | `0x54` | `0101 0100` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |
| **CmpInm** | `0x58` | `0101 1000` | $R$ en 34..32 (3 bits) | $V$ en 31..0 (32 bits) | 21 bits (55..35) | `[OpCode: 63..56] [Ceros: 55..35] [R: 34..32] [V: 31..0]` |

---

### 4.4. Formato F4: Saltos y Llamadas (OpCodes `0x60` a `0x72`)

| Mnemónico | OpCode Hex | OpCode Binario (63..56) | Dirección Objetivo $M$ (Bits) | Relleno Ceros | Mapeo de Bits en Palabra (64 Bits) |
| :--- | :---: | :---: | :---: | :---: | :--- |
| **Saltar** | `0x60` | `0110 0000` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiCero** | `0x62` | `0110 0010` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiNoCero**| `0x64` | `0110 0100` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiNeg** | `0x66` | `0110 0110` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiPos** | `0x68` | `0110 1000` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiMayor** | `0x6A` | `0110 1010` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiMenor** | `0x6C` | `0110 1100` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiMayorIgual** | `0x6E` | `0110 1110` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **SaltarSiMenorIgual** | `0x70` | `0111 0000` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |
| **Llamar** | `0x72` | `0111 0010` | $M$ en 31..0 (32 bits) | 24 bits (55..32) | `[OpCode: 63..56] [Ceros: 55..32] [M: 31..0]` |

---

### 4.5. Formato F5: Operaciones entre Registros / ALU (OpCodes `0x80` a `0x90`)

| Mnemónico | OpCode Hex | OpCode Binario (63..56) | Registro Destino $R$ (Bits) | Registro Origen $R'$ (Bits) | Relleno Ceros | Mapeo de Bits en Palabra (64 Bits) |
| :--- | :---: | :---: | :---: | :---: | :---: | :--- |
| **Copiar** | `0x80` | `1000 0000` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Sumar** | `0x81` | `1000 0001` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Restar** | `0x82` | `1000 0010` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Mult** | `0x83` | `1000 0011` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Div** | `0x84` | `1000 0100` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **And** | `0x85` | `1000 0101` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Or** | `0x86` | `1000 0110` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Xor** | `0x87` | `1000 0111` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Comparar** | `0x88` | `1000 1000` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **DespIzq** | `0x89` | `1000 1001` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **DespDer** | `0x8A` | `1000 1010` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **CargarIndR**| `0x8B` | `1000 1011` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **AlmacenarIndR**|`0x8C`| `1000 1100` | $R$ en 5..3 (3 bits) | $R'$ en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [R': 2..0]` |
| **Push** | `0x8D` | `1000 1101` | $R$ en 5..3 (3 bits) | `000` en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [000: 2..0]` |
| **Pop** | `0x8E` | `1000 1110` | $R$ en 5..3 (3 bits) | `000` en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [000: 2..0]` |
| **Neg** | `0x8F` | `1000 1111` | $R$ en 5..3 (3 bits) | `000` en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [000: 2..0]` |
| **Not** | `0x90` | `1001 0000` | $R$ en 5..3 (3 bits) | `000` en 2..0 (3 bits) | 50 bits (55..6) | `[OpCode: 63..56] [Ceros: 55..6] [R: 5..3] [000: 2..0]` |

---

## 5. Ejemplo de Aplicación Práctica: Ensamblado Manual

### Ejemplo A: `Sumar R3, R2` (Formato F5)
1. **OpCode `Sumar`:** `0x81` $\rightarrow$ `1000 0001` (Bits 63..56)
2. **Relleno:** 50 ceros (Bits 55..6)
3. **Registro Destino R3:** `011` (Bits 5..3)
4. **Registro Origen R2:** `010` (Bits 2..0)
* **Binario Completo:**  
  `10000001 00000000 00000000 00000000 00000000 00000000 00000000 00011010`
* **Hexadecimal Completo:**  
  `810000000000001A`

### Ejemplo B: `CargarValor R1, 5` (Formato F3)
1. **OpCode `CargarValor`:** `0x40` $\rightarrow$ `0100 0000` (Bits 63..56)
2. **Relleno:** 21 ceros (Bits 55..35)
3. **Registro R1:** `001` (Bits 34..32)
4. **Valor Inmediato 5:** `0000 0000 0000 0000 0000 0000 0000 0101` (Bits 31..0)
* **Binario Completo:**  
  `01000000 00000000 00000000 00000001 00000000 00000000 00000000 00000101`
* **Hexadecimal Completo:**  
  `4000000100000005`
