
# Requerimientos no funcionales - SensorCampus

## 1. Introducción

El presente documento define los requerimientos no funcionales del sistema SensorCampus, cuyo propósito es realizar el monitoreo ambiental del campus universitario mediante la recepción continua de mediciones de temperatura, humedad y calidad del aire.

Los requerimientos no funcionales establecen los atributos de calidad que orientan el diseño de la arquitectura, proporcionando métricas, umbrales cuantitativos, condiciones de carga y mecanismos de verificación.

Los valores definidos corresponden a objetivos de diseño que deberán ser evaluados mediante pruebas y evidencias durante el desarrollo del proyecto.

## 2. Escenario de operación

El sistema contempla inicialmente 20 sensores distribuidos en diferentes puntos del campus universitario. Cada sensor genera un registro con las variables de temperatura, humedad y calidad del aire cada 15 segundos.

La carga base del sistema corresponde a:

- Sensores activos: 20.
- Intervalo de medición: 15 segundos.
- Lecturas promedio por segundo: 1,33.
- Lecturas por minuto: 80.
- Lecturas por hora: 4.800.
- Lecturas por día: 115.200.
- Lecturas por mes de 30 días: 3.456.000.
- Lecturas por año de 365 días: 42.048.000.

Para efectos del diseño y las pruebas, se establece inicialmente una carga de hasta 50 usuarios concurrentes realizando consultas mediante el sistema.

## 3. Requerimientos no funcionales

### RNF-01. Disponibilidad

El sistema deberá mantener disponibles los servicios de recepción y consulta de mediciones ambientales durante su periodo de operación.

- **Atributo:** Disponibilidad.

- **Métrica:** Porcentaje mensual de tiempo en servicio.

- **Umbral:** Disponibilidad mínima del 99 % mensual, equivalente a un máximo de 432 minutos de indisponibilidad en un mes de 30 días.

- **Condición de carga:** Operación continua durante las 24 horas del día, con 20 sensores enviando mediciones cada 15 segundos y hasta 50 usuarios concurrentes realizando consultas.

- **Cómo se verifica:** Realizar comprobaciones del endpoint `/api/health` cada minuto y operaciones periódicas de recepción y consulta de mediciones. Registrar los periodos de indisponibilidad y calcular el porcentaje mensual de disponibilidad.

### RNF-02. Rendimiento

El sistema deberá responder oportunamente a las consultas de las condiciones ambientales actuales y de las mediciones históricas.

- **Atributo:** Rendimiento.

- **Métrica:** Percentil 95 (P95) del tiempo de respuesta de los endpoints de consulta.

- **Umbral:** Latencia P95 menor o igual a 500 milisegundos.

- **Condición de carga:** 50 usuarios concurrentes consultando mediciones actuales e históricos de hasta 24 horas por sensor, mientras 20 sensores envían información cada 15 segundos. La base de datos deberá contener un volumen representativo de 30 días de operación.

- **Cómo se verifica:** Ejecutar una prueba de carga mediante k6 sobre los endpoints de consulta durante 10 minutos y analizar el percentil 95 de los tiempos de respuesta obtenidos.

### RNF-03. Capacidad de ingesta

El sistema deberá procesar y almacenar las mediciones generadas continuamente por los sensores ambientales, manteniendo la integridad de los registros.

- **Atributo:** Capacidad de procesamiento e ingesta.

- **Métrica:** Cantidad de lecturas únicas persistidas por segundo y porcentaje de lecturas almacenadas correctamente.

- **Umbral:** Procesar una carga ofrecida de 10 lecturas por segundo, almacenando correctamente como mínimo el 99,9 % de las lecturas generadas, sin registros duplicados.

- **Condición de carga:** Envío sostenido de 10 lecturas por segundo durante 10 minutos, incluyendo ráfagas de mediciones simultáneas y hasta 50 usuarios concurrentes realizando consultas.

- **Cómo se verifica:** Ejecutar un simulador de sensores que genere 6.000 lecturas identificadas de forma única. Comparar los identificadores enviados con los registros almacenados en PostgreSQL, calcular el porcentaje de éxito y comprobar que no existan duplicados.

### RNF-04. Escalabilidad

La arquitectura deberá permitir el crecimiento de la cantidad de sensores sin requerir un rediseño estructural de los componentes principales.

- **Atributo:** Escalabilidad.

- **Métrica:** Factor de crecimiento de la cantidad de sensores soportados y latencia P95 de las consultas.

- **Umbral:** Soportar un crecimiento de cinco veces la cantidad inicial de sensores, pasando de 20 a 100 sensores, manteniendo una latencia P95 menor o igual a 500 milisegundos y una recepción exitosa mínima del 99,9 %.

- **Condición de carga:** 100 sensores enviando mediciones cada 15 segundos y 50 usuarios concurrentes realizando consultas, con un volumen histórico representativo de la carga evaluada.

- **Cómo se verifica:** Ejecutar pruebas progresivas con 20, 50 y 100 sensores mediante un simulador y k6. Comparar los resultados de rendimiento y recepción de datos, evaluando el escalado de las instancias de la API cuando sea necesario.

### RNF-05. Seguridad

El sistema deberá proteger las credenciales, restringir las comunicaciones no autorizadas y garantizar el aislamiento de los componentes internos.

- **Atributo:** Seguridad y aislamiento de red.

- **Métrica:** Cantidad de conexiones directas exitosas hacia los servicios internos y cantidad de secretos reales expuestos en el repositorio.

- **Umbral:** Cero conexiones directas exitosas desde internet hacia los puertos 3000 de la API y 5432 de PostgreSQL, y cero credenciales reales almacenadas en el repositorio.

- **Condición de carga:** Sistema en funcionamiento con 20 sensores activos y hasta 50 usuarios concurrentes, mientras se realizan intentos de conexión desde una red externa.

- **Cómo se verifica:** Comprobar el acceso autorizado mediante Nginx utilizando curl. Ejecutar pruebas de conexión hacia los puertos 3000 y 5432 mediante curl y Test-NetConnection. Revisar los archivos y el historial del repositorio para identificar posibles secretos expuestos.

### RNF-06. Recuperación

El sistema deberá recuperar su funcionamiento ante interrupciones de la aplicación o pérdida de la infraestructura, limitando la pérdida de información ambiental.

- **Atributo:** Recuperabilidad.

- **Métrica:** Tiempo objetivo de recuperación (RTO) y punto objetivo de recuperación (RPO).

- **Umbral:**
  - Fallo de la API: RTO menor o igual a 5 minutos y RPO menor o igual a 1 minuto.
  - Pérdida total del servidor: RTO menor o igual a 1 hora y RPO menor o igual a 24 horas.

- **Condición de carga:** Operación continua de 20 sensores enviando mediciones cada 15 segundos y hasta 50 usuarios concurrentes antes de la interrupción. Para el escenario de pérdida del servidor, se utilizará un respaldo previamente generado de la base de datos.

- **Cómo se verifica:** Para el fallo de la API, detener el servicio de forma controlada, mantener la generación de mediciones, recuperar la aplicación y medir el tiempo de restablecimiento y el periodo de información perdido. Para la pérdida del servidor, restaurar un respaldo de PostgreSQL en un entorno limpio, cronometrar la recuperación y comprobar la integridad y antigüedad de los datos recuperados.

### RNF-07. Observabilidad

El sistema deberá permitir la detección oportuna de interrupciones en sus servicios principales mediante métricas y alertas técnicas.

- **Atributo:** Observabilidad.

- **Métrica:** Tiempo transcurrido entre el inicio de una interrupción de la API y la generación de una alerta técnica.

- **Umbral:** Detectar la interrupción y generar una alerta en un tiempo máximo de 60 segundos.

- **Condición de carga:** Sistema en funcionamiento con 20 sensores activos, hasta 50 usuarios concurrentes y herramientas de monitoreo operativas.

- **Cómo se verifica:** Provocar una interrupción controlada de la API, registrar la hora de inicio del incidente y compararla con la hora de generación de la alerta mediante Prometheus y Grafana.

### RNF-08. Costo

La arquitectura deberá mantener un costo de operación acorde con el alcance académico y el volumen de información procesado por SensorCampus.

- **Atributo:** Eficiencia económica.

- **Métrica:** Costo mensual estimado de la infraestructura en dólares estadounidenses.

- **Umbral:** Costo mensual estimado menor o igual a 20 USD, sin descontar créditos promocionales.

- **Condición de carga:** Operación de 20 sensores enviando mediciones cada 15 segundos, hasta 50 usuarios concurrentes y funcionamiento continuo de la infraestructura durante un mes de 30 días, considerando una política de retención de datos.

- **Cómo se verifica:** Elaborar una estimación mensual mediante AWS Pricing Calculator, considerando los recursos de procesamiento, almacenamiento y red utilizados. Comparar el resultado con el umbral establecido y contrastarlo con los registros reales de facturación cuando estén disponibles.

## 4. Consideraciones arquitectónicas

Para satisfacer los requerimientos no funcionales definidos, la arquitectura deberá considerar los siguientes mecanismos:

- Separación de responsabilidades entre la aplicación web, la API y la base de datos.
- Procesamiento eficiente de las mediciones ambientales.
- Indexación de consultas por sensor y fecha de medición.
- Retención y agregación de información histórica.
- Almacenamiento temporal de mediciones y mecanismos de reintento ante interrupciones.
- Identificación única de las lecturas para evitar registros duplicados.
- Persistencia de la información y generación de respaldos.
- Aislamiento de los servicios internos mediante controles de red.
- Gestión segura de las credenciales mediante variables de entorno.
- Monitoreo de métricas y generación de alertas técnicas.
- Seguimiento y control de los costos de operación.

## 5. Trazabilidad arquitectónica

Los requerimientos no funcionales establecidos en este documento constituyen la base para la selección de tecnologías, la elaboración de los diagramas de arquitectura y la definición de los registros de decisiones arquitectónicas (ADR).

Cada decisión deberá justificarse mediante uno o varios requerimientos no funcionales y considerar sus consecuencias, restricciones y posibles alternativas.

El cumplimiento de los umbrales deberá demostrarse mediante pruebas, mediciones y evidencias verificables. Los resultados obtenidos podrán motivar ajustes en la arquitectura, los cuales deberán documentarse mediante nuevos ADR.
