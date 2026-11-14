-- 协同过滤演示数据：两名口味相近的旅客，便于答辩现场演示"推荐"
-- 账号 demo1 / demo2，密码都是 Demo@2026（存的是 MD5）
INSERT INTO `user` (username, password, realName, points)
VALUES ('demo1', '793239beed23cff0a99388438be89eae', '演示旅客一', 1200),
       ('demo2', '793239beed23cff0a99388438be89eae', '演示旅客二', 900);

-- demo1 订过 CA1801(1)、MU5103(2)、CZ3104(3)、CA1832(7)
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO1101', u.id, 1, '演示旅客一', '420630200001010001', '经济舱', 800.00, '13800000001', '2026-11-20 10:00:00', '已支付' FROM `user` u WHERE u.username='demo1';
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO1102', u.id, 2, '演示旅客一', '420630200001010001', '经济舱', 850.00, '13800000001', '2026-11-20 10:05:00', '已支付' FROM `user` u WHERE u.username='demo1';
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO1103', u.id, 3, '演示旅客一', '420630200001010001', '经济舱', 780.00, '13800000001', '2026-11-20 10:10:00', '已支付' FROM `user` u WHERE u.username='demo1';
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO1104', u.id, 7, '演示旅客一', '420630200001010001', '经济舱', 680.00, '13800000001', '2026-11-20 10:15:00', '已支付' FROM `user` u WHERE u.username='demo1';

-- demo2 订过 CA1801(1)、MU5103(2)、HU7181(4)、CA1832(7)
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO2101', u.id, 1, '演示旅客二', '420630200001010002', '头等舱', 1500.00, '13800000002', '2026-11-20 11:00:00', '已支付' FROM `user` u WHERE u.username='demo2';
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO2102', u.id, 2, '演示旅客二', '420630200001010002', '经济舱', 850.00, '13800000002', '2026-11-20 11:05:00', '已支付' FROM `user` u WHERE u.username='demo2';
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO2103', u.id, 4, '演示旅客二', '420630200001010002', '经济舱', 920.00, '13800000002', '2026-11-20 11:10:00', '已支付' FROM `user` u WHERE u.username='demo2';
INSERT INTO orders (orderNo, userId, flightId, passengerName, idCard, grade, price, contactPhone, orderDate, status)
SELECT 'DEMO2104', u.id, 7, '演示旅客二', '420630200001010002', '经济舱', 680.00, '13800000002', '2026-11-20 11:15:00', '已支付' FROM `user` u WHERE u.username='demo2';
