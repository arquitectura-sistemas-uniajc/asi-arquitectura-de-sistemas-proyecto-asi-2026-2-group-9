
# ADR-001 - Selección del estilo arquitectónico de SensorCampus

**Estado:** Propuesto.

**Fecha:** 28 de noviembre de 2026.

## 1. Contexto

SensorCampus es un sistema de monitoreo ambiental universitario que debe recibir, procesar, almacenar y consultar mediciones provenientes de 20 sensores, con una frecuencia de lectura de 15 segundos.

La operación normal del sistema representa aproximadamente 115.200 lecturas diarias. Adicionalmente, debe permitir la consulta de información ambiental actual e histórica, así como la generación de alertas por superación de umbrales.

El proyecto cuenta con un equipo de tres integrantes y dispone de recursos técnicos y económicos limitados.

La arquitectura debe facilitar el mantenimiento, la escalabilidad y la separación de responsabilidades, evitando introducir una complejidad operativa innecesaria.

## 2. Decisión

Se propone adoptar una arquitectura basada en una API modular desarrollada con Node.js y Express, complementada por un trabajador independiente para el procesamiento asíncrono de las mediciones ambientales.

La API estará organizada en módulos internos con responsabilidades diferenciadas:

- Recepción y validación de mediciones.
- Gestión de sensores.
- Consulta de mediciones actuales.
- Consulta de información histórica.
- Consulta de alertas ambientales.

El trabajador independiente será responsable del procesamiento de las lecturas, la persistencia de los datos y la evaluación de los umbrales ambientales.

La comunicación entre la API y el trabajador se realizará mediante RabbitMQ en la arquitectura objetivo.

PostgreSQL será utilizado como mecanismo de persistencia y Redis como mecanismo de caché para consultas frecuentes.

Nginx funcionará como punto de entrada de las solicitudes y permitirá incorporar balanceo de carga cuando se requiera aumentar la cantidad de instancias de la API.

La implementación se realizará progresivamente, comenzando con una aplicación funcional de alcance reducido y agregando los componentes complementarios según los requerimientos de cada hito.

## 3. Alternativas descartadas

### Alternativa 1. Arquitectura de microservicios

Consiste en separar la recepción de mediciones, la gestión de sensores, las consultas históricas y las alertas en servicios independientes, cada uno con su propio ciclo de desarrollo y despliegue.

Se descarta inicialmente porque:

- Incrementa la cantidad de servicios que deben configurarse, mantenerse y monitorearse.
- Introduce comunicaciones adicionales entre componentes.
- Aumenta la complejidad de las pruebas y la gestión de fallos distribuidos.
- Puede incrementar los costos de infraestructura.
- El tamaño del equipo y la carga inicial no justifican esta complejidad.

### Alternativa 2. Arquitectura monolítica no modular

Consiste en desarrollar todas las funcionalidades dentro de una única aplicación, sin establecer límites claros entre las responsabilidades internas.

Se descarta porque:

- Dificulta el mantenimiento y la evolución del código.
- Genera un mayor acoplamiento entre la recepción, las consultas y las alertas.
- Complica la realización de pruebas independientes.
- Puede provocar que operaciones pesadas de procesamiento afecten la atención de las solicitudes de los usuarios.

## 4. Criterios de decisión

La decisión se fundamenta en los siguientes requerimientos no funcionales:

- **RNF-02 - Rendimiento:** mantener una latencia P95 menor o igual a 500 milisegundos bajo las condiciones de carga definidas.
- **RNF-03 - Capacidad de ingesta:** procesar una carga ofrecida de 10 lecturas por segundo con un porcentaje mínimo de éxito del 99,9 %.
- **RNF-04 - Escalabilidad:** permitir el crecimiento de 20 a 100 sensores.
- **RNF-08 - Costo:** mantener un costo mensual estimado de infraestructura menor o igual a 20 USD.

La arquitectura modular permite reducir la complejidad operativa y facilita la evolución progresiva de los componentes.

El cumplimiento de estos requerimientos deberá comprobarse mediante pruebas de rendimiento, ingesta y estimaciones de costos.

## 5. Consecuencias

### Consecuencias positivas

- Menor complejidad de desarrollo y mantenimiento.
- Separación clara de responsabilidades dentro de la API.
- Facilidad para realizar pruebas de los módulos.
- Posibilidad de aumentar la cantidad de instancias de la API.
- Procesamiento de mediciones independiente de las consultas de los usuarios.
- Menor sobrecarga operativa frente a una arquitectura de microservicios completa.

### Consecuencias negativas

- Los módulos de la API comparten un mismo ciclo de despliegue.
- Un fallo general de la API puede afectar todas sus funcionalidades.
- La separación modular depende de mantener límites claros entre los componentes.
- La incorporación de RabbitMQ y del trabajador añade complejidad operativa frente a una aplicación completamente síncrona.
- El trabajador y la API pueden compartir dependencias de almacenamiento que se conviertan en puntos de fallo.

## 6. Condición de reversión

La decisión deberá reconsiderarse si:

- Las pruebas con 100 sensores y 50 usuarios concurrentes muestran una latencia P95 superior a 500 milisegundos de manera sostenida, incluso después de optimizar las consultas, aplicar caché y aumentar la capacidad de procesamiento.
- Algún módulo necesita escalar independientemente de los demás y su separación resulta técnicamente necesaria.
- El acoplamiento entre módulos impide realizar cambios o mantener el sistema de forma adecuada.

En caso de presentarse estas condiciones, se evaluará la separación selectiva de los módulos afectados en servicios independientes, considerando el impacto sobre los requerimientos de rendimiento, escalabilidad y costo.