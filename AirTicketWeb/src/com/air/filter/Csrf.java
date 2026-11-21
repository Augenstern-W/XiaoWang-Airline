package com.air.filter;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpSession;
import java.security.SecureRandom;

/**
 * CSRF 令牌：每个 session 一个，页面表单里带上 _csrf，服务端比对。
 *
 * 为什么需要：后台的删除用户、授权管理员、删订单，以及前台的退票、取消订单
 * 原来都是 <a href="..."> 的 GET 链接。攻击者只要让已登录的管理员打开一个
 * 带 <img src="http://站点/admin/userDelete?userId=5"> 的页面，就能借他的身份删数据。
 * 现在两件事一起做：危险操作改成 POST，且必须带正确的 CSRF 令牌。
 */
public class Csrf {

	public static final String ATTR = "csrfToken";
	public static final String PARAM = "_csrf";

	private static final SecureRandom RANDOM = new SecureRandom();

	/** 取（没有就生成）当前 session 的令牌 */
	public static String ensure(HttpSession session) {
		String token = (String) session.getAttribute(ATTR);
		if (token == null) {
			byte[] buf = new byte[16];
			RANDOM.nextBytes(buf);
			StringBuilder sb = new StringBuilder();
			for (byte b : buf) sb.append(String.format("%02x", b));
			token = sb.toString();
			session.setAttribute(ATTR, token);
		}
		return token;
	}

	/** 校验请求里的令牌是否与 session 一致（表单参数或 X-CSRF-Token 请求头都认） */
	public static boolean valid(HttpServletRequest request) {
		HttpSession session = request.getSession(false);
		if (session == null) return false;
		String expected = (String) session.getAttribute(ATTR);
		if (expected == null) return false;
		String sent = request.getParameter(PARAM);
		if (sent == null || sent.isEmpty()) {
			// JSON / FormData 这类请求体拿不到普通参数，改成走请求头
			sent = request.getHeader("X-CSRF-Token");
		}
		return sent != null && constantTimeEquals(expected, sent);
	}

	/** 常量时间比较，避免通过响应时间猜令牌 */
	private static boolean constantTimeEquals(String a, String b) {
		if (a.length() != b.length()) return false;
		int diff = 0;
		for (int i = 0; i < a.length(); i++) diff |= a.charAt(i) ^ b.charAt(i);
		return diff == 0;
	}

	/**
	 * 文件上传表单（multipart/form-data）拿不到普通参数，
	 * 退一步用同源校验：浏览器的 Origin / Referer 伪造不了，能挡住跨站提交。
	 */
	public static boolean sameOrigin(HttpServletRequest request) {
		String origin = request.getHeader("Origin");
		String referer = request.getHeader("Referer");
		String host = request.getHeader("Host");
		if (host == null) return false;
		String source = origin != null ? origin : referer;
		if (source == null) return false;
		try {
			java.net.URI uri = java.net.URI.create(source);
			String srcHost = uri.getHost();
			if (srcHost == null) return false;
			int port = uri.getPort();
			String withPort = port > 0 ? srcHost + ":" + port : srcHost;
			return host.equalsIgnoreCase(withPort) || host.equalsIgnoreCase(srcHost);
		} catch (Exception e) {
			return false;
		}
	}
}
