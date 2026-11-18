package com.air.controll;

import com.air.util.AlgoClient;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * 客流预测接口（后台用）：转调 Python 回归模型
 */
public class ForecastServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.setContentType("application/json; charset=UTF-8");
		PrintWriter out = response.getWriter();
		HttpSession session = request.getSession();
		if (session.getAttribute("admin") == null) {
			out.print("{\"error\":\"需要管理员权限\"}");
			return;
		}
		String flightNumber = request.getParameter("flightNumber");
		String date = request.getParameter("date");
		if (flightNumber == null || date == null) {
			out.print("{\"error\":\"缺少航班号或日期\"}");
			return;
		}
		String json = AlgoClient.post("/predict", "{\"flightNumber\":\"" + flightNumber.trim()
				+ "\",\"date\":\"" + date.trim() + "\"}");
		out.print(json == null ? "{\"error\":\"算法服务未启动\"}" : json);
	}
}
