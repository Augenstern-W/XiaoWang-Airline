-- 回滚模拟订单（想清掉 100 单测试数据时执行）
-- 作用：删掉 sim01..sim12 这些模拟账号及其订单，并把订单占用的座位还回航班余票。
-- 注意：只删 username like 'sim%' 的账号，真实用户（demo1/demo2/oj/test）和后台管理员不受影响。

-- 1) 先按「航班 + 舱位」统计这些账号占了多少座，加回余票
UPDATE flight f
JOIN (
	SELECT o.flightId, o.grade, COUNT(*) c
	FROM orders o JOIN user u ON u.id = o.userId
	WHERE u.username LIKE 'sim%'
	GROUP BY o.flightId, o.grade
) x ON x.flightId = f.flightId
SET f.highSeat = f.highSeat + IF(x.grade = '头等舱', x.c, 0),
    f.midSeat  = f.midSeat  + IF(x.grade = '商务舱', x.c, 0),
    f.lowSeat  = f.lowSeat  + IF(x.grade = '经济舱', x.c, 0);

-- 2) 删订单（先删订单再删账号）
DELETE FROM orders WHERE userId IN (SELECT id FROM (SELECT id FROM user WHERE username LIKE 'sim%') t);

-- 3) 删模拟账号
DELETE FROM user WHERE username LIKE 'sim%';

-- 4) 核对（执行后可跑这两句看结果）
-- SELECT COUNT(*) AS 剩余订单 FROM orders;
-- SELECT COUNT(*) AS 剩余账号 FROM user WHERE username LIKE 'sim%';
