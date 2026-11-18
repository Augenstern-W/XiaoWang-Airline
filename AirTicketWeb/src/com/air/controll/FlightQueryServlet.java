package com.air.controll;

import com.air.dao.FlightDao;
import com.air.model.Flight;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 前台航班列表 / 查询
 */
@WebServlet("/flights")
public class FlightQueryServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String startCity = request.getParameter("startCity");
		String endCity = request.getParameter("endCity");
		List<Flight> flights = new FlightDao().search(startCity, endCity);
		request.setAttribute("flights", flights);
		request.setAttribute("startCity", startCity);
		request.setAttribute("endCity", endCity);
		request.getRequestDispatcher("/index.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doGet(request, response);
	}
}
