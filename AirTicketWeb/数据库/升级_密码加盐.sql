-- 密码加盐升级：PBKDF2 存储串约 110 字符，原字段 varchar(64) 放不下
-- 执行方式：mysql -u root -p airticket < 升级_密码加盐.sql
ALTER TABLE `user`  MODIFY COLUMN `password` VARCHAR(200) NOT NULL COMMENT 'PBKDF2-HMAC-SHA256 摘要（兼容旧 MD5）';
ALTER TABLE `admin` MODIFY COLUMN `password` VARCHAR(200) NOT NULL COMMENT 'PBKDF2-HMAC-SHA256 摘要（兼容旧 MD5）';

-- 说明：老账号不用手动迁移。
-- 登录时 PasswordUtil.matches 能识别 32 位 MD5，验证通过后用 PBKDF2 重新存一遍，
-- 也就是“用户下次登录自动升级”，没人登录的历史账号保持 MD5 但只读不可用不了。
