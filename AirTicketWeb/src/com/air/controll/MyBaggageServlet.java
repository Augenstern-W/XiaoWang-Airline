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
import java.util.List;

/**
 * 我的行李申报：丢失 / 破损 / 延误申报记录。
 * 行李申报属于服务申请，不是订单，所以单独成页，不并入「我的订单」。
 */
public class MyBaggageServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		List<ServiceOrder> claims = new ServiceOrderDao().listByUserAndType(user.getId(), "baggage");
		request.setAttribute("claims", claims);
		request.getRequestDispatcher("/mybaggage.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doGet(request, response);
	}
}
