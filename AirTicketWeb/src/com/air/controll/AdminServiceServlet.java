package com.air.controll;

import com.air.dao.ServiceOrderDao;
import com.air.model.ServiceOrder;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

/**
 * 后台服务受理：行李损坏及丢失申报 / 选座 / 出行服务订单
 * 支持按类型筛选，并可把受理状态往前推（已受理 → 处理中 → 已完结）
 */
public class AdminServiceServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		String type = request.getParameter("type");
		String action = request.getParameter("action");
		String idStr = request.getParameter("id");
		ServiceOrderDao dao = new ServiceOrderDao();

		// 受理动作：accept=处理中，finish=已完结，reopen=退回已受理，del=删除
		if (action != null && idStr != null && !idStr.trim().isEmpty()) {
			int id = 0;
			try {
				id = Integer.parseInt(idStr.trim());
			} catch (NumberFormatException ignored) {
			}
			if (id > 0) {
				if ("del".equals(action)) {
					dao.delete(id);
				} else {
					String status = "finish".equals(action) ? "已完结"
							: ("accept".equals(action) ? "处理中" : "已受理");
					dao.updateStatus(id, status);
				}
			}
			String back = request.getContextPath() + "/admin/services";
			if (type != null && !type.trim().isEmpty()) {
				back += "?type=" + type.trim();
			}
			response.sendRedirect(back);
			return;
		}

		List<ServiceOrder> services = dao.listAll(type);
		for (ServiceOrder so : services) {
			so.setCabin(cabinOf(so));
		}
		request.setAttribute("services", services);
		request.setAttribute("type", type);
		request.setAttribute("totalAll", dao.countByType(null));
		request.setAttribute("totalBaggage", dao.countByType("baggage"));
		request.setAttribute("totalSeat", dao.countByType("seat"));
		request.setAttribute("totalTravel", dao.countByType("travel"));
		request.setAttribute("totalLounge", dao.countByType("lounge"));
		request.getRequestDispatcher("/admin/services.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		doGet(request, response);
	}

	/**
	 * 选座单的舱位：优先看备注里写的舱位（头等舱 / 商务舱 / 经济舱），其次按座位排号估算
	 */
	private String cabinOf(ServiceOrder so) {
		if (!"seat".equals(so.getType())) {
			return "—";
		}
		String detail = so.getDetail() == null ? "" : so.getDetail();
		if (detail.contains("头等")) {
			return "头等舱";
		}
		if (detail.contains("商务")) {
			return "商务舱";
		}
		if (detail.contains("经济")) {
			return "经济舱";
		}
		java.util.regex.Matcher m = java.util.regex.Pattern.compile("(\\d+)").matcher(detail);
		if (m.find()) {
			try {
				int row = Integer.parseInt(m.group(1));
				return row <= 2 ? "商务舱" : "经济舱";
			} catch (NumberFormatException ignored) {
			}
		}
		return "—";
	}
}
