package com.air.controll;

import com.air.dao.OrderDao;
import com.air.dao.ServiceOrderDao;
import com.air.model.Orders;
import com.air.model.ServiceOrder;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 我的订单：机票订单 / 选座订单 / 出行服务订单
 */
public class MyOrderServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		List<Orders> orders = new OrderDao().listByUser(user.getId());
		List<ServiceOrder> seatOrders = new ServiceOrderDao().listByUserAndType(user.getId(), "seat");
		List<ServiceOrder> travelOrders = new ServiceOrderDao().listByUserAndType(user.getId(), "travel");
		List<ServiceOrder> loungeOrders = new ServiceOrderDao().listByUserAndType(user.getId(), "lounge");
		request.setAttribute("orders", orders);
		request.setAttribute("seatOrders", seatOrders);
		request.setAttribute("travelOrders", travelOrders);
		request.setAttribute("loungeOrders", loungeOrders);

		String tab = request.getParameter("tab");
		if (tab == null || tab.trim().isEmpty()) tab = "ticket";
		request.setAttribute("activeTab", tab);
		request.getRequestDispatcher("/myorders.jsp").forward(request, response);
	}
}
