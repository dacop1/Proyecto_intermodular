-- electro inventario copete - ud2 - mysql 8.0.16 o superior

DROP DATABASE IF EXISTS electro_inventario_copete;
CREATE DATABASE electro_inventario_copete CHARACTER SET utf8mb4;
USE electro_inventario_copete;

-- tablas sin dependencias
CREATE TABLE Cliente (
  id_cliente   INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL,
  nif          VARCHAR(15)  NOT NULL UNIQUE,
  telefono     VARCHAR(20),
  correo       VARCHAR(100),
  direccion    VARCHAR(150),
  activo       BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE Categoria (
  id_categoria INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(60) NOT NULL UNIQUE
);

CREATE TABLE Proveedor (
  id_proveedor INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL,
  telefono     VARCHAR(20),
  correo       VARCHAR(100)
);

CREATE TABLE Usuario (
  id_usuario      INT AUTO_INCREMENT PRIMARY KEY,
  nombre          VARCHAR(100) NOT NULL,
  correo          VARCHAR(100) NOT NULL UNIQUE,
  contrasena_hash VARCHAR(255) NOT NULL,
  rol             VARCHAR(15)  NOT NULL CHECK (rol IN ('Administrador','Empleado')),
  tema            VARCHAR(10)  NOT NULL DEFAULT 'claro' CHECK (tema IN ('claro','oscuro')),
  activo          BOOLEAN NOT NULL DEFAULT TRUE
);

-- dependen de cliente, categoria y proveedor
CREATE TABLE Obra (
  id_obra      INT AUTO_INCREMENT PRIMARY KEY,
  nombre       VARCHAR(100) NOT NULL,
  direccion    VARCHAR(150),
  fecha_inicio DATE NOT NULL,
  estado       VARCHAR(15) NOT NULL DEFAULT 'pendiente'
               CHECK (estado IN ('pendiente','en curso','finalizada')),
  id_cliente   INT NOT NULL,
  FOREIGN KEY (id_cliente) REFERENCES Cliente(id_cliente)
);

CREATE TABLE Material (
  id_material   INT AUTO_INCREMENT PRIMARY KEY,
  nombre        VARCHAR(100) NOT NULL,
  referencia    VARCHAR(50)  NOT NULL UNIQUE,
  precio_compra DECIMAL(10,2) NOT NULL CHECK (precio_compra >= 0),
  stock_minimo  INT NOT NULL DEFAULT 0 CHECK (stock_minimo >= 0),
  activo        BOOLEAN NOT NULL DEFAULT TRUE,
  id_categoria  INT NOT NULL,
  id_proveedor  INT NOT NULL,
  FOREIGN KEY (id_categoria) REFERENCES Categoria(id_categoria),
  FOREIGN KEY (id_proveedor) REFERENCES Proveedor(id_proveedor)
);

-- dependen de obra, material y usuario
CREATE TABLE Presupuesto (
  id_presupuesto INT AUTO_INCREMENT PRIMARY KEY,
  fecha          DATE NOT NULL,
  estado         VARCHAR(10) NOT NULL DEFAULT 'borrador'
                 CHECK (estado IN ('borrador','enviado','aceptado','rechazado')),
  iva            DECIMAL(4,2) NOT NULL DEFAULT 21.00,
  id_obra        INT NOT NULL,
  FOREIGN KEY (id_obra) REFERENCES Obra(id_obra)
);

CREATE TABLE Gasto (
  id_gasto INT AUTO_INCREMENT PRIMARY KEY,
  concepto VARCHAR(150) NOT NULL,
  importe  DECIMAL(10,2) NOT NULL CHECK (importe > 0),
  fecha    DATE NOT NULL,
  id_obra  INT NULL, -- null: gasto general
  FOREIGN KEY (id_obra) REFERENCES Obra(id_obra)
);

CREATE TABLE Movimiento (
  id_movimiento INT AUTO_INCREMENT PRIMARY KEY,
  tipo          VARCHAR(10) NOT NULL CHECK (tipo IN ('entrada','salida')),
  cantidad      INT NOT NULL CHECK (cantidad > 0),
  fecha_hora    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  id_material   INT NOT NULL,
  id_usuario    INT NOT NULL,
  id_obra       INT NULL, -- solo en salidas
  FOREIGN KEY (id_material) REFERENCES Material(id_material),
  FOREIGN KEY (id_usuario)  REFERENCES Usuario(id_usuario),
  FOREIGN KEY (id_obra)     REFERENCES Obra(id_obra)
);

-- depende de presupuesto
CREATE TABLE LineaPresupuesto (
  id_linea        INT AUTO_INCREMENT PRIMARY KEY,
  concepto        VARCHAR(150) NOT NULL,
  tipo            VARCHAR(15) NOT NULL
                  CHECK (tipo IN ('material','mano de obra','otros')),
  cantidad        DECIMAL(10,2) NOT NULL CHECK (cantidad > 0),
  precio_unitario DECIMAL(10,2) NOT NULL CHECK (precio_unitario >= 0),
  id_presupuesto  INT NOT NULL,
  FOREIGN KEY (id_presupuesto) REFERENCES Presupuesto(id_presupuesto)
    ON DELETE CASCADE
);

-- datos de prueba
INSERT INTO Cliente (nombre, nif, telefono, correo, direccion)
VALUES ('Juan Pérez', '12345678A', '600111222', 'juan@correo.es', 'C/ Mayor 5');

INSERT INTO Categoria (nombre) VALUES ('Cableado'), ('Iluminación');

INSERT INTO Proveedor (nombre, telefono)
VALUES ('Suministros Eléctricos SL', '956000111');

INSERT INTO Usuario (nombre, correo, contrasena_hash, rol)
VALUES ('Admin', 'admin@copete.es', 'hash_de_ejemplo', 'Administrador'),
       ('Luis', 'luis@copete.es', 'hash_de_ejemplo', 'Empleado');

INSERT INTO Obra (nombre, direccion, fecha_inicio, estado, id_cliente)
VALUES ('Reforma vivienda', 'C/ Mayor 5', '2026-12-01', 'en curso', 1);

INSERT INTO Material (nombre, referencia, precio_compra, stock_minimo, id_categoria, id_proveedor)
VALUES ('Cable 2,5 mm (rollo 100 m)', 'CAB-025', 45.00, 5, 1, 1),
       ('Foco LED empotrable', 'LED-010', 6.50, 10, 2, 1);

INSERT INTO Movimiento (tipo, cantidad, id_material, id_usuario)
VALUES ('entrada', 20, 1, 1),
       ('entrada', 30, 2, 1);

INSERT INTO Movimiento (tipo, cantidad, id_material, id_usuario, id_obra)
VALUES ('salida', 4, 1, 2, 1),
       ('salida', 25, 2, 2, 1);

INSERT INTO Gasto (concepto, importe, fecha, id_obra)
VALUES ('Desplazamiento a la obra', 30.00, '2026-12-02', 1);

INSERT INTO Presupuesto (fecha, estado, id_obra)
VALUES ('2026-11-28', 'enviado', 1);

INSERT INTO LineaPresupuesto (concepto, tipo, cantidad, precio_unitario, id_presupuesto)
VALUES ('Cable 2,5 mm', 'material', 4, 60.00, 1),
       ('Focos LED', 'material', 25, 9.00, 1),
       ('Mano de obra', 'mano de obra', 10, 35.00, 1);

-- stock actual (entradas menos salidas)
SELECT m.nombre, m.stock_minimo,
       COALESCE(SUM(CASE WHEN mv.tipo = 'entrada' THEN mv.cantidad
                         ELSE -mv.cantidad END), 0) AS stock_actual
FROM Material m
LEFT JOIN Movimiento mv ON mv.id_material = m.id_material
GROUP BY m.id_material, m.nombre, m.stock_minimo;

-- total de un presupuesto
SELECT SUM(l.cantidad * l.precio_unitario)                AS base,
       SUM(l.cantidad * l.precio_unitario) * p.iva / 100  AS iva,
       SUM(l.cantidad * l.precio_unitario) * (1 + p.iva / 100) AS total
FROM Presupuesto p
JOIN LineaPresupuesto l ON l.id_presupuesto = p.id_presupuesto
WHERE p.id_presupuesto = 1
GROUP BY p.id_presupuesto, p.iva;