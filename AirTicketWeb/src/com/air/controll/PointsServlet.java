package com.air.controll;

import com.air.dao.OrderDao;
import com.air.model.Orders;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 个人中心 · 里程积分与会员等级
 */
public class PointsServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		// 积分以库里的为准：session 里的 user 是登录时的快照，
		// 在别的标签页/设备支付过就会显示旧值（而且退款扣分后也必须刷新）
		User fresh = new com.air.dao.UserDao().findByUsername(user.getUsername());
		if (fresh != null) {
			user.setPoints(fresh.getPoints());
			session.setAttribute("user", user);
		}

		int points = user.getPoints();
		// 等级阈值统一放在 MemberLevel，后台用户列表用的是同一份规则
		String level = com.air.util.MemberLevel.level(points);
		String next = com.air.util.MemberLevel.nextLevel(points);
		int gap = com.air.util.MemberLevel.gap(points);

		List<Orders> orders = new OrderDao().listByUser(user.getId());
		// 积分的来源：已支付订单的票款合计（1 元 = 1 里程），页面上摊开给用户核对
		int paidCount = 0;
		double paidTotal = 0;
		for (Orders o : orders) {
			if ("已支付".equals(o.getStatus())) {
				paidCount++;
				paidTotal += o.getPrice();
			}
		}
		request.setAttribute("paidCount", paidCount);
		request.setAttribute("paidTotal", String.format("%.0f", paidTotal));
		request.setAttribute("orders", orders);
		request.setAttribute("level", level);
		request.setAttribute("nextLevel", next);
		request.setAttribute("gap", gap);
		request.getRequestDispatcher("/points.jsp").forward(request, response);
	}
}
