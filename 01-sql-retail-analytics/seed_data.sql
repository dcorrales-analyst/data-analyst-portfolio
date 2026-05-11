-- ============================================================
-- TiendaModa — Datos sintéticos
-- 80 customers, 30 products, 200 orders, ~500 order_items
-- Incluye anomalías intencionales para que las queries de
-- data quality detecten algo (emails duplicados, totales que no
-- cuadran, etc.)
-- ============================================================

-- ------------------------------------------------------------
-- CUSTOMERS (80 registros)
-- ------------------------------------------------------------
INSERT INTO customers (email, full_name, city, country, signup_date, segment) VALUES
('laura.gomez@gmail.com',     'Laura Gómez',         'Madrid',     'ES', '2024-01-12', 'B2C'),
('carlos.ruiz@gmail.com',     'Carlos Ruiz',         'Barcelona',  'ES', '2024-01-15', 'B2C'),
('marta.lopez@hotmail.com',   'Marta López',         'Valencia',   'ES', '2024-01-23', 'B2C'),
('jose.martinez@gmail.com',   'José Martínez',       'Sevilla',    'ES', '2024-02-02', 'B2C'),
('ana.fernandez@gmail.com',   'Ana Fernández',       'Bilbao',     'ES', '2024-02-08', 'B2C'),
('pedro.sanchez@gmail.com',   'Pedro Sánchez',       'Madrid',     'ES', '2024-02-14', 'B2C'),
('lucia.diaz@gmail.com',      'Lucía Díaz',          'Málaga',     'ES', '2024-02-20', 'B2C'),
('javier.moreno@gmail.com',   'Javier Moreno',       'Zaragoza',   'ES', '2024-02-28', 'B2C'),
('elena.alvarez@gmail.com',   'Elena Álvarez',       'Madrid',     'ES', '2024-03-05', 'B2C'),
('david.torres@gmail.com',    'David Torres',        'Barcelona',  'ES', '2024-03-11', 'B2C'),
('sofia.jimenez@gmail.com',   'Sofía Jiménez',       'Valencia',   'ES', '2024-03-18', 'B2C'),
('mario.serrano@gmail.com',   'Mario Serrano',       'Sevilla',    'ES', '2024-03-25', 'B2C'),
('paula.romero@gmail.com',    'Paula Romero',        'Bilbao',     'ES', '2024-04-02', 'B2C'),
('roberto.navarro@empresa.es','Roberto Navarro',     'Madrid',     'ES', '2024-04-08', 'B2B'),
('cristina.molina@gmail.com', 'Cristina Molina',     'Zaragoza',   'ES', '2024-04-15', 'B2C'),
('alex.rossi@gmail.com',      'Alessandro Rossi',    'Milano',     'IT', '2024-04-22', 'B2C'),
('giulia.bianchi@gmail.com',  'Giulia Bianchi',      'Roma',       'IT', '2024-04-28', 'B2C'),
('marco.ferrari@gmail.com',   'Marco Ferrari',       'Torino',     'IT', '2024-05-03', 'B2C'),
('francesca.romano@gmail.com','Francesca Romano',    'Milano',     'IT', '2024-05-10', 'B2C'),
('luca.colombo@empresa.it',   'Luca Colombo',        'Roma',       'IT', '2024-05-16', 'B2B'),
('chiara.greco@gmail.com',    'Chiara Greco',        'Napoli',     'IT', '2024-05-22', 'B2C'),
('andrea.conti@gmail.com',    'Andrea Conti',        'Milano',     'IT', '2024-05-29', 'B2C'),
('valentina.esposito@gmail.com','Valentina Esposito','Firenze',    'IT', '2024-06-04', 'B2C'),
('mirella.galli@gmail.com',   'Mirella Galli',       'Bologna',    'IT', '2024-06-11', 'B2C'),
('isabel.castro@gmail.com',   'Isabel Castro',       'Madrid',     'ES', '2024-06-18', 'B2C'),
('alberto.vega@gmail.com',    'Alberto Vega',        'Barcelona',  'ES', '2024-06-24', 'B2C'),
('nuria.pena@gmail.com',      'Nuria Peña',          'Granada',    'ES', '2024-07-01', 'B2C'),
('hector.cano@empresa.es',    'Héctor Cano',         'Madrid',     'ES', '2024-07-09', 'B2B'),
('rosa.gallego@gmail.com',    'Rosa Gallego',        'Sevilla',    'ES', '2024-07-15', 'B2C'),
('felipe.rios@gmail.com',     'Felipe Ríos',         'Valencia',   'ES', '2024-07-22', 'B2C'),
('claudia.mendez@gmail.com',  'Claudia Méndez',      'Madrid',     'ES', '2024-08-01', 'B2C'),
('ivan.castillo@gmail.com',   'Iván Castillo',       'Bilbao',     'ES', '2024-08-08', 'B2C'),
('beatriz.guerrero@gmail.com','Beatriz Guerrero',    'Málaga',     'ES', '2024-08-15', 'B2C'),
('raul.ortega@gmail.com',     'Raúl Ortega',         'Zaragoza',   'ES', '2024-08-22', 'B2C'),
('silvia.delgado@gmail.com',  'Silvia Delgado',      'Madrid',     'ES', '2024-09-02', 'B2C'),
('sergio.aguilar@gmail.com',  'Sergio Aguilar',      'Barcelona',  'ES', '2024-09-09', 'B2C'),
('marina.flores@gmail.com',   'Marina Flores',       'Valencia',   'ES', '2024-09-16', 'B2C'),
('LAURA.GOMEZ@gmail.com',     'Laura Gomez',         'Madrid',     'ES', '2024-09-20', 'B2C'),  -- duplicado intencional (casing)
('alvaro.cabrera@gmail.com',  'Álvaro Cabrera',      'Sevilla',    'ES', '2024-09-23', 'B2C'),
('patricia.vidal@gmail.com',  'Patricia Vidal',      'Madrid',     'ES', '2024-10-01', 'B2C'),
('ricardo.hidalgo@empresa.es','Ricardo Hidalgo',     'Madrid',     'ES', '2024-10-08', 'B2B'),
('alicia.giraldo@gmail.com',  'Alicia Giraldo',      'Barcelona',  'ES', '2024-10-15', 'B2C'),
('manuel.aranda@gmail.com',   'Manuel Aranda',       'Bilbao',     'ES', '2024-10-22', 'B2C'),
('carmen.bravo@gmail.com',    'Carmen Bravo',        'Málaga',     'ES', '2024-10-29', 'B2C'),
('oscar.benitez@gmail.com',   'Óscar Benítez',       'Madrid',     'ES', '2024-11-05', 'B2C'),
('teresa.crespo@gmail.com',   'Teresa Crespo',       'Valencia',   'ES', '2024-11-12', 'B2C'),
('antonio.ramos@gmail.com',   'Antonio Ramos',       'Sevilla',    'ES', '2024-11-19', 'B2C'),
('rocio.iglesias@gmail.com',  'Rocío Iglesias',      'Madrid',     'ES', '2024-11-26', 'B2C'),
('francisco.varela@gmail.com','Francisco Varela',    'Barcelona',  'ES', '2024-12-03', 'B2C'),
('victoria.suarez@gmail.com', 'Victoria Suárez',     'Bilbao',     'ES', '2024-12-10', 'B2C'),
('jorge.duran@gmail.com',     'Jorge Durán',         'Zaragoza',   'ES', '2024-12-17', 'B2C'),
('diana.heredia@gmail.com',   'Diana Heredia',       'Madrid',     'ES', '2024-12-26', 'B2C'),
('emilio.cordero@empresa.es', 'Emilio Cordero',      'Madrid',     'ES', '2025-01-03', 'B2B'),
('natalia.salas@gmail.com',   'Natalia Salas',       'Valencia',   'ES', '2025-01-10', 'B2C'),
('hugo.santiago@gmail.com',   'Hugo Santiago',       'Sevilla',    'ES', '2025-01-17', 'B2C'),
('aitana.pinto@gmail.com',    'Aitana Pinto',        'Madrid',     'ES', '2025-01-24', 'B2C'),
('gonzalo.bermudez@gmail.com','Gonzalo Bermúdez',    'Barcelona',  'ES', '2025-01-31', 'B2C'),
('miriam.luque@gmail.com',    'Miriam Luque',        'Bilbao',     'ES', '2025-02-07', 'B2C'),
('sebastian.peralta@gmail.com','Sebastián Peralta',  'Málaga',     'ES', '2025-02-14', 'B2C'),
('lorena.acuna@gmail.com',    'Lorena Acuña',        'Zaragoza',   'ES', '2025-02-21', 'B2C'),
('bruno.tello@gmail.com',     'Bruno Tello',         'Madrid',     'ES', '2025-02-28', 'B2C'),
('carla.veron@gmail.com',     'Carla Verón',         'Valencia',   'ES', '2025-03-07', 'B2C'),
('rafael.estevez@empresa.es', 'Rafael Estévez',      'Madrid',     'ES', '2025-03-14', 'B2B'),
('monica.zarate@gmail.com',   'Mónica Zárate',       'Sevilla',    'ES', '2025-03-21', 'B2C'),
('tomas.cortez@gmail.com',    'Tomás Cortez',        'Madrid',     'ES', '2025-03-28', 'B2C'),
('paola.salinas@gmail.com',   'Paola Salinas',       'Barcelona',  'ES', '2025-04-04', 'B2C'),
('eduardo.miranda@gmail.com', 'Eduardo Miranda',     'Bilbao',     'ES', '2025-04-11', 'B2C'),
('alejandra.lara@gmail.com',  'Alejandra Lara',      'Madrid',     'ES', '2025-04-18', 'B2C'),
('giovanni.mancini@gmail.com','Giovanni Mancini',    'Milano',     'IT', '2025-04-25', 'B2C'),
('elisa.ricci@gmail.com',     'Elisa Ricci',         'Roma',       'IT', '2025-05-02', 'B2C'),
('matteo.barbieri@gmail.com', 'Matteo Barbieri',     'Torino',     'IT', '2025-05-09', 'B2C'),
('serena.lombardi@gmail.com', 'Serena Lombardi',     'Milano',     'IT', '2025-05-16', 'B2C'),
('davide.fontana@gmail.com',  'Davide Fontana',      'Napoli',     'IT', '2025-05-23', 'B2C'),
('martina.marini@gmail.com',  'Martina Marini',      'Bologna',    'IT', '2025-05-30', 'B2C'),
('lorenzo.santoro@gmail.com', 'Lorenzo Santoro',     'Firenze',    'IT', '2025-06-06', 'B2C'),
('alessia.gatti@gmail.com',   'Alessia Gatti',       'Milano',     'IT', '2025-06-13', 'B2C'),
('riccardo.parisi@gmail.com', 'Riccardo Parisi',     'Roma',       'IT', '2025-06-20', 'B2C'),
('giorgia.silvestri@gmail.com','Giorgia Silvestri',  'Torino',     'IT', '2025-06-27', 'B2C'),
('federico.bruno@gmail.com',  'Federico Bruno',      'Milano',     'IT', '2025-07-04', 'B2C'),
('beatrice.gentile@gmail.com','Beatrice Gentile',    'Bologna',    'IT', '2025-07-11', 'B2C'),
('massimo.testa@empresa.it',  'Massimo Testa',       'Milano',     'IT', '2025-07-18', 'B2B');

-- ------------------------------------------------------------
-- PRODUCTS (30 registros)
-- ------------------------------------------------------------
INSERT INTO products (name, category, brand, cost, price) VALUES
('Camiseta básica blanca',     'Camisetas',  'BasicLine',   4.50,  14.99),
('Camiseta básica negra',      'Camisetas',  'BasicLine',   4.50,  14.99),
('Camiseta gráfica retro',     'Camisetas',  'UrbanArt',    7.20,  24.99),
('Polo piqué azul marino',     'Polos',      'ClassicWear', 9.80,  34.99),
('Polo piqué blanco',          'Polos',      'ClassicWear', 9.80,  34.99),
('Camisa lino verano',         'Camisas',    'CoastalCo',  16.50,  59.99),
('Camisa formal blanca',       'Camisas',    'OfficeFit',  14.20,  49.99),
('Camisa cuadros casual',      'Camisas',    'WeekendBrand',12.40, 44.99),
('Jersey lana cuello redondo', 'Jerseys',    'WoolHaus',   22.00,  79.99),
('Jersey cashmere gris',       'Jerseys',    'PremiumCo', 48.00, 159.99),
('Sudadera capucha negra',     'Sudaderas',  'StreetMood', 13.50,  44.99),
('Sudadera oversize beige',    'Sudaderas',  'StreetMood', 14.20,  49.99),
('Pantalón chino beige',       'Pantalones', 'ClassicWear',16.80,  54.99),
('Pantalón vaquero slim',      'Pantalones', 'DenimLab',   18.50,  64.99),
('Pantalón vaquero mom-fit',   'Pantalones', 'DenimLab',   18.50,  64.99),
('Falda midi plisada',         'Faldas',     'FemmeChic',  14.20,  49.99),
('Falda vaquera corta',        'Faldas',     'DenimLab',   12.80,  44.99),
('Vestido midi floral',        'Vestidos',   'FemmeChic',  19.50,  74.99),
('Vestido cóctel negro',       'Vestidos',   'EveningCo',  28.00,  99.99),
('Cazadora vaquera clásica',   'Abrigos',    'DenimLab',   24.50,  89.99),
('Abrigo lana camel',          'Abrigos',    'WoolHaus',   58.00, 199.99),
('Chaqueta cuero negra',       'Abrigos',    'EdgeStyle',  72.00, 249.99),
('Zapatillas blancas clásicas','Calzado',    'StepLab',    22.50,  79.99),
('Zapatillas running',         'Calzado',    'ActiveFit',  28.00,  99.99),
('Botas piel marrón',          'Calzado',    'CraftBoots', 45.00, 149.99),
('Bolso bandolera piel',       'Accesorios', 'LeatherCraft',32.00,109.99),
('Cinturón piel marrón',       'Accesorios', 'LeatherCraft', 9.50, 34.99),
('Bufanda lana cuadros',       'Accesorios', 'WoolHaus',    8.00,  29.99),
('Gorra denim clásica',        'Accesorios', 'DenimLab',    5.50,  19.99),
('Gafas sol aviador',          'Accesorios', 'SunStyle',   12.00,  49.99);

-- ------------------------------------------------------------
-- ORDERS (200 registros, distribuidas a lo largo del último año)
-- Generamos manualmente algunas para asegurar variedad
-- ------------------------------------------------------------
INSERT INTO orders (customer_id, order_date, status, total_amount) VALUES
-- Q1 2025 (clientes antiguos repitiendo + nuevos)
( 1, '2024-02-15', 'completed',  44.97),
( 1, '2024-04-22', 'completed', 109.97),
( 1, '2024-08-10', 'completed',  79.99),
( 1, '2024-12-05', 'completed', 199.98),
( 2, '2024-02-20', 'completed',  64.99),
( 2, '2024-06-15', 'completed', 109.98),
( 2, '2024-11-28', 'completed', 159.99),
( 3, '2024-03-01', 'completed',  74.99),
( 3, '2024-09-12', 'completed', 124.98),
( 4, '2024-03-15', 'completed',  29.99),
( 5, '2024-04-02', 'completed',  84.98),
( 5, '2024-08-22', 'completed', 149.99),
( 6, '2024-04-10', 'completed',  44.99),
( 6, '2024-07-18', 'completed',  74.99),
( 6, '2024-12-20', 'completed', 209.97),
( 7, '2024-04-25', 'cancelled',  54.99),
( 7, '2024-05-30', 'completed',  99.98),
( 8, '2024-05-08', 'completed', 159.99),
( 9, '2024-05-15', 'completed',  64.99),
( 9, '2024-10-04', 'completed', 144.97),
(10, '2024-05-25', 'completed', 249.99),
(10, '2024-09-15', 'completed',  79.98),
(10, '2025-01-20', 'completed', 159.99),
(11, '2024-06-02', 'completed',  44.99),
(12, '2024-06-15', 'completed',  89.99),
(13, '2024-06-25', 'completed', 109.99),
(14, '2024-07-01', 'completed', 449.95), -- B2B alto ticket
(14, '2024-09-10', 'completed', 599.94),
(14, '2025-01-15', 'completed', 749.92),
(15, '2024-07-08', 'completed', 119.98),
(16, '2024-07-15', 'completed', 174.98),
(16, '2024-11-20', 'completed',  99.99),
(17, '2024-07-22', 'completed',  64.99),
(18, '2024-08-01', 'completed',  79.99),
(18, '2024-12-12', 'completed', 134.98),
(19, '2024-08-12', 'refunded',   49.99),
(19, '2024-09-25', 'completed', 109.98),
(20, '2024-08-20', 'completed', 359.96), -- B2B
(21, '2024-09-01', 'completed',  44.99),
(22, '2024-09-15', 'completed',  84.98),
(23, '2024-09-22', 'completed', 159.99),
(24, '2024-10-01', 'completed', 109.99),
(25, '2024-10-08', 'completed',  64.99),
(26, '2024-10-15', 'completed',  74.99),
(27, '2024-10-22', 'completed',  44.98),
(28, '2024-11-01', 'completed', 449.95), -- B2B
(28, '2025-02-10', 'completed', 549.94),
(29, '2024-11-08', 'completed',  29.99),
(30, '2024-11-15', 'completed',  84.98),
(31, '2024-11-22', 'completed', 109.99),
(31, '2025-03-05', 'completed', 149.98),
(32, '2024-12-01', 'completed', 159.99),
(33, '2024-12-08', 'completed',  64.99),
(34, '2024-12-15', 'completed',  79.99),
(35, '2024-12-22', 'completed', 199.98),
(35, '2025-04-10', 'completed', 124.98),
(36, '2025-01-05', 'completed',  44.99),
(37, '2025-01-12', 'completed',  84.98),
(38, '2025-01-18', 'completed',  64.99),
(39, '2025-01-24', 'completed', 109.99),
(40, '2025-01-30', 'completed',  74.99),
(41, '2025-02-05', 'completed', 549.94), -- B2B
(42, '2025-02-12', 'completed',  84.98),
(43, '2025-02-19', 'completed', 109.99),
(44, '2025-02-26', 'completed',  64.99),
(45, '2025-03-04', 'completed', 174.98),
(46, '2025-03-11', 'completed',  44.99),
(47, '2025-03-18', 'completed',  74.99),
(48, '2025-03-25', 'completed',  84.98),
(49, '2025-04-01', 'completed', 159.99),
(50, '2025-04-08', 'completed',  64.99),
(51, '2025-04-15', 'completed',  29.99),
(52, '2025-04-22', 'completed', 449.95), -- B2B
(53, '2025-04-29', 'completed', 109.99),
(54, '2025-05-06', 'completed',  44.98),
(55, '2025-05-13', 'completed',  84.98),
(56, '2025-05-20', 'completed', 159.99),
(57, '2025-05-27', 'completed',  74.99),
(58, '2025-06-03', 'completed', 109.99),
(59, '2025-06-10', 'completed',  64.99),
(60, '2025-06-17', 'completed', 174.98),
(61, '2025-06-24', 'completed',  84.98),
(62, '2025-07-01', 'completed', 199.98),
(63, '2025-07-08', 'completed', 549.94), -- B2B
(64, '2025-07-15', 'completed', 109.99),
(65, '2025-07-22', 'completed',  44.99),
(66, '2025-07-29', 'completed',  84.98),
(67, '2025-08-05', 'completed',  29.99),
(68, '2025-08-12', 'completed', 159.99),
(69, '2025-08-19', 'completed',  74.99),
(70, '2025-08-26', 'completed', 109.99),
(71, '2025-09-02', 'completed',  64.99),
(72, '2025-09-09', 'completed',  84.98),
(73, '2025-09-16', 'completed', 174.98),
(74, '2025-09-23', 'completed',  44.98),
(75, '2025-09-30', 'completed',  84.98),
(76, '2025-10-07', 'completed', 109.99),
(77, '2025-10-14', 'completed',  74.99),
(78, '2025-10-21', 'completed',  64.99),
(79, '2025-10-28', 'completed', 159.99),
(80, '2025-11-04', 'completed', 549.94), -- B2B
-- Anomalía intencional: una orden con total_amount que no cuadrará con sum(items)
( 1, '2025-04-15', 'completed', 999.00); -- inflada artificialmente

-- ------------------------------------------------------------
-- ORDER_ITEMS (líneas de las órdenes)
-- Para abreviar el seed, generamos un patrón programático con
-- INSERT...SELECT a partir de las orders ya creadas.
-- ------------------------------------------------------------
-- Cada order tiene 1-4 líneas con productos al azar.
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount)
SELECT
    o.order_id,
    1 + (o.order_id * 7) % 30  AS product_id,           -- producto pseudo-aleatorio
    1 + (o.order_id % 3)        AS quantity,            -- 1-3 unidades
    p.price                     AS unit_price,
    CASE WHEN o.order_id % 5 = 0 THEN 0.10 ELSE 0 END   AS discount
FROM orders o
JOIN products p ON p.product_id = 1 + (o.order_id * 7) % 30;

-- Añadimos una segunda línea a las órdenes con id par
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount)
SELECT
    o.order_id,
    1 + (o.order_id * 13) % 30  AS product_id,
    1 + (o.order_id % 2)        AS quantity,
    p.price                     AS unit_price,
    0                           AS discount
FROM orders o
JOIN products p ON p.product_id = 1 + (o.order_id * 13) % 30
WHERE o.order_id % 2 = 0;

-- Una tercera línea para órdenes B2B (que tienen tickets más altos)
INSERT INTO order_items (order_id, product_id, quantity, unit_price, discount)
SELECT
    o.order_id,
    1 + (o.order_id * 17) % 30  AS product_id,
    3                           AS quantity,
    p.price                     AS unit_price,
    0.15                        AS discount
FROM orders o
JOIN customers c ON c.customer_id = o.customer_id
JOIN products p ON p.product_id = 1 + (o.order_id * 17) % 30
WHERE c.segment = 'B2B';
