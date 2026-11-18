package com.air.controll;

import com.air.dao.UserDao;
import com.air.model.Admin;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.net.URLEncoder;

/**
 * 后台删除用户：连同订单 / 常用乘机人 / 服务单 / 评价一起清掉，并把占用的座位还回航班。
 * 管理员账号不允许直接删（要先撤销管理员权限）。
 */
@WebServlet("/admin/userDelete")
public class AdminUserDeleteServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		String ctx = request.getContextPath();
		if (session.getAttribute("admin") == null) {
			response.sendRedirect(ctx + "/login.jsp");
			return;
		}
		Admin admin = (Admin) session.getAttribute("admin");
		String idStr = request.getParameter("userId");
		if (idStr == null || !idStr.trim().matches("\\d+")) {
			response.sendRedirect(ctx + "/admin/users");
			return;
		}
		int userId = Integer.parseInt(idStr.trim());
		String keyword = request.getParameter("keyword");
		String reason = new UserDao().deleteUserCascade(userId);
		if (reason == null) {
			com.air.util.OpLog.admin(request, "delete_user", "user", userId,
					"删除用户 id=" + userId + "（连带订单/乘机人/服务单/评价，座位已归还）");
		}

		StringBuilder url = new StringBuilder(ctx + "/admin/users");
		String sep = "?";
		if (keyword != null && !keyword.trim().isEmpty()) {
			url.append(sep).append("keyword=").append(URLEncoder.encode(keyword.trim(), "UTF-8"));
			sep = "&";
		}
		if (reason != null) {
			url.append(sep).append("msg=").append(reason).append("&uid=").append(userId);
		} else {
			url.append(sep).append("msg=deleted");
		}
		response.sendRedirect(url.toString());
	}

	/** 删除用户属于改状态操作，只接受 POST（配合 CSRF 令牌）；GET 一律拒绝，避免被链接触发 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "删除用户 请通过页面按钮提交（POST）");
	}
}
