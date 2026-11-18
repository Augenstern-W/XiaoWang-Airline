package com.air.controll;

import com.air.util.AlgoClient;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台 · 数据挖掘：描述性统计 + 用户聚类，数据来自 Python 的 /mine 接口。
 */
@WebServlet("/admin/mine")
public class AdminMineServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String k = request.getParameter("k");
		if (k == null || !k.trim().matches("\\d")) k = "3";
		String json = AlgoClient.post("/mine", "{\"k\":" + k + "}");
		request.setAttribute("mineJson", json == null ? "{\"error\":\"算法服务未启动\"}" : json);
		request.setAttribute("k", k);
		request.getRequestDispatcher("/admin/mine.jsp").forward(request, response);
	}
}
