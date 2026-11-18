package com.air.controll;

import com.air.dao.UserDao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 授予 / 收回管理员权限（仅超级管理员可操作）
 */
@WebServlet("/admin/grant")
public class AdminGrantServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String userIdStr = request.getParameter("userId");
		String flagStr = request.getParameter("flag");
		if (userIdStr != null && flagStr != null) {
			try {
				int userId = Integer.parseInt(userIdStr.trim());
				int flag = Integer.parseInt(flagStr.trim());
				new UserDao().setAdmin(userId, flag == 1 ? 1 : 0);
			com.air.util.OpLog.admin(request, flag == 1 ? "grant_admin" : "revoke_admin", "user", userId,
					(flag == 1 ? "授予" : "收回") + "管理员权限，用户 id=" + userId);
			} catch (NumberFormatException ignored) {
			}
		}
		response.sendRedirect(request.getContextPath() + "/admin/users");
	}

	/** 授权/收回权限属于改状态操作，只接受 POST（配合 CSRF 令牌）；GET 一律拒绝，避免被链接触发 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "授权/收回权限 请通过页面按钮提交（POST）");
	}
}
