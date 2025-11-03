# Sistema de Gestión de Entidad Financiera

##  Descripción del Proyecto

Este proyecto consiste en el diseño e implementación de una base de datos para una institución financiera dedicada a proporcionar productos y servicios financieros (cuota social, aportes, créditos) para satisfacer las necesidades de sus asociados.

El sistema ha sido desarrollado como parte de un trabajo práctico académico que incluye el diseño conceptual, lógico y la implementación de una base de datos completa con procedimientos almacenados, triggers de auditoría y gestión de roles.

##  Objetivos

- Modernizar el sistema informático de la institución financiera
- Proporcionar una mejor gestión de la información de asociados y servicios
- Facilitar la comunicación con servicios propios y de terceros
- Implementar gestión de pagos, facturación electrónica y recibos electrónicos
- Establecer un sistema robusto de auditoría y seguridad

##  Arquitectura del Sistema

### Funcionalidades Principales

1. **Gestión de Asociados**: Registro y administración de datos personales
2. **Servicios Financieros**: Cuotas sociales, aportes y otros servicios
3. **Sistema de Créditos**: Gestión completa del ciclo de vida de créditos
4. **Cuentas Bancarias**: Manejo de cuentas de ahorro y corrientes
5. **Tarjetas**: Administración de tarjetas de débito y crédito
6. **Pagos**: Procesamiento de pagos y transferencias
7. **Servicios de Terceros**: Integración con proveedores externos

### Entidades Principales

- **Asociado**: Datos personales y de contacto de los socios
- **Cuenta**: Cuentas bancarias (ahorro/corriente)
- **Tarjeta**: Tarjetas de débito y crédito
- **Crédito**: Préstamos y financiamientos
- **Servicio**: Servicios ofrecidos (cuota social, aportes, etc.)
- **Pago**: Transacciones y pagos realizados
- **Transferencia**: Movimientos entre cuentas e instituciones

##  Estructura del Proyecto

```
├── 1. Enunciado.pdf                                    # Enunciado del proyecto
├── 2. Entidad_financiera.backup                        # Backup de la base de datos
├── 3. Entidad_financiera_script.sql                    # Script principal
├── 4. Entidad Financiera - Diagrama Entidad-Relación (DER).architect
├── 5. Entidad Financiera - Normalizado - Diagrama Entidad-Relación (DER).architect
├── 6. Cambios al normalizar.pdf                        # Cambios al DER al normalizar
├── 7. Normalizacion.drawio                             # Proceso de normalización
├── 8. Modelo Conceptual 1                              # Modelo conceptual
├── 9. Modelo Conceptual 2                              # Modelo conceptual (mejorado)
├── 10. Generacion de base de datos.sql                 # DDL - Creación de tablas
├── 11. Inserción de datos.sql                          # DML - Datos de prueba
└── README.md                                           # Este archivo
```

## Instalación y Configuración

### Prerrequisitos

- PostgreSQL 12+ 
- Cliente de base de datos (pgAdmin, DBeaver, etc.)
- Permisos de administrador en la base de datos

### Pasos de Instalación

1. **Crear la base de datos**:
   ```sql
   CREATE DATABASE entidad_financiera;
   ```

2. **Ejecutar script de creación**:
   ```bash
   psql -d entidad_financiera -f "10. Generacion de base de datos.sql"
   ```

3. **Insertar datos de prueba**:
   ```bash
   psql -d entidad_financiera -f "11. Inserción de datos.sql"
   ```

4. **Restaurar desde backup** (alternativo):
   ```bash
   pg_restore -d entidad_financiera "2. Entidad_financiera.backup"
   ```

## Funcionalidades Implementadas

### Primera Etapa - Diseño

- **Diseño Conceptual**
  - Esquema entidad/relación
  - Identificación de entidades, relaciones y atributos
  - Definición de claves primarias y foráneas

- **Diseño Lógico**
  - Esquema relacional normalizado
  - Transformaciones de entidades y relaciones
  - Proceso de normalización documentado

<img width="7320" height="4050" alt="8  Modelo Conceptual 1" src="https://github.com/user-attachments/assets/381ed865-7a74-466e-acfd-44d9e0340585" />

<img width="2973" height="1710" alt="9  Modelo Conceptual 2" src="https://github.com/user-attachments/assets/8c24ffaf-e1d8-41ef-b6f3-c36273573085" />

<img width="1618" height="943" alt="Captura de pantalla 2025-11-03 040618" src="https://github.com/user-attachments/assets/670f3e68-7e3c-4dd8-b119-fe57209914d7" />


### Segunda Etapa - Implementación

#### Procedimientos Almacenados
-  `pa_generar_cuotas.sql` - Generación de cuotas sociales
-  `pa_generar_planpago.sql` - Cálculo de planes de pago
-  `pa_rpt_op_gral.sql` - Reporte general de operaciones
-  `pa_rpt_op_socio.sql` - Reporte por socio
-  `pa_rpt_pagos_socio.sql` - Reporte de pagos específicos

#### Sistema de Auditoría
-  Triggers de auditoría para todas las tablas
-  Registro de altas, bajas y modificaciones
-  Trazabilidad temporal completa

#### Gestión de Seguridad
-  Roles y grupos de usuarios
-  Privilegios por servicio y proceso
-  Control de acceso granular

#### Servicios Cubiertos
1. **Generación de cuota social**
2. **Generación de aporte**
3. **Gestión de créditos**
4. **Procesamiento de pagos**
5. **Generación de comprobantes electrónicos**

## Modelo de Datos

### Características Principales

- **Normalización**: Base de datos normalizada hasta 3FN
- **Integridad Referencial**: Claves foráneas y constraints
- **Herencia**: Implementación de tarjetas (débito/crédito)
- **Relaciones Complejas**: Soporte para cuentas conjuntas
- **Auditoría**: Trazabilidad completa de cambios

### Relaciones Clave

- Un asociado puede tener múltiples cuentas
- Las cuentas pueden ser compartidas entre asociados
- Cada tarjeta pertenece a un asociado específico
- Los créditos generan cuotas con pagos asociados
- Los servicios tienen cuotas periódicas

## Seguridad y Auditoría

### Roles Implementados

- **Administrador**: Acceso completo al sistema
- **Operador_Cuotas**: Gestión de cuotas sociales y aportes
- **Operador_Creditos**: Manejo de créditos y pagos
- **Consultor**: Solo lectura de reportes
- **Cajero**: Procesamiento de pagos

### Auditoría

- **Triggers automáticos** en todas las tablas
- **Registro temporal** de cambios (INSERT, UPDATE, DELETE)
- **Identificación de usuario** responsable de cambios
- **Trazabilidad completa** para cumplimiento regulatorio

## Reportes Disponibles

1. **Operaciones Generales**: Vista consolidada de todas las operaciones
2. **Operaciones por Socio**: Historial específico por asociado
3. **Pagos Detallados**: Seguimiento de pagos por operación
4. **Estados de Cuenta**: Saldos y movimientos de cuentas
5. **Análisis de Créditos**: Performance crediticia

## Tecnologías Utilizadas

- **Base de Datos**: PostgreSQL
- **Modelado**: SQL Power Architect
- **Diagramación**: Draw.io
- **Control de Versiones**: Archivos SQL versionados
- **Documentación**: Markdown

---

**Nota**: Este sistema ha sido diseñado siguiendo las mejores prácticas de modelado de bases de datos y está orientado a satisfacer los requerimientos específicos de una entidad financiera cooperativa.
