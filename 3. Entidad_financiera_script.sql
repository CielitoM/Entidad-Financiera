/*
GRUPO 1  

INTEGRANTES  
-AGÜERO VERA, MANUEL ANTONIO – 5393431
-LAMAS LEZCANO, LUCAS DANIEL – 4630144
-MELGAREJO BAEZ, MARIA CIELITO – 5574506
-TORRES MARECOS, IAN ALEXANDER – 4896613

INDICE:

1. Escribir disparadores (Trigger’s) del tipo auditoria para todas las tablas de la estructura y que registren las altas, bajas y modificaciones de los datos.

Triggers (21)  
1. cliente  
2. proveedor  
3. servicio_tercero  
4. tipo_servicio  
5. servicio  
6. institucion_externa  
7. cuenta  
8. cuota  
9. transferencia  
10. asociado  
11. pago_servicio_tercero  
12. asociado_servicio  
13. cuota_servicio  
14. pago_servicio  
15. credito  
16. tarjeta_debito  
17. tarjeta  
18. tarjeta_credito  
19. ingreso  
20. pago_cuota_credito  
21. asociado_cuenta  



Procedimientos y reportes (5)  
1. Un procedimiento almacenado que permita generar los montos de las cuotas sociales para los asociados, sobre la estructura diseñada (pa_generar_cuotas.sql).

2. Un procedimiento almacenado que permita generar un plan de pago que reciba como parámetro el monto del crédito, el interés anual y el plazo en meses, simulando un cálculo lineal para establecer el monto final (pa_generar_planpago.sql).

3. Un reporte de todas las operaciones de crédito realizadas en un determinado rango de tiempo (pa_rpt_op_gral.sql). [con vista]

4. Un reporte de todas las operaciones de crédito realizadas en un determinado rango de tiempo para un determinado socio (pa_rpt_op_socio.sql). [con vista]

5. Un reporte de todos los pagos realizados sobre una operación de crédito específicos (pa_rpt_pagos_socio.sql). [con vista]

Roles y permisos (1)  
1. Creación del rol `oficial_de_cuota_social_y_aportes` con los permisos necesarios para operar sobre cuotas sociales y aportes.

*/

-----------------------------------------------Auditoría para Cliente
create schema audit;

CREATE TABLE audit.Cliente_audit (
    id_audit SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(20) NOT NULL CHECK (operacion IN ('INSERCIÓN', 'ACTUALIZACIÓN', 'BORRADO')),
    responsable VARCHAR(100) NOT NULL,
    ruc VARCHAR(20) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    apellido VARCHAR(50) NOT NULL,
    fecha_nacimiento DATE NOT NULL,
    correo VARCHAR(100) NOT NULL,
    direccion VARCHAR(100) NOT NULL,
    telefono VARCHAR(20) NOT NULL
);
COMMENT ON TABLE audit.Cliente_audit IS 'Auditoría de cambios en la tabla public.cliente';
-- Trigger para auditoría de tabla cliente

CREATE OR REPLACE FUNCTION public.registrar_audit_cliente()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE') THEN
        INSERT INTO audit.Cliente_audit (
            operacion,
            responsable,
            ruc, nombre, apellido, fecha_nacimiento, correo, direccion, telefono
        ) VALUES (
            'BORRADO',
            current_user,
            OLD.ruc, OLD.nombre, OLD.apellido, OLD.fecha_nacimiento, OLD.correo, OLD.direccion, OLD.telefono
        );
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO audit.Cliente_audit (
            operacion,
            responsable,
            ruc, nombre, apellido, fecha_nacimiento, correo, direccion, telefono
        ) VALUES (
            'ACTUALIZACIÓN',
            current_user,
            NEW.ruc, NEW.nombre, NEW.apellido, NEW.fecha_nacimiento, NEW.correo, NEW.direccion, NEW.telefono
        );
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.Cliente_audit (
            operacion,
            responsable,
            ruc, nombre, apellido, fecha_nacimiento, correo, direccion, telefono
        ) VALUES (
            'INSERCIÓN',
            current_user,
            NEW.ruc, NEW.nombre, NEW.apellido, NEW.fecha_nacimiento, NEW.correo, NEW.direccion, NEW.telefono
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- Vincular el trigger
CREATE TRIGGER trigger_audit_cliente
AFTER INSERT OR UPDATE OR DELETE ON public.cliente
FOR EACH ROW EXECUTE FUNCTION public.registrar_audit_cliente();


-----------------------------------------------Auditoría para Proveedor
CREATE TABLE audit.Proveedor_audit (
    id_audit SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(20) NOT NULL CHECK (operacion IN ('INSERCIÓN', 'ACTUALIZACIÓN', 'BORRADO')),
    responsable VARCHAR(100) NOT NULL,
    id_proveedor INTEGER NOT NULL,
    nombre VARCHAR(50) NOT NULL
);
COMMENT ON TABLE audit.Proveedor_audit IS 'Auditoría de cambios en la tabla public.proveedor';

-- Trigger para auditoría de tabla proveedor
CREATE OR REPLACE FUNCTION public.auditar_proveedor()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE') THEN
        INSERT INTO audit.Proveedor_audit (operacion, responsable, id_proveedor, nombre)
        VALUES ('BORRADO', current_user, OLD.id_proveedor, OLD.nombre);
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO audit.Proveedor_audit (operacion, responsable, id_proveedor, nombre)
        VALUES ('ACTUALIZACIÓN', current_user, NEW.id_proveedor, NEW.nombre);
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.Proveedor_audit (operacion, responsable, id_proveedor, nombre)
        VALUES ('INSERCIÓN', current_user, NEW.id_proveedor, NEW.nombre);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auditar_proveedor
AFTER INSERT OR UPDATE OR DELETE ON public.proveedor
FOR EACH ROW EXECUTE FUNCTION public.auditar_proveedor();


-----------------------------------------------Auditoría para Servicio_Tercero
CREATE TABLE audit.Servicio_Tercero_audit (
    id_audit SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(20) NOT NULL CHECK (operacion IN ('INSERCIÓN', 'ACTUALIZACIÓN', 'BORRADO')),
    responsable VARCHAR(100) NOT NULL,
    id_servicio_tercero INTEGER NOT NULL,
    id_proveedor INTEGER NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    descripcion VARCHAR(150)
);
COMMENT ON TABLE audit.Servicio_Tercero_audit IS 'Auditoría de cambios en la tabla public.servicio_tercero';

-- Trigger para auditoría de tabla servicio_tercero
CREATE OR REPLACE FUNCTION public.auditar_servicio_tercero()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE') THEN
        INSERT INTO audit.Servicio_Tercero_audit (operacion, responsable, id_servicio_tercero, id_proveedor, nombre, descripcion)
        VALUES ('BORRADO', current_user, OLD.id_servicio_tercero, OLD.id_proveedor, OLD.nombre, OLD.descripcion);
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO audit.Servicio_Tercero_audit (operacion, responsable, id_servicio_tercero, id_proveedor, nombre, descripcion)
        VALUES ('ACTUALIZACIÓN', current_user, NEW.id_servicio_tercero, NEW.id_proveedor, NEW.nombre, NEW.descripcion);
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.Servicio_Tercero_audit (operacion, responsable, id_servicio_tercero, id_proveedor, nombre, descripcion)
        VALUES ('INSERCIÓN', current_user, NEW.id_servicio_tercero, NEW.id_proveedor, NEW.nombre, NEW.descripcion);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auditar_servicio_tercero
AFTER INSERT OR UPDATE OR DELETE ON public.servicio_tercero
FOR EACH ROW EXECUTE FUNCTION public.auditar_servicio_tercero();


-----------------------------------------------Auditoría para Tipo_Servicio
CREATE TABLE audit.Tipo_Servicio_audit (
    id_audit SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(20) NOT NULL CHECK (operacion IN ('INSERCIÓN', 'ACTUALIZACIÓN', 'BORRADO')),
    responsable VARCHAR(100) NOT NULL,
    id_tipo_servicio INTEGER NOT NULL,
    tipo VARCHAR(50) NOT NULL,
    descripcion VARCHAR(150)
);
COMMENT ON TABLE audit.Tipo_Servicio_audit IS 'Auditoría de cambios en la tabla public.tipo_servicio';

-- Trigger para auditoría de tabla tipo_servicio
CREATE OR REPLACE FUNCTION public.auditar_tipo_servicio()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE') THEN
        INSERT INTO audit.Tipo_Servicio_audit (operacion, responsable, id_tipo_servicio, tipo, descripcion)
        VALUES ('BORRADO', current_user, OLD.id_tipo_servicio, OLD.tipo, OLD.descripcion);
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO audit.Tipo_Servicio_audit (operacion, responsable, id_tipo_servicio, tipo, descripcion)
        VALUES ('ACTUALIZACIÓN', current_user, NEW.id_tipo_servicio, NEW.tipo, NEW.descripcion);
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.Tipo_Servicio_audit (operacion, responsable, id_tipo_servicio, tipo, descripcion)
        VALUES ('INSERCIÓN', current_user, NEW.id_tipo_servicio, NEW.tipo, NEW.descripcion);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auditar_tipo_servicio
AFTER INSERT OR UPDATE OR DELETE ON public.tipo_servicio
FOR EACH ROW EXECUTE FUNCTION public.auditar_tipo_servicio();

-----------------------------------------------Auditoría para Servicio
CREATE TABLE audit.Servicio_audit (
    id_audit SERIAL PRIMARY KEY,
    fecha_hora TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(20) NOT NULL CHECK (operacion IN ('INSERCIÓN', 'ACTUALIZACIÓN', 'BORRADO')),
    responsable VARCHAR(100) NOT NULL,
    id_servicio INTEGER NOT NULL,
    nombre VARCHAR(100) NOT NULL,
    costo NUMERIC(12,2) NOT NULL,
    frecuencia VARCHAR(20) NOT NULL,
    vencimiento_dia INTEGER NOT NULL,
    multa_base NUMERIC(12,2) DEFAULT 0.00,
    id_tipo_servicio INTEGER NOT NULL
);
COMMENT ON TABLE audit.Servicio_audit IS 'Auditoría de cambios en la tabla public.servicio';
-- Trigger para auditoría de servicio
CREATE OR REPLACE FUNCTION public.auditar_servicio()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE') THEN
        INSERT INTO audit.Servicio_audit (operacion, responsable, id_servicio, nombre, costo, frecuencia, vencimiento_dia, multa_base, id_tipo_servicio)
        VALUES ('BORRADO', current_user, OLD.id_servicio, OLD.nombre, OLD.costo, OLD.frecuencia, OLD.vencimiento_dia, OLD.multa_base, OLD.id_tipo_servicio);
    ELSIF (TG_OP = 'UPDATE') THEN
        INSERT INTO audit.Servicio_audit (operacion, responsable, id_servicio, nombre, costo, frecuencia, vencimiento_dia, multa_base, id_tipo_servicio)
        VALUES ('ACTUALIZACIÓN', current_user, NEW.id_servicio, NEW.nombre, NEW.costo, NEW.frecuencia, NEW.vencimiento_dia, NEW.multa_base, NEW.id_tipo_servicio);
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.Servicio_audit (operacion, responsable, id_servicio, nombre, costo, frecuencia, vencimiento_dia, multa_base, id_tipo_servicio)
        VALUES ('INSERCIÓN', current_user, NEW.id_servicio, NEW.nombre, NEW.costo, NEW.frecuencia, NEW.vencimiento_dia, NEW.multa_base, NEW.id_tipo_servicio);
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auditar_servicio
AFTER INSERT OR UPDATE OR DELETE ON public.servicio
FOR EACH ROW EXECUTE FUNCTION public.auditar_servicio();

-----------------------------------------------Auditoría para tarjeta_debito


/*
 * Creación de la tabla auditora de tarjeta_debito
 */
create table audit.tarjeta_debito_auditoria
(
	like public.tarjeta_debito,
	fecha_auditoria timestamp,
	operacion varchar(6),
	usuario varchar
);

/*
 * Guarda los datos de la fila vieja en caso de que el trigger
 * sea arrojado por una función 'delete' o 'update'
 * y los datos de la nueva fila insertada en caso de insert
 */
create or replace function public.auditar_tarjeta_debito() 
	returns trigger
	language plpgsql
as $$
begin
	if (tg_op = 'DELETE' or tg_op = 'UPDATE') then
		insert into audit.tarjeta_debito_auditoria (
			id_tarjeta,
			id_asociado,
			pin,
			id_cuenta,
			limite_extraccion_diario,
			fecha_auditoria,
			operacion,
			usuario
		)
		values (
			old.id_tarjeta,
			old.id_asociado,
			old.pin,
			old.id_cuenta,
			old.limite_extraccion_diario,
			now(),
			tg_op,
			current_user
		);
	else 
		insert into audit.tarjeta_debito_auditoria (
			id_tarjeta,
			id_asociado,
			pin,
			id_cuenta,
			limite_extraccion_diario,
			fecha_auditoria,
			operacion,
			usuario
		)
		values (
			new.id_tarjeta,
			new.id_asociado,
			new.pin,
			new.id_cuenta,
			new.limite_extraccion_diario,
			now(),
			tg_op,
			current_user
		);
	end if;
	return null;
end;
$$;

/*
 * Trigger lanzado después de cada actualización, inserción o borrado
 */
create trigger tr_tarjeta_debito
after update or insert or delete
on public.tarjeta_debito
for each row
execute procedure public.auditar_tarjeta_debito();

/*
 * Casos de prueba
 */
-- Insertar nueva tarjeta en superclase
INSERT INTO public.tarjeta (
	id_tarjeta, nro_tarjeta, fecha_emision, fecha_vencimiento, estado, id_asociado
) VALUES (
	11, '1234567890123456', '2025-06-05', '2028-06-05', 'activa', 7
);

-- Insertar tarjeta débito asociada a la nueva tarjeta
INSERT INTO public.tarjeta_debito (
	id_tarjeta, id_cuenta, id_asociado, pin, limite_extraccion_diario
) VALUES (
	11, 20, 7, '4321', 1500.00
);

-- Actualización de prueba (modificar el límite de extracción de la tarjeta 5)
UPDATE public.tarjeta_debito
SET limite_extraccion_diario = 1800.00
WHERE id_tarjeta = 5;

-- Eliminación de prueba (eliminar la tarjeta 6)
DELETE FROM public.tarjeta_debito
WHERE id_tarjeta = 6;

-- Verificación en la tabla auditora
SELECT * FROM audit.tarjeta_debito_auditoria
ORDER BY fecha_auditoria;

-----------------------------------------------Auditoría para tarjeta_credito
/*
 * Creación de la tabla auditora de tarjeta_credito
 */
CREATE TABLE audit.tarjeta_credito_auditoria
(
	LIKE public.tarjeta_credito,
	fecha_auditoria TIMESTAMP,
	operacion VARCHAR(6),
	usuario VARCHAR
);

/*
 * Función que guarda los datos afectados en la tabla auditora
 */
CREATE OR REPLACE FUNCTION public.auditar_tarjeta_credito() 
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
	IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
		INSERT INTO audit.tarjeta_credito_auditoria (
			id_tarjeta,
			id_credito,
			limite_credito,
			saldo,
			fecha_cierre,
			fecha_vencimiento_pago,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			OLD.id_tarjeta,
			OLD.id_credito,
			OLD.limite_credito,
			OLD.saldo,
			OLD.fecha_cierre,
			OLD.fecha_vencimiento_pago,
			NOW(),
			TG_OP,
			current_user
		);
	ELSE
		INSERT INTO audit.tarjeta_credito_auditoria (
			id_tarjeta,
			id_credito,
			limite_credito,
			saldo,
			fecha_cierre,
			fecha_vencimiento_pago,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			NEW.id_tarjeta,
			NEW.id_credito,
			NEW.limite_credito,
			NEW.saldo,
			NEW.fecha_cierre,
			NEW.fecha_vencimiento_pago,
			NOW(),
			TG_OP,
			current_user
		);
	END IF;
	RETURN NULL;
END;
$$;

/*
 * Trigger lanzado tras operaciones en la tabla
 */
CREATE TRIGGER tr_tarjeta_credito
AFTER INSERT OR UPDATE OR DELETE
ON public.tarjeta_credito
FOR EACH ROW
EXECUTE FUNCTION public.auditar_tarjeta_credito();

/*
 * Casos de prueba
 */
-- Insertar crédito necesario para la tarjeta_credito
INSERT INTO public.credito (
	id_credito, id_asociado, monto, estado, tipo_credito, tipo_interes, interes_anual, plazo_meses, garantia, fecha_solicitud, fecha_aprobacion, fecha_emision
) VALUES (
	301, 1, 15000.00, 'activo', 'tarjeta', 'fijo', 12.50, 24, 'Garantía estándar', '2025-05-01', '2025-05-05', '2025-05-06'
);

-- Inserción en tarjeta_credito (ya con crédito existente)
INSERT INTO public.tarjeta_credito (
	id_tarjeta, id_credito, limite_credito, saldo, fecha_cierre, fecha_vencimiento_pago
) VALUES (
	1, 301, 10000.00, 2500.00, '2025-06-10', '2025-06-25'
);

-- Actualización de prueba
UPDATE public.tarjeta_credito
SET saldo = 1500.00
WHERE id_tarjeta = 1 AND id_credito = 301;

-- Eliminación de prueba
DELETE FROM public.tarjeta_credito
WHERE id_tarjeta = 1 AND id_credito = 301;

-- Verificación en la tabla auditora
SELECT * FROM audit.tarjeta_credito_auditoria
ORDER BY fecha_auditoria;

-----------------------------------------------Auditoría para tarjeta
/*
 * Creación de la tabla auditora de tarjeta
 */
CREATE TABLE audit.tarjeta_auditoria
(
	LIKE public.tarjeta,
	fecha_auditoria TIMESTAMP,
	operacion VARCHAR(6),
	usuario VARCHAR
);

/*
 * Función que guarda los datos afectados en la tabla auditora
 */
CREATE OR REPLACE FUNCTION public.auditar_tarjeta() 
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
	IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
		INSERT INTO audit.tarjeta_auditoria (
			id_tarjeta,
			id_asociado,
			nro_tarjeta,
			fecha_emision,
			fecha_vencimiento,
			estado,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			OLD.id_tarjeta,
			OLD.id_asociado,
			OLD.nro_tarjeta,
			OLD.fecha_emision,
			OLD.fecha_vencimiento,
			OLD.estado,
			NOW(),
			TG_OP,
			current_user
		);
	ELSE
		INSERT INTO audit.tarjeta_auditoria (
			id_tarjeta,
			id_asociado,
			nro_tarjeta,
			fecha_emision,
			fecha_vencimiento,
			estado,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			NEW.id_tarjeta,
			NEW.id_asociado,
			NEW.nro_tarjeta,
			NEW.fecha_emision,
			NEW.fecha_vencimiento,
			NEW.estado,
			NOW(),
			TG_OP,
			current_user
		);
	END IF;
	RETURN NULL;
END;
$$;

/*
 * Trigger lanzado tras operaciones en la tabla
 */
CREATE TRIGGER tr_tarjeta
AFTER INSERT OR UPDATE OR DELETE
ON public.tarjeta
FOR EACH ROW
EXECUTE FUNCTION public.auditar_tarjeta();

/*
 * Casos de prueba
 */
-- Insertar nueva tarjeta en superclase
INSERT INTO public.tarjeta (
	id_tarjeta, nro_tarjeta, fecha_emision, fecha_vencimiento, estado, id_asociado
) VALUES (
	12, '1234567890123456', '2025-06-05', '2028-06-05', 'activa', 7
);

-- Actualización de prueba
UPDATE public.tarjeta
SET estado = 'bloqueada'
WHERE id_tarjeta = 12;

-- Eliminación de prueba
DELETE FROM public.tarjeta
WHERE id_tarjeta = 12;

-- Verificación en la tabla auditora
SELECT * FROM audit.tarjeta_auditoria
ORDER BY fecha_auditoria;

-----------------------------------------------Auditoría de ingreso
/*
 * Creación de la tabla auditora de ingreso
 */
CREATE TABLE audit.ingreso_auditoria
(
	LIKE public.ingreso,
	fecha_auditoria TIMESTAMP,
	operacion VARCHAR(6),
	usuario VARCHAR
);

/*
 * Función que guarda los datos afectados en la tabla auditora
 */
CREATE OR REPLACE FUNCTION public.auditar_ingreso() 
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
	IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
		INSERT INTO audit.ingreso_auditoria (
			id_ingreso,
			id_cuenta,
			fecha,
			descripcion,
			monto,
			fuente_origen,
			medio_pago,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			OLD.id_ingreso,
			OLD.id_cuenta,
			OLD.fecha,
			OLD.descripcion,
			OLD.monto,
			OLD.fuente_origen,
			OLD.medio_pago,
			NOW(),
			TG_OP,
			current_user
		);
	ELSE
		INSERT INTO audit.ingreso_auditoria (
			id_ingreso,
			id_cuenta,
			fecha,
			descripcion,
			monto,
			fuente_origen,
			medio_pago,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			NEW.id_ingreso,
			NEW.id_cuenta,
			NEW.fecha,
			NEW.descripcion,
			NEW.monto,
			NEW.fuente_origen,
			NEW.medio_pago,
			NOW(),
			TG_OP,
			current_user
		);
	END IF;
	RETURN NULL;
END;
$$;

/*
 * Trigger lanzado tras operaciones en la tabla
 */
CREATE TRIGGER tr_ingreso
AFTER INSERT OR UPDATE OR DELETE
ON public.ingreso
FOR EACH ROW
EXECUTE FUNCTION public.auditar_ingreso();

/*
 * Casos de prueba
 */
-- Inserción de prueba
INSERT INTO public.ingreso (
	id_ingreso, id_cuenta, fecha, descripcion, monto, fuente_origen, medio_pago
) VALUES (
	1, 6, '2025-06-01', 'Donación mensual', 500000.00, 'Donante externo', 'Transferencia bancaria'
);

-- Actualización de prueba
UPDATE public.ingreso
SET monto = 550000.00
WHERE id_ingreso = 1;

-- Eliminación de prueba
DELETE FROM public.ingreso
WHERE id_ingreso = 1;

-- Verificación en la tabla auditora
SELECT * FROM audit.ingreso_auditoria
ORDER BY fecha_auditoria;

-----------------------------------------------Auditoría para pago_cuota_credito

/*
 * Creación de la tabla auditora de pago_cuota_credito
 */
CREATE TABLE audit.pago_cuota_credito_auditoria
(
	LIKE public.pago_cuota_credito,
	fecha_auditoria TIMESTAMP,
	operacion VARCHAR(6),
	usuario VARCHAR
);

/*
 * Función que guarda los datos afectados en la tabla auditora
 */
CREATE OR REPLACE FUNCTION public.auditar_pago_cuota_credito() 
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
	IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
		INSERT INTO audit.pago_cuota_credito_auditoria (
			id_pago_cuota_credito,
			id_cuota,
			fecha_emision,
			medio_de_pago,
			monto,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			OLD.id_pago_cuota_credito,
			OLD.id_cuota,
			OLD.fecha_emision,
			OLD.medio_de_pago,
			OLD.monto,
			NOW(),
			TG_OP,
			current_user
		);
	ELSE
		INSERT INTO audit.pago_cuota_credito_auditoria (
			id_pago_cuota_credito,
			id_cuota,
			fecha_emision,
			medio_de_pago,
			monto,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			NEW.id_pago_cuota_credito,
			NEW.id_cuota,
			NEW.fecha_emision,
			NEW.medio_de_pago,
			NEW.monto,
			NOW(),
			TG_OP,
			current_user
		);
	END IF;
	RETURN NULL;
END;
$$;

/*
 * Trigger lanzado tras operaciones en la tabla
 */
CREATE TRIGGER tr_pago_cuota_credito
AFTER INSERT OR UPDATE OR DELETE
ON public.pago_cuota_credito
FOR EACH ROW
EXECUTE FUNCTION public.auditar_pago_cuota_credito();

/*
 * Casos de prueba
 */
--Insertar en cuota
--Inserción de cuotas.
INSERT INTO public.cuota (id_cuota, nro_cuota, fecha_vencimiento, monto_total, estado, multa, id_credito)
VALUES
(1001, 1, '2024-06-01', 200000.00, 'pendiente', 0.00, 1);
-- Inserción de prueba
INSERT INTO public.pago_cuota_credito (
	id_pago_cuota_credito, id_cuota,
	fecha_emision, medio_de_pago, monto
) VALUES (
	300, 1001, '2025-06-02', 'efectivo', 800000.00
);

-- Actualización de prueba
UPDATE public.pago_cuota_credito
SET monto = 850000.00
WHERE id_pago_cuota_credito = 1;

-- Eliminación de prueba
DELETE FROM public.pago_cuota_credito
WHERE id_pago_cuota_credito = 1;

-- Verificación en la tabla auditora
SELECT * FROM audit.pago_cuota_credito_auditoria
ORDER BY fecha_auditoria;

-----------------------------------------------Auditoría para asociado_cuenta

/*
 * Creación de la tabla auditora de asociado_cuenta
 */
CREATE TABLE audit.asociado_cuenta_auditoria
(
	LIKE public.asociado_cuenta,
	fecha_auditoria TIMESTAMP,
	operacion VARCHAR(6),
	usuario VARCHAR
);

/*
 * Función que guarda los datos afectados en la tabla auditora
 */
CREATE OR REPLACE FUNCTION public.auditar_asociado_cuenta() 
RETURNS trigger
LANGUAGE plpgsql
AS $$
BEGIN
	IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
		INSERT INTO audit.asociado_cuenta_auditoria (
			id_asociado,
			id_cuenta,
			tipo_titularidad,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			OLD.id_asociado,
			OLD.id_cuenta,
			OLD.tipo_titularidad,
			NOW(),
			TG_OP,
			current_user
		);
	ELSE
		INSERT INTO audit.asociado_cuenta_auditoria (
			id_asociado,
			id_cuenta,
			tipo_titularidad,
			fecha_auditoria,
			operacion,
			usuario
		)
		VALUES (
			NEW.id_asociado,
			NEW.id_cuenta,
			NEW.tipo_titularidad,
			NOW(),
			TG_OP,
			current_user
		);
	END IF;
	RETURN NULL;
END;
$$;

/*
 * Trigger lanzado tras operaciones en la tabla
 */
CREATE TRIGGER tr_asociado_cuenta
AFTER INSERT OR UPDATE OR DELETE
ON public.asociado_cuenta
FOR EACH ROW
EXECUTE FUNCTION public.auditar_asociado_cuenta();

/*
 * Casos de prueba
 */
 --Insertar cliente nuevo
 INSERT INTO cliente (
	ruc, nombre, apellido, fecha_nacimiento, correo, direccion, telefono
) VALUES (
	'80012345-9', 'María', 'González', '1992-08-15',
	'maria.gonzalez@example.com', 'Calle Falsa 123, Asunción',
	'0981122334'
);

--Insertar asociado para el cliente
INSERT INTO asociado (
	id_asociado, ruc, fecha_registro, fecha_baja
) VALUES (
	21, '80012345-9', '2025-06-05', NULL
);

--Insertar una cuenta nueva
INSERT INTO cuenta (
	id_cuenta, nro_cuenta, tipo_cuenta, saldo, estado, fecha_apertura
) VALUES (
	31, '002789456321', 'caja_ahorro', 500000.00, 'activa', '2025-06-05'
);

-- Inserción de prueba
INSERT INTO public.asociado_cuenta (
	id_asociado, id_cuenta, tipo_titularidad
) VALUES (
	21, 31, 'titular'
);

-- Actualización de prueba (rol → si existe la columna 'rol', si no, ajusta)
UPDATE public.asociado_cuenta
SET tipo_titularidad = 'autorizado'
WHERE id_asociado = 21 AND id_cuenta = 31;

-- Eliminación de prueba
DELETE FROM public.asociado_cuenta
WHERE id_asociado = 21 AND id_cuenta = 31;

-- Verificación en la tabla auditora
SELECT * FROM audit.asociado_cuenta_auditoria
ORDER BY fecha_auditoria;

-----------------------------------------------Auditoría para institucion_externa
/*
 * Creación de la tabla auditora de institucion_externa
 */

create table audit.institucion_externa_auditoria
(
	like institucion_externa,
	fecha_auditoria timestamp,
	operacion varchar(6),
	usuario varchar
);

/*
 * Guarda los datos de la fila vieja en caso de que el trigger
 * sea arrojado por una función 'delete' o 'update'
 * y los datos de la nueva fila insertada en caso de insert
 */
create or replace function public.auditar_institucion_externa() 
	returns trigger
	language plpgsql
as $$
begin
	if (tg_op = 'DELETE' or tg_op = 'UPDATE') then
		insert into audit.institucion_externa_auditoria (id_institucion_externa, nombre, tipo, ruc, fecha_auditoria, operacion, usuario)
		values (old.id_institucion_externa,
				old.nombre, 
				old.tipo, 
				old.ruc, 
				now(), 
				tg_op,
				current_user);
	else 
		insert into audit.institucion_externa_auditoria (id_institucion_externa, nombre, tipo, ruc, fecha_auditoria, operacion, usuario)
		values (new.id_institucion_externa, 
				new.nombre, 
				new.tipo, 
				new.ruc, 
				now(), 
				tg_op,
				current_user);
	end if;
	return null;
end;
$$;

/*
 * Trigger lanzado después de cada actualización, inserción o borrado
 */
create trigger tr_institucion_externa
after update or insert or delete
on public.institucion_externa
for each row
execute procedure public.auditar_institucion_externa();
/*
 * Casos de prueba
 */
select * 
from audit.institucion_externa_auditoria;

insert into public.institucion_externa (id_institucion_externa, nombre, tipo, ruc)
values (
		(
		select max(ie.id_institucion_externa) + 1 
		from public.institucion_externa ie limit 1
		),
		'Sallustro',
		'ZAPATERIA',
		'8742829-3'
	   );

update public.institucion_externa ie
set tipo = 'calzados'
where ie.id_institucion_externa =   (
									select max(ie2.id_institucion_externa) 
									from public.institucion_externa ie2
									);

delete from public.institucion_externa 
where id_institucion_externa =  (
								select max(ie2.id_institucion_externa) 
								from public.institucion_externa ie2
								);

-----------------------------------------------Auditoría para cuenta

/*
 * Creación de la tabla auditora de cuenta
 */
create table audit.cuenta_auditoria
(
	like cuenta,
	fecha_auditoria timestamp,
	operacion varchar(6),
	usuario varchar
);

/*
 * Guarda los datos de la fila vieja en caso de que el trigger
 * sea arrojado por una función 'delete' o 'update'
 * y los datos de la nueva fila insertada en caso de insert
 */
create or replace function public.auditar_cuenta() 
	returns trigger
	language plpgsql
as $$
begin
	if (tg_op = 'DELETE' or tg_op = 'UPDATE') then
		insert into audit.cuenta_auditoria (id_cuenta, nro_cuenta, tipo_cuenta, saldo, estado, fecha_apertura, fecha_auditoria, operacion, usuario)
		values (old.id_cuenta, 
				old.nro_cuenta, 
				old.tipo_cuenta, 
				old.saldo, 
				old.estado, 
				old.fecha_apertura, 
				now(), 
				tg_op,
				current_user);
	else 
		insert into audit.cuenta_auditoria (id_cuenta, nro_cuenta, tipo_cuenta, saldo, estado, fecha_apertura, fecha_auditoria, operacion, usuario)
		values (new.id_cuenta, 
				new.nro_cuenta, 
				new.tipo_cuenta, 
				new.saldo, 
				new.estado, 
				new.fecha_apertura, 
				now(), 
				tg_op,
				current_user);
	end if;
	return null;
end;
$$;

/*
 * Trigger lanzado después de cada actualización, inserción o borrado
 */
create trigger tr_cuenta
after update or insert or delete
on public.cuenta
for each row
execute procedure public.auditar_cuenta();

/*
 * Casos de prueba
 */
select * 
from audit.cuenta_auditoria;

insert into public.cuenta (id_cuenta, nro_cuenta, tipo_cuenta, saldo, estado, fecha_apertura)
select
  max(c.id_cuenta) + 1,
  'CU-10001',
  'corriente',
  max(c.saldo) + 1000000,
  'activa',
  current_date
from public.cuenta c
limit 1;


update public.cuenta c
set estado = 'inactiva'
where c.id_cuenta = (
					select max(c2.id_cuenta) 
					from public.cuenta c2
					);

delete from public.cuenta c 
where c.id_cuenta =   (
					select max(c.id_cuenta) 
					from public.cuenta c
					);

-----------------------------------------------Auditoría para cuota

/*
 * Creación de la tabla auditora de cuota
 */
create table audit.cuota_auditoria
(
	like cuota,
	fecha_auditoria timestamp,
	operacion varchar(6),
	usuario varchar
);

/*
 * Guarda los datos de la fila vieja en caso de que el trigger
 * sea arrojado por una función 'delete' o 'update'
 * y los datos de la nueva fila insertada en caso de insert
 */
create or replace function public.auditar_cuota() 
	returns trigger
	language plpgsql
as $$
begin
	if (tg_op = 'DELETE' or tg_op = 'UPDATE') then
		insert into audit.cuota_auditoria (id_cuota, nro_cuota, fecha_vencimiento, monto_total, estado, multa, id_credito, fecha_auditoria, operacion, usuario)
		values (old.id_cuota, 
				old.nro_cuota, 
				old.fecha_vencimiento, 
				old.monto_total, 
				old.estado, 
				old.multa, 
				old.id_credito, 
				now(), 
				tg_op,
				current_user);
	else 
		insert into audit.cuota_auditoria (id_cuota, nro_cuota, fecha_vencimiento, monto_total, estado, multa, id_credito, fecha_auditoria, operacion, usuario)
		values (new.id_cuota, 
				new.nro_cuota, 
				new.fecha_vencimiento, 
				new.monto_total, 
				new.estado, 
				new.multa, 
				new.id_credito, 
				now(), 
				tg_op,
				current_user);
	end if;
	return null;
end;
$$;

/*
 * Trigger lanzado después de cada actualización, inserción o borrado
 */
create trigger tr_cuota
after update or insert or delete
on public.cuota
for each row
execute procedure public.auditar_cuota();

/*
 * Casos de prueba
 */
select * 
from audit.cuota_auditoria;

insert into public.cuota (id_cuota, nro_cuota, fecha_vencimiento, monto_total, estado, multa, id_credito)
select 
  (select max(id_cuota) + 1 from public.cuota),
  1,
  '2027-03-27',
  120000.00,
  'pendiente',
  0.00,
  (select min(id_credito) from public.credito);


update public.cuota c
set estado = 'pagada'
where c.id_credito = (
					select min(cr.id_credito) 
					from public.credito cr
					)
	  and c.nro_cuota = 1;

delete from public.cuota c 
where c.id_credito = (
					 select min(cr.id_credito) 
					 from credito cr
					 )
	  and c.nro_cuota = 1;

-----------------------------------------------Auditoría para transferencia

/*
 * Creación de la tabla auditora de transferencia
 */
create table audit.transferencia_auditoria
(
	like transferencia,
	fecha_auditoria timestamp,
	operacion varchar(6),
	usuario varchar
);

/*
 * Guarda los datos de la fila vieja en caso de que el trigger
 * sea arrojado por una función 'delete' o 'update'
 * y los datos de la nueva fila insertada en caso de insert
 */
create or replace function public.auditar_transferencia() 
	returns trigger
	language plpgsql
as $$
begin
	if (tg_op = 'DELETE' or tg_op = 'UPDATE') then
		insert into audit.transferencia_auditoria (id_transferencia, id_cuenta, monto, fecha, tipo, motivo, id_institucion_externa, fecha_auditoria, operacion, usuario)
		values (old.id_transferencia,
				old.id_cuenta,
				old.monto, 
				old.fecha, 
				old.tipo, 
				old.motivo,
				old.id_institucion_externa,
				now(), 
				tg_op,
				current_user);
	else 
		insert into audit.transferencia_auditoria (id_transferencia, id_cuenta, monto, fecha, tipo, motivo, id_institucion_externa, fecha_auditoria, operacion, usuario)
		values (new.id_transferencia,
				new.id_cuenta,
				new.monto, 
				new.fecha, 
				new.tipo, 
				new.motivo,
				new.id_institucion_externa,
				now(), 
				tg_op,
				current_user);
	end if;
	return null;
end;
$$;

/*
 * Trigger lanzado después de cada actualización, inserción o borrado
 */
create trigger tr_transferencia
after update or insert or delete
on public.transferencia
for each row
execute procedure public.auditar_transferencia();
/*
 * Casos de prueba
 */
select * 
from audit.transferencia_auditoria;

insert into public.transferencia (id_cuenta, monto, fecha, tipo, motivo, id_institucion_externa)
values (
		(
		select max(c.id_cuenta) 
		from public.cuenta c limit 1
		),
		200000.00,
		current_date,
		'saliente',
	    'transferencia entre cuentas personales',
	    (
		select max(ie.id_institucion_externa) 
		from public.institucion_externa ie limit 1
		)
	   );

update public.transferencia
set fecha = '2071-04-13'
where id_transferencia = (
					      select max(t.id_transferencia) 
						  from public.transferencia t
						 );

delete from public.transferencia 
where id_transferencia = (
					      select max(t.id_transferencia) 
						  from public.transferencia t
						 );

-----------------------------------------------Auditoría para asociado

/*
 * Creación de la tabla auditora de transferencia
 */
create table audit.asociado_auditoria
(
	like asociado,
	fecha_auditoria timestamp,
	operacion varchar(6),
	usuario varchar
);

/*
 * Guarda los datos de la fila vieja en caso de que el trigger
 * sea arrojado por una función 'delete' o 'update'
 * y los datos de la nueva fila insertada en caso de insert
 */
create or replace function public.auditar_asociado() 
	returns trigger
	language plpgsql
as $$
begin
	if (tg_op = 'DELETE' or tg_op = 'UPDATE') then
		insert into audit.asociado_auditoria (id_asociado, ruc, fecha_registro, fecha_baja, fecha_auditoria, operacion, usuario)
		values (old.id_asociado,
				old.ruc,
				old.fecha_registro, 
				old.fecha_baja, 
				now(), 
				tg_op,
				current_user);
	else 
		insert into audit.asociado_auditoria (id_asociado, ruc, fecha_registro, fecha_baja, fecha_auditoria, operacion, usuario)
		values (new.id_asociado,
				new.ruc,
				new.fecha_registro, 
				new.fecha_baja, 
				now(), 
				tg_op,
				current_user);
	end if;
	return null;
end;
$$;

/*
 * Trigger lanzado después de cada actualización, inserción o borrado
 */
create trigger tr_asociado
after update or insert or delete
on public.asociado
for each row
execute procedure public.auditar_asociado();
/*
 * Casos de prueba
 */
select * 
from audit.asociado_auditoria;

update public.asociado
set fecha_baja = '2025-04-13'
where id_asociado =  (
				      select min(a.id_asociado) 
					  from public.asociado a
					 );

insert into public.asociado (id_asociado, ruc, fecha_registro, fecha_baja)
values (
		(select max(a.id_asociado) 
		 from public.asociado a) + 1,
		(select min(c.ruc)
		 from public.cliente c),
		 current_date,
		 NULL
		);

delete from public.asociado 
where id_asociado = (
					 select max(a.id_asociado) 
		 			 from public.asociado a
					 );


-----------------------------------------------Auditoría para pago_servicio_tercero
CREATE TABLE audit.pago_servicio_tercero_auditoria (
    LIKE public.pago_servicio_tercero,
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(6),
    usuario VARCHAR(100) DEFAULT CURRENT_USER
);
COMMENT ON TABLE audit.pago_servicio_tercero_auditoria IS 'Tabla de auditoría para registrar operaciones sobre la tabla pago_servicio_tercero.';

-- 1.1)Función de Trigger para pago_servicio_tercero
CREATE OR REPLACE FUNCTION public.auditar_pago_servicio_tercero()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
        INSERT INTO audit.pago_servicio_tercero_auditoria (
            id_pago_servicio_tercero, id_servicio_tercero, id_cuenta, fecha_pago, monto,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            OLD.id_pago_servicio_tercero, OLD.id_servicio_tercero, OLD.id_cuenta, OLD.fecha_pago, OLD.monto,
            NOW(), TG_OP, CURRENT_USER
        );
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.pago_servicio_tercero_auditoria (
            id_pago_servicio_tercero, id_servicio_tercero, id_cuenta, fecha_pago, monto,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            NEW.id_pago_servicio_tercero, NEW.id_servicio_tercero, NEW.id_cuenta, NEW.fecha_pago, NEW.monto,
            NOW(), TG_OP, CURRENT_USER
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION public.auditar_pago_servicio_tercero() IS 'Función de trigger para auditar inserciones, actualizaciones y eliminaciones en la tabla pago_servicio_tercero.';

-- 1.2) Trigger para pago_servicio_tercero
CREATE TRIGGER tr_pago_servicio_tercero
AFTER INSERT OR UPDATE OR DELETE
ON public.pago_servicio_tercero
FOR EACH ROW
EXECUTE FUNCTION public.auditar_pago_servicio_tercero();
COMMENT ON TRIGGER tr_pago_servicio_tercero ON public.pago_servicio_tercero IS
'Trigger que audita las operaciones INSERT, UPDATE y DELETE en la tabla pago_servicio_tercero.';


-----------------------------------------------Auditoría para asociado_servicio
-- 2) Tabla de Auditoría para asociado_servicio
CREATE TABLE audit.asociado_servicio_auditoria (
    LIKE public.asociado_servicio,
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(6),
    usuario VARCHAR(100) DEFAULT CURRENT_USER
);
COMMENT ON TABLE audit.asociado_servicio_auditoria IS 'Tabla de auditoría para registrar operaciones sobre la tabla asociado_servicio.';

-- 2.1) Función de Trigger para asociado_servicio
CREATE OR REPLACE FUNCTION public.auditar_asociado_servicio()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
        INSERT INTO audit.asociado_servicio_auditoria (
            id_asociado, id_servicio, fecha_alta, fecha_baja, estado_servicio,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            OLD.id_asociado, OLD.id_servicio, OLD.fecha_alta, OLD.fecha_baja, OLD.estado_servicio,
            NOW(), TG_OP, CURRENT_USER
        );
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.asociado_servicio_auditoria (
            id_asociado, id_servicio, fecha_alta, fecha_baja, estado_servicio,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            NEW.id_asociado, NEW.id_servicio, NEW.fecha_alta, NEW.fecha_baja, NEW.estado_servicio,
            NOW(), TG_OP, CURRENT_USER
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION public.auditar_asociado_servicio() IS 'Función de trigger para auditar inserciones, actualizaciones y eliminaciones en la tabla asociado_servicio.';

-- 2.2) Trigger para asociado_servicio
CREATE TRIGGER tr_asociado_servicio
AFTER INSERT OR UPDATE OR DELETE
ON public.asociado_servicio
FOR EACH ROW
EXECUTE FUNCTION public.auditar_asociado_servicio();
COMMENT ON TRIGGER tr_asociado_servicio ON public.asociado_servicio IS
'Trigger que audita las operaciones INSERT, UPDATE y DELETE en la tabla asociado_servicio.';


-----------------------------------------------Auditoría para cuota_servicio
-- 3) Tabla de Auditoría para cuota_servicio
CREATE TABLE audit.cuota_servicio_auditoria (
    LIKE public.cuota_servicio,
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(6),
    usuario VARCHAR(100) DEFAULT CURRENT_USER
);
COMMENT ON TABLE audit.cuota_servicio_auditoria IS 'Tabla de auditoría para registrar operaciones sobre la tabla cuota_servicio.';

-- 3.1) Función de Trigger para cuota_servicio
CREATE OR REPLACE FUNCTION public.auditar_cuota_servicio()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
        INSERT INTO audit.cuota_servicio_auditoria (
            id_cuota_servicio, id_asociado, id_servicio, fecha_vencimiento, monto, estado,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            OLD.id_cuota_servicio, OLD.id_asociado, OLD.id_servicio, OLD.fecha_vencimiento, OLD.monto, OLD.estado,
            NOW(), TG_OP, CURRENT_USER
        );
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.cuota_servicio_auditoria (
            id_cuota_servicio, id_asociado, id_servicio, fecha_vencimiento, monto, estado,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            NEW.id_cuota_servicio, NEW.id_asociado, NEW.id_servicio, NEW.fecha_vencimiento, NEW.monto, NEW.estado,
            NOW(), TG_OP, CURRENT_USER
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION public.auditar_cuota_servicio() IS 'Función de trigger para auditar inserciones, actualizaciones y eliminaciones en la tabla cuota_servicio.';

-- 3.2) Trigger para cuota_servicio
CREATE TRIGGER tr_cuota_servicio
AFTER INSERT OR UPDATE OR DELETE
ON public.cuota_servicio
FOR EACH ROW
EXECUTE FUNCTION public.auditar_cuota_servicio();
COMMENT ON TRIGGER tr_cuota_servicio ON public.cuota_servicio IS
'Trigger que audita las operaciones INSERT, UPDATE y DELETE en la tabla cuota_servicio.';


-----------------------------------------------Auditoría para pago_servicio
-- 4) Tabla de Auditoría para pago_servicio
CREATE TABLE audit.pago_servicio_auditoria (
    LIKE public.pago_servicio,
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(6),
    usuario VARCHAR(100) DEFAULT CURRENT_USER
);
COMMENT ON TABLE audit.pago_servicio_auditoria IS 'Tabla de auditoría para registrar operaciones sobre la tabla pago_servicio.';

-- 4.1) Función de Trigger para pago_servicio
CREATE OR REPLACE FUNCTION public.auditar_pago_servicio()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
        INSERT INTO audit.pago_servicio_auditoria (
            id_pago_servicio, id_cuota_servicio, fecha_pago, monto_pagado, fecha_registro,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            OLD.id_pago_servicio, OLD.id_cuota_servicio, OLD.fecha_pago, OLD.monto_pagado, OLD.fecha_registro,
            NOW(), TG_OP, CURRENT_USER
        );
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.pago_servicio_auditoria (
            id_pago_servicio, id_cuota_servicio, fecha_pago, monto_pagado, fecha_registro,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            NEW.id_pago_servicio, NEW.id_cuota_servicio, NEW.fecha_pago, NEW.monto_pagado, NEW.fecha_registro,
            NOW(), TG_OP, CURRENT_USER
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION public.auditar_pago_servicio() IS 'Función de trigger para auditar inserciones, actualizaciones y eliminaciones en la tabla pago_servicio.';

-- 4.2) Trigger para pago_servicio
CREATE TRIGGER tr_pago_servicio
AFTER INSERT OR UPDATE OR DELETE
ON public.pago_servicio
FOR EACH ROW
EXECUTE FUNCTION public.auditar_pago_servicio();
COMMENT ON TRIGGER tr_pago_servicio ON public.pago_servicio IS
'Trigger que audita las operaciones INSERT, UPDATE y DELETE en la tabla pago_servicio.';



-----------------------------------------------Auditoría para credito
CREATE TABLE audit.credito_auditoria (
    LIKE public.credito,
    fecha_auditoria TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    operacion VARCHAR(6),
    usuario VARCHAR(100) DEFAULT CURRENT_USER
);
COMMENT ON TABLE audit.credito_auditoria IS 'Tabla de auditoría para registrar operaciones sobre la tabla credito.';

-- 5.1) Función de Trigger para credito
CREATE OR REPLACE FUNCTION public.auditar_credito()
RETURNS TRIGGER AS $$
BEGIN
    IF (TG_OP = 'DELETE' OR TG_OP = 'UPDATE') THEN
        INSERT INTO audit.credito_auditoria (
            id_credito, id_asociado, id_tipo_credito, id_cuenta, monto, fecha_solicitud, estado,
            fecha_aprobacion, fecha_desembolso, plazo_meses, tasa_interes,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            OLD.id_credito, OLD.id_asociado, OLD.id_tipo_credito, OLD.id_cuenta, OLD.monto, OLD.fecha_solicitud, OLD.estado,
            OLD.fecha_aprobacion, OLD.fecha_desembolso, OLD.plazo_meses, OLD.tasa_interes,
            NOW(), TG_OP, CURRENT_USER
        );
    ELSIF (TG_OP = 'INSERT') THEN
        INSERT INTO audit.credito_auditoria (
            id_credito, id_asociado, id_tipo_credito, id_cuenta, monto, fecha_solicitud, estado,
            fecha_aprobacion, fecha_desembolso, plazo_meses, tasa_interes,
            fecha_auditoria, operacion, usuario
        )
        VALUES (
            NEW.id_credito, NEW.id_asociado, NEW.id_tipo_credito, NEW.id_cuenta, NEW.monto, NEW.fecha_solicitud, NEW.estado,
            NEW.fecha_aprobacion, NEW.fecha_desembolso, NEW.plazo_meses, NEW.tasa_interes,
            NOW(), TG_OP, CURRENT_USER
        );
    END IF;
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;
COMMENT ON FUNCTION public.auditar_credito() IS 'Función de trigger para auditar inserciones, actualizaciones y eliminaciones en la tabla credito.';

-- 5.2) Trigger para credito
CREATE TRIGGER tr_credito
AFTER INSERT OR UPDATE OR DELETE
ON public.credito
FOR EACH ROW
EXECUTE FUNCTION public.auditar_credito();
COMMENT ON TRIGGER tr_credito ON public.credito IS 
'Trigger que audita las operaciones INSERT, UPDATE y DELETE en la tabla credito.';





/*
Un procedimiento almacenado que permita generar los montos de las cuotas sociales para los asociados, sobre la estructura diseñada (pa_generar_cuotas.sql).
*/

CREATE OR REPLACE PROCEDURE public.pa_generar_cuotas(
    p_identificador VARCHAR(20) -- Puede ser RUC o ID_ASOCIADO
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_id_asociado INTEGER;
    v_ruc_cliente VARCHAR(20);
    v_id_servicio_cuota_social INTEGER;
    v_costo_cuota_social NUMERIC(12,2);
    v_vencimiento_dia_cuota_social INTEGER;
    v_servicio_asociado_existente BOOLEAN := FALSE; -- Inicializar FALSE
    v_proximo_nro_cuota INTEGER;
    v_fecha_vencimiento_cuota DATE;
BEGIN
    -- 1. Determinar si el identificador es RUC o ID_ASOCIADO y obtener el ID_ASOCIADO
    IF p_identificador ~ '^[0-9]{8}-[0-9]{1}$' THEN --formato RUC
        SELECT a.id_asociado, a.ruc
        INTO v_id_asociado, v_ruc_cliente
        FROM public.asociado a
        WHERE a.ruc = p_identificador;
    ELSIF p_identificador ~ '^[0-9]+$' THEN
        SELECT a.id_asociado, a.ruc
        INTO v_id_asociado, v_ruc_cliente
        FROM public.asociado a
        WHERE a.id_asociado = p_identificador::INTEGER;
    ELSE -- No es RUC ni id_asociado
        RAISE EXCEPTION 'Formato de identificador no válido. Debe ser RUC (XXXXXXXX-X) o un ID de asociado numérico.';
    END IF;

    -- Verificar si el asociado existe
    IF v_id_asociado IS NULL THEN
        RAISE EXCEPTION 'Asociado con identificador % no encontrado.', p_identificador;
    END IF;

    -- 2. Obtener la información del servicio 'Cuota Social' (id_tipo_servicio = 1)
    SELECT
        s.id_servicio,
        s.costo,
        s.vencimiento_dia
    INTO
        v_id_servicio_cuota_social,
        v_costo_cuota_social,
        v_vencimiento_dia_cuota_social
    FROM
        public.servicio s
    JOIN
        public.tipo_servicio ts ON s.id_tipo_servicio = ts.id_tipo_servicio
    WHERE
        ts.tipo = 'Cuota Social' AND ts.id_tipo_servicio = 1
    LIMIT 1;

    -- Verificar si el servicio 'Cuota Social' existe
    IF v_id_servicio_cuota_social IS NULL THEN
        RAISE EXCEPTION 'El servicio de tipo "Cuota Social" no está configurado en la base de datos (tipo_servicio id 1).';
    END IF;

    -- 3. Revisar si el asociado ya tiene el servicio 'Cuota Social'
    SELECT EXISTS (
        SELECT 1
        FROM public.asociado_servicio
        WHERE id_asociado = v_id_asociado
          AND id_servicio = v_id_servicio_cuota_social
          AND estado = 'activo'
    ) INTO v_servicio_asociado_existente;

    -- 4. Si el asociado NO tiene el servicio 'Cuota Social' activo, asociarlo
    IF NOT v_servicio_asociado_existente THEN
        INSERT INTO public.asociado_servicio (id_asociado, id_servicio, estado, fecha_inicio, fecha_fin)
        VALUES (v_id_asociado, v_id_servicio_cuota_social, 'activo', CURRENT_DATE, NULL);
        RAISE NOTICE 'Asociado % (RUC: %) ha sido asociado al servicio "Cuota Social".', v_id_asociado, v_ruc_cliente;
    ELSE
        RAISE NOTICE 'Asociado % (RUC: %) ya tiene el servicio "Cuota Social" activo.', v_id_asociado, v_ruc_cliente;
    END IF;

    -- 5. Generar la cuota de servicio para el próximo mes (o mes actual si es antes del día de vencimiento)
    IF EXTRACT(DAY FROM CURRENT_DATE) <= v_vencimiento_dia_cuota_social THEN
        v_fecha_vencimiento_cuota := (DATE_TRUNC('month', CURRENT_DATE) + (v_vencimiento_dia_cuota_social - 1) * INTERVAL '1 day')::DATE;
    ELSE
        v_fecha_vencimiento_cuota := (DATE_TRUNC('month', CURRENT_DATE) + INTERVAL '1 month' + (v_vencimiento_dia_cuota_social - 1) * INTERVAL '1 day')::DATE;
    END IF;

    SELECT COALESCE(MAX(nro_cuota), 0) + 1
    INTO v_proximo_nro_cuota
    FROM public.cuota_servicio
    WHERE id_asociado = v_id_asociado
      AND id_servicio = v_id_servicio_cuota_social;


    IF NOT EXISTS (SELECT 1 FROM public.cuota_servicio
                   WHERE id_asociado = v_id_asociado
                     AND id_servicio = v_id_servicio_cuota_social
                     AND EXTRACT(MONTH FROM fecha_vencimiento) = EXTRACT(MONTH FROM v_fecha_vencimiento_cuota)
                     AND EXTRACT(YEAR FROM fecha_vencimiento) = EXTRACT(YEAR FROM v_fecha_vencimiento_cuota)) THEN

        INSERT INTO public.cuota_servicio (id_servicio, id_asociado, nro_cuota, fecha_vencimiento, monto_total, estado)
        VALUES (v_id_servicio_cuota_social, v_id_asociado, v_proximo_nro_cuota, v_fecha_vencimiento_cuota, v_costo_cuota_social, 'pendiente');

        RAISE NOTICE 'Cuota de servicio #% (Cuota Social) generada para el asociado % (RUC: %) con vencimiento el % y monto %. Estado: pendiente.',
                      v_proximo_nro_cuota, v_id_asociado, v_ruc_cliente, v_fecha_vencimiento_cuota, v_costo_cuota_social;
    ELSE
        RAISE NOTICE 'Ya existe una cuota de Cuota Social para el asociado % (RUC: %) con vencimiento en %/%s.',
                      v_id_asociado, v_ruc_cliente, EXTRACT(MONTH FROM v_fecha_vencimiento_cuota), EXTRACT(YEAR FROM v_fecha_vencimiento_cuota);
    END IF;

EXCEPTION
    WHEN OTHERS THEN
        RAISE EXCEPTION 'Error al generar cuota: %', SQLERRM;
END;
$$;
/*
Un procedimiento almacenado que permita generar un plan de pago que reciba como parámetro el
monto del crédito, el interés anual y el plazo en meses, simulando un cálculo lineal para establecer el
monto final (pa_generar_planpago.sql).
*/

/*
 * Función que realiza el cálculo del plan de pago de un crédito
 * con los datos de monto, interés anual y plazo en meses
 */
create or replace function public.pa_generar_planpago(monto_credito decimal, interes_anual decimal, plazo_meses integer)
	returns table (
        nro_cuota INTEGER,
        fecha_vencimiento DATE,
        monto_total NUMERIC(12,2)
	)
	language plpgsql 
as $$
DECLARE
	interes_mensual decimal;
	monto_mensual numeric(12,2);
	monto_final decimal; 
    fecha_base date := current_date + interval '1 month';
BEGIN
	--el interes mensual se consigue dividiendo el interes anual, expresado 
	--en valor decimal, dividido 12(cantidad de meses en un año)
	interes_mensual = (interes_anual/100) / 12;
	--el monto a cobrar mensualmente es parte del capital y parte del interés total
	monto_mensual = (monto_credito/plazo_meses) + (monto_credito*interes_mensual);
	--el monto a cobrar finalmente es el producto de los montos mensuales por el plazo
	monto_final = monto_mensual * plazo_meses;

	--retorna una fila por cada cuota
    FOR i IN 1..plazo_meses LOOP
        nro_cuota := i;
        fecha_vencimiento := fecha_base + (i - 1) * INTERVAL '1 month';
        monto_total := monto_mensual;
        return next;
    END LOOP;
END;
$$;

/*
 * Ejemplo de uso en select de la función, el select podría 
 * ser utilizado para insertar las cuotas directamente a la tabla cuota
 */
select
  (select max(c.id_cuota) from public.cuota c) + gs.nro_cuota as id_cuota,
  cr.id_credito,
  gs.nro_cuota,
  gs.fecha_vencimiento,
  gs.monto_total,
  'pendiente' as estado,
  0 as multa
from public.credito cr
join lateral public.pa_generar_planpago(cr.monto, cr.interes_anual, cr.plazo_meses) as gs(nro_cuota, fecha_vencimiento, monto_total)
  on true
where cr.id_credito = (select max(id_credito) from credito);





/*
Un reporte de todas las operaciones de crédito realizadas en un determinado rango de tiempo
(pa_rpt_op_gral.sql).
*/
/*
Vista: v_reporte_op_gral
*/

CREATE OR REPLACE FUNCTION public.pa_rpt_op_gral(
    p_fecha_inicio DATE,
    p_fecha_fin DATE
)
RETURNS TABLE (
    fecha_auditoria TIMESTAMP,
    operacion VARCHAR(6),
    usuario VARCHAR(100),
    id_credito INTEGER,
    id_asociado INTEGER,
    id_tipo_credito INTEGER,
    id_cuenta INTEGER,
    monto NUMERIC, -- Usamos NUMERIC sin precisión si es lo que 'LIKE credito' infiere, o puedes especificarla
    fecha_solicitud DATE,
    estado VARCHAR, -- Usamos VARCHAR sin longitud si es lo que 'LIKE credito' infiere, o puedes especificarla
    fecha_aprobacion DATE,
    fecha_desembolso DATE,
    plazo_meses INTEGER,
    tasa_interes NUMERIC -- Usamos NUMERIC sin precisión
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        ca.fecha_auditoria,
        ca.operacion,
        ca.usuario,
        ca.id_credito,
        ca.id_asociado,
        ca.id_tipo_credito,
        ca.id_cuenta,
        ca.monto,
        ca.fecha_solicitud,
        ca.estado,
        ca.fecha_aprobacion,
        ca.fecha_desembolso,
        ca.plazo_meses,
        ca.tasa_interes
    FROM
        audit.credito_auditoria ca
    WHERE
        ca.fecha_auditoria::DATE BETWEEN p_fecha_inicio AND p_fecha_fin
    ORDER BY
        ca.fecha_auditoria ASC, ca.id_credito ASC;
END;
$$;

COMMENT ON FUNCTION public.pa_rpt_op_gral(DATE, DATE) IS 'Genera un reporte de todas las operaciones de auditoría (INSERT, UPDATE, DELETE) realizadas sobre la tabla de créditos en un rango de fechas determinado.';

/*

*/
CREATE OR REPLACE VIEW v_rpt_op_gral AS
SELECT *
FROM public.pa_rpt_op_gral('1900-01-01'::DATE, '2999-12-31'::DATE);

/*Ejemplo de uso*/
SELECT *
FROM v_rpt_op_gral
WHERE fecha_auditoria::DATE BETWEEN '2025-01-01' AND '2025-06-01';


-- Ejemplo de cómo llamar a la función para obtener el reporte:
-- SELECT * FROM public.pa_rpt_op_gral('2024-01-01', '2024-12-31');
-- SELECT * FROM public.pa_rpt_op_gral(CURRENT_DATE - INTERVAL '1 year', CURRENT_DATE);




/*
Un reporte de todas las operaciones de crédito realizadas en un determinado rango de tiempo para un determinado socio (pa_rpt_op_socio.sql).
*/

/*
Vista: v_reportecredito
*/
CREATE OR REPLACE VIEW v_reportecredito AS
SELECT
    c.id_credito,
    c.id_asociado,
    a.ruc,
    c.monto AS monto_credito,
    c.tipo_credito,
    c.estado AS estado_credito,
    cu.id_cuota,
    cu.nro_cuota,
    cu.fecha_vencimiento,
    cu.monto_total AS monto_cuota,
    cu.estado AS estado_cuota,
    pcc.id_pago_cuota_credito,
    pcc.fecha_emision AS fecha_pago,
    pcc.monto AS monto_pagado,
    pcc.medio_de_pago
FROM credito c
JOIN asociado a ON a.id_asociado = c.id_asociado
LEFT JOIN cuota cu ON cu.id_credito = c.id_credito
LEFT JOIN pago_cuota_credito pcc ON pcc.id_cuota = cu.id_cuota;

/*
Procedimiento almacenado: pa_rpt_op_socio
*/
CREATE OR REPLACE FUNCTION pa_rpt_op_socio(
    p_id_asociado INT,
    p_fecha_inicio DATE,
    p_fecha_fin DATE
)
RETURNS TABLE (
    id_credito INT,
    id_asociado INT,
    ruc TEXT,
    monto_credito NUMERIC,
    tipo_credito TEXT,
    estado_credito TEXT,
    id_cuota INT,
    nro_cuota INT,
    fecha_vencimiento DATE,
    monto_cuota NUMERIC,
    estado_cuota TEXT,
    id_pago_cuota_credito INT,
    fecha_pago DATE,
    monto_pagado NUMERIC,
    medio_de_pago TEXT
)
LANGUAGE SQL
AS $$
    SELECT *
    FROM v_reportecredito
    WHERE id_asociado = p_id_asociado
      AND (
        (fecha_pago IS NOT NULL AND fecha_pago BETWEEN p_fecha_inicio AND p_fecha_fin)
        OR (fecha_vencimiento BETWEEN p_fecha_inicio AND p_fecha_fin)
      )
    ORDER BY fecha_vencimiento, fecha_pago;
$$;

/*
Ejemplo de uso
*/
SELECT * FROM pa_rpt_op_socio(1, '2025-01-01', '2025-12-31');
SELECT * FROM v_reportecredito;



/*
Un reporte de todos los pagos realizados sobre una operación de crédito específicos (pa_rpt_pagos_socio.sql).
*/

/*
Vista v_pagos_credito
*/
CREATE OR REPLACE VIEW v_pagos_credito AS
SELECT
    c.id_credito,
    a.id_asociado,
    a.ruc,
    cu.id_cuota,
    cu.nro_cuota,
    cu.fecha_vencimiento,
    pcc.id_pago_cuota_credito,
    pcc.fecha_emision AS fecha_pago,
    pcc.monto AS monto_pagado,
    pcc.medio_de_pago
FROM credito c
JOIN asociado a ON a.id_asociado = c.id_asociado
JOIN cuota cu ON cu.id_credito = c.id_credito
JOIN pago_cuota_credito pcc ON pcc.id_cuota = cu.id_cuota;

/*ejemplo de uso*/
SELECT * 
FROM v_pagos_credito
WHERE id_credito = 5;


/*
Procedimiento pa_rpt_pagos_socio
*/
CREATE OR REPLACE FUNCTION pa_rpt_pagos_socio(
    p_id_asociado INT,
    p_id_credito INT
)
RETURNS TABLE (
    id_credito INT,
    id_asociado INT,
    ruc TEXT,
    id_cuota INT,
    nro_cuota INT,
    fecha_vencimiento DATE,
    id_pago_cuota_credito INT,
    fecha_pago DATE,
    monto_pagado NUMERIC,
    medio_de_pago TEXT
)
LANGUAGE SQL
AS $$
    SELECT *
    FROM v_pagos_credito
    WHERE id_asociado = p_id_asociado
      AND id_credito = p_id_credito
    ORDER BY fecha_pago;
$$;
/*
Ejemplo de uso
*/
SELECT * FROM pa_rpt_pagos_socio(1, 1);


-- 1. Crear el usuario (rol)
CREATE ROLE oficial_de_cuota_social_y_aportes WITH
    LOGIN
    PASSWORD 'password' -- Cambiar en contexto real
    NOSUPERUSER
    INHERIT
    NOCREATEDB
    NOCREATEROLE
    NOREPLICATION;

-- 2. Conceder permisos en el esquema public
-- Permisos para crear cuotas sociales y aportes:
GRANT USAGE ON SCHEMA public TO oficial_de_cuota_social_y_aportes;

-- Permisos sobre tablas para crear/consultar cuotas y servicios:
GRANT SELECT, INSERT, UPDATE ON public.asociado TO oficial_de_cuota_social_y_aportes;
GRANT SELECT, INSERT, UPDATE ON public.servicio TO oficial_de_cuota_social_y_aportes;
GRANT SELECT, INSERT, UPDATE ON public.tipo_servicio TO oficial_de_cuota_social_y_aportes;
GRANT SELECT, INSERT, UPDATE ON public.asociado_servicio TO oficial_de_cuota_social_y_aportes;
GRANT SELECT, INSERT, UPDATE ON public.cuota_servicio TO oficial_de_cuota_social_y_aportes;
GRANT SELECT, INSERT, UPDATE ON public.pago_servicio TO oficial_de_cuota_social_y_aportes;
GRANT SELECT ON public.cliente TO oficial_de_cuota_social_y_aportes; -- Solo consulta para obtener RUC

-- Permisos sobre secuencias para las tablas donde insertará:
GRANT USAGE ON SEQUENCE public.servicio_id_servicio_seq TO oficial_de_cuota_social_y_aportes;
GRANT USAGE ON SEQUENCE public.tipo_servicio_id_tipo_servicio_seq TO oficial_de_cuota_social_y_aportes;
GRANT USAGE ON SEQUENCE public.cuota_servicio_id_cuota_servicio_seq TO oficial_de_cuota_social_y_aportes;
GRANT USAGE ON SEQUENCE public.pago_servicio_id_pago_servicio_seq TO oficial_de_cuota_social_y_aportes;

-- Permisos para ejecutar el procedimiento almacenado:
GRANT EXECUTE ON PROCEDURE public.pa_generar_cuotas(VARCHAR) TO oficial_de_cuota_social_y_aportes;