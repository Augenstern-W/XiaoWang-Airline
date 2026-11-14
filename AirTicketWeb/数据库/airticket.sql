-- =============================================================
-- 航空公司航班信息与订票系统  MySQL 脚本
-- 数据库：airticket    端口：3306    账号：root（密码不写进脚本，按 README 自行配置）
-- =============================================================

DROP DATABASE IF EXISTS airticket;
CREATE DATABASE airticket DEFAULT CHARACTER SET utf8;
USE airticket;

-- 管理员表
CREATE TABLE admin (
  id       INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(20) NOT NULL,
  password VARCHAR(200) NOT NULL COMMENT 'PBKDF2-HMAC-SHA256 摘要（兼容旧 MD5）'
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 注册用户（乘客）表
-- isAdmin：1 已被授予管理员权限，0 普通乘客；内置超级管理员 admin 存于 admin 表
CREATE TABLE `user` (
  id       INT PRIMARY KEY AUTO_INCREMENT,
  username VARCHAR(20) NOT NULL,
  password VARCHAR(200) NOT NULL COMMENT 'PBKDF2-HMAC-SHA256 摘要（兼容旧 MD5）',
  realName VARCHAR(20),
  idCard   VARCHAR(20),
  phone    VARCHAR(20),
  isAdmin  TINYINT DEFAULT 0,
  email    VARCHAR(50),
  points   INT DEFAULT 0,
  avatar   MEDIUMTEXT COMMENT '头像：裁剪后 JPEG 的 base64'
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 常用乘机人表
CREATE TABLE passenger (
  id      INT PRIMARY KEY AUTO_INCREMENT,
  userId  INT NOT NULL,
  name    VARCHAR(20),
  idCard  VARCHAR(20),
  phone   VARCHAR(20),
  KEY idx_user (userId)
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 航班表
CREATE TABLE flight (
  flightId     INT PRIMARY KEY AUTO_INCREMENT,
  flightNumber VARCHAR(20),
  startCity    VARCHAR(20),
  endCity      VARCHAR(20),
  startAir     VARCHAR(30),
  endAir       VARCHAR(30),
  startTime    DATETIME,
  endTime      DATETIME,
  highPrice    DECIMAL(10,2),
  highSeat     INT,
  midPrice     DECIMAL(10,2),
  midSeat      INT,
  lowPrice     DECIMAL(10,2),
  lowSeat      INT,
  delay        VARCHAR(10) DEFAULT '正常'
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 订单表
CREATE TABLE orders (
  orderId       INT PRIMARY KEY AUTO_INCREMENT,
  orderNo       VARCHAR(30),
  userId        INT,
  flightId      INT,
  passengerName VARCHAR(20),
  idCard        VARCHAR(20),
  grade         VARCHAR(10),
  price         DECIMAL(10,2),
  contactPhone  VARCHAR(20),
  orderDate     DATETIME,
  status        VARCHAR(10) DEFAULT '已出票',
  
refundFee decimal(10,2) DEFAULT NULL COMMENT '退票手续费',
  
refundAmount decimal(10,2) DEFAULT NULL COMMENT '实际退款金额',
  
refundTime datetime DEFAULT NULL COMMENT '退票时间'
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 航班评价表（提交前先过敏感词 + 情感分析，sentiment 存正面/负面/中性）
CREATE TABLE comment (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  userId     INT NOT NULL,
  flightId   INT NOT NULL,
  orderId    INT,
  content    VARCHAR(500) NOT NULL,
  sentiment  VARCHAR(10),
  createTime DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  KEY idx_comment_flight (flightId)
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 服务订单表（选座订单 / 出行服务订单）
CREATE TABLE service_order (
  id           INT PRIMARY KEY AUTO_INCREMENT,
  orderNo      VARCHAR(30),
  userId       INT,
  type         VARCHAR(10),
  title        VARCHAR(50),
  detail       VARCHAR(255),
  flightNo     VARCHAR(20),
  contactPhone VARCHAR(20),
  orderDate    DATETIME,
  status       VARCHAR(10) DEFAULT '已受理',
  
refundFee decimal(10,2) DEFAULT NULL COMMENT '退票手续费',
  
refundAmount decimal(10,2) DEFAULT NULL COMMENT '实际退款金额',
  
refundTime datetime DEFAULT NULL COMMENT '退票时间'
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 系统简介表（后台简介 / 宣传内容管理，三张配图）
CREATE TABLE intro (
  id         INT PRIMARY KEY AUTO_INCREMENT,
  title      VARCHAR(100) NOT NULL,
  subtitle   VARCHAR(255),
  img1       VARCHAR(255),
  img2       VARCHAR(255),
  img3       VARCHAR(255),
  createTime DATETIME DEFAULT CURRENT_TIMESTAMP
) ENGINE = InnoDB DEFAULT CHARSET = utf8;

-- 索引：航班按“出发城市+到达城市+起飞时间”走联合索引；订单按用户、航班+舱位、证件号查询
CREATE INDEX idx_flight_route ON flight(startCity,endCity,startTime);
CREATE INDEX idx_orders_user ON orders(userId);
CREATE INDEX idx_orders_flight ON orders(flightId,grade);
CREATE INDEX idx_orders_idcard ON orders(flightId,idCard);
CREATE INDEX idx_service_user ON service_order(userId);
CREATE INDEX idx_orders_no ON orders(orderNo);
CREATE INDEX idx_orders_date ON orders(orderDate);
CREATE INDEX idx_flight_time ON flight(startTime);

INSERT INTO flight (flightNumber,startCity,endCity,startAir,endAir,startTime,endTime,highPrice,highSeat,midPrice,midSeat,lowPrice,lowSeat,delay) VALUES
('CA1801','北京','成都','北京大兴机场','成都双流机场','2026-12-01 09:00:00','2026-12-01 12:30:00',1500.00,19,1200.00,30,800.00,114,'正常'),
('MU5103','上海','广州','上海虹桥机场','广州白云机场','2026-12-01 10:30:00','2026-12-01 13:20:00',1600.00,14,1250.00,25,850.00,100,'正常'),
('CZ3104','广州','上海','广州白云机场','上海浦东机场','2026-12-02 08:15:00','2026-12-02 11:05:00',1550.00,18,1180.00,28,780.00,103,'正常'),
('HU7181','北京','深圳','北京首都机场','深圳宝安机场','2026-12-02 14:00:00','2026-12-02 17:40:00',1800.00,12,1350.00,22,920.00,90,'延误'),
('MF8065','厦门','杭州','厦门高崎机场','杭州萧山机场','2026-12-03 07:50:00','2026-12-03 09:20:00',1200.00,10,900.00,20,600.00,80,'正常'),
('KN5987','成都','西安','成都天府机场','西安咸阳机场','2026-12-03 16:30:00','2026-12-03 18:10:00',1100.00,16,850.00,24,550.00,95,'正常'),
('CA1832','北京','上海','北京首都机场','上海虹桥机场','2026-12-04 08:00:00','2026-12-04 10:15:00',2040.00,6,1360.00,18,680.00,126,'正常'),
('MU5217','上海','成都','上海浦东机场','成都双流机场','2026-12-04 11:20:00','2026-12-04 14:30:00',2280.00,6,1520.00,18,760.00,126,'正常'),
('CZ3521','广州','北京','广州白云机场','北京首都机场','2026-12-05 09:40:00','2026-12-05 12:50:00',2640.00,6,1760.00,18,880.00,126,'正常'),
('HU7605','北京','三亚','北京首都机场','三亚凤凰机场','2026-12-05 13:10:00','2026-12-05 17:20:00',3150.00,6,2100.00,18,1050.00,126,'正常'),
('MF8128','杭州','厦门','杭州萧山机场','厦门高崎机场','2026-12-06 15:30:00','2026-12-06 17:05:00',1860.00,6,1240.00,18,620.00,126,'正常'),
('ZH9346','深圳','昆明','深圳宝安机场','昆明长水机场','2026-12-06 18:00:00','2026-12-06 20:20:00',2100.00,6,1400.00,18,700.00,126,'正常'),
('CA925','北京','东京','北京首都机场','东京成田机场','2026-12-07 09:30:00','2026-12-07 14:05:00',6600.00,8,4400.00,24,2200.00,150,'正常'),
('MU523','上海','大阪','上海浦东机场','大阪关西机场','2026-12-07 10:45:00','2026-12-07 14:20:00',5940.00,8,3960.00,24,1980.00,150,'正常'),
('CZ3039','广州','首尔','广州白云机场','首尔仁川机场','2026-12-08 12:00:00','2026-12-08 16:35:00',5280.00,8,3520.00,24,1760.00,150,'正常'),
('CA933','北京','巴黎','北京首都机场','巴黎戴高乐机场','2026-12-08 13:30:00','2026-12-08 18:55:00',13500.00,8,9000.00,24,4500.00,150,'正常'),
('MU551','上海','新加坡','上海浦东机场','新加坡樟宜机场','2026-12-09 09:00:00','2026-12-09 14:40:00',7800.00,8,5200.00,24,2600.00,150,'正常'),
('CZ3051','广州','曼谷','广州白云机场','曼谷素万那普机场','2026-12-09 11:15:00','2026-12-09 13:30:00',4140.00,8,2760.00,24,1380.00,150,'正常'),
('CA985','北京','纽约','北京首都机场','纽约肯尼迪机场','2026-12-10 15:00:00','2026-12-10 17:40:00',20400.00,8,13600.00,24,6800.00,150,'正常'),
('HU7969','北京','迪拜','北京首都机场','迪拜国际机场','2026-12-10 16:25:00','2026-12-10 22:10:00',11700.00,8,7800.00,24,3900.00,150,'正常'),
('SC4651','济南','上海','济南遥墙机场','上海虹桥机场','2026-12-11 07:30:00','2026-12-11 09:10:00',980.00,16,720.00,26,480.00,96,'正常'),
('MU2812','南京','广州','南京禄口机场','广州白云机场','2026-12-11 09:15:00','2026-12-11 11:40:00',1100.00,14,820.00,24,540.00,90,'正常'),
('CZ3844','深圳','上海','深圳宝安机场','上海浦东机场','2026-12-11 13:00:00','2026-12-11 15:15:00',1250.00,12,900.00,22,600.00,88,'正常'),
('CA1311','北京','广州','北京首都机场','广州白云机场','2026-12-12 08:40:00','2026-12-12 11:55:00',1650.00,12,1250.00,20,860.00,84,'正常'),
('HU7807','北京','武汉','北京首都机场','武汉天河机场','2026-12-12 10:20:00','2026-12-12 12:35:00',1150.00,14,860.00,24,560.00,92,'正常'),
('MF8542','厦门','成都','厦门高崎机场','成都天府机场','2026-12-12 14:10:00','2026-12-12 17:05:00',1320.00,12,980.00,22,660.00,80,'延误'),
('ZH9105','深圳','西安','深圳宝安机场','西安咸阳机场','2026-12-13 07:55:00','2026-12-13 10:35:00',1280.00,12,940.00,22,620.00,86,'正常'),
('MU2351','西安','上海','西安咸阳机场','上海虹桥机场','2026-12-13 12:20:00','2026-12-13 14:40:00',1180.00,14,880.00,24,580.00,90,'正常'),
('CZ6623','广州','重庆','广州白云机场','重庆江北机场','2026-12-13 16:15:00','2026-12-13 18:25:00',1050.00,14,780.00,24,520.00,88,'正常'),
('CA4501','成都','北京','成都双流机场','北京大兴机场','2026-12-14 08:10:00','2026-12-14 11:00:00',1580.00,12,1180.00,22,820.00,86,'正常'),
('HU7355','三亚','北京','三亚凤凰机场','北京首都机场','2026-12-14 12:45:00','2026-12-14 16:50:00',1900.00,10,1450.00,20,980.00,78,'正常'),
('SC4086','青岛','上海','青岛流亭机场','上海虹桥机场','2026-12-15 07:20:00','2026-12-15 08:55:00',860.00,16,640.00,26,420.00,98,'正常'),
('9C8801','上海','深圳','上海浦东机场','深圳宝安机场','2026-12-15 10:05:00','2026-12-15 12:25:00',1290.00,0,960.00,0,399.00,120,'正常'),
('CZ3417','广州','杭州','广州白云机场','杭州萧山机场','2026-12-15 15:40:00','2026-12-15 17:45:00',980.00,16,720.00,26,470.00,94,'正常'),
('CA1477','北京','成都','北京大兴机场','成都天府机场','2026-12-16 09:20:00','2026-12-16 12:45:00',1680.00,12,1260.00,22,850.00,84,'正常'),
('MU5642','上海','西安','上海虹桥机场','西安咸阳机场','2026-12-16 13:30:00','2026-12-16 16:10:00',1350.00,12,1000.00,22,690.00,86,'正常'),
('MF8321','杭州','深圳','杭州萧山机场','深圳宝安机场','2026-12-17 07:40:00','2026-12-17 09:50:00',1120.00,14,840.00,26,550.00,90,'正常'),
('HU7279','北京','昆明','北京首都机场','昆明长水机场','2026-12-17 11:10:00','2026-12-17 14:50:00',1720.00,10,1300.00,20,900.00,80,'正常'),
('CZ3733','深圳','三亚','深圳宝安机场','三亚凤凰机场','2026-12-18 09:05:00','2026-12-18 10:40:00',880.00,18,660.00,28,430.00,100,'正常'),
('CA1907','北京','青岛','北京首都机场','青岛流亭机场','2026-12-18 17:20:00','2026-12-18 18:55:00',820.00,16,610.00,26,400.00,96,'正常'),
('MU587','上海','纽约','上海浦东机场','纽约肯尼迪机场','2026-12-11 11:00:00','2026-12-11 14:20:00',8800.00,6,6900.00,12,5200.00,40,'正常'),
('CZ327','广州','洛杉矶','广州白云机场','洛杉矶国际机场','2026-12-12 15:30:00','2026-12-12 19:10:00',8200.00,6,6500.00,12,4900.00,42,'正常'),
('CA981','北京','旧金山','北京首都机场','旧金山国际机场','2026-12-13 13:00:00','2026-12-13 16:30:00',7900.00,6,6200.00,12,4700.00,40,'正常'),
('MU5033','上海','首尔','上海浦东机场','首尔仁川机场','2026-12-14 08:30:00','2026-12-14 11:35:00',2100.00,10,1650.00,18,1180.00,60,'正常'),
('CZ337','广州','新加坡','广州白云机场','新加坡樟宜机场','2026-12-15 09:40:00','2026-12-15 13:45:00',2850.00,8,2200.00,16,1580.00,56,'正常'),
('HU7907','北京','曼谷','北京首都机场','曼谷素万那普机场','2026-12-16 18:20:00','2026-12-16 22:30:00',2600.00,8,2050.00,16,1450.00,58,'延误'),
('MU2051','上海','香港','上海浦东机场','香港国际机场','2026-12-17 10:10:00','2026-12-17 12:40:00',1850.00,10,1420.00,18,980.00,64,'正常'),
('CZ309','广州','吉隆坡','广州白云机场','吉隆坡国际机场','2026-12-18 14:50:00','2026-12-18 19:00:00',2400.00,8,1880.00,16,1320.00,58,'正常'),
('CA167','北京','大阪','北京首都机场','大阪关西机场','2026-12-19 09:15:00','2026-12-19 13:05:00',2300.00,8,1800.00,16,1250.00,60,'正常'),
('NH920','上海','东京','上海浦东机场','东京成田机场','2026-12-20 14:30:00','2026-12-20 18:10:00',2450.00,8,1900.00,16,1350.00,58,'正常');

-- 后台管理员演示账号：admin / Admin@2026
-- 存的是 MD5，首次登录成功后会自动升级为 PBKDF2 摘要
-- 部署或公开演示前请务必改掉这个密码，并且不要让它和数据库 root 密码相同
INSERT INTO admin (username, password) VALUES ('admin', 'ce5dec5f7d5cda41bd625bd6a23bb9aa');

-- 测试乘客演示账号（密码 Demo@2026 的 MD5）
INSERT INTO `user` (username, password, realName, idCard, phone) VALUES ('test', '793239beed23cff0a99388438be89eae', '张三', '420630200001011234', '13800001111');


-- 示例简介内容
INSERT INTO intro (title, subtitle, img1, img2, img3) VALUES
('小汪航空 · 一站式在线订票平台', '查航班、订机票、办值机，出行的事一个网站办完',
 'default/images/plane-787.png', 'default/images/plane-fly.png', 'default/images/plane-purple.jpg');
INSERT INTO flight(flightNumber,startCity,endCity,startAir,endAir,startTime,endTime,highPrice,highSeat,midPrice,midSeat,lowPrice,lowSeat,delay) VALUES
('3U8891','成都','西安','成都双流国际机场','西安咸阳国际机场','2026-12-06 08:00:00','2026-12-06 09:40:00',1280,70,980,70,560,70,'正常'),
('MU2105','西安','上海','西安咸阳国际机场','上海虹桥国际机场','2026-12-06 11:20:00','2026-12-06 13:35:00',1560,70,1180,70,690,70,'正常');
INSERT INTO flight(flightNumber,startCity,endCity,startAir,endAir,startTime,endTime,highPrice,highSeat,midPrice,midSeat,lowPrice,lowSeat,delay) VALUES
('3U8867','成都','上海','成都双流国际机场','上海浦东国际机场','2026-12-06 14:00:00','2026-12-06 16:25:00',2100,60,1580,60,1280,60,'正常');
