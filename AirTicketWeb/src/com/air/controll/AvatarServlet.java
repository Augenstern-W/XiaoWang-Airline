package com.air.controll;

import com.air.dao.UserDao;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

/**
 * 头像保存：前端裁剪后用 canvas 导出 JPEG 的 base64，这里解码校验后存入 user.avatar
 */
public class AvatarServlet extends HttpServlet {

	/** 200x200 的 JPEG 一般只有十几 K，留足余量 */
	private static final int MAX_LENGTH = 300000;

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		// 这个地址只接收裁剪结果，直接在浏览器打开就回到账户页
		response.sendRedirect(request.getContextPath() + "/account");
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		String data = request.getParameter("avatarData");
		String msg;
		if (data == null || data.trim().isEmpty()) {
			msg = "没有拿到图片数据，请重新选择";
		} else {
			data = data.trim();
			int comma = data.indexOf(',');
			if (data.startsWith("data:") && comma > 0) {
				data = data.substring(comma + 1);
			}
			if (!data.matches("[A-Za-z0-9+/=]+") || data.length() > MAX_LENGTH) {
				msg = "图片格式不支持或体积过大";
			} else {
				UserDao dao = new UserDao();
				if (dao.updateAvatar(user.getId(), data)) {
					user.setAvatar(data);
					session.setAttribute("user", user);
					response.sendRedirect(request.getContextPath() + "/account?msg=" + encode("头像已更新"));
					return;
				}
				msg = "保存失败，请稍后重试";
			}
		}
		response.sendRedirect(request.getContextPath() + "/account?msg=" + encode(msg));
	}

	private String encode(String text) {
		try {
			return java.net.URLEncoder.encode(text, "UTF-8");
		} catch (Exception e) {
			return "";
		}
	}
}
