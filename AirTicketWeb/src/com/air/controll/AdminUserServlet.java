package com.air.controll;

import com.air.dao.UserDao;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.net.URLEncoder;
import java.util.List;

/**
 * 后台用户管理：搜索 + 分页 + 会员等级汇总
 */
@WebServlet("/admin/users")
public class AdminUserServlet extends HttpServlet {

	private static final int PAGE_SIZE = 10;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String keyword = request.getParameter("keyword");
		if (keyword == null) keyword = "";
		keyword = keyword.trim();

		UserDao dao = new UserDao();
		int total = dao.countSearch(keyword);
		int totalPages = total == 0 ? 1 : (total + PAGE_SIZE - 1) / PAGE_SIZE;
		int pageNo = 1;
		try {
			pageNo = Integer.parseInt(request.getParameter("page"));
		} catch (Exception ignored) {
		}
		if (pageNo < 1) pageNo = 1;
		if (pageNo > totalPages) pageNo = totalPages;

		List<User> users = dao.searchPaged(keyword, (pageNo - 1) * PAGE_SIZE, PAGE_SIZE);
		// 汇总走全量统计，翻页时数字不会变
		int[] st = dao.statsSearch(keyword);

		request.setAttribute("users", users);
		request.setAttribute("keyword", keyword);
		request.setAttribute("goldCount", st[0]);
		request.setAttribute("silverCount", st[1]);
		request.setAttribute("normalCount", st[2]);
		request.setAttribute("pointsTotal", st[3]);
		request.setAttribute("total", total);
		request.setAttribute("pageNo", pageNo);
		request.setAttribute("totalPages", totalPages);
		request.setAttribute("pageSize", PAGE_SIZE);
		request.setAttribute("queryBase", keyword.isEmpty() ? "" : "&keyword="
				+ URLEncoder.encode(keyword, "UTF-8"));
		request.getRequestDispatcher("/admin/users.jsp").forward(request, response);
	}
}
