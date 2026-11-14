-- 演示评价数据（可重复执行：已存在相同内容则跳过）
-- 用法：mysql -u root -p --default-character-set=utf8mb4 airticket < 演示数据_评价.sql
INSERT INTO comment (userId, flightId, orderId, content, sentiment)
SELECT 2, 1, NULL, '服务很好，空乘很热情，准时起飞', '正面'
WHERE NOT EXISTS (SELECT 1 FROM comment WHERE content = '服务很好，空乘很热情，准时起飞');

INSERT INTO comment (userId, flightId, orderId, content, sentiment)
SELECT 3, 2, NULL, '不推荐这家，航班延误了三个小时还没人解释', '负面'
WHERE NOT EXISTS (SELECT 1 FROM comment WHERE content = '不推荐这家，航班延误了三个小时还没人解释');

INSERT INTO comment (userId, flightId, orderId, content, sentiment)
SELECT 4, 3, NULL, '座位挺舒服，值机也方便，整体满意', '正面'
WHERE NOT EXISTS (SELECT 1 FROM comment WHERE content = '座位挺舒服，值机也方便，整体满意');

INSERT INTO comment (userId, flightId, orderId, content, sentiment)
SELECT 2, 4, NULL, '行李托运太慢，等了四十分钟才拿到箱子', '负面'
WHERE NOT EXISTS (SELECT 1 FROM comment WHERE content = '行李托运太慢，等了四十分钟才拿到箱子');

INSERT INTO comment (userId, flightId, orderId, content, sentiment)
SELECT 3, 6, NULL, '还可以吧，没什么特别的，价格倒是划算', '正面'
WHERE NOT EXISTS (SELECT 1 FROM comment WHERE content = '还可以吧，没什么特别的，价格倒是划算');

INSERT INTO comment (userId, flightId, orderId, content, sentiment)
SELECT 4, 7, NULL, '这次体验一般', '中性'
WHERE NOT EXISTS (SELECT 1 FROM comment WHERE content = '这次体验一般');
