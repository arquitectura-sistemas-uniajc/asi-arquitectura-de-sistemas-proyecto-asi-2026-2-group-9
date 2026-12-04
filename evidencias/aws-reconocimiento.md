# Reconocimiento de servicios AWS

## Información general

- Proyecto: SensorCampus.
- Grupo: G06.
- Cuenta AWS: ASI-G06-SensorCampus.
- Región de trabajo: us-east-1 (Norte de Virginia).
- Fecha de reconocimiento: 29 de noviembre de 2026.

## 1. Amazon EC2

Amazon Elastic Compute Cloud (EC2) es un servicio que
permite aprovisionar servidores virtuales en la nube
para ejecutar aplicaciones y servicios.

### Tipos de instancia consultados

- t3.nano: 2 vCPU, 0.5 GiB de RAM.
- t3.micro: 2 vCPU, 1 GiB de RAM.
- t3.small: 2 vCPU, 2 GiB de RAM.
- t3.medium: 2 vCPU, 4 GiB de RAM.
- t3.large: 2 vCPU, 8 GiB de RAM.

De acuerdo con la información consultada en la consola,
las instancias t3.micro y t3.small son elegibles para
el plan gratuito de AWS.

### Instancia seleccionada

- Tipo de instancia: t3.micro.
- CPU virtual: 2 vCPU.
- Memoria RAM: 1 GiB.
- Arquitectura: x86_64.
- Rendimiento de red: hasta 5 Gbps.
- Precio bajo demanda Linux: 0.0104 USD por hora.
- Sistema operativo propuesto: Ubuntu Server 24.04 LTS.
- Elegible para el plan gratuito: Sí.

### Justificación de la selección

Se selecciona la instancia t3.micro por ser la de menor
capacidad elegible para el plan gratuito entre las
instancias consultadas y por ajustarse a la propuesta
de despliegue inicial del proyecto.

En esta instancia se ejecutarán Nginx, la API REST
desarrollada con Node.js y Express, y PostgreSQL,
mediante Docker Compose.

Esta selección busca reducir el consumo de recursos
y mantener un equilibrio entre capacidad de
procesamiento y costos de infraestructura.

La capacidad de la instancia será validada mediante
pruebas de funcionamiento y rendimiento.

## 2. Amazon S3

Amazon Simple Storage Service (S3) es un servicio
de almacenamiento de objetos que permite guardar
archivos y copias de seguridad en la nube.

### Nombre propuesto del bucket

sensorcampus-g06-uniajc-2026-backups

### Finalidad

El bucket estará destinado al almacenamiento futuro
de copias de seguridad de la información ambiental
registrada por SensorCampus.

El nombre propuesto identifica el proyecto, el grupo,
la institución, el año y la finalidad del recurso.

Su disponibilidad global deberá verificarse antes
de realizar su creación.

## 3. Amazon RDS

Amazon Relational Database Service (RDS) es un
servicio administrado que facilita la implementación,
operación y mantenimiento de bases de datos
relacionales en AWS.

### Motores identificados en la consola

Motores habilitados:

- Amazon Aurora compatible con PostgreSQL.
- MySQL.
- PostgreSQL.
- MariaDB.
- Microsoft SQL Server.

Motores deshabilitados en la configuración
actual de la cuenta:

- Amazon Aurora compatible con MySQL.
- Oracle Database.
- IBM Db2.

### Motor seleccionado para SensorCampus

PostgreSQL.

### Justificación de la selección

PostgreSQL es el motor de base de datos definido
en la arquitectura de SensorCampus.

Permitirá almacenar información de sensores,
mediciones ambientales, agregaciones históricas
y alertas generadas por el sistema.

Además, permite implementar estrategias de
particionamiento temporal y retención de datos,
conforme a las decisiones arquitectónicas
establecidas en el ADR-002.

Durante el Hito 1, PostgreSQL se ejecutará mediante
Docker dentro de la instancia EC2, sin aprovisionar
una base de datos administrada en Amazon RDS.

## 4. Amazon VPC

Amazon Virtual Private Cloud (VPC) permite establecer
redes virtuales dentro de AWS, administrar subredes
y controlar la comunicación entre los recursos
desplegados.

### Información de la red consultada

- Región: us-east-1 (Norte de Virginia).
- Identificador VPC: vpc-085d5a565399811b8.
- Número de subredes predeterminadas: 6.
- Número de zonas de disponibilidad: 6.
- Estado de las subredes: Available.
- Tipo de subredes: Públicas.
- Asignación automática de IPv4 pública: Habilitada.
- Direcciones IPv4 disponibles por subred: 4091.

### Distribución de las subredes

- us-east-1a: 172.31.0.0/20.
- us-east-1b: 172.31.64.0/20.
- us-east-1c: 172.31.16.0/20.
- us-east-1d: 172.31.32.0/20.
- us-east-1e: 172.31.48.0/20.
- us-east-1f: 172.31.80.0/20.

### Análisis de la configuración

La red consultada dispone de seis subredes
predeterminadas distribuidas en seis zonas de
disponibilidad de la región us-east-1.

Todas las subredes presentan acceso público a
internet y tienen habilitada la asignación
automática de direcciones IPv4 públicas.

Asimismo, comparten la misma tabla de enrutamiento
y lista de control de acceso a la red.

### Aplicación en SensorCampus

Para el despliegue de SensorCampus se diseñará
una VPC personalizada, independiente de la red
predeterminada de AWS.

La red del proyecto estará compuesta inicialmente
por una subred pública y una subred privada,
permitiendo establecer controles de acceso y
reducir la exposición innecesaria de los
servicios internos.

Durante el reconocimiento de Amazon VPC no se
crearon ni modificaron recursos de red.

## 5. Billing and Cost Management

AWS Billing and Cost Management permite consultar
el consumo de servicios, administrar créditos,
configurar presupuestos y supervisar los costos
asociados a la cuenta.

### Información de créditos

- Plan de la cuenta: Free account plan.
- Créditos iniciales AWS Free Tier: 100 USD.
- Créditos adicionales por AWS Budgets: 20 USD.
- Total de créditos disponibles: 120 USD.
- Total de créditos utilizados: 0 USD.
- Saldo restante estimado: 120 USD.
- Fecha de emisión: 29/11/2026.
- Fecha de vencimiento de los créditos: 29/11/2027.
- Estado de los créditos: Active.

La fecha de vencimiento de los créditos no debe
confundirse con la fecha de finalización del
plan gratuito de AWS.

### Control de costos

La cuenta dispone de los mecanismos de supervisión
configurados durante el taller:

- Presupuesto mensual de 1 USD.
- Alertas de presupuesto del 50 %, 80 % y 100 %.
- Alarmas de facturación de 1 USD y 5 USD.
- Tema de notificaciones mediante Amazon SNS.
- Monitor de detección de anomalías de costo.
- Alertas de uso de la capa gratuita.

## Conclusión

El reconocimiento de los servicios de AWS permitió
identificar las alternativas tecnológicas necesarias
para el despliegue de SensorCampus, considerando
las características de la arquitectura, los recursos
disponibles y las restricciones de costos.

La selección de EC2, PostgreSQL y Amazon VPC
constituye la base de la infraestructura inicial
del proyecto.

Durante el procedimiento de reconocimiento no
se aprovisionaron recursos de infraestructura.