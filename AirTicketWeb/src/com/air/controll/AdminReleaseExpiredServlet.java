package com.air.controll;

import com.air.dao.OrderDao;
import com.air.util.OpLog;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 后台手动触发「超时未支付订单释放」。
 * 定时任务本身每 5 分钟跑一次，这个按钮是为了演示和应急：
 * 不想到点等、或者刚改完阈值想立刻看效果时用。
 */
@WebServlet("/admin/releaseExpired")
public class AdminReleaseExpiredServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "请通过页面按钮提交（POST）");
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		String ctx = request.getContextPath();
		if (session.getAttribute("admin") == null) {
			response.sendRedirect(ctx + "/login.jsp");
			return;
		}
		// 阈值优先取页面传的，其次取 JVM 参数，最后默认 30 分钟
		int minutes = Integer.getInteger("order.timeout.minutes", 30);
		String m = request.getParameter("minutes");
		if (m != null && m.trim().matches("\\d{1,4}")) {
			minutes = Integer.parseInt(m.trim());
		}
		int released = new OrderDao().releaseExpired(minutes);
		OpLog.admin(request, "release_expired_manual", "order", null,
				"手动清理超时未支付订单：阈值 " + minutes + " 分钟，释放 " + released + " 单");
		response.sendRedirect(ctx + "/admin/orders?msg=released&n=" + released + "&min=" + minutes);
	}
}
