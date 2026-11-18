package com.air.controll;

import com.air.dao.IntroDao;
import com.air.model.Intro;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 前台 · 系统简介展示
 */
public class AboutServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		List<Intro> intros = new IntroDao().listAll();
		request.setAttribute("intros", intros);
		request.getRequestDispatcher("/about.jsp").forward(request, response);
	}
}
