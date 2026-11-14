-- 升级脚本：给「订单表」补上退票手续费/实退金额/退票时间三个字段
-- 用途：退票现在会把手续费和实退金额写进订单，后台和前台的订单列表都能看到，也方便对账。
-- 执行一次即可（字段已存在会报 Duplicate column name，忽略即可）。
USE airticket;

ALTER TABLE orders ADD COLUMN refundFee DECIMAL(10,2) DEFAULT NULL COMMENT '退票手续费' AFTER status;
ALTER TABLE orders ADD COLUMN refundAmount DECIMAL(10,2) DEFAULT NULL COMMENT '实际退款金额' AFTER refundFee;
ALTER TABLE orders ADD COLUMN refundTime DATETIME DEFAULT NULL COMMENT '退票时间' AFTER refundAmount;