
# Despliegue en AWS — SensorCampus

## 1. Información general del despliegue

- Proyecto: SensorCampus.
- Proveedor de nube: Amazon Web Services (AWS).
- Región: us-east-1 (Norte de Virginia).
- Zona de disponibilidad: us-east-1a.
- Fecha del despliegue: 1 de diciembre de 2026.
- Estado actual de la instancia: Detenida (Stopped).
- Dirección IPv4 pública durante las pruebas: 18.213.192.186.
- Sistema operativo: Ubuntu Server 24.04 LTS.
- Tipo de instancia: t3.micro.
- Capacidad de procesamiento: 2 vCPU.
- Memoria RAM: 1 GiB.
- Almacenamiento previsto: 10 GiB EBS gp3.

La dirección IPv4 pública es dinámica, por lo que puede cambiar cuando se vuelva a iniciar la instancia.

## 2. Recursos implementados en AWS

Para el despliegue de SensorCampus se utilizaron los siguientes recursos:

- VPC: sensorcampus-vpc.
- CIDR de la VPC: 10.0.0.0/16.
- Subred pública: sensorcampus-public-subnet.
- CIDR de la subred pública: 10.0.0.0/20.
- Subred privada: sensorcampus-private-subnet.
- CIDR de la subred privada: 10.0.128.0/20.
- Internet Gateway: sensorcampus-igw.
- Tabla de enrutamiento pública: sensorcampus-rt-public.
- Tabla de enrutamiento privada: sensorcampus-rt-private.
- Tabla de enrutamiento principal: sensorcampus-rt-main.
- Grupo de seguridad: sensorcampus-sg.
- Instancia EC2: sensorcampus-ec2.
- Par de llaves SSH: kp-sensorcampus.

La instancia EC2 se encuentra ubicada en la subred pública. La subred privada se mantiene reservada para futuras ampliaciones de la arquitectura.

No se utilizaron NAT Gateway, Amazon RDS ni direcciones IP elásticas, con el propósito de reducir los costos del despliegue inicial.

## 3. Arquitectura de despliegue

SensorCampus se desplegó utilizando Docker Engine y Docker Compose sobre una instancia EC2 con Ubuntu Server.

La implementación inicial está conformada por tres contenedores:

### Proxy inverso — proxy

- Tecnología: Nginx 1.27-alpine.
- Puerto publicado: TCP 80.
- Función: recibir solicitudes HTTP, servir la interfaz web y reenviar las solicitudes hacia la API REST.

### API REST — api

- Tecnología: Node.js 24-alpine y Express.
- Puerto interno: TCP 3000.
- Función: procesar solicitudes, consultar sensores y registrar mediciones ambientales.
- No cuenta con un puerto publicado hacia internet.

### Base de datos — db

- Tecnología: PostgreSQL 17-alpine.
- Puerto interno: TCP 5432.
- Función: almacenar los sensores y las mediciones ambientales.
- No cuenta con un puerto publicado hacia internet.
- Utiliza el volumen persistente datos.

### Segmentación de redes Docker

Se implementaron tres redes independientes:

- publica: conectada al contenedor proxy.
- aplicacion: conecta los contenedores proxy y api.
- datos: conecta los contenedores api y db.

Las redes aplicacion y datos se encuentran configuradas como internas, lo que permite limitar la comunicación de los componentes y evitar la exposición directa de los servicios de aplicación y almacenamiento.

### Diagrama de arquitectura de despliegue

![Arquitectura de despliegue de SensorCampus](arquitectura/despliegue.png)

## 4. Grupo de seguridad

El grupo de seguridad sensorcampus-sg controla las comunicaciones de entrada y salida de la instancia EC2.

### Reglas de entrada

- HTTP — TCP 80.
  - Origen: 0.0.0.0/0.
  - Justificación: permite acceder públicamente a la aplicación web mediante el proxy inverso Nginx.

- SSH — TCP 22.
  - Origen: dirección IPv4 pública autorizada del administrador con máscara /32.
  - Justificación: permite administrar remotamente la instancia mediante autenticación con llave privada.

No se configuraron reglas de entrada para los puertos TCP 3000 y TCP 5432, debido a que corresponden a servicios internos de la aplicación.

### Reglas de salida

- Tipo: todo el tráfico.
- Destino: 0.0.0.0/0.
- Justificación: permite descargar las imágenes de Docker, instalar dependencias y realizar actualizaciones del sistema operativo.

### Evidencia del grupo de seguridad

![Reglas de entrada](despliegue/security-group-inbound.png)

![Reglas de salida](despliegue/security-group-outbound.png)

## 5. Procedimiento de despliegue

El despliegue se realizó mediante las siguientes actividades:

1. Creación de la infraestructura de red en AWS.
2. Configuración del grupo de seguridad.
3. Creación del par de llaves SSH.
4. Creación de la instancia EC2.
5. Instalación automática de Docker mediante el script infra/nube/user-data.sh.
6. Conexión remota a Ubuntu mediante SSH.
7. Transferencia del código del repositorio oficial mediante SCP.
8. Configuración del archivo .env en el servidor.
9. Configuración del puerto HTTP 80.
10. Construcción y ejecución de los contenedores mediante Docker Compose.
11. Verificación del funcionamiento de la aplicación desde internet.
12. Realización de pruebas de aislamiento de puertos.
13. Detención de la instancia EC2 para reducir costos.

El archivo .env y la llave privada SSH se mantienen fuera del repositorio por motivos de seguridad.

El comando utilizado para desplegar la aplicación fue:

```bash
docker compose up -d --build
```

Posteriormente, se verificó el estado de los servicios mediante:

```bash
docker compose ps
```

Los contenedores api y db presentaron estado healthy, mientras que el contenedor proxy se encontró en ejecución y con el puerto TCP 80 publicado.

## 6. Pruebas de funcionamiento y aislamiento

Las pruebas externas se realizaron desde un computador fuera de la instancia EC2, utilizando la dirección IPv4 pública asignada durante el despliegue.

### Prueba 1. Acceso mediante Nginx

Comando ejecutado:

```bash
curl -i http://18.213.192.186/api/health
```

- Resultado esperado: HTTP 200 OK.
- Resultado obtenido: HTTP 200 OK.
- Estado: satisfactorio.

Esta prueba permite verificar que la API puede atender solicitudes externas a través del proxy inverso Nginx.

![Prueba de funcionamiento de la API](despliegue/prueba-health.png)

### Prueba 2. Aislamiento de la API REST

Comando ejecutado:

```bash
curl --max-time 5 http://18.213.192.186:3000/api/health
```

- Resultado esperado: tiempo de espera agotado.
- Resultado obtenido: conexión no establecida.
- Estado: satisfactorio.

La API REST no se encuentra expuesta directamente a internet, debido a que su puerto no está publicado en Docker ni autorizado en el grupo de seguridad.

![Prueba de aislamiento del puerto 3000](despliegue/prueba-3000.png)

### Prueba 3. Aislamiento de PostgreSQL

Comando ejecutado desde PowerShell:

```powershell
Test-NetConnection 18.213.192.186 -Port 5432
```

- Resultado esperado: TcpTestSucceeded : False.
- Resultado obtenido: TcpTestSucceeded : False.
- Estado: satisfactorio.

Esta prueba permite comprobar que la base de datos no puede recibir conexiones TCP directas desde internet.

![Prueba de aislamiento del puerto 5432](despliegue/prueba-5432.png)

## 7. Evidencias del despliegue

### Mapa de recursos de la VPC

El mapa de recursos permite identificar la VPC, las subredes, las tablas de enrutamiento y el Internet Gateway implementados.

![Mapa de recursos de AWS](despliegue/resource-map.png)

### Contenedores en ejecución

Se comprobó que los tres servicios de SensorCampus se encontraban en funcionamiento.

![Estado de Docker Compose](despliegue/compose-ps.png)

### Aplicación funcionando en AWS

Se verificó el acceso a la interfaz web mediante la dirección IPv4 pública de la instancia EC2.

![SensorCampus funcionando en AWS](despliegue/sensorcampus-aws.png)

### Instancia EC2 detenida

Después de realizar las pruebas, se detuvo la instancia para reducir el consumo de recursos y conservar la infraestructura para la sustentación.

![Instancia EC2 detenida](despliegue/stopped.png)

## 8. Estimación de costos

La estimación se realiza utilizando precios de referencia bajo demanda de AWS en la región us-east-1, sin aplicar créditos promocionales.

Se considera un mes promedio de 730 horas y un volumen EBS gp3 de 10 GiB.

### Instancia encendida durante todo el mes

- Instancia EC2 t3.micro:
  - Precio por hora: USD 0,0104.
  - Costo mensual: USD 7,59.

- Almacenamiento EBS gp3:
  - Precio por GB al mes: USD 0,08.
  - Capacidad: 10 GiB.
  - Costo mensual: USD 0,80.

- Dirección IPv4 pública:
  - Precio por hora: USD 0,005.
  - Costo mensual: USD 3,65.

Costo mensual total estimado: USD 12,04.

### Instancia detenida durante todo el mes

- Procesamiento EC2: USD 0,00.
- Dirección IPv4 pública de asignación automática: USD 0,00.
- Almacenamiento EBS: USD 0,80.

Costo mensual total estimado: USD 0,80.

Los valores anteriores corresponden a una estimación y no incluyen impuestos, transferencia adicional de datos, excedentes de créditos de CPU u otros servicios que puedan generar cargos.

### Comparación con el RNF de costo

El requisito no funcional de costo establece un presupuesto máximo mensual de USD 20.

El costo mensual estimado de USD 12,04 se encuentra por debajo del límite establecido, con un margen disponible de USD 7,96.

Por lo tanto, la arquitectura inicial satisface el umbral económico según la estimación realizada, aunque su cumplimiento efectivo debe verificarse mediante los datos de facturación de AWS.

### Consumo real

- Consumo acumulado según AWS Billing: PENDIENTE DE CONSULTAR.
- Fecha de consulta: PENDIENTE.

### Estrategia de optimización

Para reducir los costos se establecieron las siguientes medidas:

- Utilizar una única instancia EC2 t3.micro.
- Ejecutar los servicios mediante contenedores Docker.
- Evitar servicios administrados innecesarios.
- No utilizar NAT Gateway.
- No asignar direcciones IP elásticas.
- Detener la instancia cuando no se encuentre en uso.
- Monitorear los costos mediante AWS Budgets, CloudWatch y Cost Anomaly Detection.

## 9. Recuperación del despliegue

La infraestructura se conserva en estado detenido para permitir su utilización durante la sustentación del proyecto.

Para recuperar el servicio se debe iniciar la instancia EC2, consultar su nueva dirección IPv4 pública y verificar el estado de los contenedores.

Si los contenedores no se inician automáticamente, se debe ejecutar:

```bash
cd ~/sensorcampus
docker compose up -d
```

Posteriormente se debe comprobar el acceso a la aplicación mediante el puerto 80.

Estado de la prueba de recuperación en AWS: pendiente de ejecución.

## 10. Evidencias del despliegue en EC2 y pruebas de aislamiento

A continuación se presentan las evidencias obtenidas durante el despliegue de la aplicación en Amazon EC2 y la ejecución de las pruebas de aislamiento de los servicios.

### Capturas de evidencia

![Evidencia 1](despliegue/evidencias-ec2/Evidencia-1.jpeg)

![Evidencia 2](despliegue/evidencias-ec2/Evidencia-2.jpeg)

![Evidencia 3](despliegue/evidencias-ec2/Evidencia-3.jpeg)

![Evidencia 4](despliegue/evidencias-ec2/Evidencia-4.jpeg)

![Evidencia 5](despliegue/evidencias-ec2/Evidencia-5.jpeg)

![Evidencia 6](despliegue/evidencias-ec2/Evidencia-6.jpeg)

![Evidencia 7](despliegue/evidencias-ec2/Evidencia-7.jpeg)

## 11. Conclusión

El despliegue inicial de SensorCampus permitió comprobar la ejecución de una aplicación contenerizada sobre una infraestructura de nube utilizando Amazon Web Services.

La implementación presenta una separación entre el acceso público, la lógica de aplicación y el almacenamiento de datos mediante redes Docker independientes y reglas de seguridad en AWS.

Las pruebas de funcionamiento y aislamiento permiten verificar que el acceso público se realiza mediante Nginx, sin exponer directamente los puertos de la API REST y PostgreSQL.

La infraestructura implementada constituye la base para futuras ampliaciones de la arquitectura, incluyendo mecanismos de procesamiento asíncrono, almacenamiento en caché, observabilidad y escalabilidad.

Finalmente, la instancia EC2 se mantiene detenida para reducir los costos y conservar los recursos necesarios para la sustentación del proyecto.
