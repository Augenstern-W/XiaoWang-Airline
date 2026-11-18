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
 * 后台简介新增 / 编辑表单：带 id 回显，否则为新增
 */
@WebServlet("/admin/introForm")
public class IntroFormServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String idParam = request.getParameter("id");
		if (idParam != null && !idParam.trim().isEmpty()) {
			Intro intro = new IntroDao().findById(Integer.parseInt(idParam.trim()));
			if (intro != null) request.setAttribute("intro", intro);
		}
		request.getRequestDispatcher("/admin/introForm.jsp").forward(request, response);
	}
}
