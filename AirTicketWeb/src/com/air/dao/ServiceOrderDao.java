package com.air.dao;

import com.air.model.ServiceOrder;
import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.Date;
import java.util.List;

/**
 * 服务订单数据访问（选座 / 出行服务）
 */
public class ServiceOrderDao {

	/** 当前乘客的全部服务订单 */
	public List<ServiceOrder> listByUser(int userId) {
		return listByUserAndType(userId, null);
	}

	/** 按类型查询当前乘客的服务订单 */
	public List<ServiceOrder> listByUserAndType(int userId, String type) {
		List<ServiceOrder> list = new ArrayList<>();
		String sql = "select * from service_order where userId=?";
		if (type != null && !type.trim().isEmpty()) {
			sql += " and type=?";
		}
		sql += " order by id desc";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, userId);
			if (type != null && !type.trim().isEmpty()) {
				ps.setString(2, type);
			}
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	/** 新增服务订单 */
	public boolean add(ServiceOrder so) {
		if (so.getOrderNo() == null) {
			so.setOrderNo("SR" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()));
		}
		if (so.getOrderDate() == null) {
			so.setOrderDate(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()));
		}
		if (so.getStatus() == null) {
			so.setStatus("已受理");
		}
		String sql = "insert into service_order(orderNo,userId,type,title,detail,flightNo,contactPhone,orderDate,status)" +
				" values(?,?,?,?,?,?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, so.getOrderNo());
			ps.setInt(2, so.getUserId());
			ps.setString(3, so.getType());
			ps.setString(4, so.getTitle());
			ps.setString(5, so.getDetail());
			ps.setString(6, so.getFlightNo());
			ps.setString(7, so.getContactPhone());
			ps.setString(8, so.getOrderDate());
			ps.setString(9, so.getStatus());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 将当前乘客的待支付服务订单标记为已支付 */
	public boolean markPaidByUser(int userId) {
		String sql = "update service_order set status='已支付' where userId=? and status<>'已支付'";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, userId);
			return ps.executeUpdate() >= 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 取消服务订单（后台管理用，不校验归属） */
	public boolean delete(int id) {
		String sql = "delete from service_order where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, id);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 乘客取消自己的服务订单：带上 userId 条件，防止改个 id 就删别人的单 */
	public boolean deleteOwned(int id, int userId) {
		String sql = "delete from service_order where id=? and userId=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, id);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 后台：列出全部服务订单（可只取某一类），联表带出提交人账号 */
	public List<ServiceOrder> listAll(String type) {
		List<ServiceOrder> list = new ArrayList<>();
		StringBuilder sql = new StringBuilder(
				"select s.*, u.username from service_order s"
						+ " left join `user` u on u.id = s.userId where 1=1");
		boolean hasType = type != null && !type.trim().isEmpty();
		if (hasType) {
			sql.append(" and s.type=?");
		}
		sql.append(" order by s.id desc");
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql.toString());
			if (hasType) {
				ps.setString(1, type.trim());
			}
			rs = ps.executeQuery();
			while (rs.next()) {
				ServiceOrder so = mapRow(rs);
				so.setUsername(rs.getString("username"));
				list.add(so);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	/** 后台：更新受理状态（已受理 → 处理中 → 已完结） */
	public boolean updateStatus(int id, String status) {
		String sql = "update service_order set status=? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, status);
			ps.setInt(2, id);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 后台：按类型统计条数，type 为空则统计全部 */
	public int countByType(String type) {
		String sql = "select count(*) from service_order";
		boolean hasType = type != null && !type.trim().isEmpty();
		if (hasType) {
			sql += " where type=?";
		}
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			if (hasType) {
				ps.setString(1, type.trim());
			}
			rs = ps.executeQuery();
			if (rs.next()) {
				return rs.getInt(1);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return 0;
	}

	private ServiceOrder mapRow(ResultSet rs) throws SQLException {
		ServiceOrder so = new ServiceOrder();
		so.setId(rs.getInt("id"));
		so.setOrderNo(rs.getString("orderNo"));
		so.setUserId(rs.getInt("userId"));
		so.setType(rs.getString("type"));
		so.setTitle(rs.getString("title"));
		so.setDetail(rs.getString("detail"));
		so.setFlightNo(rs.getString("flightNo"));
		so.setContactPhone(rs.getString("contactPhone"));
		so.setOrderDate(rs.getString("orderDate"));
		so.setStatus(rs.getString("status"));
		so.setPrice(computePrice(so));
		return so;
	}

	/** 按服务类型与名称计算应付金额：优选座 30，接送机 80，行李托运按逾重费用，其余帮扶服务免费 */
	private double computePrice(ServiceOrder so) {
		if (so == null) return 0;
		String title = so.getTitle() == null ? "" : so.getTitle();
		String detail = so.getDetail() == null ? "" : so.getDetail();
		if ("travel".equals(so.getType()) && title.contains("接送")) return 80;
		if ("seat".equals(so.getType()) && (detail.contains("30") || title.contains("30"))) return 30;
		if (title.contains("行李托运")) {
			java.util.regex.Matcher m = java.util.regex.Pattern.compile("费用¥(\\d+)").matcher(detail);
			if (m.find()) {
				try { return Double.parseDouble(m.group(1)); } catch (NumberFormatException ignored) { }
			}
		}
		return 0;
	}

	private void close(ResultSet rs, PreparedStatement ps, Connection con) {
		try {
			if (rs != null) rs.close();
			if (ps != null) ps.close();
			if (con != null) con.close();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}
}
