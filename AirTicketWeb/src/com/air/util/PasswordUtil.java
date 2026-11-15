package com.air.util;

import javax.crypto.SecretKeyFactory;
import javax.crypto.spec.PBEKeySpec;
import java.security.MessageDigest;
import java.security.SecureRandom;
import java.util.Base64;

/**
 * 密码处理：PBKDF2-HMAC-SHA256 + 每用户随机盐。
 *
 * 为什么换掉 MD5：MD5 无盐，网上现成的彩虹表能把 md5("123456") 一秒反查出来，
 * 数据库一泄漏就等于明文。PBKDF2 加了随机盐（同密码每次结果都不同，彩虹表失效）
 * 和迭代次数（暴力破解成本被放大几十万倍）。
 *
 * 存储格式：pbkdf2$<迭代次数>$<盐 base64>$<摘要 base64>
 * 兼容旧数据：库里还是 32 位 MD5 的账号仍可登录，成功登录后自动升级成 PBKDF2。
 */
public class PasswordUtil {

	private static final String PREFIX = "pbkdf2";
	private static final String ALGO = "PBKDF2WithHmacSHA256";
	private static final int ITERATIONS = 120000;
	private static final int SALT_BYTES = 16;
	private static final int KEY_BITS = 256;
	private static final SecureRandom RANDOM = new SecureRandom();

	/** 生成新密码的存储串（注册、改密都用这个） */
	public static String hash(String raw) {
		if (raw == null) raw = "";
		byte[] salt = new byte[SALT_BYTES];
		RANDOM.nextBytes(salt);
		byte[] key = pbkdf2(raw.toCharArray(), salt, ITERATIONS, KEY_BITS);
		return PREFIX + "$" + ITERATIONS + "$"
				+ Base64.getEncoder().encodeToString(salt) + "$"
				+ Base64.getEncoder().encodeToString(key);
	}

	/**
	 * 校验密码：PBKDF2 走标准比对；旧数据兼容 32 位 MD5 与早期明文。
	 * 返回值只看对不对，是否需要升级用 needsRehash 判断。
	 */
	public static boolean matches(String raw, String stored) {
		if (raw == null || stored == null || stored.isEmpty()) return false;
		if (stored.startsWith(PREFIX + "$")) {
			String[] parts = stored.split("\\$");
			if (parts.length != 4) return false;
			try {
				int iterations = Integer.parseInt(parts[1]);
				byte[] salt = Base64.getDecoder().decode(parts[2]);
				byte[] expected = Base64.getDecoder().decode(parts[3]);
				byte[] actual = pbkdf2(raw.toCharArray(), salt, iterations, expected.length * 8);
				return MessageDigest.isEqual(expected, actual);   // 常量时间比较
			} catch (Exception e) {
				return false;
			}
		}
		if (isLegacyMd5(stored)) return stored.equalsIgnoreCase(md5(raw));
		return stored.equals(raw);        // 更早期的明文数据
	}

	/** 库里存的还是 MD5/明文，登录成功后应该重新用 PBKDF2 存一遍 */
	public static boolean needsRehash(String stored) {
		return stored == null || !stored.startsWith(PREFIX + "$");
	}

	/** 32 位十六进制视为旧 MD5 */
	public static boolean isLegacyMd5(String stored) {
		return stored != null && stored.matches("[0-9a-fA-F]{32}");
	}

	private static byte[] pbkdf2(char[] password, byte[] salt, int iterations, int keyBits) {
		try {
			PBEKeySpec spec = new PBEKeySpec(password, salt, iterations, keyBits);
			return SecretKeyFactory.getInstance(ALGO).generateSecret(spec).getEncoded();
		} catch (Exception e) {
			throw new RuntimeException("密码摘要计算失败", e);
		}
	}

	/** 32 位小写 MD5：只为兼容历史数据，新密码不要再调用它 */
	@Deprecated
	public static String md5(String text) {
		if (text == null) text = "";
		try {
			MessageDigest md = MessageDigest.getInstance("MD5");
			byte[] bytes = md.digest(text.getBytes("UTF-8"));
			StringBuilder sb = new StringBuilder();
			for (byte b : bytes) {
				String hex = Integer.toHexString(b & 0xff);
				if (hex.length() == 1) sb.append('0');
				sb.append(hex);
			}
			return sb.toString();
		} catch (Exception e) {
			throw new RuntimeException(e);
		}
	}
}
