-- Script DDL + Seed PostgreSQL para Supabase (FERRAMAS)
-- Compatible con las entidades JPA de ferramas-api

BEGIN;

CREATE TABLE IF NOT EXISTS sucursal (
    id_sucursal BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(255),
    direccion VARCHAR(255),
    comuna VARCHAR(255),
    region VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS marca (
    id_marca BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(255)
);

CREATE TABLE IF NOT EXISTS producto (
    id_producto BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(255),
    descripcion VARCHAR(255),
    precio NUMERIC(38,2),
    url_imagen VARCHAR(255),
    estado BOOLEAN DEFAULT TRUE,
    id_marca BIGINT REFERENCES marca(id_marca)
);

CREATE TABLE IF NOT EXISTS usuario (
    id_usuario BIGSERIAL PRIMARY KEY,
    nombre VARCHAR(255) NOT NULL,
    rut VARCHAR(255) NOT NULL UNIQUE,
    correo VARCHAR(255) NOT NULL UNIQUE,
    telefono VARCHAR(255),
    nombre_usuario VARCHAR(255) NOT NULL UNIQUE,
    contrasenia VARCHAR(255) NOT NULL,
    tipo_usuario VARCHAR(255) NOT NULL,
    cambio_password BOOLEAN,
    id_sucursal BIGINT REFERENCES sucursal(id_sucursal)
);

CREATE TABLE IF NOT EXISTS pedido (
    id_pedido BIGSERIAL PRIMARY KEY,
    id_usuario_cliente BIGINT NOT NULL REFERENCES usuario(id_usuario),
    fecha TIMESTAMP(6),
    estado VARCHAR(255),
    metodo_pago VARCHAR(255),
    retiro_en_tienda BOOLEAN
);

CREATE TABLE IF NOT EXISTS detallepedido (
    id_detalle BIGSERIAL PRIMARY KEY,
    id_pedido BIGINT REFERENCES pedido(id_pedido),
    id_producto BIGINT REFERENCES producto(id_producto),
    cantidad INTEGER,
    precio_unitario DOUBLE PRECISION
);

CREATE TABLE IF NOT EXISTS pago (
    id_pago BIGSERIAL PRIMARY KEY,
    id_pedido BIGINT UNIQUE REFERENCES pedido(id_pedido),
    fecha_pago TIMESTAMP(6),
    confirmado BOOLEAN NOT NULL,
    confirmado_por BIGINT REFERENCES usuario(id_usuario)
);

CREATE TABLE IF NOT EXISTS despacho (
    id_despacho BIGSERIAL PRIMARY KEY,
    id_pedido BIGINT UNIQUE REFERENCES pedido(id_pedido),
    encargado_despacho BIGINT REFERENCES usuario(id_usuario),
    fecha_despacho TIMESTAMP(6),
    direccion_entrega VARCHAR(255),
    entregado BOOLEAN NOT NULL
);

CREATE TABLE IF NOT EXISTS inventario (
    id_inventario BIGSERIAL PRIMARY KEY,
    id_producto BIGINT REFERENCES producto(id_producto),
    id_sucursal BIGINT REFERENCES sucursal(id_sucursal),
    stock INTEGER,
    ultima_actualizacion_por VARCHAR(255)
);

-- Limpieza completa y reinicio de secuencias
TRUNCATE TABLE despacho, pago, detallepedido, pedido, usuario, inventario, producto, marca, sucursal
RESTART IDENTITY CASCADE;

-- Sucursales
INSERT INTO sucursal (nombre, direccion, comuna, region) VALUES
('Sucursal Centro', 'Av. Libertador Bernardo O’Higgins 1234', 'Santiago Centro', 'Región Metropolitana'),
('Sucursal Norte', 'Av. Américo Vespucio 5678', 'Conchalí', 'Región Metropolitana'),
('Sucursal Sur', 'Gran Avenida 9020', 'La Cisterna', 'Región Metropolitana'),
('Sucursal Poniente', 'Av. Pajaritos 1123', 'Maipú', 'Región Metropolitana');

-- Marcas
INSERT INTO marca (nombre) VALUES
('Bosch'),
('Makita'),
('Stanley'),
('Sika'),
('DeWalt'),
('Black+Decker'),
('3M'),
('Tramontina'),
('Irwin'),
('Total');

-- Productos
INSERT INTO producto (nombre, descripcion, precio, id_marca, url_imagen, estado) VALUES
('Taladro Bosch 500W', 'Taladro eléctrico profesional', 59990, 1, 'https://imagedelivery.net/4fYuQyy-r8_rpBpcY7lH_A/sodimacCL/7318774_03/w=800,h=800,fit=pad', TRUE),
('Sierra Circular Makita', 'Corte de madera profesional', 89990, 2, 'https://herramientas.cl/media/catalog/product/2/2/22281.jpg?quality=100&fit=bounds&height=650&width=550', TRUE),
('Cinta métrica Stanley', '5 metros, metálica', 5990, 3, 'https://http2.mlstatic.com/D_Q_NP_633860-MLA74676490278_022024-O.webp', TRUE),
('Sellador Sika Flex', 'Sellador para grietas', 4990, 4, 'https://trongemen.cl/wp-content/uploads/Sikaflex_11C.jpg', TRUE),
('Atornillador DeWalt', 'Inalámbrico con batería', 65990, 5, 'https://herramientas.cl/media/catalog/product/d/c/dcf7871b-b3_1.jpg?quality=100&fit=bounds&height=650&width=550', TRUE),
('Lijadora Black+Decker', 'Multifunción 200W', 32990, 6, 'https://http2.mlstatic.com/D_NQ_NP_925699-MLC42119920241_062020-O-lijadora-13-135w-black-decker-cd450-b2c.webp', TRUE),
('Mascarillas 3M', 'N95, caja de 10 unidades', 9900, 7, 'https://multimedia.3m.com/mws/media/1203374J/3m-8801h-shell-hospital-mask.jpg?width=506', TRUE),
('Alicate Tramontina', 'Uso general, ergonómico', 7990, 8, 'https://herramientasferreteria.cl/wp-content/uploads/2024/01/44302016PDM001B-600x600.webp', TRUE),
('Nivel Irwin', '60 cm, magnético', 12990, 9, 'https://http2.mlstatic.com/D_Q_NP_876478-MLU74123306753_012024-O.webp', TRUE),
('Destornillador Total', 'Punta plana, mango de goma', 2990, 10, 'https://rimage.ripley.cl/home.ripley/Attachment/MKP/2/MPM00060501206/full_image-1.webp', TRUE);

-- Usuarios por rol
INSERT INTO usuario (nombre, rut, correo, telefono, nombre_usuario, contrasenia, tipo_usuario, cambio_password, id_sucursal) VALUES
('Cliente Ferramas', '11.111.111-1', 'cliente@ferramas.cl', '+56910010000', 'cliente', 'cliente123', 'cliente', FALSE, 1),
('Admin Ferramas', '22.222.222-2', 'admin@ferramas.cl', '+56920020000', 'admin', '22.222.222-2', 'administrador', TRUE, 2),
('Vendedor Ferramas', '33.333.333-3', 'vendedor@ferramas.cl', '+56930030000', 'vendedor', 'vendedor123', 'vendedor', FALSE, 3),
('Bodeguero Ferramas', '44.444.444-4', 'bodega@ferramas.cl', '+56940040000', 'bodeguero', 'bodega123', 'bodeguero', FALSE, 4),
('Contador Ferramas', '55.555.555-5', 'contador@ferramas.cl', '+56950050000', 'contador', 'contador123', 'contador', FALSE, 1);

-- Pedidos con variedad de métodos de pago
INSERT INTO pedido (id_usuario_cliente, metodo_pago, retiro_en_tienda, estado) VALUES
(1, 'debito', TRUE, 'pendiente'),
(1, 'credito', FALSE, 'aprobado'),
(1, 'transferencia', TRUE, 'despachado'),
(1, 'paypal', FALSE, 'rechazado');

-- Detalle de pedidos
INSERT INTO detallepedido (id_pedido, id_producto, cantidad, precio_unitario) VALUES
(1, 1, 2, 59990),
(2, 2, 1, 89990),
(3, 3, 3, 5990),
(4, 4, 1, 4990);

-- Pagos
INSERT INTO pago (id_pedido, confirmado_por, confirmado) VALUES
(1, 2, TRUE),
(2, 2, TRUE),
(3, 2, TRUE),
(4, 2, FALSE);

-- Despachos
INSERT INTO despacho (id_pedido, encargado_despacho, fecha_despacho, direccion_entrega, entregado) VALUES
(1, 4, NOW(), 'Calle Ejemplo 123, Santiago', TRUE),
(3, 4, NOW(), 'Pasaje San Diego 456, La Cisterna', FALSE);

-- Inventario distribuido por sucursal y producto
INSERT INTO inventario (id_sucursal, id_producto, stock) VALUES
(1, 1, 10),
(1, 3, 20),
(1, 5, 8),
(2, 2, 12),
(2, 6, 6),
(2, 8, 15),
(3, 1, 5),
(3, 4, 25),
(3, 7, 18),
(4, 9, 7),
(4, 10, 10),
(4, 2, 6);

COMMIT;
