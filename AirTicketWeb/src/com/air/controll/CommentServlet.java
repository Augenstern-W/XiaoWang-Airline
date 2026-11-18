package com.air.controll;

import com.air.dao.CommentDao;
import com.air.model.Comment;
import com.air.model.User;
import com.air.util.AlgoClient;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

/**
 * 航班评价：先调 Python 服务做敏感词拦截与情感判断，通过后才入库
 */
public class CommentServlet extends HttpServlet {

	private static final Pattern BLOCKED = Pattern.compile("\"blocked\"\\s*:\\s*true");
	private static final Pattern HIT = Pattern.compile("\"hit\"\\s*:\\s*\"([^\"]*)\"");
	private static final Pattern LABEL = Pattern.compile("\"label\"\\s*:\\s*\"([^\"]*)\"");

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		if (session.getAttribute("user") == null) {
			session.setAttribute("redirectAfterLogin", "/comment");
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		request.getRequestDispatcher("/comment.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		String content = request.getParameter("content");
		String flightId = request.getParameter("flightId");
		String orderId = request.getParameter("orderId");
		if (content == null || content.trim().isEmpty()) {
			request.setAttribute("msg", "评价内容不能为空");
			request.getRequestDispatcher("/comment.jsp").forward(request, response);
			return;
		}
		if (content.trim().length() > 300) {
			request.setAttribute("msg", "评价最多 300 字");
			request.getRequestDispatcher("/comment.jsp").forward(request, response);
			return;
		}

		String json = AlgoClient.post("/sentiment", "{\"text\":\"" + escape(content.trim()) + "\"}");
		if (json == null) {
			request.setAttribute("msg", "算法服务没启动，先在 AirAlgo 里运行 algo_server.py");
			request.getRequestDispatcher("/comment.jsp").forward(request, response);
			return;
		}

		Matcher hit = HIT.matcher(json);
		if (BLOCKED.matcher(json).find()) {
			request.setAttribute("msg", "评价里含有敏感词「" + (hit.find() ? hit.group(1) : "") + "」，请修改后再提交");
			request.getRequestDispatcher("/comment.jsp").forward(request, response);
			return;
		}

		Comment c = new Comment();
		c.setUserId(user.getId());
		c.setFlightId(parseInt(flightId));
		c.setOrderId(parseInt(orderId));
		c.setContent(content.trim());
		Matcher label = LABEL.matcher(json);
		c.setSentiment(label.find() ? label.group(1) : "中性");

		new CommentDao().add(c);
		response.sendRedirect(request.getContextPath() + "/myorders?tab=ticket&msg=commented");
	}

	private int parseInt(String s) {
		try {
			return Integer.parseInt(s);
		} catch (Exception e) {
			return 0;
		}
	}

	/** 极简转义，够用即可 */
	private String escape(String s) {
		return s.replace("\\", "\\\\").replace("\"", "\\\"");
	}
}
