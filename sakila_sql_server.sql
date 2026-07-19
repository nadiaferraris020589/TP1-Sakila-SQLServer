
USE master;
GO

IF DB_ID('Sakila') IS NOT NULL
BEGIN
    ALTER DATABASE Sakila
    SET SINGLE_USER
    WITH ROLLBACK IMMEDIATE;

    DROP DATABASE Sakila;
END;
GO

CREATE DATABASE Sakila;
GO

USE Sakila;
GO


--Tabla Pais
CREATE TABLE Pais (
    id_pais SMALLINT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_pais
        PRIMARY KEY (id_pais)
);
GO


--Tabla Ciudad
CREATE TABLE Ciudad (
    id_ciudad SMALLINT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    id_pais SMALLINT NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_ciudad
        PRIMARY KEY (id_ciudad),

    CONSTRAINT fk_ciudad_pais
        FOREIGN KEY (id_pais)
        REFERENCES Pais(id_pais)
);
GO

CREATE INDEX idx_fk_pais
ON Ciudad(id_pais);
GO

--Tabla Direccion
CREATE TABLE Direccion (
    id_direccion SMALLINT IDENTITY(1,1) NOT NULL,
    direccion VARCHAR(50) NOT NULL,
    direccion_secundaria VARCHAR(50) NULL,
    distrito VARCHAR(20) NOT NULL,
    id_ciudad SMALLINT NOT NULL,
    codigo_postal VARCHAR(10) NULL,
    telefono VARCHAR(20) NOT NULL,
    ubicacion GEOMETRY NULL,
    ultima_actualizacion DATETIME NOT NULL
        CONSTRAINT df_direccion_ultima_actualizacion
        DEFAULT GETDATE(),

    CONSTRAINT pk_direccion
        PRIMARY KEY (id_direccion),

    CONSTRAINT fk_direccion_ciudad
        FOREIGN KEY (id_ciudad)
        REFERENCES Ciudad(id_ciudad)
);
GO

CREATE INDEX idx_direccion_id_ciudad
ON Direccion(id_ciudad);
GO

--Tabla Categoria
CREATE TABLE Categoria (
    id_categoria TINYINT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(25) NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_categoria
        PRIMARY KEY (id_categoria)
);
GO

--Tabla Actor
CREATE TABLE Actor (
    id_actor SMALLINT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(45) NOT NULL,
    apellido VARCHAR(45) NOT NULL,
    ultima_actualizacion DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT pk_actor PRIMARY KEY (id_actor)
);

CREATE INDEX idx_actor_apellido
ON Actor(apellido);
GO

--Tabla Idioma
CREATE TABLE Idioma (
    id_idioma TINYINT IDENTITY(1,1) NOT NULL,
    nombre CHAR(20) NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_idioma
        PRIMARY KEY (id_idioma)
);
GO

--Tabla Pelicula
CREATE TABLE Pelicula (
    id_pelicula SMALLINT IDENTITY(1,1) NOT NULL,
    titulo VARCHAR(128) NOT NULL,
    descripcion VARCHAR(MAX) NULL,
    anio_estreno SMALLINT NULL,
    id_idioma TINYINT NOT NULL,
    id_idioma_original TINYINT NULL,
    duracion_alquiler TINYINT NOT NULL DEFAULT 3,
    tarifa_alquiler DECIMAL(4,2) NOT NULL DEFAULT 4.99,
    duracion SMALLINT NULL,
    costo_reemplazo DECIMAL(5,2) NOT NULL DEFAULT 19.99,
    clasificacion VARCHAR(5) NOT NULL DEFAULT 'G',
    caracteristicas_especiales VARCHAR(100) NULL,
    ultima_actualizacion DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT pk_pelicula
        PRIMARY KEY (id_pelicula),

    CONSTRAINT ck_pelicula_clasificacion
        CHECK (clasificacion IN ('G', 'PG', 'PG-13', 'R', 'NC-17')),

    CONSTRAINT fk_pelicula_idioma
        FOREIGN KEY (id_idioma)
        REFERENCES Idioma(id_idioma),

    CONSTRAINT fk_pelicula_idioma_original
        FOREIGN KEY (id_idioma_original)
        REFERENCES Idioma(id_idioma)
);
GO

CREATE INDEX idx_pelicula_titulo
ON Pelicula(titulo);
GO

CREATE INDEX idx_pelicula_idioma
ON Pelicula(id_idioma);
GO

CREATE INDEX idx_pelicula_idioma_original
ON Pelicula(id_idioma_original);
GO

--Tabla TextoPelicula
CREATE TABLE Texto_Pelicula (
    id_pelicula SMALLINT NOT NULL,
    titulo VARCHAR(255) NOT NULL,
    descripcion VARCHAR(MAX) NULL,

    CONSTRAINT pk_texto_pelicula
        PRIMARY KEY (id_pelicula)
);
GO

--Tabla Actor Pelicula
CREATE TABLE Actor_Pelicula (
    id_actor SMALLINT NOT NULL,
    id_pelicula SMALLINT NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_actor_pelicula
        PRIMARY KEY (id_actor, id_pelicula),

    CONSTRAINT fk_actor_pelicula_actor
        FOREIGN KEY (id_actor)
        REFERENCES Actor(id_actor),

    CONSTRAINT fk_actor_pelicula_pelicula
        FOREIGN KEY (id_pelicula)
        REFERENCES Pelicula(id_pelicula)
);
GO

CREATE INDEX idx_actor_pelicula_id_pelicula
ON Actor_Pelicula(id_pelicula);
GO


--Tabla PeliculaCategoria
CREATE TABLE Pelicula_Categoria (
    id_pelicula SMALLINT NOT NULL,
    id_categoria TINYINT NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_pelicula_categoria
        PRIMARY KEY (id_pelicula, id_categoria),

    CONSTRAINT fk_pelicula_categoria_pelicula
        FOREIGN KEY (id_pelicula)
        REFERENCES Pelicula(id_pelicula),

    CONSTRAINT fk_pelicula_categoria_categoria
        FOREIGN KEY (id_categoria)
        REFERENCES Categoria(id_categoria)
);
GO

--Tabla Cliente
CREATE TABLE Cliente (
    id_cliente SMALLINT IDENTITY(1,1) NOT NULL,
    id_tienda TINYINT NOT NULL,
    nombre VARCHAR(45) NOT NULL,
    apellido VARCHAR(45) NOT NULL,
    email VARCHAR(50) NULL,
    id_direccion SMALLINT NOT NULL,
    activo BIT NOT NULL DEFAULT 1,
    fecha_creacion DATETIME NOT NULL,
    ultima_actualizacion DATETIME NOT NULL DEFAULT GETDATE(),

    CONSTRAINT pk_cliente
        PRIMARY KEY (id_cliente),

    CONSTRAINT fk_cliente_direccion
        FOREIGN KEY (id_direccion)
        REFERENCES Direccion(id_direccion)
);
GO

CREATE INDEX idx_cliente_tienda
ON Cliente(id_tienda);
GO

CREATE INDEX idx_cliente_direccion
ON Cliente(id_direccion);
GO

CREATE INDEX idx_cliente_apellido
ON Cliente(apellido);
GO

--Tabla Inventario
CREATE TABLE Inventario (
    id_inventario INT IDENTITY(1,1) NOT NULL,
    id_pelicula SMALLINT NOT NULL,
    id_tienda TINYINT NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_inventario
        PRIMARY KEY (id_inventario),

    CONSTRAINT fk_inventario_pelicula
        FOREIGN KEY (id_pelicula)
        REFERENCES Pelicula(id_pelicula)
);
GO

CREATE INDEX idx_inventario_pelicula
ON Inventario(id_pelicula);
GO

CREATE INDEX idx_inventario_tienda_pelicula
ON Inventario(id_tienda, id_pelicula);
GO

--Tabla Alquiler
CREATE TABLE Alquiler (
    id_alquiler INT IDENTITY(1,1) NOT NULL,
    fecha_alquiler DATETIME NOT NULL,
    id_inventario INT NOT NULL,
    id_cliente SMALLINT NOT NULL,
    fecha_devolucion DATETIME NULL,
    id_empleado TINYINT NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_alquiler
        PRIMARY KEY (id_alquiler),

    CONSTRAINT uq_alquiler_fecha_inventario_cliente
        UNIQUE (fecha_alquiler, id_inventario, id_cliente),

    CONSTRAINT fk_alquiler_inventario
        FOREIGN KEY (id_inventario)
        REFERENCES Inventario(id_inventario),

    CONSTRAINT fk_alquiler_cliente
        FOREIGN KEY (id_cliente)
        REFERENCES Cliente(id_cliente)
);
GO

CREATE INDEX idx_alquiler_inventario
ON Alquiler(id_inventario);
GO

CREATE INDEX idx_alquiler_cliente
ON Alquiler(id_cliente);
GO

CREATE INDEX idx_alquiler_empleado
ON Alquiler(id_empleado);
GO

--Tabla Pago
CREATE TABLE Pago (
    id_pago SMALLINT IDENTITY(1,1) NOT NULL,
    id_cliente SMALLINT NOT NULL,
    id_empleado TINYINT NOT NULL,
    id_alquiler INT NULL,
    importe DECIMAL(5,2) NOT NULL,
    fecha_pago DATETIME NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_pago
        PRIMARY KEY (id_pago)
);
GO

CREATE INDEX idx_pago_empleado
ON Pago(id_empleado);
GO

CREATE INDEX idx_pago_cliente
ON Pago(id_cliente);
GO

CREATE INDEX idx_pago_alquiler
ON Pago(id_alquiler);
GO

--Tabla Empleado
CREATE TABLE Empleado (
    id_empleado TINYINT IDENTITY(1,1) NOT NULL,
    nombre VARCHAR(45) NOT NULL,
    apellido VARCHAR(45) NOT NULL,
    id_direccion SMALLINT NOT NULL,
    foto VARBINARY(MAX) NULL,
    email VARCHAR(50) NULL,
    id_tienda TINYINT NOT NULL,
    activo BIT NOT NULL DEFAULT 1,
    usuario VARCHAR(16) NOT NULL,
    [contraseña] VARCHAR(40) NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_empleado
        PRIMARY KEY (id_empleado),

    CONSTRAINT fk_empleado_direccion
        FOREIGN KEY (id_direccion)
        REFERENCES Direccion(id_direccion)
);
GO

CREATE INDEX idx_empleado_tienda
ON Empleado(id_tienda);
GO

CREATE INDEX idx_empleado_direccion
ON Empleado(id_direccion);
GO
use sakila

select * from tienda
select * from empleado

--Tabla Tienda
CREATE TABLE Tienda (
    id_tienda TINYINT IDENTITY(1,1) NOT NULL,
    id_empleado_encargado TINYINT NOT NULL,
    id_direccion SMALLINT NOT NULL,
    ultima_actualizacion DATETIME NOT NULL
        DEFAULT GETDATE(),

    CONSTRAINT pk_tienda
        PRIMARY KEY (id_tienda),

    CONSTRAINT uq_tienda_encargado
        UNIQUE (id_empleado_encargado),

    CONSTRAINT fk_tienda_direccion
        FOREIGN KEY (id_direccion)
        REFERENCES Direccion(id_direccion)
);
GO

CREATE INDEX idx_tienda_direccion
ON Tienda(id_direccion);
GO

ALTER TABLE Cliente
ADD CONSTRAINT fk_cliente_tienda
FOREIGN KEY (id_tienda)
REFERENCES Tienda(id_tienda);
GO

ALTER TABLE Inventario
ADD CONSTRAINT fk_inventario_tienda
FOREIGN KEY (id_tienda)
REFERENCES Tienda(id_tienda);
GO

ALTER TABLE Alquiler
ADD CONSTRAINT fk_alquiler_empleado
FOREIGN KEY (id_empleado)
REFERENCES Empleado(id_empleado);
GO

ALTER TABLE Pago
ADD CONSTRAINT fk_pago_alquiler
FOREIGN KEY (id_alquiler)
REFERENCES Alquiler(id_alquiler)
ON DELETE SET NULL;
GO

ALTER TABLE Pago
ADD CONSTRAINT fk_pago_cliente
FOREIGN KEY (id_cliente)
REFERENCES Cliente(id_cliente);
GO

ALTER TABLE Pago
ADD CONSTRAINT fk_pago_empleado
FOREIGN KEY (id_empleado)
REFERENCES Empleado(id_empleado);
GO

ALTER TABLE Empleado
ADD CONSTRAINT fk_empleado_tienda
FOREIGN KEY (id_tienda)
REFERENCES Tienda(id_tienda);
GO

ALTER TABLE Tienda
ADD CONSTRAINT fk_tienda_empleado
FOREIGN KEY (id_empleado_encargado)
REFERENCES Empleado(id_empleado);
GO

