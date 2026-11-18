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
 * 后台航班管理：支持按航班号 / 出发城市 / 到达城市 / 出发日期检索，并分页展示
 */
@WebServlet("/admin/flights")
public class AdminFlightServlet extends HttpServlet {

	private static final int PAGE_SIZE = 10;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String flightNo = trim(request.getParameter("flightNo"));
		String startCity = trim(request.getParameter("startCity"));
		String endCity = trim(request.getParameter("endCity"));
		String date = trim(request.getParameter("date"));

		FlightDao dao = new FlightDao();
		int total = dao.countSearch(flightNo, startCity, endCity, date);
		int totalPages = total == 0 ? 1 : (total + PAGE_SIZE - 1) / PAGE_SIZE;
		int pageNo = 1;
		try {
			pageNo = Integer.parseInt(trim(request.getParameter("page")));
		} catch (Exception ignored) {
		}
		if (pageNo < 1) pageNo = 1;
		if (pageNo > totalPages) pageNo = totalPages;
		int offset = (pageNo - 1) * PAGE_SIZE;

		List<Flight> flights = dao.searchPaged(flightNo, startCity, endCity, date, offset, PAGE_SIZE);

		request.setAttribute("flights", flights);
		request.setAttribute("total", total);
		request.setAttribute("pageNo", pageNo);
		request.setAttribute("totalPages", totalPages);
		request.setAttribute("pageSize", PAGE_SIZE);
		// 回填搜索条件，翻页时保留
		request.setAttribute("flightNo", flightNo);
		request.setAttribute("startCity", startCity);
		request.setAttribute("endCity", endCity);
		request.setAttribute("date", date);
		// 拼好的查询串（已 URL 编码），翻页链接直接拼在后面
		StringBuilder q = new StringBuilder();
		appendParam(q, "flightNo", flightNo);
		appendParam(q, "startCity", startCity);
		appendParam(q, "endCity", endCity);
		appendParam(q, "date", date);
		request.setAttribute("queryBase", q.toString());
		request.getRequestDispatcher("/admin/flights.jsp").forward(request, response);
	}

	private void appendParam(StringBuilder sb, String name, String value) {
		if (value == null || value.isEmpty()) return;
		try {
			sb.append("&").append(name).append("=").append(java.net.URLEncoder.encode(value, "UTF-8"));
		} catch (Exception ignored) {
		}
	}

	private String trim(String s) {
		return s == null ? "" : s.trim();
	}
}
