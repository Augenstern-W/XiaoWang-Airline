package com.air.controll;

import com.air.dao.FlightDao;
import com.air.model.Flight;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台新增航班
 */
@WebServlet("/admin/flightAdd")
public class AdminFlightAddServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.getRequestDispatcher("/admin/flightAdd.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		Flight f = new Flight();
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

		new FlightDao().add(f);
		com.air.util.OpLog.admin(request, "add_flight", "flight", f.getFlightId(),
				"新增航班：" + f.getFlightNumber() + "（" + f.getStartCity() + "→" + f.getEndCity() + "）");
		response.sendRedirect(request.getContextPath() + "/admin/flights");
	}
}
