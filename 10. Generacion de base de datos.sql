
CREATE SEQUENCE public.servicio_tercero_id_servicio_tercero_seq;

CREATE TABLE public.servicio_tercero (
                id_servicio_tercero INTEGER NOT NULL DEFAULT nextval('public.servicio_tercero_id_servicio_tercero_seq'),
                nombre VARCHAR(100) NOT NULL,
                descripcion VARCHAR(150),
                proveedor VARCHAR(100) NOT NULL,
                CONSTRAINT pk_servicio_tercero PRIMARY KEY (id_servicio_tercero)
);
COMMENT ON TABLE public.servicio_tercero IS 'Servicio de tercero.';
COMMENT ON COLUMN public.servicio_tercero.id_servicio_tercero IS 'Identificador único';
COMMENT ON COLUMN public.servicio_tercero.nombre IS 'Nombre del servicio';
COMMENT ON COLUMN public.servicio_tercero.descripcion IS 'Descripción detallada';
COMMENT ON COLUMN public.servicio_tercero.proveedor IS 'Nombre del proveedor';


ALTER SEQUENCE public.servicio_tercero_id_servicio_tercero_seq OWNED BY public.servicio_tercero.id_servicio_tercero;

CREATE SEQUENCE public.tipo_servicio_id_tipo_servicio_seq;

CREATE TABLE public.tipo_servicio (
                id_tipo_servicio INTEGER NOT NULL DEFAULT nextval('public.tipo_servicio_id_tipo_servicio_seq'),
                tipo VARCHAR(50) NOT NULL,
                descripcion VARCHAR(150),
                CONSTRAINT pk_tipo_servicio PRIMARY KEY (id_tipo_servicio)
);
COMMENT ON TABLE public.tipo_servicio IS 'Tabla que clasifica los tipos de servicios disponibles (ej: cuota social, aporte, etc.).';
COMMENT ON COLUMN public.tipo_servicio.id_tipo_servicio IS 'Identificador único del tipo';
COMMENT ON COLUMN public.tipo_servicio.tipo IS 'Nombre del tipo de servicio';
COMMENT ON COLUMN public.tipo_servicio.descripcion IS 'Descripción opcional del tipo.';


ALTER SEQUENCE public.tipo_servicio_id_tipo_servicio_seq OWNED BY public.tipo_servicio.id_tipo_servicio;

CREATE SEQUENCE public.servicio_id_servicio_seq;

CREATE TABLE public.servicio (
                id_servicio INTEGER NOT NULL DEFAULT nextval('public.servicio_id_servicio_seq'),
                nombre VARCHAR(100) NOT NULL,
                costo NUMERIC(12,2) NOT NULL,
                frecuencia VARCHAR(20) NOT NULL,
                vencimiento_dia INTEGER NOT NULL,
                multa_base NUMERIC(12,2) DEFAULT 0.00,
                id_tipo_servicio INTEGER NOT NULL,
                CONSTRAINT pk_servicio PRIMARY KEY (id_servicio)
);
COMMENT ON TABLE public.servicio IS 'Define los servicios disponibles, como la cuota social, y sus características.';
COMMENT ON COLUMN public.servicio.id_servicio IS 'Identificador del servicio';
COMMENT ON COLUMN public.servicio.nombre IS 'Nombre del servicio';
COMMENT ON COLUMN public.servicio.costo IS 'Monto base del servicio';
COMMENT ON COLUMN public.servicio.frecuencia IS 'mensual, anual, etc.';
COMMENT ON COLUMN public.servicio.vencimiento_dia IS 'Día del mes en que vence.';
COMMENT ON COLUMN public.servicio.multa_base IS 'Multa en caso de retraso';
COMMENT ON COLUMN public.servicio.id_tipo_servicio IS 'Identificador único del tipo';


ALTER SEQUENCE public.servicio_id_servicio_seq OWNED BY public.servicio.id_servicio;

CREATE TABLE public.institucion_externa (
                id_institucion_externa INTEGER NOT NULL,
                nombre VARCHAR(100) NOT NULL,
                tipo VARCHAR(50) NOT NULL,
                ruc VARCHAR(20) NOT NULL,
                CONSTRAINT pk_institucion_externa PRIMARY KEY (id_institucion_externa)
);
COMMENT ON TABLE public.institucion_externa IS 'Representa instituciones externas como bancos, cooperativas u otras entidades financieras.';
COMMENT ON COLUMN public.institucion_externa.id_institucion_externa IS 'Clave primaria';
COMMENT ON COLUMN public.institucion_externa.nombre IS 'Nombre de la institución';
COMMENT ON COLUMN public.institucion_externa.tipo IS 'Banco, Cooperativa, Empresa, etc.';
COMMENT ON COLUMN public.institucion_externa.ruc IS 'Registro Único del Contribuyente.';


CREATE SEQUENCE public.cuenta_id_cuenta_seq;

CREATE TABLE public.cuenta (
                id_cuenta INTEGER NOT NULL DEFAULT nextval('public.cuenta_id_cuenta_seq'),
                nro_cuenta VARCHAR(30) NOT NULL,
                tipo_cuenta VARCHAR(20) NOT NULL,
                saldo NUMERIC(15,2) DEFAULT 0.00 NOT NULL,
                estado VARCHAR(20) DEFAULT 'activa' NOT NULL,
                fecha_apertura DATE NOT NULL,
                CONSTRAINT pk_cuenta PRIMARY KEY (id_cuenta)
);
COMMENT ON TABLE public.cuenta IS 'Representa las cuentas bancarias asociadas a los asociados.';
COMMENT ON COLUMN public.cuenta.id_cuenta IS 'Identificador único de la cuenta.';
COMMENT ON COLUMN public.cuenta.nro_cuenta IS 'Número único de cuenta (visible al socio).';
COMMENT ON COLUMN public.cuenta.tipo_cuenta IS 'Tipo de cuenta: ahorro, corriente, etc.';
COMMENT ON COLUMN public.cuenta.saldo IS 'Saldo actual de la cuenta.';
COMMENT ON COLUMN public.cuenta.estado IS 'Estado de la cuenta: activa, cerrada, etc.';
COMMENT ON COLUMN public.cuenta.fecha_apertura IS 'Fecha en la que se creó la cuenta.';


ALTER SEQUENCE public.cuenta_id_cuenta_seq OWNED BY public.cuenta.id_cuenta;

CREATE SEQUENCE public.transferencia_id_transferencia_seq;

CREATE TABLE public.transferencia (
                id_transferencia INTEGER NOT NULL DEFAULT nextval('public.transferencia_id_transferencia_seq'),
                id_cuenta INTEGER NOT NULL,
                monto NUMERIC(12,2) NOT NULL,
                fecha DATE NOT NULL,
                tipo VARCHAR(20) NOT NULL,
                motivo VARCHAR(200) DEFAULT NULL,
                id_institucion_externa INTEGER NOT NULL,
                CONSTRAINT pk_transferencia PRIMARY KEY (id_transferencia)
);
COMMENT ON TABLE public.transferencia IS 'Representa una transferencia hecha desde una cuenta a una institución externa.';
COMMENT ON COLUMN public.transferencia.id_transferencia IS 'Clave primaria';
COMMENT ON COLUMN public.transferencia.id_cuenta IS 'Identificador único de la cuenta.';
COMMENT ON COLUMN public.transferencia.monto IS 'Monto de la transferencia';
COMMENT ON COLUMN public.transferencia.fecha IS 'Fecha en la que se realizó la transferencia';
COMMENT ON COLUMN public.transferencia.tipo IS 'Ej: "saliente", "entrante"';
COMMENT ON COLUMN public.transferencia.motivo IS 'Descripción o razón de la transferencia
';
COMMENT ON COLUMN public.transferencia.id_institucion_externa IS 'Clave primaria';


ALTER SEQUENCE public.transferencia_id_transferencia_seq OWNED BY public.transferencia.id_transferencia;

CREATE TABLE public.asociado (
                id_asociado INTEGER NOT NULL,
                nombre VARCHAR(50) NOT NULL,
                apellido VARCHAR(50) NOT NULL,
                cedula VARCHAR(20) NOT NULL,
                ruc VARCHAR(20),
                fecha_nacimiento DATE NOT NULL,
                direccion VARCHAR(100) NOT NULL,
                correo VARCHAR(100) NOT NULL,
                telefono VARCHAR(20) NOT NULL,
                fecha_registro DATE NOT NULL,
                CONSTRAINT pk_asociado PRIMARY KEY (id_asociado)
);
COMMENT ON TABLE public.asociado IS 'Tabla que almacena los datos personales de los asociados.';
COMMENT ON COLUMN public.asociado.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.asociado.nombre IS 'Primer nombre del asociado.';
COMMENT ON COLUMN public.asociado.apellido IS 'Apellido del asociado.';
COMMENT ON COLUMN public.asociado.cedula IS 'Documento de identidad personal.';
COMMENT ON COLUMN public.asociado.ruc IS 'Registro Único de Contribuyente.';
COMMENT ON COLUMN public.asociado.fecha_nacimiento IS 'Fecha de nacimiento.';
COMMENT ON COLUMN public.asociado.direccion IS 'Domicilio o lugar de residencia.';
COMMENT ON COLUMN public.asociado.correo IS 'Email del asociado.';
COMMENT ON COLUMN public.asociado.telefono IS 'Teléfono de contacto.';
COMMENT ON COLUMN public.asociado.fecha_registro IS 'Fecha en que se registró el asociado.';


CREATE TABLE public.pago_servicio_tercero (
                id_asociado INTEGER NOT NULL,
                id_servicio_tercero INTEGER NOT NULL,
                fecha_pago DATE NOT NULL,
                medio_de_pago VARCHAR(50) NOT NULL,
                monto NUMERIC(12,2) NOT NULL,
                CONSTRAINT pk_pago_servicio_tercero PRIMARY KEY (id_asociado, id_servicio_tercero)
);
COMMENT ON TABLE public.pago_servicio_tercero IS 'Registra el pago que realiza un asociado a un servicio de terceros.';
COMMENT ON COLUMN public.pago_servicio_tercero.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.pago_servicio_tercero.id_servicio_tercero IS 'Identificador único';
COMMENT ON COLUMN public.pago_servicio_tercero.fecha_pago IS 'Fecha del pago';
COMMENT ON COLUMN public.pago_servicio_tercero.medio_de_pago IS 'Tipo: efectivo, tarjeta, etc.';
COMMENT ON COLUMN public.pago_servicio_tercero.monto IS 'Monto pagado.';


CREATE TABLE public.asociado_servicio (
                id_asociado INTEGER NOT NULL,
                id_servicio INTEGER NOT NULL,
                estado VARCHAR(20) DEFAULT 'activo' NOT NULL,
                fecha_inicio DATE NOT NULL,
                fecha_fin DATE,
                CONSTRAINT pk_asociado_servicio PRIMARY KEY (id_asociado, id_servicio)
);
COMMENT ON TABLE public.asociado_servicio IS 'Relación que asocia a cada socio con los servicios que tiene activos o pasados.';
COMMENT ON COLUMN public.asociado_servicio.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.asociado_servicio.id_servicio IS 'Identificador del servicio';
COMMENT ON COLUMN public.asociado_servicio.estado IS 'Estado actual del servicio';
COMMENT ON COLUMN public.asociado_servicio.fecha_inicio IS 'Fecha en que comenzó el servicio';
COMMENT ON COLUMN public.asociado_servicio.fecha_fin IS 'Fecha de finalización opcional';


CREATE SEQUENCE public.cuota_servicio_id_cuota_servicio_seq;

CREATE TABLE public.cuota_servicio (
                id_cuota_servicio INTEGER NOT NULL DEFAULT nextval('public.cuota_servicio_id_cuota_servicio_seq'),
                id_asociado INTEGER NOT NULL,
                id_servicio INTEGER NOT NULL,
                nro_cuota INTEGER NOT NULL,
                fecha_vencimiento DATE NOT NULL,
                monto_total NUMERIC(12,2) NOT NULL,
                estado VARCHAR(20) NOT NULL,
                CONSTRAINT pk_cuota_servicio PRIMARY KEY (id_cuota_servicio, id_asociado, id_servicio)
);
COMMENT ON TABLE public.cuota_servicio IS 'Cuotas que deben pagarse por cada servicio asociado.';
COMMENT ON COLUMN public.cuota_servicio.id_cuota_servicio IS 'Identificador único de la cuota';
COMMENT ON COLUMN public.cuota_servicio.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.cuota_servicio.id_servicio IS 'Identificador del servicio';
COMMENT ON COLUMN public.cuota_servicio.nro_cuota IS 'Número de la cuota';
COMMENT ON COLUMN public.cuota_servicio.fecha_vencimiento IS 'Fecha límite de pago';
COMMENT ON COLUMN public.cuota_servicio.monto_total IS 'Monto total a pagar';
COMMENT ON COLUMN public.cuota_servicio.estado IS 'Estado de la cuota';


ALTER SEQUENCE public.cuota_servicio_id_cuota_servicio_seq OWNED BY public.cuota_servicio.id_cuota_servicio;

CREATE SEQUENCE public.pago_servicio_id_pago_servicio_seq;

CREATE TABLE public.pago_servicio (
                id_pago_servicio INTEGER NOT NULL DEFAULT nextval('public.pago_servicio_id_pago_servicio_seq'),
                fecha_emision DATE NOT NULL,
                medio_de_pago VARCHAR(30) NOT NULL,
                monto NUMERIC(12,2) NOT NULL,
                id_cuota_servicio INTEGER NOT NULL,
                id_asociado INTEGER NOT NULL,
                id_servicio INTEGER NOT NULL,
                CONSTRAINT pk_pago_servicio PRIMARY KEY (id_pago_servicio)
);
COMMENT ON TABLE public.pago_servicio IS 'Pagos realizados por el asociado para un servicio.';
COMMENT ON COLUMN public.pago_servicio.id_pago_servicio IS 'Identificador único del pago';
COMMENT ON COLUMN public.pago_servicio.fecha_emision IS '	Fecha de emisión del pago';
COMMENT ON COLUMN public.pago_servicio.medio_de_pago IS 'Efectivo, transferencia, etc';
COMMENT ON COLUMN public.pago_servicio.monto IS 'Monto pagado';
COMMENT ON COLUMN public.pago_servicio.id_cuota_servicio IS 'Identificador único de la cuota';
COMMENT ON COLUMN public.pago_servicio.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.pago_servicio.id_servicio IS 'Identificador del servicio';


ALTER SEQUENCE public.pago_servicio_id_pago_servicio_seq OWNED BY public.pago_servicio.id_pago_servicio;

CREATE SEQUENCE public.tarjeta_id_tarjeta_seq;

CREATE TABLE public.tarjeta (
                id_tarjeta INTEGER NOT NULL DEFAULT nextval('public.tarjeta_id_tarjeta_seq'),
                nro_tarjeta CHAR(16) NOT NULL,
                fecha_emision DATE NOT NULL,
                fecha_vencimiento DATE NOT NULL,
                estado VARCHAR(20) DEFAULT 'activa' NOT NULL,
                id_asociado INTEGER NOT NULL,
                CONSTRAINT pk_tarjeta PRIMARY KEY (id_tarjeta)
);
COMMENT ON TABLE public.tarjeta IS 'Tabla base de todas las tarjetas. Es superclase para tarjetas de débito y crédito.';
COMMENT ON COLUMN public.tarjeta.id_tarjeta IS 'Clave primaria';
COMMENT ON COLUMN public.tarjeta.nro_tarjeta IS 'Número único de tarjeta';
COMMENT ON COLUMN public.tarjeta.fecha_emision IS 'Fecha en que se generó la tarjeta';
COMMENT ON COLUMN public.tarjeta.fecha_vencimiento IS 'Fecha de vencimiento de la tarjeta';
COMMENT ON COLUMN public.tarjeta.estado IS 'activa, bloqueada, vencida, etc.';
COMMENT ON COLUMN public.tarjeta.id_asociado IS 'Identificador único del asociado.';


ALTER SEQUENCE public.tarjeta_id_tarjeta_seq OWNED BY public.tarjeta.id_tarjeta;

CREATE TABLE public.tarjeta_debito (
                id_tarjeta INTEGER NOT NULL,
                id_cuenta INTEGER NOT NULL,
                pin CHAR(4) NOT NULL,
                limite_extraccion_diario NUMERIC(10,2) NOT NULL,
                CONSTRAINT pk_tarjeta_debito PRIMARY KEY (id_tarjeta, id_cuenta)
);
COMMENT ON TABLE public.tarjeta_debito IS 'Subclase de tarjeta que permite operar con cuenta asociada. Disjoint con tarjeta de crédito.';
COMMENT ON COLUMN public.tarjeta_debito.id_tarjeta IS 'Clave primaria';
COMMENT ON COLUMN public.tarjeta_debito.id_cuenta IS 'Identificador único de la cuenta.';
COMMENT ON COLUMN public.tarjeta_debito.pin IS 'Clave de seguridad';
COMMENT ON COLUMN public.tarjeta_debito.limite_extraccion_diario IS 'Monto máximo que puede extraerse al día.';


CREATE SEQUENCE public.credito_id_credito_seq;

CREATE TABLE public.credito (
                id_credito INTEGER NOT NULL DEFAULT nextval('public.credito_id_credito_seq'),
                id_asociado INTEGER NOT NULL,
                monto NUMERIC(12,2) NOT NULL,
                estado VARCHAR(20) DEFAULT 'activo' NOT NULL,
                tipo_credito VARCHAR(30) NOT NULL,
                tipo_interes VARCHAR(15) NOT NULL,
                interes_anual NUMERIC(5,2) NOT NULL,
                plazo_meses INTEGER NOT NULL,
                garantia VARCHAR(100) DEFAULT NULL,
                fecha_solicitud DATE NOT NULL,
                fecha_aprobacion DATE DEFAULT NULL,
                fecha_emision DATE DEFAULT NULL,
                CONSTRAINT pk_credito PRIMARY KEY (id_credito, id_asociado)
);
COMMENT ON TABLE public.credito IS 'Contiene información sobre los créditos solicitados o activos por parte de los asociados.';
COMMENT ON COLUMN public.credito.id_credito IS 'Clave primaria';
COMMENT ON COLUMN public.credito.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.credito.monto IS 'Monto total del crédito';
COMMENT ON COLUMN public.credito.estado IS 'Estado: aprobado, activo, cancelado…';
COMMENT ON COLUMN public.credito.tipo_credito IS 'Común o tarjeta.';
COMMENT ON COLUMN public.credito.tipo_interes IS 'Fijo o variable';
COMMENT ON COLUMN public.credito.interes_anual IS '% de interés anual';
COMMENT ON COLUMN public.credito.plazo_meses IS 'Plazo de pago';
COMMENT ON COLUMN public.credito.garantia IS 'Garantía ofrecida, si aplica';
COMMENT ON COLUMN public.credito.fecha_solicitud IS 'Fecha de solicitud del crédito';
COMMENT ON COLUMN public.credito.fecha_aprobacion IS 'Fecha en que se aprobó';
COMMENT ON COLUMN public.credito.fecha_emision IS 'Fecha de emisión (inicio)';


ALTER SEQUENCE public.credito_id_credito_seq OWNED BY public.credito.id_credito;

CREATE TABLE public.tarjeta_credito (
                id_tarjeta INTEGER NOT NULL,
                id_credito INTEGER NOT NULL,
                id_asociado INTEGER NOT NULL,
                limite_credito NUMERIC(12,2) NOT NULL,
                saldo NUMERIC(12,2) DEFAULT 0.00 NOT NULL,
                fecha_cierre DATE NOT NULL,
                fecha_vencimiento_pago DATE NOT NULL,
                CONSTRAINT pk_tarjeta_credito PRIMARY KEY (id_tarjeta, id_credito, id_asociado)
);
COMMENT ON TABLE public.tarjeta_credito IS 'Subclase de tarjeta que está asociada a un crédito. Disjoint con tarjeta de débito.';
COMMENT ON COLUMN public.tarjeta_credito.id_tarjeta IS 'Clave primaria';
COMMENT ON COLUMN public.tarjeta_credito.id_credito IS 'Clave primaria';
COMMENT ON COLUMN public.tarjeta_credito.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.tarjeta_credito.limite_credito IS 'Monto máximo disponible';
COMMENT ON COLUMN public.tarjeta_credito.saldo IS 'Saldo disponible.';
COMMENT ON COLUMN public.tarjeta_credito.fecha_cierre IS 'Fecha en que se cierra el resumen mensual';
COMMENT ON COLUMN public.tarjeta_credito.fecha_vencimiento_pago IS 'Fecha límite para abonar el resumen';


CREATE SEQUENCE public.cuota_id_cuota_seq;

CREATE TABLE public.cuota (
                id_cuota INTEGER NOT NULL DEFAULT nextval('public.cuota_id_cuota_seq'),
                id_asociado INTEGER NOT NULL,
                id_credito INTEGER NOT NULL,
                nro_cuota INTEGER NOT NULL,
                fecha_vencimiento DATE NOT NULL,
                monto_total NUMERIC(12,2) NOT NULL,
                estado VARCHAR(20) DEFAULT 'pendiente' NOT NULL,
                multa NUMERIC(10,2) DEFAULT 0.00,
                CONSTRAINT pk_cuota PRIMARY KEY (id_cuota, id_asociado, id_credito)
);
COMMENT ON TABLE public.cuota IS 'Representa cada cuota correspondiente a un crédito.';
COMMENT ON COLUMN public.cuota.id_cuota IS 'Clave primaria';
COMMENT ON COLUMN public.cuota.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.cuota.id_credito IS 'Clave primaria';
COMMENT ON COLUMN public.cuota.nro_cuota IS 'Número de la cuota';
COMMENT ON COLUMN public.cuota.fecha_vencimiento IS 'Vencimiento de la cuota';
COMMENT ON COLUMN public.cuota.monto_total IS 'Monto total de esta cuota';
COMMENT ON COLUMN public.cuota.estado IS 'Pagado, pendiente, atrasado…';
COMMENT ON COLUMN public.cuota.multa IS 'Multa si existe retraso
';


ALTER SEQUENCE public.cuota_id_cuota_seq OWNED BY public.cuota.id_cuota;

CREATE SEQUENCE public.pago_cuota_credito_id_pago_cuota_credito_seq;

CREATE TABLE public.pago_cuota_credito (
                id_pago_cuota_credito INTEGER NOT NULL DEFAULT nextval('public.pago_cuota_credito_id_pago_cuota_credito_seq'),
                fecha_emision DATE NOT NULL,
                medio_de_pago VARCHAR(30) NOT NULL,
                monto NUMERIC(12,2) NOT NULL,
                id_cuota INTEGER NOT NULL,
                id_asociado INTEGER NOT NULL,
                id_credito INTEGER NOT NULL,
                CONSTRAINT pk_pago_cuota_credito PRIMARY KEY (id_pago_cuota_credito)
);
COMMENT ON TABLE public.pago_cuota_credito IS 'Registra los pagos realizados para cuotas de créditos.';
COMMENT ON COLUMN public.pago_cuota_credito.id_pago_cuota_credito IS 'Clave primaria';
COMMENT ON COLUMN public.pago_cuota_credito.fecha_emision IS 'Fecha en que se realizó el pago';
COMMENT ON COLUMN public.pago_cuota_credito.medio_de_pago IS 'Efectivo, transferencia, tarjeta, etc.';
COMMENT ON COLUMN public.pago_cuota_credito.monto IS 'Monto abonado
';
COMMENT ON COLUMN public.pago_cuota_credito.id_cuota IS 'Clave primaria';
COMMENT ON COLUMN public.pago_cuota_credito.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.pago_cuota_credito.id_credito IS 'Clave primaria';


ALTER SEQUENCE public.pago_cuota_credito_id_pago_cuota_credito_seq OWNED BY public.pago_cuota_credito.id_pago_cuota_credito;

CREATE TABLE public.asociado_cuenta (
                id_asociado INTEGER NOT NULL,
                id_cuenta INTEGER NOT NULL,
                tipo_titularidad VARCHAR(20) NOT NULL,
                CONSTRAINT pk_asociado_cuenta PRIMARY KEY (id_asociado, id_cuenta)
);
COMMENT ON TABLE public.asociado_cuenta IS 'Relaciona un asociado con una cuenta. Se utiliza para manejar cuentas conjuntas.';
COMMENT ON COLUMN public.asociado_cuenta.id_asociado IS 'Identificador único del asociado.';
COMMENT ON COLUMN public.asociado_cuenta.id_cuenta IS 'Identificador único de la cuenta.';
COMMENT ON COLUMN public.asociado_cuenta.tipo_titularidad IS 'Ej: "titular", "cotitular", "autorizado"';


ALTER TABLE public.pago_servicio_tercero ADD CONSTRAINT servicio_tercero_pago_servicio_tercero_fk
FOREIGN KEY (id_servicio_tercero)
REFERENCES public.servicio_tercero (id_servicio_tercero)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.servicio ADD CONSTRAINT tipo_servicio_servicio_fk
FOREIGN KEY (id_tipo_servicio)
REFERENCES public.tipo_servicio (id_tipo_servicio)
ON DELETE RESTRICT
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.asociado_servicio ADD CONSTRAINT servicio_asociado_servicio_fk
FOREIGN KEY (id_servicio)
REFERENCES public.servicio (id_servicio)
ON DELETE RESTRICT
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.transferencia ADD CONSTRAINT institucion_externa_transferencia_fk
FOREIGN KEY (id_institucion_externa)
REFERENCES public.institucion_externa (id_institucion_externa)
ON DELETE RESTRICT
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.asociado_cuenta ADD CONSTRAINT cuenta_asociado_cuenta_fk
FOREIGN KEY (id_cuenta)
REFERENCES public.cuenta (id_cuenta)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.transferencia ADD CONSTRAINT cuenta_transferencia_fk
FOREIGN KEY (id_cuenta)
REFERENCES public.cuenta (id_cuenta)
ON DELETE RESTRICT
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.tarjeta_debito ADD CONSTRAINT cuenta_tarjeta_debito_fk
FOREIGN KEY (id_cuenta)
REFERENCES public.cuenta (id_cuenta)
ON DELETE RESTRICT
ON UPDATE RESTRICT
NOT DEFERRABLE;

ALTER TABLE public.asociado_cuenta ADD CONSTRAINT asociado_asociado_cuenta_fk
FOREIGN KEY (id_asociado)
REFERENCES public.asociado (id_asociado)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.credito ADD CONSTRAINT asociado_credito_fk
FOREIGN KEY (id_asociado)
REFERENCES public.asociado (id_asociado)
ON DELETE RESTRICT
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.tarjeta ADD CONSTRAINT asociado_tarjeta_fk
FOREIGN KEY (id_asociado)
REFERENCES public.asociado (id_asociado)
ON DELETE RESTRICT
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.asociado_servicio ADD CONSTRAINT asociado_asociado_servicio_fk
FOREIGN KEY (id_asociado)
REFERENCES public.asociado (id_asociado)
ON DELETE NO ACTION
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.pago_servicio_tercero ADD CONSTRAINT asociado_pago_servicio_tercero_fk
FOREIGN KEY (id_asociado)
REFERENCES public.asociado (id_asociado)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.cuota_servicio ADD CONSTRAINT asociado_servicio_cuota_servicio_fk
FOREIGN KEY (id_asociado, id_servicio)
REFERENCES public.asociado_servicio (id_asociado, id_servicio)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.pago_servicio ADD CONSTRAINT cuota_servicio_pago_servicio_fk
FOREIGN KEY (id_servicio, id_cuota_servicio, id_asociado)
REFERENCES public.cuota_servicio (id_servicio, id_cuota_servicio, id_asociado)
ON DELETE SET NULL
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.tarjeta_debito ADD CONSTRAINT tarjeta_tarjeta_debito_fk
FOREIGN KEY (id_tarjeta)
REFERENCES public.tarjeta (id_tarjeta)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.tarjeta_credito ADD CONSTRAINT tarjeta_tarjeta_credito_fk
FOREIGN KEY (id_tarjeta)
REFERENCES public.tarjeta (id_tarjeta)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.cuota ADD CONSTRAINT credito_cuota_fk
FOREIGN KEY (id_credito, id_asociado)
REFERENCES public.credito (id_credito, id_asociado)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;

ALTER TABLE public.tarjeta_credito ADD CONSTRAINT credito_tarjeta_credito_fk
FOREIGN KEY (id_credito, id_asociado)
REFERENCES public.credito (id_credito, id_asociado)
ON DELETE RESTRICT
ON UPDATE RESTRICT
NOT DEFERRABLE;

ALTER TABLE public.pago_cuota_credito ADD CONSTRAINT cuota_pago_cuota_credito_fk
FOREIGN KEY (id_cuota, id_asociado, id_credito)
REFERENCES public.cuota (id_cuota, id_asociado, id_credito)
ON DELETE CASCADE
ON UPDATE CASCADE
NOT DEFERRABLE;
