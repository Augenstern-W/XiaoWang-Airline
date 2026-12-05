-- 按订单重算里程积分（一次性对齐历史数据）
-- 规则与代码一致：每支付 1 元机票款累计 1 里程，四舍五入；已退票的不算（退票时已扣回）。
-- 用在：初始化种子数据的积分是手填的、和真实订单对不上时。
UPDATE user u
LEFT JOIN (
	SELECT userId, SUM(ROUND(price)) AS pts
	FROM orders
	WHERE status = '已支付'
	GROUP BY userId
) x ON x.userId = u.id
SET u.points = COALESCE(x.pts, 0);

-- 核对：积分应等于「已支付订单票款合计」
-- SELECT u.username, u.points,
--        COALESCE(SUM(CASE WHEN o.status='已支付' THEN ROUND(o.price) ELSE 0 END),0) AS 应得
-- FROM user u LEFT JOIN orders o ON o.userId=u.id GROUP BY u.id,u.username,u.points;
