package com.air.controll;

import com.air.dao.OrderDao;
import com.air.dao.ServiceOrderDao;
import com.air.dao.UserDao;
import com.air.model.Orders;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 统一支付：把当前乘客的待支付机票与服务订单一次性标记为已支付
 */
public class PayServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		java.util.List<Orders> orders = new OrderDao().listByUser(user.getId());
		int earned = 0;
		for (Orders o : orders) {
			if (!"已支付".equals(o.getStatus())) {
				earned += (int) Math.round(o.getPrice());
			}
		}

		new OrderDao().markPaidByUser(user.getId());
		new ServiceOrderDao().markPaidByUser(user.getId());
		if (earned > 0) {
			new UserDao().addPoints(user.getId(), earned);
			user.setPoints(user.getPoints() + earned);
		}
		response.sendRedirect(request.getContextPath() + "/checkout?paid=1");
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.sendRedirect(request.getContextPath() + "/checkout");
	}
}
