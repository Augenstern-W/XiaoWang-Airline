package com.air.filter;

import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.FilterConfig;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 全局 CSRF 校验：
 *   1. 每个请求都保证 session 里有令牌（页面用 ${sessionScope.csrfToken} 取）
 *   2. 所有 POST 必须带正确令牌，否则直接 403，不进业务代码
 *   3. multipart 表单（文件上传）拿不到参数，退化为同源校验
 *
 * 注意：这里不能只管"危险接口"，因为漏掉的接口就是漏洞；统一在入口拦最省心。
 */
public class CsrfFilter implements Filter {

	@Override
	public void init(FilterConfig filterConfig) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest req = (HttpServletRequest) request;
		HttpServletResponse resp = (HttpServletResponse) response;

		HttpSession session = req.getSession(true);
		Csrf.ensure(session);

		if ("POST".equalsIgnoreCase(req.getMethod())) {
			String contentType = req.getContentType();
			boolean multipart = contentType != null
					&& contentType.toLowerCase().startsWith("multipart/");
			boolean ok = Csrf.valid(req);
			if (!ok && multipart) {
				ok = Csrf.sameOrigin(req);
			}
			if (!ok) {
				resp.setStatus(HttpServletResponse.SC_FORBIDDEN);
				resp.setContentType("text/html;charset=UTF-8");
				resp.getWriter().write("<!DOCTYPE html><html><head><meta charset='UTF-8'>"
						+ "<title>请求被拒绝</title></head><body style='font-family:Microsoft YaHei;padding:60px;text-align:center'>"
						+ "<h2 style='color:#c0392b'>请求被拒绝（4003）</h2>"
						+ "<p style='color:#666'>提交的表单缺少有效的安全令牌，可能是页面停留过久或来源不可信。</p>"
						+ "<p><a href='" + req.getContextPath() + "/login.jsp'>返回登录页</a></p>"
						+ "</body></html>");
				return;
			}
		}
		chain.doFilter(request, response);
	}

	@Override
	public void destroy() {
	}
}
