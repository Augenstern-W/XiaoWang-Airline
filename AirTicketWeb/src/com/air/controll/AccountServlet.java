package com.air.controll;

import com.air.dao.UserDao;
import com.air.model.User;
import com.air.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 个人中心 · 账户管理：基本资料修改与密码修改
 */
public class AccountServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		String msg = request.getParameter("msg");
		if (msg != null && !msg.trim().isEmpty()) {
			request.setAttribute("msg", msg);
		}
		request.getRequestDispatcher("/account.jsp").forward(request, response);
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

		String action = request.getParameter("action");
		UserDao dao = new UserDao();
		String msg;

		if ("password".equals(action)) {
			String oldPwd = request.getParameter("oldPassword");
			String newPwd = request.getParameter("newPassword");
			String confirmPwd = request.getParameter("confirmPassword");
			if (newPwd == null || newPwd.trim().isEmpty()) {
				msg = "新密码不能为空";
			} else if (newPwd.trim().length() < 6 || newPwd.trim().length() > 20) {
				msg = "新密码长度需在 6 到 20 位之间";
			} else if (!newPwd.equals(confirmPwd)) {
				msg = "两次输入的新密码不一致";
			} else if (oldPwd == null || !PasswordUtil.matches(oldPwd, user.getPassword())) {
				msg = "原密码不正确";
			} else {
				// 新密码用 PBKDF2 + 随机盐，不再存 MD5
				String hashed = PasswordUtil.hash(newPwd.trim());
				dao.updatePassword(user.getId(), hashed);
				com.air.util.OpLog.user(request, "change_password", "user", user.getId(), "用户修改登录密码");
				user.setPassword(hashed);
				msg = "密码修改成功";
			}
		} else {
			String username = request.getParameter("username");
			username = username == null ? "" : username.trim();
			boolean renamed = !username.equals(user.getUsername());
			if (!renamed) {
				msg = "个人资料已保存";
			} else if (!username.matches("[A-Za-z0-9_]{4,20}")) {
				username = user.getUsername();
				renamed = false;
				msg = "登录账号需为 4-20 位字母、数字或下划线，其余资料已保存";
			} else if (dao.exists(username)) {
				msg = "登录账号 “" + username + "” 已被占用，其余资料已保存";
				username = user.getUsername();
				renamed = false;
			} else {
				msg = "个人资料已保存，登录账号已改为 " + username;
			}
			user.setUsername(username);
			user.setRealName(request.getParameter("realName"));
			user.setIdCard(request.getParameter("idCard"));
			user.setPhone(request.getParameter("phone"));
			user.setEmail(request.getParameter("email"));
			dao.updateProfile(user);
			if (renamed) {
				msg = "个人资料已保存，下次请用新账号 “" + username + "” 登录";
			}
		}

		request.setAttribute("msg", msg);
		request.getRequestDispatcher("/account.jsp").forward(request, response);
	}
}
