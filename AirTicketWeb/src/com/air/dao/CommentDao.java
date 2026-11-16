package com.air.dao;

import com.air.model.Comment;
import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Timestamp;
import java.util.ArrayList;
import java.util.List;

/**
 * 航班评价数据访问
 */
public class CommentDao {

	/** 新增一条评价，sentiment 由情感分析给出：正面 / 负面 / 中性 */
	public boolean add(Comment c) {
		String sql = "insert into comment(userId,flightId,orderId,content,sentiment) values(?,?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, c.getUserId());
			ps.setInt(2, c.getFlightId());
			ps.setInt(3, c.getOrderId());
			ps.setString(4, c.getContent());
			ps.setString(5, c.getSentiment());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(ps, con);
		}
		return false;
	}

	/** 后台舆情报表：全部评价 + 用户名、航班号、航线 */
	public List<Comment> findAll() {
		return query("select c.*, u.username, f.flightNumber, f.startCity, f.endCity "
				+ "from comment c left join user u on u.id=c.userId "
				+ "left join flight f on f.flightId=c.flightId "
				+ "order by c.createTime desc, c.id desc", 0);
	}

	/** 某个用户自己的评价 */
	public List<Comment> findByUser(int userId) {
		return query("select c.*, u.username, f.flightNumber, f.startCity, f.endCity "
				+ "from comment c left join user u on u.id=c.userId "
				+ "left join flight f on f.flightId=c.flightId "
				+ "where c.userId=? order by c.createTime desc, c.id desc", userId);
	}

	private List<Comment> query(String sql, int userId) {
		List<Comment> list = new ArrayList<>();
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			if (userId > 0) ps.setInt(1, userId);
			rs = ps.executeQuery();
			while (rs.next()) {
				Comment c = new Comment();
				c.setId(rs.getInt("id"));
				c.setUserId(rs.getInt("userId"));
				c.setFlightId(rs.getInt("flightId"));
				c.setOrderId(rs.getInt("orderId"));
				c.setContent(rs.getString("content"));
				c.setSentiment(rs.getString("sentiment"));
				Timestamp ts = rs.getTimestamp("createTime");
				c.setCreateTime(ts == null ? "" : ts.toString().substring(0, 16));
				c.setUsername(rs.getString("username"));
				c.setFlightNumber(rs.getString("flightNumber"));
				c.setStartCity(rs.getString("startCity"));
				c.setEndCity(rs.getString("endCity"));
				list.add(c);
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			try {
				if (rs != null) rs.close();
				if (ps != null) ps.close();
				if (con != null) con.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
		return list;
	}

	private void close(PreparedStatement ps, Connection con) {
		try {
			if (ps != null) ps.close();
			if (con != null) con.close();
		} catch (SQLException e) {
			e.printStackTrace();
		}
	}
}
