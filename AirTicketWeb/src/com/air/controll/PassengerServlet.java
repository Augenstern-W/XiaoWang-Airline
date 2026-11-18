package com.air.controll;

import com.air.dao.PassengerDao;
import com.air.model.Passenger;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 常用乘机人管理：查询、添加、删除
 */
public class PassengerServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		String action = request.getParameter("action");
		PassengerDao dao = new PassengerDao();

		if ("delete".equals(action)) {
			int id = Integer.parseInt(request.getParameter("id"));
			dao.delete(id, user.getId());
			response.sendRedirect(request.getContextPath() + "/passengers");
			return;
		}

		List<Passenger> passengers = dao.listByUser(user.getId());
		request.setAttribute("passengers", passengers);
		request.getRequestDispatcher("/passengers.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		String name = request.getParameter("name");
		String idCard = request.getParameter("idCard");
		String phone = request.getParameter("phone");
		PassengerDao dao = new PassengerDao();

		if (name == null || name.trim().isEmpty()
				|| idCard == null || idCard.trim().isEmpty()) {
			request.setAttribute("msg", "姓名和身份证号不能为空");
		} else if (dao.existsIdCard(user.getId(), idCard.trim())) {
			request.setAttribute("msg", "该证件号已存在于常用乘机人，无需重复添加");
		} else {
			Passenger p = new Passenger();
			p.setUserId(user.getId());
			p.setName(name.trim());
			p.setIdCard(idCard.trim());
			p.setPhone(phone == null ? "" : phone.trim());
			dao.add(p);
			request.setAttribute("msg", "乘机人添加成功");
		}

		request.setAttribute("passengers", dao.listByUser(user.getId()));
		request.getRequestDispatcher("/passengers.jsp").forward(request, response);
	}
}
