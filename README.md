
# SensorCampus

## 1. Descripción del proyecto

SensorCampus es un sistema de monitoreo ambiental universitario que permite recibir, almacenar y consultar mediciones de temperatura, humedad y calidad del aire provenientes de 20 puntos de monitoreo del campus, con una frecuencia de lectura de 15 segundos.

El sistema permite visualizar las condiciones ambientales actuales, consultar datos históricos y generar alertas cuando las mediciones se encuentran fuera de los umbrales establecidos.

## 2. Información académica

- Institución: Institución Universitaria Antonio José Camacho (UNIAJC).
- Programa: Ingeniería de Sistemas.
- Asignatura: Arquitectura de Sistemas Computacionales.
- Proyecto: SensorCampus.
- Periodo académico: 2026-2.

## 3. Integrantes

- Cristian Alexis Bermeo - GitHub: @Cristian-1384
- Husay Seiza Delgado - GitHub: @HSeiza
- Diego Rivera del integrante 3 - GitHub: @Drivera9808

## 4. Objetivo del proyecto

Diseñar e implementar una arquitectura de software para el monitoreo ambiental del campus universitario, capaz de gestionar la recepción continua de mediciones, garantizar su almacenamiento y facilitar su consulta, considerando atributos de disponibilidad, rendimiento, escalabilidad, seguridad, recuperación, observabilidad y costo.

## 5. Usuarios del sistema

- Personal de mantenimiento: consulta las condiciones ambientales y atiende las alertas generadas.
- Administración del campus: consulta información actual e histórica para apoyar la toma de decisiones.
- Público general: visualiza las condiciones ambientales mediante un tablero web.

## 6. Funcionalidades principales

- Recepción automática de mediciones ambientales.
- Almacenamiento de series de tiempo.
- Visualización de las condiciones ambientales actuales.
- Consulta del histórico de mediciones.
- Generación de alertas por superación de umbrales.

## 7. Reto arquitectónico

SensorCampus debe gestionar un flujo continuo de información generado por 20 sensores que realizan mediciones cada 15 segundos, lo que representa aproximadamente 115.200 registros diarios.

El principal reto arquitectónico consiste en garantizar una ingesta eficiente de datos, controlar el crecimiento del almacenamiento mediante políticas de retención y agregación histórica, y minimizar la pérdida de mediciones ante interrupciones del servicio.

## 8. Tecnologías propuestas

- Frontend: HTML, CSS y JavaScript.
- Backend: Node.js y Express.
- Base de datos: PostgreSQL.
- Proxy inverso: Nginx.
- Contenedores: Docker.
- Gestión de contenedores: Docker Compose.
- Simulación de sensores: Python.
- Caché: Redis.
- Observabilidad: Prometheus y Grafana.
- Control de versiones: Git y GitHub.
- Modelado de arquitectura: Draw.io.
- Cola de mensajes: RabbitMQ.
- Procesamiento asíncrono: Worker desarrollado con Node.js.
- Almacenamiento temporal del simulador: SQLite.

## 9. Documentación del proyecto

### Requerimientos

- [Requerimientos no funcionales](docs/rnf.md)

### Diagramas de arquitectura

- [C1 - Diagrama de contexto](docs/arquitectura/c1-contexto.png)
- [C2 - Diagrama de contenedores](docs/arquitectura/c2-contenedores.png)
- [C3 - Diagrama de componentes](docs/arquitectura/c3-componentes.png)
- [Diagrama de despliegue](docs/arquitectura/despliegue.png)
- [Diagrama de red](docs/arquitectura/red.png)
- [Justificación del plan de red](docs/arquitectura/red.md)

### Decisiones arquitectónicas

- [Registros de decisiones arquitectónicas (ADR)](docs/adr/)
- [ADR-001 - Selección del estilo arquitectónico](docs/adr/0001-arquitectura-modular.md)
- [ADR-002 - Particionamiento temporal, retención y agregación de mediciones](docs/adr/0002-particionamiento-retencion.md)
- [ADR-003 - Procesamiento asíncrono y recuperación de mediciones](docs/adr/0003-procesamiento-asincrono.md)

### Manual y despliegue

- [Manual de instalación y ejecución](MANUAL.md)
- [Documentación del despliegue](docs/despliegue.md)

## Región de trabajo en AWS

La infraestructura de SensorCampus se desplegará en la región
US East (N. Virginia), identificada como `us-east-1`.

Todos los recursos regionales del proyecto serán creados en esta
región, con el propósito de mantener centralizada la infraestructura,
facilitar su administración y controlar los costos asociados.

## Política de etiquetado de recursos AWS

Todos los recursos creados para SensorCampus deberán contar
con las siguientes etiquetas obligatorias:

- **Proyecto:** SensorCampus.
- **Owner:** Nombre del usuario IAM responsable de la
  creación del recurso.

Esta política permite identificar los recursos pertenecientes
al proyecto, establecer responsabilidades, facilitar la
administración de la infraestructura y apoyar el control
de costos en AWS.

## Configuración de AWS

- [Configuración de la cuenta AWS](docs/aws-cuenta.md)
- [Reconocimiento de servicios AWS](evidencias/aws-reconocimiento.md)
- [Evidencias de configuración AWS](evidencias/)

### Infraestructura y despliegue

- [Diagrama de red](docs/arquitectura/red.png)
- [Plan de red](docs/arquitectura/red.md)
- [Documentación del despliegue](docs/despliegue.md)
- [Mapa de recursos AWS](docs/despliegue/resource-map.png)
- [Reglas de entrada](docs/despliegue/security-group-inbound.png)
- [Reglas de salida](docs/despliegue/security-group-outbound.png)

## 10. Estado del proyecto

Hito 1 - Diseño de arquitectura y construcción de la aplicación base.

Proyecto en desarrollo.