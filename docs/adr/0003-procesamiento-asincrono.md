
# ADR-003 - Procesamiento asíncrono y recuperación de mediciones

**Estado:** Propuesto.

**Fecha:** 28 de noviembre de 2026.

## 1. Contexto

SensorCampus recibe mediciones ambientales de 20 sensores que generan información cada 15 segundos.

La carga del sistema es continua e independiente de la interacción de los usuarios. Incluso cuando no existen personas consultando el tablero web, los sensores continúan generando información.

Durante una interrupción de 10 minutos, el sistema recibiría potencialmente:

20 sensores x 600 segundos / 15 segundos = 800 mediciones.

Si las mediciones se envían directamente a un servicio que no está disponible y no existe un mecanismo de almacenamiento temporal, estas podrían perderse.

Adicionalmente, realizar la validación, persistencia y generación de alertas dentro de una misma solicitud puede incrementar el tiempo de respuesta de la API.

Es necesario desacoplar la recepción de las mediciones de su procesamiento y establecer mecanismos de recuperación ante fallos.

## 2. Decisión

Se propone implementar una arquitectura de procesamiento asíncrono mediante RabbitMQ y un trabajador independiente desarrollado con Node.js.

El flujo de procesamiento será el siguiente:

1. El simulador genera una medición ambiental.
2. La medición recibe un identificador único y una fecha de generación.
3. El simulador conserva temporalmente la medición en almacenamiento local persistente.
4. La medición se envía a la API REST mediante HTTP y JSON.
5. La API valida la estructura de los datos recibidos.
6. La API publica la medición en RabbitMQ.
7. RabbitMQ confirma la publicación del mensaje.
8. La API responde al simulador indicando que la medición fue aceptada para procesamiento.
9. El simulador elimina la copia temporal cuando recibe la confirmación correspondiente.
10. El trabajador consume el mensaje desde RabbitMQ.
11. El trabajador almacena la medición en PostgreSQL y evalúa los umbrales ambientales.
12. El trabajador registra las alertas correspondientes cuando se detectan valores fuera de rango.
13. El trabajador confirma el procesamiento del mensaje después de completar correctamente la transacción de almacenamiento.

RabbitMQ deberá configurarse mediante colas durables, mensajes persistentes y confirmaciones de publicación.

El trabajador utilizará confirmaciones manuales de consumo para evitar eliminar mensajes que todavía no hayan sido procesados correctamente.

Cuando una operación falle, se aplicarán reintentos controlados. Los mensajes que no puedan procesarse después del límite establecido serán enviados a una cola de mensajes fallidos para su revisión.

El simulador utilizará almacenamiento local persistente, inicialmente mediante SQLite, para conservar las mediciones cuando la API no esté disponible.

Se propone una capacidad mínima de almacenamiento temporal de 4.800 lecturas para el conjunto inicial de sensores, equivalente a una hora de operación normal.

Cada medición deberá conservar su identificador y fecha original durante los reintentos, permitiendo que PostgreSQL detecte duplicados y garantice un procesamiento idempotente.

La incorporación de RabbitMQ y del trabajador se realizará progresivamente. Mientras estos componentes no estén implementados, el mecanismo inicial de recepción directa deberá confirmar las mediciones únicamente después de almacenarlas correctamente.

## 3. Alternativas descartadas

### Alternativa 1. Procesamiento completamente síncrono

Consiste en recibir la medición, validar los datos, almacenar la información y generar las alertas dentro de una misma solicitud HTTP.

Se descarta como arquitectura objetivo porque:

- La respuesta de la API depende de la finalización de todas las operaciones.
- Una operación lenta de almacenamiento puede retrasar la recepción de nuevas mediciones.
- No permite desacoplar fácilmente la recepción del procesamiento.
- Dificulta el escalado independiente del procesamiento de lecturas.

Puede utilizarse como solución inicial mientras se incorporan los componentes asíncronos.

### Alternativa 2. Cola temporal en memoria de la API

Consiste en almacenar las mediciones pendientes dentro de una estructura de datos mantenida en la memoria del proceso de la API.

Se descarta porque:

- Las mediciones pendientes pueden perderse si la aplicación se reinicia.
- La capacidad de almacenamiento depende de la memoria disponible.
- Complica el uso de múltiples instancias de la API.
- No proporciona mecanismos de persistencia y confirmación equivalentes a los de un intermediario de mensajes durable.

## 4. Criterios de decisión

La decisión se fundamenta en los siguientes requerimientos no funcionales:

- **RNF-01 - Disponibilidad:** mantener una disponibilidad mensual mínima del 99 %.
- **RNF-03 - Capacidad de ingesta:** procesar una carga ofrecida de 10 lecturas por segundo con un porcentaje mínimo de éxito del 99,9 %, sin duplicados.
- **RNF-04 - Escalabilidad:** permitir el crecimiento de 20 a 100 sensores.
- **RNF-06 - Recuperación:** alcanzar un RTO menor o igual a 5 minutos y un RPO menor o igual a 1 minuto ante un fallo de la API.

El procesamiento asíncrono permite desacoplar la recepción de mediciones de las operaciones de persistencia y evaluación de umbrales.

El almacenamiento temporal persistente en el simulador permite conservar las mediciones generadas durante una interrupción de la API.

La identificación única de las mediciones permite realizar reintentos sin generar registros duplicados.

El cumplimiento de los requerimientos deberá verificarse mediante pruebas de interrupción, recuperación, ingesta y comparación de mediciones.

## 5. Consecuencias

### Consecuencias positivas

- Separación entre la recepción y el procesamiento de las mediciones.
- Posibilidad de procesar mensajes pendientes después de interrupciones temporales.
- Reducción potencial del tiempo de respuesta de la API.
- Posibilidad de aumentar independientemente la capacidad de los trabajadores.
- Recuperación de mediciones mediante reintentos.
- Prevención de registros duplicados mediante procesamiento idempotente.

### Consecuencias negativas

- Se incorpora un componente adicional que debe mantenerse y monitorearse.
- RabbitMQ consume recursos de procesamiento, memoria y almacenamiento.
- Las mediciones aceptadas pueden no estar disponibles inmediatamente para su consulta.
- Es necesario gestionar mensajes fallidos, reintentos y acumulación de mensajes.
- La confirmación de una publicación no garantiza que la medición ya esté almacenada en PostgreSQL.
- Una única instancia de RabbitMQ puede representar un punto único de fallo.
- La durabilidad local no protege por sí sola frente a la pérdida total de la infraestructura.

## 6. Condición de reversión

La decisión deberá reconsiderarse si:

- La arquitectura asíncrona supera el límite económico establecido en el RNF-08 y no es posible optimizar sus recursos.
- Las pruebas demuestran un porcentaje de mediciones almacenadas inferior al 99,9 % bajo la carga establecida en el RNF-03.
- Los mecanismos de persistencia y recuperación no permiten cumplir los objetivos RTO y RPO del RNF-06.
- El procesamiento de mensajes pendientes presenta retrasos sostenidos que afectan las consultas o la generación de alertas ambientales.

En estos escenarios se evaluará optimizar la configuración de RabbitMQ, aumentar la capacidad de los trabajadores, utilizar procesamiento por lotes o adoptar otro mecanismo de procesamiento que permita satisfacer los requerimientos no funcionales.
