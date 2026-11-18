package com.air.controll;

import com.air.dao.OpLogDao;
import com.air.util.OpLog;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;
import java.util.Map;

/**
 * 后台 · 操作日志：查谁在什么时候删了什么
 */
@WebServlet("/admin/logs")
public class AdminLogServlet extends HttpServlet {

	private static final int PAGE_SIZE = 20;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String action = trim(request.getParameter("action"));
		String actorType = trim(request.getParameter("actorType"));
		String keyword = trim(request.getParameter("keyword"));

		OpLogDao dao = new OpLogDao();
		int total = dao.count(action, actorType, keyword);
		int totalPages = total == 0 ? 1 : (total + PAGE_SIZE - 1) / PAGE_SIZE;
		int pageNo = 1;
		try {
			pageNo = Integer.parseInt(trim(request.getParameter("page")));
		} catch (Exception ignored) {
		}
		if (pageNo < 1) pageNo = 1;
		if (pageNo > totalPages) pageNo = totalPages;

		List<Map<String, Object>> logs = dao.page(action, actorType, keyword,
				(pageNo - 1) * PAGE_SIZE, PAGE_SIZE);

		request.setAttribute("logs", logs);
		request.setAttribute("total", total);
		request.setAttribute("pageNo", pageNo);
		request.setAttribute("totalPages", totalPages);
		request.setAttribute("pageSize", PAGE_SIZE);
		request.setAttribute("actionCounts", dao.actionCounts());
		request.setAttribute("allCount", dao.totalCount());
		request.setAttribute("actionNames", OpLog.ACTIONS);
		java.util.Map<String, String> labels = new java.util.LinkedHashMap<>();
		for (String[] a : OpLog.ACTIONS) labels.put(a[0], a[1]);
		request.setAttribute("actionLabel", labels);
		request.setAttribute("action", action);
		request.setAttribute("actorType", actorType);
		request.setAttribute("keyword", keyword);
		request.getRequestDispatcher("/admin/logs.jsp").forward(request, response);
	}

	private String trim(String s) {
		return s == null ? "" : s.trim();
	}
}
