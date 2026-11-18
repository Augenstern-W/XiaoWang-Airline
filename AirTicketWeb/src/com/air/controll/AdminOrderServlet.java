package com.air.controll;

import com.air.dao.OrderDao;
import com.air.model.Orders;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

/**
 * 后台订单管理
 */
@WebServlet("/admin/orders")
public class AdminOrderServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String orderNo = request.getParameter("orderNo");
		String orderDate = request.getParameter("orderDate");
		int lastId = 0;
		if (request.getParameter("lastId") != null && !request.getParameter("lastId").isEmpty()) {
			lastId = Integer.parseInt(request.getParameter("lastId"));
		}
		// 书签翻页只能往后翻，想支持「上一页」就得记住走过的书签：
		// trail 形如 "0,120"，表示依次用过 0、120 两个书签，当前页用的是 lastId
		List<Integer> trail = new ArrayList<Integer>();
		String trailParam = request.getParameter("trail");
		if (trailParam != null && !trailParam.trim().isEmpty()) {
			for (String s : trailParam.split(",")) {
				try {
					trail.add(Integer.parseInt(s.trim()));
				} catch (NumberFormatException ignore) {
				}
			}
		}
		boolean searching = (orderNo != null && !orderNo.trim().isEmpty())
				|| (orderDate != null && !orderDate.trim().isEmpty());
		OrderDao dao = new OrderDao();
		int pageSize = 20;
		List<Orders> orders = searching ? dao.search(orderNo, orderDate) : dao.pageDesc(lastId, pageSize);
		int nextId = 0;
		if (!searching && !orders.isEmpty()) {
			nextId = orders.get(orders.size() - 1).getOrderId();
		}

		// 上一页：退掉最后一个书签；首页：清空 trail 回 lastId=0
		int prevId = trail.isEmpty() ? -1 : trail.get(trail.size() - 1).intValue();
		StringBuilder prevTrail = new StringBuilder();
		for (int i = 0; i < trail.size() - 1; i++) {
			if (prevTrail.length() > 0) prevTrail.append(",");
			prevTrail.append(trail.get(i));
		}
		boolean hasMore = !searching && orders.size() == pageSize;
		StringBuilder nextTrail = new StringBuilder();
		for (Integer c : trail) {
			if (nextTrail.length() > 0) nextTrail.append(",");
			nextTrail.append(c);
		}
		if (nextTrail.length() > 0) nextTrail.append(",");
		nextTrail.append(lastId);

		request.setAttribute("orders", orders);
		// 退票汇总：手续费不能只在提示语里出现一次，后台要能对账
		double[] refund = dao.refundSummary();
		request.setAttribute("refundCount", (long) refund[0]);
		request.setAttribute("refundFeeTotal", String.format("%.0f", refund[1]));
		request.setAttribute("refundAmountTotal", String.format("%.0f", refund[2]));
		request.setAttribute("refundLegacy", (long) refund[3]);
		request.setAttribute("orderNo", orderNo);
		request.setAttribute("orderDate", orderDate);
		request.setAttribute("lastId", lastId);
		request.setAttribute("nextId", nextId);
		request.setAttribute("hasMore", hasMore);
		request.setAttribute("pageNo", trail.size() + 1);
		request.setAttribute("prevId", prevId);
		request.setAttribute("prevTrail", prevTrail.toString());
		request.setAttribute("nextTrail", hasMore ? nextTrail.toString() : "");
		request.getRequestDispatcher("/admin/orders.jsp").forward(request, response);
	}
}
