package com.air.controll;

import com.air.dao.IntroDao;
import com.air.model.Intro;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台系统简介详情
 */
@WebServlet("/admin/introDetail")
public class IntroDetailServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		int id = Integer.parseInt(request.getParameter("id"));
		Intro intro = new IntroDao().findById(id);
		if (intro == null) {
			response.sendRedirect(request.getContextPath() + "/admin/intros");
			return;
		}
		request.setAttribute("intro", intro);
		request.getRequestDispatcher("/admin/introDetail.jsp").forward(request, response);
	}
}
