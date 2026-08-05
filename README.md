# Funciones y Procedimientos PL/SQL (Oracle)

Script SQL*Plus con **funciones y procedimientos almacenados en PL/SQL** sobre una tabla `empleados`, desarrollado para el curso de **Bases de Datos**. Cada bloque crea el objeto, muestra los errores de compilación (`show error`) y lo pone a prueba con casos de uso variados (incluyendo casos límite y de error).

## 📋 Contenido

El script recrea la tabla `empleados` (`id`, `nombre`, `salario`) con datos de ejemplo y define los siguientes objetos, en dos bloques:

### Primer bloque

| Objeto | Tipo | Descripción |
|---|---|---|
| `fun_suma_salarios(Pid1, Pid2)` | Función | Suma los salarios de todos los empleados **excepto** `Pid1`, usando un cursor con `UNION` sobre dos condiciones de exclusión (`id <> Pid1` y `id <> Pid2`). |
| `fun_verifica_salario(Pid)` | Función | Clasifica el salario de un empleado como `'Alto'` (≥ 8000), `'Medio'` (≥ 5000) o `'Bajo'`; devuelve `'No existe'` si el id no existe. |
| `fun_maximo_salario()` | Función | Devuelve el salario más alto entre todos los empleados, recorriendo un cursor ordenado. |
| `prc_aumento_salario(Pid, Pporcentaje)` | Procedimiento | Aumenta el salario de un empleado en el porcentaje indicado y confirma el cambio; informa si el empleado no existe. |
| `prc_eliminar_empleado(Pid)` | Procedimiento | Elimina un empleado por id; informa si no existe. |
| `prc_reporte_salarios(Pmin, Pmax)` | Procedimiento | Imprime un reporte de empleados con salario en un rango dado (excluyendo los ids 100 y 999), con nombre en mayúsculas, nivel de salario (reutilizando `fun_verifica_salario`) y totales/promedio. |
| `prc_estadisticas_salarios()` | Procedimiento | Imprime cantidad, suma, promedio, máximo y mínimo de salarios de toda la tabla. |
| `fun_resumen_emp(Pmin, Pmax)` | Función | Cuenta cuántos empleados tienen salario **fuera** del rango `[Pmin, Pmax]`. |

### Segundo bloque

La tabla `empleados` se recrea desde cero con los mismos datos base y se agregan:

| Objeto | Tipo | Descripción |
|---|---|---|
| `prc_insertar_empleado(Pid, Pnombre, Psalario)` | Procedimiento | Inserta un nuevo empleado. |
| `fun_promedio_salarios()` | Función | Devuelve el promedio de salarios de toda la tabla. |
| `prc_mostrar_empleado(Pid)` | Procedimiento | Imprime el nombre y salario de un empleado. |
| `fun_suma_dos_empleados(Pid1, Pid2)` | Función | Suma los salarios de dos empleados específicos usando un cursor con `UNION`. |
| `fun_salario_por_posicion(Pposicion)` | Función | Devuelve el salario del empleado que ocupa la posición `Pposicion` al ordenar por `id` descendente; devuelve `0` si la posición no existe. |
| `fun_invertir(Ptexto)` (extra) | Función | Invierte el "caso" de un texto: si está todo en mayúsculas lo pasa a minúsculas y viceversa; si es mixto, lo devuelve igual. |

Todas las pruebas (`select ... from dual` y `execute ...`) quedan incluidas justo después de cada objeto, cubriendo casos normales, ids inexistentes y valores límite.

## 🛠️ Tecnología

- **Oracle Database** (probado contra un contenedor `FREEPDB1`)
- **SQL*Plus** / PL/SQL

## 🚀 Cómo ejecutarlo

1. Conéctate a tu instancia de Oracle (el script ya incluye la conexión de ejemplo, ajústala a tu usuario):

   ```sql
   conn bases1/bases123@FREEPDB1
   ```

2. Ejecuta el script completo desde SQL*Plus:

   ```sql
   SQL> @nombre_del_script.sql
   ```

3. El script deja `SERVEROUTPUT` activado, por lo que los mensajes de `dbms_output.put_line` (usados en los procedimientos) se muestran automáticamente en consola.

> ⚠️ El script empieza con `drop table empleados cascade constraints;`, por lo que **eliminará y recreará** la tabla `empleados` si ya existe en el esquema donde se ejecute.

## 👤 Autor

Keneth Andrey Jara Herrera

## 📄 Licencia

Trabajo académico desarrollado con fines educativos.
