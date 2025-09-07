/* SQL Manager for MySQL                              5.9.1.55826 */
/* -------------------------------------------------------------- */
/* Host     : localhost                                           */
/* Port     : 3306                                                */
/* Database : pedidos_venda                                       */


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES 'utf8mb4' */;

SET FOREIGN_KEY_CHECKS=0;

DROP DATABASE IF EXISTS `pedidos_venda`;

CREATE DATABASE `pedidos_venda`
    CHARACTER SET 'utf8mb4'
    COLLATE 'utf8mb4_general_ci';

USE `pedidos_venda`;

/* Structure for the `clientes` table : */

CREATE TABLE `clientes` (
  `codigo` INTEGER(11) NOT NULL AUTO_INCREMENT,
  `nome` VARCHAR(100) COLLATE utf8mb4_general_ci NOT NULL,
  `cidade` VARCHAR(60) COLLATE utf8mb4_general_ci NOT NULL,
  `uf` CHAR(2) COLLATE utf8mb4_general_ci NOT NULL,
  PRIMARY KEY USING BTREE (`codigo`),
  KEY `idx_clientes_nome` USING BTREE (`nome`),
  KEY `idx_clientes_cidade_uf` USING BTREE (`cidade`, `uf`),
  KEY `idx_clientes_nome_cidade` USING BTREE (`nome`, `cidade`)
) ENGINE=InnoDB
AUTO_INCREMENT=26 ROW_FORMAT=DYNAMIC CHARACTER SET 'utf8mb4' COLLATE 'utf8mb4_general_ci';

/* Structure for the `pedidos` table : */

CREATE TABLE `pedidos` (
  `numero_pedido` INTEGER(11) NOT NULL AUTO_INCREMENT,
  `data_emissao` DATE NOT NULL,
  `codigo_cliente` INTEGER(11) NOT NULL,
  `valor_total` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  PRIMARY KEY USING BTREE (`numero_pedido`),
  KEY `idx_pedidos_cliente` USING BTREE (`codigo_cliente`),
  KEY `idx_pedidos_data` USING BTREE (`data_emissao`),
  KEY `idx_pedidos_valor` USING BTREE (`valor_total`),
  KEY `idx_pedidos_data_cliente` USING BTREE (`data_emissao`, `codigo_cliente`),
  CONSTRAINT `fk_pedidos_cliente` FOREIGN KEY (`codigo_cliente`) REFERENCES `clientes` (`codigo`) ON UPDATE CASCADE
) ENGINE=InnoDB
AUTO_INCREMENT=7 ROW_FORMAT=DYNAMIC CHARACTER SET 'utf8mb4' COLLATE 'utf8mb4_general_ci';

/* Structure for the `produtos` table : */

CREATE TABLE `produtos` (
  `codigo` INTEGER(11) NOT NULL AUTO_INCREMENT,
  `descricao` VARCHAR(100) COLLATE utf8mb4_general_ci NOT NULL,
  `preco_venda` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY USING BTREE (`codigo`),
  KEY `idx_produtos_descricao` USING BTREE (`descricao`),
  KEY `idx_produtos_preco` USING BTREE (`preco_venda`),
  KEY `idx_produtos_preco_descricao` USING BTREE (`preco_venda`, `descricao`)
) ENGINE=InnoDB
AUTO_INCREMENT=31 ROW_FORMAT=DYNAMIC CHARACTER SET 'utf8mb4' COLLATE 'utf8mb4_general_ci';

/* Structure for the `pedidos_produtos` table : */

CREATE TABLE `pedidos_produtos` (
  `id` INTEGER(11) NOT NULL AUTO_INCREMENT,
  `numero_pedido` INTEGER(11) NOT NULL,
  `codigo_produto` INTEGER(11) NOT NULL,
  `quantidade` DECIMAL(10,3) NOT NULL,
  `valor_unitario` DECIMAL(10,2) NOT NULL,
  `valor_total` DECIMAL(10,2) NOT NULL,
  PRIMARY KEY USING BTREE (`id`),
  KEY `idx_pedidos_produtos_pedido` USING BTREE (`numero_pedido`),
  KEY `idx_pedidos_produtos_produto` USING BTREE (`codigo_produto`),
  KEY `idx_pedidos_produtos_valor` USING BTREE (`valor_total`),
  KEY `idx_pedidos_produtos_pedido_produto` USING BTREE (`numero_pedido`, `codigo_produto`),
  CONSTRAINT `fk_pedidos_produtos_pedido` FOREIGN KEY (`numero_pedido`) REFERENCES `pedidos` (`numero_pedido`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_pedidos_produtos_produto` FOREIGN KEY (`codigo_produto`) REFERENCES `produtos` (`codigo`) ON UPDATE CASCADE
) ENGINE=InnoDB
AUTO_INCREMENT=19 ROW_FORMAT=DYNAMIC CHARACTER SET 'utf8mb4' COLLATE 'utf8mb4_general_ci';

/* Data for the `clientes` table  (LIMIT 0,500) */

INSERT INTO `clientes` (`codigo`, `nome`, `cidade`, `uf`) VALUES
  (1,'João Silva Santos','São Paulo','SP'),
  (2,'Maria Oliveira Costa','Rio de Janeiro','RJ'),
  (3,'Pedro Almeida Souza','Belo Horizonte','MG'),
  (4,'Ana Paula Ferreira','Porto Alegre','RS'),
  (5,'Carlos Eduardo Lima','Salvador','BA'),
  (6,'Fernanda Rodrigues','Fortaleza','CE'),
  (7,'Roberto Carlos Pereira','Recife','PE'),
  (8,'Juliana Martins','Brasília','DF'),
  (9,'Marcos Antonio Silva','Curitiba','PR'),
  (10,'Luciana Barbosa','Manaus','AM'),
  (11,'Ricardo Mendes','Belém','PA'),
  (12,'Patrícia Gomes','Goiânia','GO'),
  (13,'Anderson Carvalho','São Luís','MA'),
  (14,'Camila Nascimento','Natal','RN'),
  (15,'Diego Fernandes','Campo Grande','MS'),
  (16,'Renata Vieira','João Pessoa','PB'),
  (17,'Thiago Moreira','Aracaju','SE'),
  (18,'Vanessa Cardoso','Maceió','AL'),
  (19,'Bruno Henrique','Teresina','PI'),
  (20,'Gabriela Santos','Vitória','ES'),
  (21,'Leonardo Dias','Florianópolis','SC'),
  (22,'Priscila Ramos','Cuiabá','MT'),
  (23,'Rodrigo Teixeira','Palmas','TO'),
  (24,'Tatiana Lopes','Macapá','AP'),
  (25,'Vinicius Araújo','Boa Vista','RR');
COMMIT;

/* Data for the `pedidos` table  (LIMIT 0,500) */

INSERT INTO `pedidos` (`numero_pedido`, `data_emissao`, `codigo_cliente`, `valor_total`) VALUES
  (1,'2024-01-15',1,3449.88),
  (2,'2024-01-16',2,3697.99),
  (3,'2024-01-17',3,4898.89),
  (4,'2024-01-18',4,3899.95),
  (5,'2024-01-19',5,3498.98),
  (6,'2025-09-06',1,165125.00);
COMMIT;

/* Data for the `produtos` table  (LIMIT 0,500) */

INSERT INTO `produtos` (`codigo`, `descricao`, `preco_venda`) VALUES
  (1,'Notebook Dell Inspiron 15',2499.99),
  (2,'Mouse Logitech MX Master 3',349.90),
  (3,'Teclado Mecânico Corsair K70',599.99),
  (4,'Monitor LG 24 Polegadas',899.00),
  (5,'Smartphone Samsung Galaxy S21',1899.99),
  (6,'Tablet Apple iPad Air',3299.00),
  (7,'Fone de Ouvido Sony WH-1000XM4',1299.99),
  (8,'Webcam Logitech C920',299.90),
  (9,'SSD Kingston 1TB',449.99),
  (10,'Memória RAM DDR4 16GB',399.99),
  (11,'Placa de Vídeo RTX 3060',2199.99),
  (12,'Processador Intel i7',1599.99),
  (13,'Cadeira Gamer DXRacer',1299.00),
  (14,'Mesa para Computador',599.99),
  (15,'Impressora HP LaserJet',899.99),
  (16,'Roteador TP-Link AC1200',199.99),
  (17,'HD Externo Seagate 2TB',349.99),
  (18,'Cabo HDMI 2.0 - 3 metros',49.99),
  (19,'Carregador Portátil 20000mAh',129.99),
  (20,'Suporte para Monitor',89.99),
  (21,'Mousepad Gamer Grande',79.99),
  (22,'Microfone Blue Yeti',699.99),
  (23,'Caixa de Som JBL Flip 5',399.99),
  (24,'Pen Drive SanDisk 64GB',39.99),
  (25,'Adaptador USB-C para HDMI',79.99),
  (26,'Filtro de Linha 8 Tomadas',59.99),
  (27,'Cooler para Notebook',49.99),
  (28,'Suporte para Laptop',149.99),
  (29,'Lâmpada LED Inteligente',89.99),
  (30,'Cabo USB-C 2 metros',29.99);
COMMIT;

/* Data for the `pedidos_produtos` table  (LIMIT 0,500) */

INSERT INTO `pedidos_produtos` (`id`, `numero_pedido`, `codigo_produto`, `quantidade`, `valor_unitario`, `valor_total`) VALUES
  (1,1,1,1.000,2499.99,2499.99),
  (2,1,2,1.000,349.90,349.90),
  (3,1,3,1.000,599.99,599.99),
  (4,2,4,2.000,899.00,1798.00),
  (5,2,5,1.000,1899.99,1899.99),
  (6,3,6,1.000,3299.00,3299.00),
  (7,3,7,1.000,1299.99,1299.99),
  (8,3,8,1.000,299.90,299.90),
  (9,4,9,2.000,449.99,899.98),
  (10,4,10,2.000,399.99,799.98),
  (11,4,11,1.000,2199.99,2199.99),
  (12,5,12,1.000,1599.99,1599.99),
  (13,5,13,1.000,1299.00,1299.00),
  (14,5,14,1.000,599.99,599.99),
  (16,6,1,150.000,100.00,15000.00),
  (17,6,2,100.000,1500.00,150000.00),
  (18,6,1,50.000,2.50,125.00);
COMMIT;

/* Definition for the `tr_pedidos_produtos_before_insert` trigger : */

DELIMITER $$

CREATE DEFINER = 'root'@'localhost' TRIGGER `tr_pedidos_produtos_before_insert` BEFORE INSERT ON `pedidos_produtos`
  FOR EACH ROW
BEGIN
    SET NEW.valor_total = NEW.quantidade * NEW.valor_unitario;
END$$

DELIMITER ;

/* Definition for the `tr_pedidos_produtos_after_insert` trigger : */

DELIMITER $$

CREATE DEFINER = 'root'@'localhost' TRIGGER `tr_pedidos_produtos_after_insert` AFTER INSERT ON `pedidos_produtos`
  FOR EACH ROW
BEGIN
    UPDATE pedidos 
    SET valor_total = (
        SELECT COALESCE(SUM(valor_total), 0) 
        FROM pedidos_produtos 
        WHERE numero_pedido = NEW.numero_pedido
    )
    WHERE numero_pedido = NEW.numero_pedido;
END$$

DELIMITER ;

/* Definition for the `tr_pedidos_produtos_before_update` trigger : */

DELIMITER $$

CREATE DEFINER = 'root'@'localhost' TRIGGER `tr_pedidos_produtos_before_update` BEFORE UPDATE ON `pedidos_produtos`
  FOR EACH ROW
BEGIN
    SET NEW.valor_total = NEW.quantidade * NEW.valor_unitario;
END$$

DELIMITER ;

/* Definition for the `tr_pedidos_produtos_after_update` trigger : */

DELIMITER $$

CREATE DEFINER = 'root'@'localhost' TRIGGER `tr_pedidos_produtos_after_update` AFTER UPDATE ON `pedidos_produtos`
  FOR EACH ROW
BEGIN
    UPDATE pedidos 
    SET valor_total = (
        SELECT COALESCE(SUM(valor_total), 0) 
        FROM pedidos_produtos 
        WHERE numero_pedido = NEW.numero_pedido
    )
    WHERE numero_pedido = NEW.numero_pedido;
END$$

DELIMITER ;

/* Definition for the `tr_pedidos_produtos_after_delete` trigger : */

DELIMITER $$

CREATE DEFINER = 'root'@'localhost' TRIGGER `tr_pedidos_produtos_after_delete` AFTER DELETE ON `pedidos_produtos`
  FOR EACH ROW
BEGIN
    UPDATE pedidos 
    SET valor_total = (
        SELECT COALESCE(SUM(valor_total), 0) 
        FROM pedidos_produtos 
        WHERE numero_pedido = OLD.numero_pedido
    )
    WHERE numero_pedido = OLD.numero_pedido;
END$$

DELIMITER ;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;