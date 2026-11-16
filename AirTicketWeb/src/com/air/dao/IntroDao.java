package com.air.dao;

import com.air.model.Intro;
import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 系统简介数据访问
 */
public class IntroDao {

	/** 全部简介，按时间倒序 */
	public List<Intro> listAll() {
		List<Intro> list = new ArrayList<>();
		String sql = "select * from intro order by id desc";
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

	/** 按标题关键字模糊搜索 */
	public List<Intro> search(String keyword) {
		List<Intro> list = new ArrayList<>();
		if (keyword == null || keyword.trim().isEmpty()) {
			return listAll();
		}
		String sql = "select * from intro where title like ? order by id desc";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, "%" + keyword.trim() + "%");
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	/** 按主键查询 */
	public Intro findById(int id) {
		Intro intro = null;
		String sql = "select * from intro where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, id);
			rs = ps.executeQuery();
			if (rs.next()) intro = mapRow(rs);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return intro;
	}

	/** 新增简介 */
	public boolean add(Intro intro) {
		String sql = "insert into intro(title,subtitle,img1,img2,img3) values(?,?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, intro.getTitle());
			ps.setString(2, intro.getSubtitle());
			ps.setString(3, intro.getImg1());
			ps.setString(4, intro.getImg2());
			ps.setString(5, intro.getImg3());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 更新简介（图片字段为空时保留原图） */
	public boolean update(Intro intro) {
		String sql = "update intro set title=?,subtitle=?,img1=?,img2=?,img3=? where id=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, intro.getTitle());
			ps.setString(2, intro.getSubtitle());
			ps.setString(3, intro.getImg1());
			ps.setString(4, intro.getImg2());
			ps.setString(5, intro.getImg3());
			ps.setInt(6, intro.getId());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 删除简介 */
	public boolean delete(int id) {
		String sql = "delete from intro where id=?";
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

	private Intro mapRow(ResultSet rs) throws SQLException {
		Intro intro = new Intro();
		intro.setId(rs.getInt("id"));
		intro.setTitle(rs.getString("title"));
		intro.setSubtitle(rs.getString("subtitle"));
		intro.setImg1(rs.getString("img1"));
		intro.setImg2(rs.getString("img2"));
		intro.setImg3(rs.getString("img3"));
		try {
			intro.setCreateTime(rs.getString("createTime"));
		} catch (SQLException ignored) {
		}
		return intro;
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
