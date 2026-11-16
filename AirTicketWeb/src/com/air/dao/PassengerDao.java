package com.air.dao;

import com.air.model.Passenger;
import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 常用乘机人数据访问
 */
public class PassengerDao {

	public List<Passenger> listByUser(int userId) {
		List<Passenger> list = new ArrayList<>();
		String sql = "select * from passenger where userId=? order by id";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, userId);
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	public Passenger findById(int id, int userId) {
		Passenger p = null;
		String sql = "select * from passenger where id=? and userId=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, id);
			ps.setInt(2, userId);
			rs = ps.executeQuery();
			if (rs.next()) p = mapRow(rs);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return p;
	}

	/** 同账号下是否已有该证件号的乘机人 */
	public boolean existsIdCard(int userId, String idCard) {
		String sql = "select count(*) c from passenger where userId=? and idCard=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, userId);
			ps.setString(2, idCard);
			rs = ps.executeQuery();
			if (rs.next()) return rs.getInt("c") > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return false;
	}

	public boolean add(Passenger p) {
		String sql = "insert into passenger(userId,name,idCard,phone) values(?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, p.getUserId());
			ps.setString(2, p.getName());
			ps.setString(3, p.getIdCard());
			ps.setString(4, p.getPhone());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	public boolean delete(int id, int userId) {
		String sql = "delete from passenger where id=? and userId=?";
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

	private Passenger mapRow(ResultSet rs) throws SQLException {
		Passenger p = new Passenger();
		p.setId(rs.getInt("id"));
		p.setUserId(rs.getInt("userId"));
		p.setName(rs.getString("name"));
		p.setIdCard(rs.getString("idCard"));
		p.setPhone(rs.getString("phone"));
		return p;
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
