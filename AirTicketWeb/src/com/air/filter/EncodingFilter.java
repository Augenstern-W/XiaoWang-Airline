package com.air.filter;

import javax.servlet.*;
import java.io.IOException;

/**
 * 全站编码过滤器，解决中文乱码
 */
public class EncodingFilter implements Filter {

	private String encoding;

	@Override
	public void init(FilterConfig filterConfig) {
		encoding = filterConfig.getInitParameter("encoding");
		if (encoding == null) encoding = "UTF-8";
	}

	@Override
	public void doFilter(ServletRequest request, ServletResponse response, FilterChain chain)
			throws IOException, ServletException {
		request.setCharacterEncoding(encoding);
		response.setCharacterEncoding(encoding);
		chain.doFilter(request, response);
	}

	@Override
	public void destroy() {
	}
}
