package com.air.controll;

import com.air.dao.UserDao;
import com.air.model.User;
import com.air.util.PasswordUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 乘客注册
 */
@WebServlet("/register")
public class RegisterServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String username = request.getParameter("username");
		String password = request.getParameter("password");
		String confirm = request.getParameter("confirm");
		String realName = request.getParameter("realName");
		String idCard = request.getParameter("idCard");
		String phone = request.getParameter("phone");

		if (username == null || username.trim().isEmpty() || password == null
				|| password.trim().isEmpty()) {
			request.setAttribute("msg", "账号和密码不能为空！");
			request.getRequestDispatcher("/register.jsp").forward(request, response);
			return;
		}
		if (!password.equals(confirm)) {
			request.setAttribute("msg", "两次输入的密码不一致！");
			request.getRequestDispatcher("/register.jsp").forward(request, response);
			return;
		}
		if (password.length() < 6 || password.length() > 20) {
			request.setAttribute("msg", "密码长度需在 6 到 20 位之间！");
			request.getRequestDispatcher("/register.jsp").forward(request, response);
			return;
		}
		UserDao userDao = new UserDao();
		if (userDao.exists(username.trim())) {
			request.setAttribute("msg", "该账号已被注册！");
			request.getRequestDispatcher("/register.jsp").forward(request, response);
			return;
		}
		User user = new User(username.trim(), PasswordUtil.hash(password.trim()), realName, idCard, phone);
		boolean ok = userDao.addUser(user);
		if (ok) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
		} else {
			request.setAttribute("msg", "注册失败，请稍后重试！");
			request.getRequestDispatcher("/register.jsp").forward(request, response);
		}
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.getRequestDispatcher("/register.jsp").forward(request, response);
	}
}
