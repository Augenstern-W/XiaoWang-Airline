package com.air.controll;

import com.air.dao.ServiceOrderDao;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 取消服务订单
 */
public class ServiceOrderDeleteServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		String idStr = request.getParameter("id");
		String tab = request.getParameter("tab");
		if (idStr != null && idStr.trim().matches("\\d+")) {
			// 带 userId 条件：只删自己的服务单，改 id 也删不到别人的
			new ServiceOrderDao().deleteOwned(Integer.parseInt(idStr.trim()), user.getId());
		}
		if ("baggage".equals(tab)) {
			// 行李申报记录在「我的行李申报」页里
			response.sendRedirect(request.getContextPath() + "/mybaggage");
			return;
		}
		response.sendRedirect(request.getContextPath() + "/myorders?tab=" + (tab == null ? "seat" : tab));
	}
}
