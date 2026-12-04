
# Configuración de la cuenta AWS - SensorCampus

## 1. Información general

- Proyecto: SensorCampus.
- Grupo: G06.
- Asignatura: Arquitectura de Sistemas.
- Institución: Institución Universitaria Antonio José Camacho.
- Fecha de creación: 29 de noviembre de 2026.

## 2. Valores de referencia de la cuenta

- Nombre de la cuenta: ASI-G06-SensorCampus.
- Alias de la cuenta: asi-g06.
- Dirección de inicio de sesión:
  https://asi-g06.signin.aws.amazon.com/console
- Correo de la cuenta: [cabermeo@estudiante.uniajc.edu.co].
- Tipo de cuenta: Personal.
- Plan de AWS: Free account plan.
- Plan de soporte: Basic Support.
- Región de trabajo: us-east-1 (Norte de Virginia).

## 3. Seguridad y gestión de accesos

### Usuario raíz

El usuario raíz se reserva exclusivamente para
actividades administrativas que requieren permisos
especiales sobre la cuenta de AWS.

Se establece el uso de autenticación multifactor
(MFA) como mecanismo de protección y no se permite
el uso de claves de acceso programático del usuario
raíz.

### Usuarios IAM

Se crearon tres usuarios IAM, uno por cada integrante
del grupo:

- cristianbermeo.
- diegorivera.
- husayseiza.

Cada integrante dispone de credenciales individuales
para acceder a la consola de administración de AWS.

### Políticas de permisos

Las políticas iniciales asignadas a los usuarios son:

- ReadOnlyAccess.
- Billing.

Adicionalmente, se definieron políticas personalizadas
para solucionar las restricciones de autorización
identificadas durante la configuración:

- SensorCampus-MFA-SelfManagement.
- SensorCampus-EmailVerification.

Estas políticas permiten realizar las operaciones
necesarias de administración del MFA propio y
verificación de contactos de correo electrónico,
sin otorgar permisos administrativos generales.

### Política de contraseñas

- Longitud mínima: 14 caracteres.
- Al menos una letra mayúscula.
- Al menos una letra minúscula.
- Al menos un número.
- Al menos un carácter especial.
- Cambio de contraseña por parte del usuario habilitado.
- Cambio obligatorio de contraseña en el primer acceso.

## 4. Preferencias de facturación

Se configuraron los siguientes mecanismos de
supervisión de costos:

- AWS Free Tier Alerts.
- CloudWatch Billing Alerts.
- AWS Cost Explorer.

Estos mecanismos permiten consultar el consumo de
recursos y supervisar los costos asociados a la
infraestructura del proyecto.

## 5. Presupuesto de costos

- Nombre: presupuesto-G06.
- Tipo: Cost budget.
- Periodicidad: Mensual.
- Renovación: Recurrente.
- Método: Fijo.
- Presupuesto mensual: 1 USD.
- Tipo de activación de alertas: Actual.
- Destinatarios: Los tres integrantes del grupo.

### Umbrales de alerta

- 50 % del presupuesto: 0.50 USD.
- 80 % del presupuesto: 0.80 USD.
- 100 % del presupuesto: 1.00 USD.

El presupuesto permite notificar a los integrantes
cuando el consumo alcanza los umbrales establecidos.

Este mecanismo no detiene automáticamente los
recursos ni constituye un límite efectivo de gasto.

## 6. Tema de notificaciones

- Servicio: Amazon SNS.
- Nombre del tema: alertas-costos-G06.
- Tipo: Standard.
- Región: us-east-1.
- Protocolo de suscripción: Email.
- Destinatarios: Los tres integrantes del grupo.

El tema centraliza las notificaciones provenientes
de las alarmas de facturación y del monitor de
detección de anomalías de costo.

## 7. Alarmas de facturación

### Alarma primaria

- Nombre: alarma-cargos-1usd-G06.
- Servicio: Amazon CloudWatch.
- Métrica: EstimatedCharges.
- Estadística: Maximum.
- Periodo: 6 horas.
- Condición: Mayor que 1 USD.
- Puntos de datos: 1 de 1.
- Tema SNS: alertas-costos-G06.
- Región: us-east-1.

### Alarma secundaria

- Nombre: alarma-cargos-5usd-G06.
- Servicio: Amazon CloudWatch.
- Métrica: EstimatedCharges.
- Estadística: Maximum.
- Periodo: 6 horas.
- Condición: Mayor que 5 USD.
- Puntos de datos: 1 de 1.
- Tema SNS: alertas-costos-G06.
- Región: us-east-1.

La alarma secundaria funciona como mecanismo
adicional de advertencia ante un incremento
de los cargos estimados de la cuenta.

## 8. Detección de anomalías de costo

- Servicio: AWS Cost Anomaly Detection.
- Nombre del monitor: monitor-G06.
- Tipo de monitor: AWS Services.
- Método de administración: Managed by AWS.
- Alcance: Todos los servicios.
- Nombre de la suscripción: alertas-anomalias-G06.
- Frecuencia: Individual alerts.
- Umbral de anomalía: 1 USD sobre el gasto esperado.
- Canal de notificación: Amazon SNS.
- Tema SNS: alertas-costos-G06.

El monitor permite identificar desviaciones
respecto al comportamiento esperado de los costos
de los servicios utilizados en AWS.

## 9. Créditos disponibles

Información consultada el 29 de noviembre de 2026.

- Créditos iniciales AWS Free Tier: 100 USD.
- Créditos adicionales por AWS Budgets: 20 USD.
- Total de créditos disponibles: 120 USD.
- Créditos utilizados: 0 USD.
- Saldo restante estimado: 120 USD.
- Fecha de emisión: 29/11/2026.
- Fecha de vencimiento de los créditos: 29/11/2027.

La fecha de vencimiento de los créditos es
independiente de la fecha de finalización del
plan gratuito.

## 10. Región de trabajo

La infraestructura de SensorCampus se desplegará
en la región US East (N. Virginia), identificada
como us-east-1.

Los recursos regionales del proyecto serán
creados en esta región para facilitar su
administración y supervisión.

## 11. Política de etiquetado

Los recursos del proyecto deberán incluir las
siguientes etiquetas obligatorias:

- Proyecto: SensorCampus.
- Owner: Nombre del usuario IAM responsable
  de la creación del recurso.

La política de etiquetado permitirá identificar
los recursos del proyecto, establecer
responsabilidades y facilitar el control de costos.

## 12. Evidencias

- [Cuenta AWS](../evidencias/aws-cuenta.png)
- [MFA del usuario raíz](../evidencias/aws-mfa-raiz.png)
- [Usuarios IAM](../evidencias/aws-usuarios.png)
- [Presupuesto](../evidencias/aws-presupuesto.png)
- [Preferencias de facturación](../evidencias/aws-preferencias.png)
- [Alarmas de facturación](../evidencias/aws-alarmas.png)
- [Monitor de anomalías](../evidencias/aws-anomalias.png)
- [Reconocimiento de servicios](../evidencias/aws-reconocimiento.md)

## 13. Conclusión

La configuración inicial de la cuenta AWS de
SensorCampus establece mecanismos de seguridad,
control de accesos, supervisión del consumo y
notificación de costos.

Estos mecanismos constituyen la base para el
posterior despliegue de la infraestructura del
proyecto, aplicando el principio de mínimo
privilegio y una administración responsable
de los recursos disponibles.
