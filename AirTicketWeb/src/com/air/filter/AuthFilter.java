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
 * 乘客登录拦截：游客可浏览首页、查询航班，
 * 但订票、订单、个人中心、乘机人、结算支付等操作需先登录。
 * 未登录时记录来源地址并跳转登录页，登录成功后跳回原页面。
 */
public class AuthFilter implements Filter {

	@Override
	public void init(FilterConfig filterConfig) throws ServletException {
	}

	@Override
	public void doFilter(ServletRequest req, ServletResponse res, FilterChain chain)
			throws IOException, ServletException {
		HttpServletRequest request = (HttpServletRequest) req;
		HttpServletResponse response = (HttpServletResponse) res;
		HttpSession session = request.getSession();

		if (session.getAttribute("user") != null || session.getAttribute("admin") != null) {
			chain.doFilter(request, response);
			return;
		}

		// 记录想去的地址（含查询串），登录后原路跳回
		String uri = request.getRequestURI().substring(request.getContextPath().length());
		String query = request.getQueryString();
		String target = uri + (query != null ? "?" + query : "");
		session.setAttribute("redirectAfterLogin", target);

		response.sendRedirect(request.getContextPath() + "/login.jsp?needLogin=1");
	}

	@Override
	public void destroy() {
	}
}
