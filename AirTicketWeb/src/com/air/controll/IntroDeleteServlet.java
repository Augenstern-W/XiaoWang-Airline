package com.air.controll;

import com.air.dao.IntroDao;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台简介删除
 */
@WebServlet("/admin/introDelete")
public class IntroDeleteServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		int id = Integer.parseInt(request.getParameter("id"));
		new IntroDao().delete(id);
		response.sendRedirect(request.getContextPath() + "/admin/intros");
	}
}
