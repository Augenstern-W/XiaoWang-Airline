package com.air.util;

import javax.servlet.http.HttpServletRequest;
import java.sql.Connection;
import java.sql.PreparedStatement;

/**
 * 操作日志：把"谁、什么时候、对什么、做了什么"落库。
 *
 * 记录原则：只记会改变数据或涉及权限的动作（删除、授权、退票、取消），
 * 不做全量访问日志——那种日志量太大，查问题时反而找不到重点。
 *
 * 日志失败绝不影响业务：整个记录过程吞掉异常，只打一行控制台。
 */
public class OpLog {

	/** 动作码 → 中文名，页面和查询都用这一份 */
	public static final String[][] ACTIONS = {
			{"delete_user", "删除用户"},
			{"grant_admin", "授予管理员"},
			{"revoke_admin", "收回管理员"},
			{"delete_order", "删除订单"},
			{"delete_flight", "删除航班"},
			{"add_flight", "新增航班"},
			{"update_flight", "修改航班"},
			{"refund", "退票"},
			{"cancel_order", "取消订单"},
			{"change_password", "修改密码"},
			{"admin_login", "后台登录"},
			{"waitlist_promote", "候补自动转正"},
			{"release_expired", "超时订单释放"},
			{"release_expired_manual", "手动清理超时订单"},
	};

	public static String actionName(String code) {
		for (String[] a : ACTIONS) {
			if (a[0].equals(code)) return a[1];
		}
		return code;
	}

	/** 后台操作（从 session 里的 admin 取操作者） */
	public static void admin(HttpServletRequest request, String action, String targetType,
							 Object targetId, String detail) {
		Object admin = request.getSession().getAttribute("admin");
		Integer id = null;
		String name = "";
		if (admin instanceof com.air.model.Admin) {
			com.air.model.Admin a = (com.air.model.Admin) admin;
			id = a.getId();
			name = a.getUsername();
		}
		write("admin", id, name, action, targetType, targetId, detail, ip(request));
	}

	/** 前台操作（从 session 里的 user 取操作者） */
	public static void user(HttpServletRequest request, String action, String targetType,
							Object targetId, String detail) {
		Object user = request.getSession().getAttribute("user");
		Integer id = null;
		String name = "";
		if (user instanceof com.air.model.User) {
			com.air.model.User u = (com.air.model.User) user;
			id = u.getId();
			name = u.getUsername();
		}
		write("user", id, name, action, targetType, targetId, detail, ip(request));
	}

	/** 显式指定操作者（登录成功但 session 还没放进去的时候用） */
	public static void write(String actorType, Integer actorId, String actorName, String action,
							 String targetType, Object targetId, String detail, String ip) {
		String idText = targetId == null ? null : String.valueOf(targetId);
		Connection con = null;
		PreparedStatement ps = null;
		try {
			con = DbConn.getConn();
			ps = con.prepareStatement(
					"insert into op_log(actorType,actorId,actorName,action,targetType,targetId,detail,ip) "
							+ "values(?,?,?,?,?,?,?,?)");
			ps.setString(1, actorType);
			if (actorId == null) ps.setNull(2, java.sql.Types.INTEGER);
			else ps.setInt(2, actorId);
			ps.setString(3, actorName);
			ps.setString(4, action);
			ps.setString(5, targetType);
			ps.setString(6, idText);
			ps.setString(7, detail != null && detail.length() > 500 ? detail.substring(0, 500) : detail);
			ps.setString(8, ip);
			ps.executeUpdate();
		} catch (Exception e) {
			// 日志写失败不能影响业务
			System.err.println("[oplog] 写入失败：" + e.getMessage());
		} finally {
			try {
				if (ps != null) ps.close();
			} catch (Exception ignored) {
			}
			try {
				if (con != null) con.close();
			} catch (Exception ignored) {
			}
		}
	}

	private static String ip(HttpServletRequest request) {
		String ip = request.getHeader("X-Forwarded-For");
		if (ip != null && !ip.isEmpty() && !"unknown".equalsIgnoreCase(ip)) {
			int comma = ip.indexOf(',');
			return (comma > 0 ? ip.substring(0, comma) : ip).trim();
		}
		return request.getRemoteAddr();
	}
}
