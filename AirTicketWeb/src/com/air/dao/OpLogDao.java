package com.air.dao;

import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

/**
 * 操作日志查询（写入在 OpLog 里，这边只管读）
 */
public class OpLogDao {

	private static final String BASE =
			"from op_log where 1=1";

	/** 条件拼接：动作 / 操作者类型 / 关键字（操作者或描述里包含） */
	private String where(String action, String actorType, String keyword, List<Object> params) {
		StringBuilder w = new StringBuilder();
		if (action != null && !action.isEmpty()) {
			w.append(" and action=?");
			params.add(action);
		}
		if (actorType != null && !actorType.isEmpty()) {
			w.append(" and actorType=?");
			params.add(actorType);
		}
		if (keyword != null && !keyword.trim().isEmpty()) {
			w.append(" and (actorName like ? or detail like ? or targetId like ?)");
			String like = "%" + keyword.trim() + "%";
			params.add(like);
			params.add(like);
			params.add(like);
		}
		return w.toString();
	}

	public int count(String action, String actorType, String keyword) {
		List<Object> params = new ArrayList<>();
		String sql = "select count(*) " + BASE + where(action, actorType, keyword, params);
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			bind(ps, params);
			rs = ps.executeQuery();
			if (rs.next()) return rs.getInt(1);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return 0;
	}

	/** 分页查询，按时间倒序 */
	public List<Map<String, Object>> page(String action, String actorType, String keyword,
										  int offset, int limit) {
		List<Object> params = new ArrayList<>();
		String sql = "select id,actorType,actorId,actorName,action,targetType,targetId,detail,ip,createTime "
				+ BASE + where(action, actorType, keyword, params)
				+ " order by id desc limit ? offset ?";
		List<Map<String, Object>> out = new ArrayList<>();
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			int i = bind(ps, params);
			ps.setInt(i++, limit);
			ps.setInt(i, offset);
			rs = ps.executeQuery();
			while (rs.next()) {
				Map<String, Object> m = new LinkedHashMap<>();
				m.put("id", rs.getLong("id"));
				m.put("actorType", rs.getString("actorType"));
				m.put("actorName", rs.getString("actorName"));
				m.put("action", rs.getString("action"));
				m.put("targetType", rs.getString("targetType"));
				m.put("targetId", rs.getString("targetId"));
				m.put("detail", rs.getString("detail"));
				m.put("ip", rs.getString("ip"));
				m.put("createTime", rs.getTimestamp("createTime"));
				out.add(m);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return out;
	}

	/** 每个动作各有多少条，用于筛选下拉框显示数量 */
	public Map<String, Integer> actionCounts() {
		Map<String, Integer> out = new LinkedHashMap<>();
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select action, count(*) c from op_log group by action order by c desc");
			rs = ps.executeQuery();
			while (rs.next()) out.put(rs.getString(1), rs.getInt(2));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return out;
	}

	public int totalCount() {
		return count(null, null, null);
	}

	private int bind(PreparedStatement ps, List<Object> params) throws SQLException {
		int i = 1;
		for (Object p : params) ps.setObject(i++, p);
		return i;
	}

	private void close(ResultSet rs, PreparedStatement ps, Connection con) {
		try {
			if (rs != null) rs.close();
		} catch (SQLException ignored) {
		}
		try {
			if (ps != null) ps.close();
		} catch (SQLException ignored) {
		}
		try {
			if (con != null) con.close();
		} catch (SQLException ignored) {
		}
	}
}
