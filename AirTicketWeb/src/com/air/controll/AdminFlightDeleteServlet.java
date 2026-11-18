package com.air.controll;

import com.air.dao.FlightDao;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台删除航班
 */
@WebServlet("/admin/flightDelete")
public class AdminFlightDeleteServlet extends HttpServlet {

	/** 删除类操作只接受 POST（配合 CSRF 令牌），GET 一律拒绝 */
	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
		response.sendError(HttpServletResponse.SC_METHOD_NOT_ALLOWED, "删除操作请通过页面按钮提交（POST）");
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
		String idStr = request.getParameter("flightId");
		if (idStr == null || !idStr.trim().matches("\\d+")) {
			response.sendRedirect(request.getContextPath() + "/admin/flights");
			return;
		}
		int fid = Integer.parseInt(idStr.trim());
		new FlightDao().delete(fid);
		com.air.util.OpLog.admin(request, "delete_flight", "flight", fid, "删除航班 id=" + fid);
		response.sendRedirect(request.getContextPath() + "/admin/flights");
	}
}
