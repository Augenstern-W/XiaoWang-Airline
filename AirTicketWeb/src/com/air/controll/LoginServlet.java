package com.air.controll;

import com.air.dao.AdminDao;
import com.air.dao.UserDao;
import com.air.model.Admin;
import com.air.model.User;
import com.air.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 统一登录：无需选择身份，系统根据账号密码自动识别管理员 / 普通乘客。
 * 内置超级管理员在 admin 表；被授予管理员权限的乘客在 user 表（isAdmin=1）。
 */
@WebServlet("/login")
public class LoginServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String username = request.getParameter("username");
		String password = request.getParameter("password");

		if (username == null || password == null || username.trim().isEmpty()) {
			request.setAttribute("msg", "账号和密码不能为空！");
			request.getRequestDispatcher("/login.jsp").forward(request, response);
			return;
		}
		username = username.trim();

		HttpSession session = request.getSession();

		// 1. 内置超级管理员（admin 表）
		AdminDao adminDao = new AdminDao();
		Admin admin = adminDao.findByName(username);
		if (admin != null && PasswordUtil.matches(password, admin.getPassword())) {
			if (PasswordUtil.needsRehash(admin.getPassword())) {
				// 老账号是 MD5/明文，登录成功后顺手升级成 PBKDF2 + 随机盐
				String upgraded = PasswordUtil.hash(password);
				adminDao.updatePassword(admin.getId(), upgraded);
				admin.setPassword(upgraded);
			}
			session.setAttribute("role", "admin");
			session.setAttribute("admin", admin);
			com.air.util.OpLog.write("admin", admin.getId(), admin.getUsername(), "admin_login",
					"admin", null, "后台管理员登录", request.getRemoteAddr());
			response.sendRedirect(request.getContextPath() + "/admin/frame.jsp");
			return;
		}

		// 2. 注册乘客（user 表），isAdmin=1 表示已被授予管理员权限
		UserDao userDao = new UserDao();
		User user = userDao.findByUsername(username);
		if (user != null && PasswordUtil.matches(password, user.getPassword())) {
			if (PasswordUtil.needsRehash(user.getPassword())) {
				String upgraded = PasswordUtil.hash(password);
				userDao.updatePassword(user.getId(), upgraded);
				user.setPassword(upgraded);
			}
			if (user.getIsAdmin() == 1) {
				Admin granted = new Admin();
				granted.setId(user.getId());
				granted.setUsername(user.getUsername());
				session.setAttribute("role", "admin");
				session.setAttribute("admin", granted);
				session.setAttribute("user", user);
				response.sendRedirect(request.getContextPath() + "/admin/frame.jsp");
			} else {
				session.setAttribute("role", "user");
				session.setAttribute("user", user);
				String target = (String) session.getAttribute("redirectAfterLogin");
				if (target != null && !target.isEmpty() && !target.startsWith("/admin")) {
					session.removeAttribute("redirectAfterLogin");
					response.sendRedirect(request.getContextPath() + target);
				} else {
					response.sendRedirect(request.getContextPath() + "/flights");
				}
			}
			return;
		}

		request.setAttribute("msg", "账号或密码错误！");
		request.getRequestDispatcher("/login.jsp").forward(request, response);
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doPost(request, response);
	}
}
