
# ADR-002 - Particionamiento temporal, retención y agregación de mediciones

**Estado:** Propuesto.

**Fecha:** 28 de noviembre de 2026.

## 1. Contexto

SensorCampus recibe información ambiental proveniente de 20 sensores que generan mediciones de temperatura, humedad y calidad del aire cada 15 segundos.

Considerando un registro por sensor en cada intervalo de medición, el sistema genera aproximadamente:

- 80 lecturas por minuto.
- 4.800 lecturas por hora.
- 115.200 lecturas por día.
- 3.456.000 lecturas por mes de 30 días.
- 42.048.000 lecturas por año de 365 días.

El crecimiento continuo de la información puede incrementar el espacio de almacenamiento requerido, afectar el rendimiento de las consultas históricas y aumentar los costos de operación.

Los usuarios necesitan consultar tanto mediciones recientes con detalle como tendencias ambientales correspondientes a periodos prolongados.

Por esta razón, es necesario establecer una estrategia de organización, retención y agregación de los datos.

## 2. Decisión

Se propone utilizar PostgreSQL como sistema de persistencia de las mediciones ambientales, aplicando particionamiento por rango temporal sobre la fecha y hora de cada lectura.

Las mediciones originales se organizarán en particiones diarias, facilitando las consultas por intervalos temporales y la eliminación controlada de información antigua.

Se establece la siguiente política de retención:

- Conservar las mediciones originales durante 30 días.
- Generar agregaciones históricas por hora y por sensor.
- Conservar los registros agregados durante 12 meses.
- Eliminar las particiones antiguas únicamente después de verificar que su información ha sido agregada correctamente.
- Automatizar la creación de nuevas particiones y la aplicación de la política de retención.

Cada registro agregado conservará:

- Identificador del sensor.
- Fecha y hora del intervalo agregado.
- Promedio, mínimo y máximo de temperatura.
- Promedio, mínimo y máximo de humedad.
- Promedio, mínimo y máximo de calidad del aire.
- Cantidad de mediciones utilizadas para la agregación.

Se utilizarán índices sobre el identificador del sensor y la fecha de medición para optimizar las consultas frecuentes.

La identificación de las mediciones deberá permitir detectar registros duplicados. En la tabla particionada, la restricción de unicidad incluirá la fecha de medición utilizada como clave de particionamiento.

Los procesos de agregación deberán admitir el reprocesamiento de intervalos cuando lleguen mediciones retrasadas, evitando duplicar los registros agregados.

Las consultas recientes utilizarán las mediciones originales, mientras que las consultas de periodos prolongados utilizarán los datos agregados.

## 3. Alternativas descartadas

### Alternativa 1. Tabla única con almacenamiento indefinido

Consiste en almacenar todas las mediciones ambientales dentro de una única tabla de PostgreSQL sin aplicar una política de eliminación.

Se descarta porque:

- Después de un año se acumularían aproximadamente 42.048.000 registros originales.
- El almacenamiento continuaría creciendo de manera indefinida.
- Los índices y respaldos podrían incrementar considerablemente su tamaño.
- Puede aumentar los costos de almacenamiento y mantenimiento.
- No existe un mecanismo para limitar el crecimiento de las mediciones.

### Alternativa 2. Tabla única con política de retención

Consiste en almacenar todas las mediciones en una sola tabla y eliminar periódicamente mediante operaciones DELETE los registros que superen el periodo de retención.

Se descarta como arquitectura objetivo porque:

- La eliminación periódica de grandes cantidades de registros puede generar una carga adicional sobre la base de datos.
- Las eliminaciones masivas requieren tareas de mantenimiento para reutilizar espacio y controlar registros obsoletos.
- Las consultas históricas dependen principalmente de la eficiencia de los índices.
- La eliminación de particiones completas ofrece una alternativa más adecuada para gestionar datos organizados por fecha.

Esta alternativa puede ser viable para una carga reducida, pero se considera menos conveniente frente al crecimiento esperado de SensorCampus.

## 4. Criterios de decisión

La decisión se fundamenta en los siguientes requerimientos no funcionales:

- **RNF-02 - Rendimiento:** mantener una latencia P95 menor o igual a 500 milisegundos en las consultas.
- **RNF-03 - Capacidad de ingesta:** procesar una carga ofrecida de 10 lecturas por segundo con un éxito mínimo del 99,9 %.
- **RNF-04 - Escalabilidad:** permitir el crecimiento de 20 a 100 sensores.
- **RNF-08 - Costo:** mantener un costo mensual estimado de infraestructura menor o igual a 20 USD.

Con una retención de 30 días, el volumen objetivo de mediciones originales para 20 sensores será de aproximadamente 3.456.000 registros.

La generación de un registro agregado por hora y por sensor representa:

20 sensores x 24 horas x 365 días = 175.200 registros agregados por año.

La cantidad combinada aproximada de mediciones originales y agregadas será:

3.456.000 + 175.200 = 3.631.200 registros.

En comparación con el almacenamiento indefinido de las 42.048.000 lecturas originales generadas durante un año, esta estrategia representa una reducción aproximada del 91,36 % en la cantidad de registros considerados.

La reducción corresponde al número de registros y no constituye una estimación directa del espacio ocupado en disco.

El rendimiento y consumo de almacenamiento deberán verificarse utilizando datos representativos de la operación del sistema.

## 5. Consecuencias

### Consecuencias positivas

- Control del crecimiento de las mediciones originales.
- Posibilidad de eliminar información antigua mediante la gestión de particiones.
- Optimización potencial de consultas por intervalos temporales.
- Conservación de tendencias ambientales durante periodos prolongados.
- Reducción del volumen de registros almacenados.
- Mayor facilidad para planificar la capacidad de almacenamiento.

### Consecuencias negativas

- Se pierde el detalle individual de las mediciones originales después de 30 días.
- Las agregaciones pueden ocultar variaciones ocurridas dentro de un intervalo de una hora.
- Se requiere automatizar y supervisar la creación de particiones.
- Se incrementa la complejidad del esquema y de los procesos de mantenimiento.
- Los procesos de agregación deben gestionar mediciones retrasadas.
- Es necesario verificar las agregaciones antes de eliminar las particiones originales.

## 6. Condición de reversión

La estrategia deberá reconsiderarse si:

- Los usuarios requieren consultar mediciones individuales con una antigüedad superior a 30 días.
- Las pruebas demuestran que la latencia P95 supera los 500 milisegundos de manera sostenida bajo las condiciones establecidas en el RNF-02.
- El volumen de almacenamiento supera la capacidad prevista o provoca el incumplimiento del RNF-08.
- La agregación horaria resulta insuficiente para los análisis ambientales requeridos.
- La carga de ingesta supera la capacidad del modelo de almacenamiento implementado.

En estos escenarios se evaluará ampliar el periodo de retención, modificar la granularidad de las agregaciones, ajustar el tamaño de las particiones o incorporar tecnologías especializadas en almacenamiento de series de tiempo.
