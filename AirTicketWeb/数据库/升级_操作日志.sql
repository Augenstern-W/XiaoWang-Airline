-- 操作日志：记录后台/前台的敏感操作，出事能追溯
CREATE TABLE IF NOT EXISTS `op_log` (
  `id` BIGINT NOT NULL AUTO_INCREMENT,
  `actorType` VARCHAR(10) NOT NULL COMMENT '操作者类型：admin / user',
  `actorId` INT DEFAULT NULL,
  `actorName` VARCHAR(50) DEFAULT NULL COMMENT '操作者账号',
  `action` VARCHAR(30) NOT NULL COMMENT '动作码：delete_user / grant_admin / delete_order ...',
  `targetType` VARCHAR(20) DEFAULT NULL COMMENT '目标类型：user / order / flight ...',
  `targetId` VARCHAR(50) DEFAULT NULL COMMENT '目标主键',
  `detail` VARCHAR(500) DEFAULT NULL COMMENT '可读描述，便于人工核对',
  `ip` VARCHAR(45) DEFAULT NULL,
  `createTime` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_time` (`createTime`),
  KEY `idx_actor` (`actorType`, `actorId`),
  KEY `idx_action` (`action`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COMMENT='敏感操作审计日志';
