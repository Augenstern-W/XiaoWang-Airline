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
import java.util.ArrayList;
import java.util.List;

/**
 * 结算汇总：机票 + 选座 + 出行服务待支付清单与应付总额
 */
public class CheckoutServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		List<Orders> allOrders = new OrderDao().listByUser(user.getId());
		List<ServiceOrder> allSeat = new ServiceOrderDao().listByUserAndType(user.getId(), "seat");
		List<ServiceOrder> allTravel = new ServiceOrderDao().listByUserAndType(user.getId(), "travel");

		List<Orders> pendingOrders = new ArrayList<>();
		List<ServiceOrder> pendingSeat = new ArrayList<>();
		List<ServiceOrder> pendingTravel = new ArrayList<>();

		double ticketTotal = 0;
		double serviceTotal = 0;

		for (Orders o : allOrders) {
			if ("待支付".equals(o.getStatus())) {
				pendingOrders.add(o);
				ticketTotal += o.getPrice();
			}
		}
		for (ServiceOrder s : allSeat) {
			if (!"已支付".equals(s.getStatus())) {
				pendingSeat.add(s);
				serviceTotal += s.getPrice();
			}
		}
		for (ServiceOrder s : allTravel) {
			if (!"已支付".equals(s.getStatus())) {
				pendingTravel.add(s);
				serviceTotal += s.getPrice();
			}
		}

		request.setAttribute("pendingOrders", pendingOrders);
		request.setAttribute("pendingSeat", pendingSeat);
		request.setAttribute("pendingTravel", pendingTravel);
		request.setAttribute("ticketTotal", ticketTotal);
		request.setAttribute("serviceTotal", serviceTotal);
		request.setAttribute("total", ticketTotal + serviceTotal);
		request.getRequestDispatcher("/checkout.jsp").forward(request, response);
	}
}
