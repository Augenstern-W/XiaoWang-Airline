package com.air.controll;

import com.air.dao.OrderDao;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台删除订单
 */
@WebServlet("/admin/orderDelete")
public class AdminOrderDeleteServlet extends HttpServlet {

	/** 删除类操作只接受 POST（配合 CSRF 令牌），GET 一律拒绝，避免被链接触发 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "删除操作请通过页面按钮提交（POST）");
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
		String idStr = request.getParameter("orderId");
		if (idStr == null || !idStr.trim().matches("\\d+")) {
			response.sendRedirect(request.getContextPath() + "/admin/orders");
			return;
		}
		int oid = Integer.parseInt(idStr.trim());
		new OrderDao().delete(oid);
		com.air.util.OpLog.admin(request, "delete_order", "order", oid, "后台直接删除订单 #" + oid);
		response.sendRedirect(request.getContextPath() + "/admin/orders");
	}
}
