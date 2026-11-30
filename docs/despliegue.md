# Despliegue de SensorCampus en AWS

## 1. Información general

- Proyecto: SensorCampus.
- Grupo: G06.
- Proveedor de infraestructura: Amazon Web Services.
- Región: us-east-1 (Norte de Virginia).
- Zona de disponibilidad: us-east-1a.
- Fecha de creación de la infraestructura: 29/11/2026.
- Estado actual: Infraestructura de red aprovisionada.
- Estado de la instancia EC2: Pendiente de creación.
- Fecha de despliegue de la aplicación: Pendiente.
- Dirección IPv4 pública de la instancia: Pendiente.

## 2. Recursos de infraestructura

### 2.1. VPC

- Nombre: sensorcampus-vpc.
- ID: vpc-02d617664b5c66b50.
- CIDR IPv4: 10.0.0.0/16.
- Estado: Available.
- DNS Hostnames: Habilitado.
- DNS Resolution: Habilitado.
- VPC predeterminada: No.

La VPC establece una red virtual independiente
para alojar los recursos de SensorCampus.

### 2.2. Subred pública

- Nombre previsto: sensorcampus-public-subnet.
- ID: subnet-066cfb342a651f74e.
- CIDR: 10.0.0.0/20.
- Zona de disponibilidad: us-east-1a.
- Tabla de rutas: sensorcampus-rt-public.

Esta subred alojará la instancia EC2 encargada
de ejecutar la aplicación mediante Docker Compose.

### 2.3. Subred privada

- Nombre previsto: sensorcampus-private-subnet.
- ID: subnet-0ca4f23799619609a.
- CIDR: 10.0.128.0/20.
- Zona de disponibilidad: us-east-1a.
- Tabla de rutas: sensorcampus-rt-private.

La subred privada queda reservada para futuras
ampliaciones de la arquitectura.

Durante el Hito 1 no se desplegarán recursos
en esta subred.

### 2.4. Internet Gateway

- Nombre: sensorcampus-igw.
- ID: igw-098d4e143d7a5efd7.
- Estado: Asociado a sensorcampus-vpc.

Permite la comunicación entre internet y los
recursos autorizados de la subred pública.

### 2.5. Tablas de enrutamiento

Tabla pública:

- Nombre: sensorcampus-rt-public.
- ID: rtb-0945d0c5e88c5d39c.
- Ruta local: 10.0.0.0/16.
- Ruta prevista hacia internet: 0.0.0.0/0
  mediante el Internet Gateway.

Tabla privada:

- Nombre: sensorcampus-rt-private.
- ID: rtb-0d043a3feeadc77cb.
- Ruta local prevista: 10.0.0.0/16.
- Sin ruta predeterminada hacia internet.

Tabla principal:

- Nombre: sensorcampus-rt-main.
- ID: rtb-0fbf4f231e8d93da9.
- Ruta local verificada: 10.0.0.0/16.
- Sin ruta predeterminada hacia internet.
- Sin asociación a las dos subredes actuales.

AWS creó automáticamente la tabla principal
durante el aprovisionamiento de la VPC.

Las subredes pública y privada cuentan con
asociaciones explícitas a sus respectivas
tablas de enrutamiento.

### 2.6. NAT Gateway

No se creó ningún NAT Gateway.

Esta decisión permite reducir los costos
de la infraestructura y mantener aislada
la subred privada de internet.

## 3. Grupo de seguridad

- Nombre: sensorcampus-sg.
- ID: sg-028d601ccda1c24ef.
- VPC: sensorcampus-vpc.
- Reglas de entrada: 2.
- Reglas de salida: 1.
- Estado: Creado y verificado.
- Asociación a EC2: Pendiente.

### 3.1. Reglas de seguridad

| Dirección | Protocolo | Puerto | Origen o destino | Justificación |
|---|---|---|---|---|
| Entrada | TCP | 80 | 0.0.0.0/0 | Permitir el acceso HTTP mediante Nginx. |
| Entrada | TCP | 22 | IPv4 autorizada /32 | Permitir la administración remota restringida. |
| Salida | Todos | Todos | 0.0.0.0/0 | Descargar dependencias, imágenes Docker y actualizaciones. |

No se configuraron reglas de entrada para
los puertos TCP 3000 y TCP 5432.

El puerto 3000 corresponde a la API REST
y el puerto 5432 a PostgreSQL.

Ambos servicios deberán comunicarse mediante
la red interna de Docker, sin publicar sus
puertos en la instancia EC2.

### 3.2. Etiquetas

- Name: sensorcampus-sg.
- Proyecto: SensorCampus.
- Owner: cristianbermeo.

## 4. Instancia EC2

Configuración prevista:

- Nombre: sensorcampus-ec2.
- Tipo de instancia: t3.micro.
- CPU: 2 vCPU.
- Memoria RAM: 1 GiB.
- Sistema operativo: Ubuntu Server 24.04 LTS.
- Almacenamiento propuesto: 10 GiB gp3.
- VPC: sensorcampus-vpc.
- Subred: sensorcampus-public-subnet.
- Security Group: sensorcampus-sg.
- Dirección IPv4 pública: Habilitada al crear.
- Par de llaves: kp-sensorcampus.
- Script de inicialización: infra/nube/user-data.sh.

Datos pendientes de diligenciar:

- ID de instancia:
- Dirección IPv4 pública:
- Fecha de creación:
- Fecha de despliegue:
- Estado final:

La instancia deberá permanecer detenida
(Stopped), no terminada, después de finalizar
las pruebas del Hito 1.

## 5. Arquitectura de ejecución

La aplicación se desplegará utilizando
Docker Engine y Docker Compose.

### Servicio proxy

- Tecnología: Nginx.
- Puerto del contenedor: 80.
- Puerto publicado: 80:80.

### Servicio api

- Tecnología: Node.js y Express.
- Puerto interno: 3000.
- Puerto publicado: Ninguno.

### Servicio db

- Tecnología: PostgreSQL.
- Puerto interno: 5432.
- Puerto publicado: Ninguno.
- Volumen persistente: pgdata.

Nginx será el único punto de entrada público
de la aplicación.

La API REST y PostgreSQL permanecerán aislados
del acceso directo desde internet.

Estado actual: Pendiente de implementación
y despliegue.

## 6. Pruebas de funcionamiento y aislamiento

Las siguientes pruebas deberán realizarse
desde un equipo externo a la instancia EC2.

### 6.1. Prueba de funcionamiento HTTP

Comando:

    curl.exe -i http://IP-PUBLICA/api/health

Resultado esperado:

- HTTP/1.1 200 OK.
- Respuesta de la API REST mediante Nginx.

Resultado obtenido: Pendiente.

Evidencia: despliegue/prueba-health.png.

### 6.2. Prueba de aislamiento de la API REST

Comando:

    curl.exe -m 5 http://IP-PUBLICA:3000/api/health

Resultado esperado:

- Tiempo de espera agotado (timeout).
- Sin acceso directo a la API REST.

Resultado obtenido: Pendiente.

Evidencia: despliegue/prueba-3000.png.

### 6.3. Prueba de aislamiento de PostgreSQL

Comando en PowerShell:

    Test-NetConnection IP-PUBLICA -Port 5432

Resultado esperado:

- TcpTestSucceeded: False.

Resultado obtenido: Pendiente.

Evidencia: despliegue/prueba-5432.png.

### 6.4. Verificación de contenedores

Comando dentro de EC2:

    docker compose ps

Resultado esperado:

- Contenedor proxy en ejecución.
- Contenedor api en ejecución y healthy.
- Contenedor db en ejecución y healthy.
- Únicamente el puerto 80 publicado al host.

Resultado obtenido: Pendiente.

Evidencia: despliegue/compose-ps.png.

### 6.5. Detención y reactivación de EC2

Después de realizar las pruebas, se deberá
detener la instancia EC2.

También se deberá verificar que la aplicación
funcione nuevamente después de iniciar la
instancia y utilizar su nueva dirección IP.

Estado final esperado: Stopped.

Resultado obtenido: Pendiente.

Evidencia: despliegue/stopped.png.

## 7. Estimación de costos

La estimación utiliza los valores de referencia
presentados por el profesor para us-east-1,
considerando un disco gp3 de 10 GiB y 730 horas
mensuales de funcionamiento.

### Escenario 1: Instancia encendida

- EC2 t3.micro: aproximadamente 7.60 USD/mes.
- IPv4 pública: aproximadamente 3.65 USD/mes.
- Almacenamiento gp3: aproximadamente 0.80 USD/mes.
- NAT Gateway: 0 USD.
- Balanceador administrado: 0 USD.

Costo mensual estimado: 12.05 USD.

### Escenario 2: Instancia detenida

- Procesamiento EC2: 0 USD.
- IPv4 pública automática liberada: 0 USD.
- Almacenamiento gp3: aproximadamente 0.80 USD/mes.

Costo mensual estimado: 0.80 USD.

### Comparación con el RNF de costo

- Presupuesto arquitectónico máximo: 20 USD/mes.
- Costo estimado con instancia encendida: 12.05 USD.
- Costo estimado con instancia detenida: 0.80 USD.

Ambos escenarios se encuentran por debajo
del umbral mensual definido en el RNF de costo.

Estos valores son estimaciones y no representan
una medición del consumo real.

Los costos adicionales por transferencia de
datos, respaldos, créditos de CPU excedentes
u otros servicios deberán verificarse.

### Consumo real de AWS

- Fecha de consulta:
- Consumo acumulado:
- Saldo de créditos disponible:

Pendiente de diligenciar después del despliegue.

## 8. Evidencias de infraestructura

### Mapa de recursos

![Mapa de recursos AWS](despliegue/resource-map.png)

### Reglas de entrada

![Reglas de entrada](despliegue/security-group-inbound.png)

### Reglas de salida

![Reglas de salida](despliegue/security-group-outbound.png)

### Detalles del grupo de seguridad

![Detalles del Security Group](despliegue/security-group-details.png)

### Etiquetas del grupo de seguridad

![Etiquetas](despliegue/security-group-tags.png)

## 9. Evidencias pendientes

- compose-ps.png.
- prueba-health.png.
- prueba-3000.png.
- prueba-5432.png.
- stopped.png.

Estas evidencias serán incorporadas después
del despliegue y la ejecución de las pruebas.

## 10. Documentos relacionados

- [Plan de red](arquitectura/red.md)
- [Diagrama de red](arquitectura/red.png)
- [Diagrama de despliegue](arquitectura/despliegue.png)
- [Requisitos no funcionales](rnf.md)
- [Configuración de cuenta AWS](aws-cuenta.md)

## 11. Conclusión

La infraestructura básica de red de SensorCampus
fue aprovisionada en AWS mediante una VPC
personalizada, dos subredes, un Internet Gateway,
tres tablas de enrutamiento y un grupo de seguridad.

La configuración del grupo de seguridad permite
restringir la exposición pública de los servicios
internos de la aplicación.

La implementación de la instancia EC2,
el despliegue de los contenedores y las pruebas
de funcionamiento y aislamiento se encuentran
pendientes de ejecución.