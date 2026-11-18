package com.air.controll;

import com.air.dao.IntroDao;
import com.air.model.Intro;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 后台系统简介列表（支持按标题搜索）
 */
@WebServlet("/admin/intros")
public class IntroServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String keyword = request.getParameter("keyword");
		List<Intro> intros = new IntroDao().search(keyword);
		request.setAttribute("intros", intros);
		request.setAttribute("keyword", keyword);
		request.getRequestDispatcher("/admin/intro.jsp").forward(request, response);
	}
}
