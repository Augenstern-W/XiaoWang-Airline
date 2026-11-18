package com.air.controll;

import com.air.model.User;
import com.air.util.AlgoClient;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * 首页「为你推荐」接口：转调 Python 协同过滤服务，前端拿到 JSON 自己渲染
 */
public class RecommendServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.setContentType("application/json; charset=UTF-8");
		PrintWriter out = response.getWriter();
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			out.print("{\"error\":\"未登录\"}");
			return;
		}
		String json = AlgoClient.post("/recommend", "{\"userId\":" + user.getId() + ",\"limit\":6}");
		out.print(json == null ? "{\"error\":\"算法服务未启动，先运行 AirAlgo/algo_server.py\"}" : json);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doGet(request, response);
	}
}
