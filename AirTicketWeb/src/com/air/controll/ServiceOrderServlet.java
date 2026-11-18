package com.air.controll;

import com.air.dao.ServiceOrderDao;
import com.air.model.ServiceOrder;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 提交选座 / 出行服务 / 行李丢失申报订单
 */
public class ServiceOrderServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		String type = request.getParameter("type");
		if (type == null || !(type.equals("seat") || type.equals("travel")
				|| type.equals("baggage") || type.equals("lounge"))) {
			response.sendRedirect(request.getContextPath() + "/myorders");
			return;
		}

		String title = request.getParameter("title");
		String detail = request.getParameter("detail");
		String flightNo = request.getParameter("flightNo");
		String phone = request.getParameter("contactPhone");
		if (phone == null || phone.trim().isEmpty()) {
			phone = user.getPhone();
		}

		String defaultTitle = "seat".equals(type) ? "预选座位"
				: ("baggage".equals(type) ? "行李损坏及丢失申报"
				: ("lounge".equals(type) ? "休息室预定" : "出行服务"));

		ServiceOrder so = new ServiceOrder();
		so.setUserId(user.getId());
		so.setType(type);
		so.setTitle(title == null || title.trim().isEmpty() ? defaultTitle : title.trim());
		so.setDetail(detail == null ? "" : detail.trim());
		so.setFlightNo(flightNo == null ? "" : flightNo.trim());
		so.setContactPhone(phone == null ? "" : phone.trim());

		new ServiceOrderDao().add(so);
		if ("baggage".equals(type)) {
			// 行李申报是服务申请，不是订单，提交后去「我的行李申报」页看记录
			response.sendRedirect(request.getContextPath() + "/mybaggage?submitted=1");
			return;
		}
		response.sendRedirect(request.getContextPath() + "/myorders?tab=" + type);
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.sendRedirect(request.getContextPath() + "/myorders");
	}
}
