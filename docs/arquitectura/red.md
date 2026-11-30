
# Plan de red - SensorCampus

## 1. Objetivo

El plan de red de SensorCampus tiene como objetivo
establecer una infraestructura segura, organizada
y de bajo costo para el despliegue inicial del
proyecto en Amazon Web Services.

La configuración busca limitar la exposición de
los servicios internos y garantizar que el acceso
externo a la aplicación se realice mediante un
único punto de entrada HTTP.

## 2. Región y zona de disponibilidad

- Región: us-east-1 (Norte de Virginia).
- Zona de disponibilidad propuesta: us-east-1a.
- Número de zonas utilizadas: 1.

Se utiliza una sola zona de disponibilidad para
mantener una infraestructura sencilla y reducir
la complejidad del despliegue inicial.

Esta decisión no proporciona alta disponibilidad
entre zonas y deberá revisarse si los requisitos
de disponibilidad no pueden cumplirse.

## 3. Red virtual privada (VPC)

- Nombre: sensorcampus-vpc.
- Bloque CIDR IPv4: 10.0.0.0/16.

La VPC permite aislar los recursos de SensorCampus
dentro de una red virtual independiente de la
VPC predeterminada de AWS.

El direccionamiento seleccionado permite dividir
la red en subredes públicas y privadas, dejando
espacio disponible para futuras ampliaciones.

## 4. Subred pública

- Nombre: sensorcampus-public-subnet.
- CIDR IPv4: 10.0.0.0/20.
- Zona de disponibilidad: us-east-1a.

La subred pública alojará la instancia EC2
encargada de ejecutar la aplicación SensorCampus.

La instancia tendrá una dirección IPv4 pública
para permitir el acceso HTTP y la administración
remota mediante SSH.

## 5. Subred privada

- Nombre: sensorcampus-private-subnet.
- CIDR IPv4: 10.0.128.0/20.
- Zona de disponibilidad: us-east-1a.

La subred privada permanecerá sin recursos
desplegados durante el Hito 1.

Se reserva para futuras ampliaciones de la
arquitectura, como la separación del servicio
de base de datos de la instancia principal.

No contará con una ruta predeterminada hacia
internet ni con un NAT Gateway.

## 6. Internet Gateway

- Nombre: sensorcampus-igw.

El Internet Gateway se asociará a la VPC para
permitir la comunicación entre internet y los
recursos de la subred pública que dispongan
de una dirección IP pública y reglas de
seguridad autorizadas.

## 7. Tablas de enrutamiento

### 7.1. Tabla pública

- Nombre: sensorcampus-rt-public.
- Subred asociada: sensorcampus-public-subnet.
- Destino 10.0.0.0/16: local.
- Destino 0.0.0.0/0: Internet Gateway.

La ruta local permite la comunicación dentro
de la VPC.

La ruta predeterminada hacia el Internet Gateway
permite la comunicación de la instancia pública
con internet, sujeta a las reglas de seguridad.

### 7.2. Tabla privada

- Nombre: sensorcampus-rt-private.
- Subred asociada: sensorcampus-private-subnet.
- Destino 10.0.0.0/16: local.

La tabla privada no tendrá una ruta
predeterminada hacia internet.

Se mantiene la comunicación local dentro de la
VPC para futuras ampliaciones de la infraestructura.

### 7.3. Tabla de enrutamiento principal

- Nombre: sensorcampus-rt-main.
- ID: rtb-0fbf4f231e8d93da9.
- Destino 10.0.0.0/16: local.
- Estado de la ruta: Active.

La tabla principal fue creada automáticamente
por AWS durante el aprovisionamiento de la VPC.

Las dos subredes del proyecto cuentan con
asociaciones explícitas a sus respectivas
tablas de enrutamiento.

La tabla principal se conserva como configuración
predeterminada de la VPC, sin una ruta hacia
internet.

## 8. Grupo de seguridad

- Nombre: sensorcampus-sg.
- Recurso asociado: sensorcampus-ec2.

### 8.1. Regla de entrada HTTP

- Protocolo: TCP.
- Puerto: 80.
- Origen: 0.0.0.0/0.
- Acción: Permitir.

Justificación:

Permite a los usuarios y sensores simulados
comunicarse con SensorCampus mediante Nginx.

Es el único puerto de la aplicación expuesto
públicamente a internet durante el Hito 1.

### 8.2. Regla de entrada SSH

- Protocolo: TCP.
- Puerto: 22.
- Origen: Dirección IPv4 pública autorizada /32.
- Acción: Permitir.

Justificación:

Permite administrar la instancia EC2, instalar
dependencias, desplegar los contenedores y
consultar el estado de los servicios.

El acceso se restringe a una dirección IP
autorizada y no se permite desde 0.0.0.0/0.

### 8.3. Puerto de la API REST

- Protocolo: TCP.
- Puerto: 3000.
- Regla de entrada pública: No configurada.

Justificación:

La API REST recibe solicitudes exclusivamente
a través de Nginx mediante la red interna
de Docker.

No es necesario exponer directamente el
puerto 3000 a internet.

### 8.4. Puerto de PostgreSQL

- Protocolo: TCP.
- Puerto: 5432.
- Regla de entrada pública: No configurada.

Justificación:

PostgreSQL recibe conexiones desde la API REST
mediante la red interna de Docker.

El puerto 5432 no debe estar disponible desde
internet, evitando la exposición directa del
servicio de base de datos.

### 8.5. Reglas de salida

- Protocolo: Todos.
- Destino: 0.0.0.0/0.
- Acción: Permitir.

Justificación:

Permite realizar actualizaciones del sistema
operativo, descargar imágenes Docker, acceder
a repositorios de código y resolver las
dependencias necesarias para el despliegue.

Esta configuración podrá restringirse en
futuras etapas de endurecimiento de seguridad.

## 9. Comunicaciones internas

### Nginx hacia API REST

- Origen: Contenedor proxy.
- Destino: Contenedor api.
- Protocolo: HTTP / JSON.
- Puerto: TCP 3000.

Nginx actúa como punto de entrada y reenvía
las solicitudes a la API REST mediante la red
interna de Docker.

### API REST hacia PostgreSQL

- Origen: Contenedor api.
- Destino: Contenedor db.
- Protocolo: PostgreSQL sobre TCP.
- Puerto: 5432.

La API registra y consulta la información
ambiental sin exponer PostgreSQL a internet.

### PostgreSQL hacia almacenamiento persistente

- Origen: Contenedor db.
- Destino: Volumen Docker pgdata.
- Mecanismo: Montaje de volumen.

El volumen permite conservar la información
almacenada al detener o recrear el contenedor.

No sustituye una estrategia de respaldo y
restauración ante la pérdida del servidor.

## 10. Aislamiento de servicios

Se establecen dos barreras de protección:

- El grupo de seguridad de AWS no permite
  conexiones entrantes a los puertos 3000 y 5432.

- Docker Compose únicamente publica el puerto 80
  del contenedor Nginx.

Los servicios api y db no utilizan la propiedad
ports de Docker Compose.

De esta manera, los servicios internos no
disponen de un acceso público directo.

## 11. Consideraciones de costo

La infraestructura inicial utilizará una sola
instancia EC2 de tipo t3.micro.

No se aprovisionarán los siguientes recursos:

- NAT Gateway.
- Amazon RDS.
- Balanceadores administrados de AWS.
- Instancias EC2 adicionales.

Esta decisión busca mantener un costo reducido
durante la etapa inicial del proyecto.

Los costos serán supervisados mediante AWS
Budgets, CloudWatch y Cost Anomaly Detection.

## 12. Verificación del aislamiento

Después del despliegue se ejecutarán las
siguientes pruebas desde un equipo externo:

- Acceso HTTP al puerto 80:
  respuesta HTTP 200 en /api/health.

- Acceso directo al puerto 3000:
  conexión no disponible o timeout.

- Acceso directo al puerto 5432:
  TcpTestSucceeded igual a False.

Los resultados reales se documentarán en
docs/despliegue.md junto con sus evidencias.

## 13. Alcance del Hito 1

Este plan representa la infraestructura inicial
de SensorCampus.

La arquitectura objetivo contempla servicios
adicionales como RabbitMQ, Redis, Worker,
Prometheus y Grafana, los cuales se incorporarán
progresivamente en etapas posteriores.

## 14. Diagramas asociados

- [Diagrama de red](red.png)
- [Archivo editable del diagrama de red](red.drawio)
- [Diagrama de despliegue](despliegue.png)
- [Archivo editable de despliegue](despliegue.drawio)

## 15. Estado

La infraestructura básica de red fue aprovisionada
en AWS el 29 de noviembre de 2026.

Se crearon los siguientes recursos:

- VPC personalizada.
- Subred pública.
- Subred privada.
- Internet Gateway.
- Tabla de enrutamiento pública.
- Tabla de enrutamiento privada.
- Tabla de enrutamiento principal.
- Grupo de seguridad personalizado.

Se verificaron las reglas de entrada y salida
del grupo de seguridad.

Queda pendiente la creación de la instancia EC2,
la implementación de la aplicación, el despliegue
y las pruebas de funcionamiento y aislamiento.

[Evidencia del mapa de recursos](../despliegue/resource-map.png)