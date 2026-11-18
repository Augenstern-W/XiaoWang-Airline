package com.air.controll;

import com.air.dao.FlightDao;
import com.air.dao.OrderDao;
import com.air.model.Flight;
import com.air.model.Orders;
import com.air.model.User;
import com.air.util.RefundRule;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.text.SimpleDateFormat;
import java.util.Date;

/**
 * 乘客退票：按离起飞的剩余时间套阶梯手续费
 */
@WebServlet("/refund")
public class RefundServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		String ctx = request.getContextPath();
		String idStr = request.getParameter("orderId");
		if (idStr == null || !idStr.trim().matches("\\d+")) {
			response.sendRedirect(ctx + "/myorders");   // 没有订单号 / 参数非法，别抛 500
			return;
		}
		int orderId = Integer.parseInt(idStr.trim());
		OrderDao dao = new OrderDao();
		Orders order = dao.findById(orderId);
		if (order == null || order.getUserId() != user.getId()) {
			response.sendRedirect(ctx + "/myorders?msg=nopower");
			return;
		}
		Flight flight = new FlightDao().findById(order.getFlightId());
		Date depart = parse(flight == null ? null : flight.getStartTime());
		double rate = RefundRule.feeRate(depart, new Date());
		if (rate >= 1.0) {
			response.sendRedirect(ctx + "/myorders?msg=closed");
			return;
		}
		boolean wasPaid = "已支付".equals(order.getStatus());
		int rows = dao.refund(orderId, rate);
		if (rows != 1) {
			response.sendRedirect(ctx + "/myorders?msg=fail");
			return;
		}
		// 退票成功才记日志（之前误埋在失败分支，成功了反而查不到）
		com.air.util.OpLog.user(request, "refund", "order", orderId,
				"退票订单 #" + orderId + "，票价 ¥" + order.getPrice()
						+ "，手续费率 " + Math.round(rate * 100) + "%");
		// 退票要把当初送的里程扣回去：否则「买票 → 支付拿积分 → 退票」能白刷积分升级
		if (wasPaid) {
			User fresh = new com.air.dao.UserDao().findByUsername(user.getUsername());
			int cur = fresh == null ? 0 : fresh.getPoints();
			int deduct = Math.min(cur, (int) Math.round(order.getPrice()));
			if (deduct > 0) {
				new com.air.dao.UserDao().addPoints(user.getId(), -deduct);
				user.setPoints(cur - deduct);
			}
		}
		double back = order.getPrice() * (1 - rate);
		response.sendRedirect(ctx + "/myorders?msg=refunded&rate=" + Math.round(rate * 100)
				+ "&back=" + String.format("%.0f", back));
	}

	private Date parse(String s) {
		if (s == null || s.length() < 16) return null;
		try {
			return new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(s.substring(0, 19));
		} catch (Exception e) {
			return null;
		}
	}

	/** 退票属于改状态操作，只接受 POST（配合 CSRF 令牌）；GET 直接拒绝，避免被链接触发 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "退票 请通过页面按钮提交（POST）");
	}
}
