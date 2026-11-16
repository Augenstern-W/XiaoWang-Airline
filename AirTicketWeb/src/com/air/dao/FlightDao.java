package com.air.dao;

import com.air.model.Flight;
import com.air.model.TransferRoute;
import com.air.model.TripOption;
import com.air.util.DbConn;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

/**
 * 航班数据访问
 */
public class FlightDao {

	/** 显式列清单，代替 select *，减少返回列数带来的网络传输和内存开销 */
	private static final String COLS = "flightId,flightNumber,startCity,endCity,startAir,endAir," +
			"startTime,endTime,highPrice,highSeat,midPrice,midSeat,lowPrice,lowSeat,delay";

	/** 首页航班列表缓存：30 秒内重复访问直接走内存，避免每次都扫库 */
	private static volatile List<Flight> cacheAll = null;
	private static volatile long cacheTime = 0;
	private static final long CACHE_MILLIS = 30000;

	public static void clearCache() {
		cacheAll = null;
		cacheTime = 0;
	}

	/** 全部航班 */
	public List<Flight> listAll() {
		List<Flight> cached = cacheAll;
		if (cached != null && System.currentTimeMillis() - cacheTime < CACHE_MILLIS) {
			return cached;
		}
		List<Flight> list = new ArrayList<>();
		String sql = "select " + COLS + " from flight order by startTime";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			rs = ps.executeQuery();
			while (rs.next()) list.add(mapRow(rs));
			cacheAll = list;
			cacheTime = System.currentTimeMillis();
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return list;
	}

	/**
	 * 后台航班检索（条件都可为空）：航班号模糊、出发/到达城市模糊、出发日期（精确到天）。
	 * offset/limit 用于分页。为避免 SQL 拼字符串注入，条件全部走占位符。
	 */
	public List<Flight> searchPaged(String flightNo, String startCity, String endCity, String date,
									int offset, int limit) {
		List<Object> params = new ArrayList<Object>();
		String where = buildWhere(flightNo, startCity, endCity, date, params);
		List<Flight> list = new ArrayList<Flight>();
		String sql = "select " + COLS + " from flight where 1=1" + where
				+ " order by startTime asc, flightId asc limit ? offset ?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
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

	/** 与 searchPaged 配套的总数统计 */
	public int countSearch(String flightNo, String startCity, String endCity, String date) {
		List<Object> params = new ArrayList<Object>();
		String where = buildWhere(flightNo, startCity, endCity, date, params);
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select count(*) from flight where 1=1" + where);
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

	private String buildWhere(String flightNo, String startCity, String endCity, String date,
							  List<Object> params) {
		StringBuilder w = new StringBuilder();
		if (flightNo != null && !flightNo.trim().isEmpty()) {
			w.append(" and flightNumber like ?");
			params.add("%" + flightNo.trim().toUpperCase() + "%");
		}
		if (startCity != null && !startCity.trim().isEmpty()) {
			w.append(" and startCity like ?");
			params.add("%" + startCity.trim() + "%");
		}
		if (endCity != null && !endCity.trim().isEmpty()) {
			w.append(" and endCity like ?");
			params.add("%" + endCity.trim() + "%");
		}
		if (date != null && !date.trim().isEmpty()) {
			w.append(" and date(startTime) = ?");
			params.add(date.trim());
		}
		return w.toString();
	}

	/**
	 * 按出发城市 / 到达城市查询（条件可为空）
	 * 先用等值匹配走联合索引，查不到再退回模糊匹配，兼顾速度与容错
	 */
	public List<Flight> search(String startCity, String endCity) {
		List<Flight> list = queryByCity(startCity, endCity, true);
		if (list.isEmpty()) {
			list = queryByCity(startCity, endCity, false);
		}
		return list;
	}

	private List<Flight> queryByCity(String startCity, String endCity, boolean exact) {
		List<Flight> list = new ArrayList<>();
		boolean hasStart = startCity != null && !startCity.trim().isEmpty();
		boolean hasEnd = endCity != null && !endCity.trim().isEmpty();
		if (!hasStart && !hasEnd) {
			return listAll();
		}
		StringBuilder sql = new StringBuilder("select " + COLS + " from flight where 1=1");
		List<String> args = new ArrayList<>();
		if (hasStart) {
			sql.append(exact ? " and startCity=?" : " and startCity like ?");
			args.add(exact ? startCity.trim() : "%" + startCity.trim() + "%");
		}
		if (hasEnd) {
			sql.append(exact ? " and endCity=?" : " and endCity like ?");
			args.add(exact ? endCity.trim() : "%" + endCity.trim() + "%");
		}
		sql.append(" order by startTime limit 200");
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql.toString());
			for (int i = 0; i < args.size(); i++) ps.setString(i + 1, args.get(i));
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
	public Flight findById(int flightId) {
		Flight flight = null;
		String sql = "select " + COLS + " from flight where flightId=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, flightId);
			rs = ps.executeQuery();
			if (rs.next()) flight = mapRow(rs);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return flight;
	}

	/** 新增航班 */
	public boolean add(Flight f) {
		String sql = "insert into flight(flightNumber,startCity,endCity,startAir,endAir,startTime,endTime," +
				"highPrice,highSeat,midPrice,midSeat,lowPrice,lowSeat,delay) values(?,?,?,?,?,?,?,?,?,?,?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, f.getFlightNumber());
			ps.setString(2, f.getStartCity());
			ps.setString(3, f.getEndCity());
			ps.setString(4, f.getStartAir());
			ps.setString(5, f.getEndAir());
			ps.setString(6, f.getStartTime());
			ps.setString(7, f.getEndTime());
			ps.setDouble(8, f.getHighPrice());
			ps.setInt(9, f.getHighSeat());
			ps.setDouble(10, f.getMidPrice());
			ps.setInt(11, f.getMidSeat());
			ps.setDouble(12, f.getLowPrice());
			ps.setInt(13, f.getLowSeat());
			ps.setString(14, f.getDelay());
			boolean ok = ps.executeUpdate() > 0;
			clearCache();
			return ok;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 更新航班信息 */
	public boolean update(Flight f) {
		String sql = "update flight set flightNumber=?,startCity=?,endCity=?,startAir=?,endAir=?," +
				"startTime=?,endTime=?,highPrice=?,highSeat=?,midPrice=?,midSeat=?," +
				"lowPrice=?,lowSeat=?,delay=? where flightId=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, f.getFlightNumber());
			ps.setString(2, f.getStartCity());
			ps.setString(3, f.getEndCity());
			ps.setString(4, f.getStartAir());
			ps.setString(5, f.getEndAir());
			ps.setString(6, f.getStartTime());
			ps.setString(7, f.getEndTime());
			ps.setDouble(8, f.getHighPrice());
			ps.setInt(9, f.getHighSeat());
			ps.setDouble(10, f.getMidPrice());
			ps.setInt(11, f.getMidSeat());
			ps.setDouble(12, f.getLowPrice());
			ps.setInt(13, f.getLowSeat());
			ps.setString(14, f.getDelay());
			ps.setInt(15, f.getFlightId());
			boolean ok = ps.executeUpdate() > 0;
			clearCache();
			return ok;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 删除航班 */
	public boolean delete(int flightId) {
		String sql = "delete from flight where flightId=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, flightId);
			boolean ok = ps.executeUpdate() > 0;
			clearCache();
			return ok;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/** 舱位对应的余票字段 */
	public String seatColumn(String grade) {
		if ("头等舱".equals(grade)) return "highSeat";
		if ("商务舱".equals(grade)) return "midSeat";
		return "lowSeat";
	}

	/** 舱位对应的票价字段 */
	public String priceColumn(String grade) {
		if ("头等舱".equals(grade)) return "highPrice";
		if ("商务舱".equals(grade)) return "midPrice";
		return "lowPrice";
	}

	/**
	 * 订票后扣减对应舱位座位
	 * 采用条件更新（update ... where 余票>0），由数据库行锁保证同一舱位串行扣减，
	 * 影响行数为 0 说明已被别人买走，避免“先查后改”造成的超卖
	 */
	public boolean reduceSeat(int flightId, String grade) {
		String col = seatColumn(grade);
		String sql = "update flight set " + col + "=" + col + "-1 where flightId=? and " + col + ">0";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, flightId);
			boolean ok = ps.executeUpdate() > 0;
			clearCache();
			return ok;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/**
	 * 超售处理：该航班该舱位已满时，给出可改签的同航线航班
	 * 硬条件：同航线、同一舱位还有余票
	 * 排序：按“起飞时间接近度 + 票价接近度 + 准点率”加权打分，分高者优先
	 */
	public List<Flight> recommendAlternative(Flight sold, String grade, int limit) {
		String col = seatColumn(grade);
		String sql = "select " + COLS + " from flight where startCity=? and endCity=? and flightId<>? and " + col + ">0";
		List<Flight> candidates = new ArrayList<>();
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, sold.getStartCity());
			ps.setString(2, sold.getEndCity());
			ps.setInt(3, sold.getFlightId());
			rs = ps.executeQuery();
			while (rs.next()) candidates.add(mapRow(rs));
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}

		java.util.Date base = parseTime(sold.getStartTime());
		double basePrice = priceOf(sold, grade);

		// 先过硬约束：起飞时间至少晚 30 分钟，票价不超过原票价 1.5 倍
		List<Flight> feasible = new ArrayList<>();
		for (Flight f : candidates) {
			java.util.Date t = parseTime(f.getStartTime());
			boolean timeOk = base == null || t == null || t.getTime() - base.getTime() >= 30 * 60000L;
			boolean priceOk = basePrice <= 0 || priceOf(f, grade) <= basePrice * 1.5;
			if (timeOk && priceOk) feasible.add(f);
		}
		if (feasible.isEmpty()) feasible = candidates;

		final List<Flight> sorted = feasible;
		java.util.Collections.sort(sorted, new java.util.Comparator<Flight>() {
			public int compare(Flight a, Flight b) {
				return Double.compare(score(b, base, basePrice, grade), score(a, base, basePrice, grade));
			}
		});
		return sorted.size() > limit ? sorted.subList(0, limit) : sorted;
	}

	/** 综合评分：时间接近 50%、票价接近 30%、准点 20% */
	private double score(Flight f, java.util.Date base, double basePrice, String grade) {
		double timeScore = 0;
		java.util.Date t = parseTime(f.getStartTime());
		if (base != null && t != null) {
			long gap = Math.abs(t.getTime() - base.getTime());
			double hourGap = gap / 3600000.0;
			timeScore = 1 - Math.min(hourGap / 24.0, 1.0);
		}
		double priceScore = 0;
		if (basePrice > 0) {
			double diff = Math.abs(priceOf(f, grade) - basePrice) / basePrice;
			priceScore = 1 - Math.min(diff, 1.0);
		}
		double punctual = "正常".equals(f.getDelay()) ? 1 : 0;
		return 0.5 * timeScore + 0.3 * priceScore + 0.2 * punctual;
	}

	private double priceOf(Flight f, String grade) {
		if ("头等舱".equals(grade)) return f.getHighPrice();
		if ("商务舱".equals(grade)) return f.getMidPrice();
		return f.getLowPrice();
	}

	/**
	 * 一次中转方案：无直飞时，把航班看成节点、衔接关系看成边，
	 * 筛出“前段落地城市 = 后段起飞城市”且过站时间 90 分钟到 12 小时的组合，按全程耗时排序
	 */
	public List<TransferRoute> transferRoutes(String from, String to, int max) {
		List<TransferRoute> routes = new ArrayList<>();
		if (from == null || to == null) return routes;
		List<Flight> all = listAll();
		List<Flight> legs1 = new ArrayList<>();
		List<Flight> legs2 = new ArrayList<>();
		for (Flight f : all) {
			if (from.trim().equals(f.getStartCity()) && f.getLowSeat() > 0) legs1.add(f);
			if (to.trim().equals(f.getEndCity()) && f.getLowSeat() > 0) legs2.add(f);
		}
		for (Flight a : legs1) {
			java.util.Date arrive = parseTime(a.getEndTime());
			if (arrive == null) continue;
			for (Flight b : legs2) {
				if (!a.getEndCity().equals(b.getStartCity())) continue;
				java.util.Date depart = parseTime(b.getStartTime());
				if (depart == null) continue;
				long wait = depart.getTime() - arrive.getTime();
				if (wait < 90 * 60000L || wait > 12 * 3600000L) continue;
				java.util.Date out = parseTime(a.getStartTime());
				java.util.Date back = parseTime(b.getEndTime());
				if (out == null || back == null) continue;
				int total = (int) ((back.getTime() - out.getTime()) / 60000);
				if (total <= 0 || total > 48 * 60) continue;
				routes.add(new TransferRoute(a, b, (int) (wait / 60000), total));
			}
		}
		java.util.Collections.sort(routes, new java.util.Comparator<TransferRoute>() {
			public int compare(TransferRoute x, TransferRoute y) {
				if (x.getTotalMinutes() != y.getTotalMinutes()) return x.getTotalMinutes() - y.getTotalMinutes();
				return Double.compare(x.getPrice(), y.getPrice());
			}
		});
		return routes.size() > max ? routes.subList(0, max) : routes;
	}

	/**
	 * 直达与中转放在同一个候选集合里统一打分：耗时 50%、价格 40%、中转惩罚 10%
	 * 各项指标在本次候选集合内归一化，保证不同城市、不同日期都能横向比较
	 */
	public List<TripOption> planTrips(String from, String to, int max) {
		List<TripOption> all = new ArrayList<>();
		if (from == null || to == null) return all;
		List<Flight> direct = search(from, to);
		for (Flight f : direct) {
			java.util.Date a = parseTime(f.getStartTime());
			java.util.Date b = parseTime(f.getEndTime());
			if (a == null || b == null) continue;
			int dur = (int) ((b.getTime() - a.getTime()) / 60000);
			if (dur <= 0) continue;
			all.add(new TripOption("直达", f.getFlightNumber(), f.getStartTime(), f.getEndTime(),
					dur, f.getLowPrice(), f.getFlightId(), 0, 0, null));
		}
		for (TransferRoute r : transferRoutes(from, to, 10)) {
			all.add(new TripOption("中转", r.getLeg1().getFlightNumber() + " + " + r.getLeg2().getFlightNumber(),
					r.getLeg1().getStartTime(), r.getLeg2().getEndTime(), r.getTotalMinutes(), r.getPrice(),
					r.getLeg1().getFlightId(), r.getLeg2().getFlightId(), r.getWaitMinutes(),
					r.getLeg1().getEndCity()));
		}
		if (all.isEmpty()) return all;

		int minDur = Integer.MAX_VALUE, maxDur = 0;
		double minPrice = Double.MAX_VALUE, maxPrice = 0;
		for (TripOption o : all) {
			if (o.getDurationMinutes() < minDur) minDur = o.getDurationMinutes();
			if (o.getDurationMinutes() > maxDur) maxDur = o.getDurationMinutes();
			if (o.getPrice() < minPrice) minPrice = o.getPrice();
			if (o.getPrice() > maxPrice) maxPrice = o.getPrice();
		}

		double directMinPrice = -1;
		int directMinDur = Integer.MAX_VALUE;
		for (TripOption o : all) {
			if ("直达".equals(o.getType())) {
				if (directMinPrice < 0 || o.getPrice() < directMinPrice) directMinPrice = o.getPrice();
				if (o.getDurationMinutes() < directMinDur) directMinDur = o.getDurationMinutes();
			}
		}

		for (TripOption o : all) {
			double timeScore = maxDur == minDur ? 1.0
					: 1.0 - (double) (o.getDurationMinutes() - minDur) / (maxDur - minDur);
			double priceScore = maxPrice == minPrice ? 1.0
					: 1.0 - (o.getPrice() - minPrice) / (maxPrice - minPrice);
			double penalty = "直达".equals(o.getType()) ? 1.0 : 0.4;
			o.setScore(0.5 * timeScore + 0.4 * priceScore + 0.1 * penalty);

			if ("直达".equals(o.getType())) {
				if (o.getDurationMinutes() == directMinDur) o.setReason("全程最快，不用中转");
				else if (directMinPrice >= 0 && o.getPrice() == directMinPrice) o.setReason("直飞里价格最低");
				else o.setReason("直飞省心，落地即到");
			} else {
				double save = directMinPrice - o.getPrice();
				int extra = o.getDurationMinutes() - directMinDur;
				if (save > 0) o.setReason("比直飞省 ¥" + (int) save + "，全程多 " + extra + " 分钟");
				else o.setReason("在 " + o.getTransferCity() + " 中转，等待 " + o.getWaitMinutes() + " 分钟");
			}
		}

		java.util.Collections.sort(all, new java.util.Comparator<TripOption>() {
			public int compare(TripOption x, TripOption y) {
				return Double.compare(y.getScore(), x.getScore());
			}
		});
		return all.size() > max ? all.subList(0, max) : all;
	}

	private java.util.Date parseTime(String s) {
		if (s == null || s.length() < 16) return null;
		try {
			return new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").parse(s.substring(0, 19));
		} catch (Exception e) {
			return null;
		}
	}

	private Flight mapRow(ResultSet rs) throws SQLException {
		Flight f = new Flight();
		f.setFlightId(rs.getInt("flightId"));
		f.setFlightNumber(rs.getString("flightNumber"));
		f.setStartCity(rs.getString("startCity"));
		f.setEndCity(rs.getString("endCity"));
		f.setStartAir(rs.getString("startAir"));
		f.setEndAir(rs.getString("endAir"));
		f.setStartTime(rs.getString("startTime"));
		f.setEndTime(rs.getString("endTime"));
		f.setHighPrice(rs.getDouble("highPrice"));
		f.setHighSeat(rs.getInt("highSeat"));
		f.setMidPrice(rs.getDouble("midPrice"));
		f.setMidSeat(rs.getInt("midSeat"));
		f.setLowPrice(rs.getDouble("lowPrice"));
		f.setLowSeat(rs.getInt("lowSeat"));
		f.setDelay(rs.getString("delay"));
		return f;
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
