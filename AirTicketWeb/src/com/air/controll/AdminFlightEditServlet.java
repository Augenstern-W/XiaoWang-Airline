package com.air.controll;

import com.air.dao.FlightDao;
import com.air.model.Flight;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台编辑航班：GET 回显表单，POST 保存修改
 */
public class AdminFlightEditServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		int flightId = Integer.parseInt(request.getParameter("flightId"));
		Flight flight = new FlightDao().findById(flightId);
		if (flight == null) {
			response.sendRedirect(request.getContextPath() + "/admin/flights");
			return;
		}
		request.setAttribute("flight", flight);
		request.getRequestDispatcher("/admin/flightAdd.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		Flight f = new Flight();
		f.setFlightId(Integer.parseInt(request.getParameter("flightId")));
		f.setFlightNumber(request.getParameter("flightNumber"));
		f.setStartCity(request.getParameter("startCity"));
		f.setEndCity(request.getParameter("endCity"));
		f.setStartAir(request.getParameter("startAir"));
		f.setEndAir(request.getParameter("endAir"));
		f.setStartTime(request.getParameter("startTime"));
		f.setEndTime(request.getParameter("endTime"));
		f.setHighPrice(Double.parseDouble(request.getParameter("highPrice")));
		f.setHighSeat(Integer.parseInt(request.getParameter("highSeat")));
		f.setMidPrice(Double.parseDouble(request.getParameter("midPrice")));
		f.setMidSeat(Integer.parseInt(request.getParameter("midSeat")));
		f.setLowPrice(Double.parseDouble(request.getParameter("lowPrice")));
		f.setLowSeat(Integer.parseInt(request.getParameter("lowSeat")));
		f.setDelay(request.getParameter("delay"));

		new FlightDao().update(f);
		com.air.util.OpLog.admin(request, "update_flight", "flight", f.getFlightId(),
				"修改航班：" + f.getFlightNumber() + "（" + f.getStartCity() + "→" + f.getEndCity() + "）");
		// 若把余票调高（相当于换大机型），候补订单按登记顺序自动转正
		com.air.dao.OrderDao orderDao = new com.air.dao.OrderDao();
		orderDao.promoteWaitlist(f.getFlightId(), "头等舱");
		orderDao.promoteWaitlist(f.getFlightId(), "商务舱");
		orderDao.promoteWaitlist(f.getFlightId(), "经济舱");
		response.sendRedirect(request.getContextPath() + "/admin/flights");
	}
}
