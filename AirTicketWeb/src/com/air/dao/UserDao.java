package com.air.dao;

import com.air.model.User;
import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 乘客数据访问
 */
public class UserDao {

	/** 按账号查用户，密码由调用方比对（库里通常是 MD5 摘要） */
	public User findByUsername(String username) {
		User user = null;
		String sql = "select * from user where username=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, username);
			rs = ps.executeQuery();
			if (rs.next()) {
				user = mapRow(rs);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return user;
	}

	/** 账号是否已存在 */
	public boolean exists(String username) {
		String sql = "select count(*) c from user where username=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, username);
			rs = ps.executeQuery();
			if (rs.next()) return rs.getInt("c") > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return false;
	}

	/** 注册新增用户 */
	public boolean addUser(User user) {
		String sql = "insert into user(username,password,realName,idCard,phone) values(?,?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, user.getUsername());
			ps.setString(2, user.getPassword());
			ps.setString(3, user.getRealName());
			ps.setString(4, user.getIdCard());
			ps.setString(5, user.getPhone());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 后台用户列表 */
	public List<User> findAll() {
		List<User> list = new ArrayList<>();
		String sql = "select * from user order by id";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	/**
	 * 后台用户搜索：用户名 / 真实姓名 / 证件号 / 手机号 模糊匹配，纯数字时再额外按 ID 精确匹配。
	 * 原来只支持“ID 精确 + 证件号精确”，搜用户名什么都搜不到。
	 */
	public List<User> search(String keyword) {
		List<User> list = new ArrayList<>();
		List<Object> params = new ArrayList<>();
		String where = buildWhere(keyword, params);
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select * from user where 1=1" + where + " order by id");
			int idx = 1;
			for (Object p : params) ps.setObject(idx++, p);
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	/** 分页版搜索（后台用户列表用），配合 countSearch 算总页数 */
	public List<User> searchPaged(String keyword, int offset, int limit) {
		List<User> list = new ArrayList<>();
		List<Object> params = new ArrayList<>();
		String where = buildWhere(keyword, params);
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select * from user where 1=1" + where
					+ " order by id limit ? offset ?");
			int idx = 1;
			for (Object p : params) ps.setObject(idx++, p);
			ps.setInt(idx++, limit);
			ps.setInt(idx, offset);
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	public int countSearch(String keyword) {
		List<Object> params = new ArrayList<>();
		String where = buildWhere(keyword, params);
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select count(*) from user where 1=1" + where);
			int idx = 1;
			for (Object p : params) ps.setObject(idx++, p);
			rs = ps.executeQuery();
			if (rs.next()) return rs.getInt(1);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return 0;
	}

	/**
	 * 会员分布统计：按同样的筛选条件统计金卡/银卡/普通人数与积分合计。
	 * 必须用全量统计，不能只统计当前页——否则翻页时汇总数字会跳。
	 */
	public int[] statsSearch(String keyword) {
		List<Object> params = new ArrayList<>();
		String where = buildWhere(keyword, params);
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select "
					+ "sum(case when points>=5000 then 1 else 0 end), "
					+ "sum(case when points>=1000 and points<5000 then 1 else 0 end), "
					+ "sum(case when points<1000 then 1 else 0 end), "
					+ "coalesce(sum(points),0) from user where 1=1" + where);
			int idx = 1;
			for (Object p : params) ps.setObject(idx++, p);
			rs = ps.executeQuery();
			if (rs.next()) {
				return new int[]{rs.getInt(1), rs.getInt(2), rs.getInt(3), rs.getInt(4)};
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return new int[]{0, 0, 0, 0};
	}

	/** 拼搜索条件（search / searchPaged / countSearch / statsSearch 共用，避免四处写串） */
	private String buildWhere(String keyword, List<Object> params) {
		if (keyword == null || keyword.trim().isEmpty()) return "";
		String kw = keyword.trim();
		String like = "%" + kw + "%";
		StringBuilder w = new StringBuilder(
				" and (username like ? or realName like ? or idCard like ? or phone like ?");
		params.add(like);
		params.add(like);
		params.add(like);
		params.add(like);
		// 只有“短数字”才可能是用户 ID；18 位证件号、11 位手机号也全是数字，
		// 直接 parseInt 会抛 NumberFormatException（搜索框填证件号就 500）
		if (kw.matches("\\d{1,9}")) {
			w.append(" or id=?");
			params.add(Integer.parseInt(kw));
		}
		w.append(")");
		return w.toString();
	}

	/**
	 * 删除用户及其全部业务数据（同一事务）：
	 * 先把该用户「已支付 / 待支付」订单占用的座位还回航班，再删订单、常用乘机人、服务单、评价，最后删账号。
	 * 返回 null 表示成功；否则返回原因码：notfound / admin / error。
	 * 注意：登录后台的是 admin 表的人，和 user 表的 id 不是同一套编号，
	 * 所以这里不做“不能删自己”的判断（那样会把 id 恰好相同的普通用户误判掉），
	 * 管理权限完全由 isAdmin 标记来保护。
	 */
	public String deleteUserCascade(int userId) {
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			con.setAutoCommit(false);
			ps = con.prepareStatement("select isAdmin from user where id=?");
			ps.setInt(1, userId);
			rs = ps.executeQuery();
			if (!rs.next()) {
				con.rollback();
				return "notfound";
			}
			int isAdmin = rs.getInt(1);
			rs.close();
			ps.close();
			if (isAdmin == 1) {          // 管理员账号要先撤销权限，避免误删后台账号
				con.rollback();
				return "admin";
			}
			// 1) 还座位
			ps = con.prepareStatement(
					"update flight f join (select flightId, grade, count(*) c from orders "
							+ "where userId=? and status in ('已支付','待支付') group by flightId, grade) x "
							+ "on x.flightId=f.flightId "
							+ "set f.highSeat=f.highSeat+if(x.grade='头等舱',x.c,0), "
							+ "f.midSeat=f.midSeat+if(x.grade='商务舱',x.c,0), "
							+ "f.lowSeat=f.lowSeat+if(x.grade='经济舱',x.c,0)");
			ps.setInt(1, userId);
			ps.executeUpdate();
			ps.close();
			// 2) 删业务数据
			String[] del = {"delete from orders where userId=?",
					"delete from service_order where userId=?",
					"delete from passenger where userId=?",
					"delete from comment where userId=?"};
			for (String sql : del) {
				ps = con.prepareStatement(sql);
				ps.setInt(1, userId);
				ps.executeUpdate();
				ps.close();
			}
			// 3) 删账号
			ps = con.prepareStatement("delete from user where id=?");
			ps.setInt(1, userId);
			int rows = ps.executeUpdate();
			ps.close();
			if (rows != 1) {
				con.rollback();
				return "notfound";
			}
			con.commit();
			FlightDao.clearCache();
			return null;
		} catch (SQLException e) {
			e.printStackTrace();
			try {
				con.rollback();
			} catch (SQLException ignored) {
			}
			return "error";
		} finally {
			close(rs, ps, con);
		}
	}

	private List<User> queryUsers(String sql, String param, boolean numeric) {
		List<User> list = new ArrayList<>();
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			if (numeric) {
				ps.setInt(1, Integer.parseInt(param));
			} else {
				ps.setString(1, param);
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

	/** 设置 / 收回管理员权限，flag: 1 授予，0 收回 */
	public boolean setAdmin(int userId, int flag) {
		String sql = "update user set isAdmin=? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, flag);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 更新个人资料（不改密码与权限） */
	public boolean updateProfile(User user) {
		String sql = "update user set username=?,realName=?,idCard=?,phone=?,email=? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, user.getUsername());
			ps.setString(2, user.getRealName());
			ps.setString(3, user.getIdCard());
			ps.setString(4, user.getPhone());
			ps.setString(5, user.getEmail());
			ps.setInt(6, user.getId());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 修改密码 */
	public boolean updatePassword(int userId, String password) {
		String sql = "update user set password=? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, password);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 里程积分累加 */
	public boolean addPoints(int userId, int delta) {
		String sql = "update user set points=points+? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, delta);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 更新头像（base64，传 null 表示恢复默认） */
	public boolean updateAvatar(int userId, String avatar) {
		String sql = "update user set avatar=? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, avatar);
			ps.setInt(2, userId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	private User mapRow(ResultSet rs) throws SQLException {
		User user = new User();
		user.setId(rs.getInt("id"));
		user.setUsername(rs.getString("username"));
		user.setPassword(rs.getString("password"));
		user.setRealName(rs.getString("realName"));
		user.setIdCard(rs.getString("idCard"));
		user.setPhone(rs.getString("phone"));
		try {
			user.setIsAdmin(rs.getInt("isAdmin"));
		} catch (SQLException ignored) {
			user.setIsAdmin(0);
		}
		try {
			user.setEmail(rs.getString("email"));
		} catch (SQLException ignored) {
		}
		try {
			user.setPoints(rs.getInt("points"));
		} catch (SQLException ignored) {
		}
		try {
			user.setAvatar(rs.getString("avatar"));
		} catch (SQLException ignored) {
		}
		return user;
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
