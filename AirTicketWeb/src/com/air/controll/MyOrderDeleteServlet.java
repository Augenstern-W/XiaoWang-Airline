package com.air.controll;

import com.air.dao.OrderDao;
import com.air.model.User;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 乘客取消自己的订单。
 * 只有「待支付 / 超售候补」能直接取消（会还回座位）；
 * 已支付的不许直接删，必须走退票（/refund），否则座位不回库存、积分也不扣。
 */
@WebServlet("/myorderDelete")
public class MyOrderDeleteServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		String ctx = request.getContextPath();
		String idStr = request.getParameter("orderId");
		if (idStr == null || !idStr.trim().matches("\\d+")) {
			response.sendRedirect(ctx + "/myorders");
			return;
		}
		int orderId = Integer.parseInt(idStr.trim());
		// 带上 userId 条件，别人传个 orderId 也删不掉我的单
		int r = new OrderDao().cancel(orderId, user.getId());
		if (r == 1) {
			if (r == 1) {
			com.air.util.OpLog.user(request, "cancel_order", "order", orderId, "用户取消订单 #" + orderId + "，座位已回库存");
		}
		response.sendRedirect(ctx + "/myorders?msg=canceled");
		} else if (r == -1) {
			response.sendRedirect(ctx + "/myorders?msg=useRefund");
		} else {
			response.sendRedirect(ctx + "/myorders?msg=fail");
		}
	}

	/** 取消订单属于改状态操作，只接受 POST（配合 CSRF 令牌）；GET 直接拒绝，避免被链接触发 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "取消订单 请通过页面按钮提交（POST）");
	}
}
