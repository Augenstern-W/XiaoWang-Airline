package com.air.dao;

import com.air.model.Orders;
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
 * 订单数据访问
 */
public class OrderDao {

	/** 当前乘客的订单 */
	public List<Orders> listByUser(int userId) {
		List<Orders> list = new ArrayList<>();
		String sql = "select o.*, f.flightNumber, f.startCity, f.endCity from orders o " +
				"left join flight f on o.flightId=f.flightId where o.userId=? order by o.orderId desc";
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

	/** 后台全部订单 */
	public List<Orders> listAll() {
		List<Orders> list = new ArrayList<>();
		String sql = "select o.*, f.flightNumber, f.startCity, f.endCity, u.username from orders o " +
				"left join flight f on o.flightId=f.flightId " +
				"left join user u on o.userId=u.id order by o.orderId desc limit 500";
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
	 * 后台订单搜索：订单号走前缀匹配（可命中索引），下单日期走区间查询
	 * 原来用 like '2026-11-30%' 会让日期索引失效，改成 >= 当天 00:00 且 < 次日 00:00
	 */
	public List<Orders> search(String orderNo, String orderDate) {
		List<Orders> list = new ArrayList<>();
		boolean hasNo = orderNo != null && !orderNo.trim().isEmpty();
		boolean hasDate = orderDate != null && !orderDate.trim().isEmpty();
		if (!hasNo && !hasDate) {
			return listAll();
		}
		StringBuilder sql = new StringBuilder(
				"select o.*, f.flightNumber, f.startCity, f.endCity, u.username from orders o " +
				"left join flight f on o.flightId=f.flightId " +
				"left join user u on o.userId=u.id where 1=1");
		if (hasNo) sql.append(" and o.orderNo like ?");
		if (hasDate) sql.append(" and o.orderDate>=? and o.orderDate<?");
		sql.append(" order by o.orderId desc limit 200");
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql.toString());
			int idx = 1;
			if (hasNo) ps.setString(idx++, orderNo.trim() + "%");
			if (hasDate) {
				String day = orderDate.trim();
				ps.setString(idx++, day + " 00:00:00");
				ps.setString(idx++, nextDay(day) + " 00:00:00");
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

	private String nextDay(String day) {
		try {
			java.text.SimpleDateFormat df = new java.text.SimpleDateFormat("yyyy-MM-dd");
			java.util.Calendar c = java.util.Calendar.getInstance();
			c.setTime(df.parse(day));
			c.add(java.util.Calendar.DAY_OF_MONTH, 1);
			return df.format(c.getTime());
		} catch (Exception e) {
			return day;
		}
	}

	/** 进程内自增序号，保证同一秒内生成的订单号也不会重复 */
	private static final java.util.concurrent.atomic.AtomicInteger ORDER_SEQ =
			new java.util.concurrent.atomic.AtomicInteger(0);

	/**
	 * 订单号：OD + 时间戳(秒) + 3 位自增序号 + 2 位随机数。
	 * 只用随机后缀时，同一秒内批量下单仍会撞号（实测 600 单里撞了 3 组）；
	 * 改成自增序号后，同一秒最多可生成 1000 个不重复的单号，末尾两位随机数再防多实例部署。
	 */
	private String genOrderNo() {
		String base = new SimpleDateFormat("yyyyMMddHHmmss").format(new Date());
		int seq = ORDER_SEQ.getAndIncrement() % 1000;
		int rnd = (int) (Math.random() * 100);
		return "OD" + base + String.format("%03d", seq) + String.format("%02d", rnd);
	}

	/** 新增订单 */
	public boolean add(Orders o) {
		if (o.getOrderNo() == null) {
			o.setOrderNo(genOrderNo());
		}
		if (o.getOrderDate() == null) {
			o.setOrderDate(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()));
		}
		String sql = "insert into orders(orderNo,userId,flightId,passengerName,idCard,grade,price,contactPhone,orderDate,status)" +
				" values(?,?,?,?,?,?,?,?,?,?)";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setString(1, o.getOrderNo());
			ps.setInt(2, o.getUserId());
			ps.setInt(3, o.getFlightId());
			ps.setString(4, o.getPassengerName());
			ps.setString(5, o.getIdCard());
			ps.setString(6, o.getGrade());
			ps.setDouble(7, o.getPrice());
			ps.setString(8, o.getContactPhone());
			ps.setString(9, o.getOrderDate());
			ps.setString(10, o.getStatus());
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	/**
	 * 订票事务：扣座位和写订单放在同一个事务里
	 * 返回 1 下单成功 / 0 该舱位余票不足 / -1 其他失败（失败时座位不会被扣掉）
	 */
	public int book(Orders o, String grade) {
		String col = "头等舱".equals(grade) ? "highSeat" : ("商务舱".equals(grade) ? "midSeat" : "lowSeat");
		if (o.getOrderNo() == null) {
			o.setOrderNo(genOrderNo());
		}
		if (o.getOrderDate() == null) {
			o.setOrderDate(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()));
		}
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		if (con == null) return -1;
		try {
			con.setAutoCommit(false);

			// 条件更新，余票大于 0 才扣，扣不动说明已被别人抢先
			ps = con.prepareStatement("update flight set " + col + "=" + col + "-1 where flightId=? and " + col + ">0");
			ps.setInt(1, o.getFlightId());
			int changed = ps.executeUpdate();
			ps.close();
			if (changed == 0) {
				con.rollback();
				return 0;
			}

			ps = con.prepareStatement("insert into orders(orderNo,userId,flightId,passengerName,idCard,grade,price,contactPhone,orderDate,status)" +
					" values(?,?,?,?,?,?,?,?,?,?)");
			ps.setString(1, o.getOrderNo());
			ps.setInt(2, o.getUserId());
			ps.setInt(3, o.getFlightId());
			ps.setString(4, o.getPassengerName());
			ps.setString(5, o.getIdCard());
			ps.setString(6, o.getGrade());
			ps.setDouble(7, o.getPrice());
			ps.setString(8, o.getContactPhone());
			ps.setString(9, o.getOrderDate());
			ps.setString(10, o.getStatus());
			int rows = ps.executeUpdate();
			ps.close();
			if (rows > 0) {
				con.commit();
				FlightDao.clearCache();
				return 1;
			}
			con.rollback();
			return -1;
		} catch (SQLException e) {
			try {
				con.rollback();
			} catch (SQLException ignored) {
			}
			e.printStackTrace();
			return -1;
		} finally {
			try {
				con.setAutoCommit(true);
			} catch (SQLException ignored) {
			}
			close(null, ps, con);
		}
	}

	/** 登记超售候补（不扣座位，等航班放出座位后按登记顺序转正） */
	public boolean addWaitlist(Orders o) {
		o.setStatus("超售候补");
		if (o.getOrderNo() == null) {
			o.setOrderNo("WL" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()));
		}
		if (o.getOrderDate() == null) {
			o.setOrderDate(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()));
		}
		return add(o);
	}

	/** 查出该用户在某个航班某个舱位下尚未处理的候补订单 */
	public Orders findWaitlist(int userId, int flightId, String grade) {
		String sql = "select * from orders where userId=? and flightId=? and grade=? and status='超售候补' order by orderId limit 1";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, userId);
			ps.setInt(2, flightId);
			ps.setString(3, grade);
			rs = ps.executeQuery();
			if (rs.next()) return mapRow(rs);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return null;
	}

	/**
	 * 超时未支付订单自动释放。
	 *
	 * 为什么要做：下单即扣座，如果有人下了单一直不付款，座位就被占死，
	 * 真实航司一般 15 分钟不付款就自动取消。这里按 minutes 参数扫描
	 * 「待支付且下单时间早于 now-minutes」的订单，置为「已超时取消」并把座位还回去，
	 * 还完座位再按优先级给候补补位（否则座位又空了）。
	 *
	 * 只处理「待支付」，已支付/已退票/候补一律不碰。
	 *
	 * @return 实际释放的单数
	 */
	public int releaseExpired(int minutes) {
		if (minutes < 0) minutes = 0;
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		if (con == null) return 0;
		java.util.List<int[]> released = new ArrayList<>();      // [orderId, flightId, gradeIndex]
		java.util.List<String> gradeList = new ArrayList<>();
		java.util.List<Integer> flights = new ArrayList<>();
		java.util.Map<String, Integer> byFlightGrade = new java.util.LinkedHashMap<>();
		int count = 0;
		try {
			con.setAutoCommit(false);
			// 先取候选（少一列是一列，只取需要的）
			ps = con.prepareStatement(
					"select orderId, flightId, grade, orderNo, price from orders "
							+ "where status='待支付' and orderDate < date_sub(now(), interval ? minute)");
			ps.setInt(1, minutes);
			rs = ps.executeQuery();
			java.util.List<Object[]> candidates = new ArrayList<>();
			while (rs.next()) {
				candidates.add(new Object[]{rs.getInt("orderId"), rs.getInt("flightId"),
						rs.getString("grade"), rs.getString("orderNo"), rs.getDouble("price")});
			}
			rs.close();
			ps.close();

			PreparedStatement upd = con.prepareStatement(
					"update orders set status='已超时取消' where orderId=? and status='待支付'");
			for (Object[] c : candidates) {
				int orderId = (Integer) c[0];
				int flightId = (Integer) c[1];
				String grade = (String) c[2];
				upd.setInt(1, orderId);
				if (upd.executeUpdate() == 0) continue;          // 被别人先处理了
				// 还座位（同一事务）
				String col = new FlightDao().seatColumn(grade);
				PreparedStatement back = con.prepareStatement(
						"update flight set " + col + "=" + col + "+1 where flightId=?");
				back.setInt(1, flightId);
				back.executeUpdate();
				back.close();
				String key = flightId + "|" + grade;
				byFlightGrade.merge(key, 1, Integer::sum);
				com.air.util.OpLog.write("system", null, "系统", "release_expired", "order", orderId,
						"待支付超过 " + minutes + " 分钟自动取消：" + c[3] + "（¥" + c[4] + "），座位已释放", null);
				count++;
			}
			upd.close();
			con.commit();
			FlightDao.clearCache();
		} catch (SQLException e) {
			try {
				con.rollback();
			} catch (SQLException ignored) {
			}
			e.printStackTrace();
			count = 0;
			byFlightGrade.clear();
		} finally {
			try {
				con.setAutoCommit(true);
			} catch (SQLException ignored) {
			}
			close(rs, ps, con);
		}
		// 座位回到航班后，按优先级把候补补上（在事务外做，避免长事务）
		for (java.util.Map.Entry<String, Integer> e : byFlightGrade.entrySet()) {
			String[] parts = e.getKey().split("\\|");
			try {
				promoteWaitlist(Integer.parseInt(parts[0]), parts[1]);
			} catch (Exception ignored) {
			}
		}
		return count;
	}


/**
	 * 超售转正：航班放出座位后，把候补订单转成待支付。
	 *
	 *
	 * 两处改进：
	 *  1. 不再按「登记先后」一刀切，而是按 PassengerPriority 打分排序（票价 40%、提前购票 25%、
	 *     特殊旅客 20%、联程 15%）——谁更值得保留座位就优先谁；
	 *  2. 有了空座就能补，不再只在管理员改航班时才触发（退票、取消订单也会调用）。
	 *
	 * 打分用的四个因子都从库里推导，不新造字段：
	 *  · 票价  = 订单 price
	 *  · 提前  = 下单日期到起飞的间隔天数（上限 30 天）
	 *  · 特殊  = 该用户是不是金卡会员（高价值旅客）
	 *  · 联程  = 同一天还有另一张有效订单（近似视为联程旅客）
	 */
	public int promoteWaitlist(int flightId, String grade) {
		String col = "头等舱".equals(grade) ? "highSeat" : ("商务舱".equals(grade) ? "midSeat" : "lowSeat");
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		if (con == null) return 0;
		int promoted = 0;
		java.util.List<Integer> promotedIds = new ArrayList<>();
		try {
			// 1) 取出候选候补单，连同打分需要的字段一起查出来
			String sql = "select o.orderId, o.price, o.userId, u.points, f.startTime, "
					+ "timestampdiff(day, o.orderDate, f.startTime) as daysBefore, "
					+ "(select count(*) from orders o2 join flight f2 on f2.flightId=o2.flightId "
					+ "  where o2.userId=o.userId and o2.orderId<>o.orderId "
					+ "  and o2.status in ('已支付','待支付') "
					+ "  and date(f2.startTime)=date(f.startTime)) as sameDayOther "
					+ "from orders o join flight f on f.flightId=o.flightId "
					+ "left join user u on u.id=o.userId "
					+ "where o.flightId=? and o.grade=? and o.status='超售候补'";
			ps = con.prepareStatement(sql);
			ps.setInt(1, flightId);
			ps.setString(2, grade);
			rs = ps.executeQuery();
			java.util.List<double[]> scored = new ArrayList<>();   // [orderId, score]
			double maxPrice = 0;
			while (rs.next()) {
				maxPrice = Math.max(maxPrice, rs.getDouble("price"));
			}
			rs.close();
			ps.close();

			ps = con.prepareStatement(sql);
			ps.setInt(1, flightId);
			ps.setString(2, grade);
			rs = ps.executeQuery();
			while (rs.next()) {
				boolean special = rs.getInt("points") >= 5000;          // 金卡会员
				boolean connecting = rs.getInt("sameDayOther") > 0;     // 当天还有别的航段
				double score = com.air.util.PassengerPriority.score(
						rs.getDouble("price"), maxPrice, rs.getInt("daysBefore"), special, connecting);
				scored.add(new double[]{rs.getInt("orderId"), score});
			}
			rs.close();
			ps.close();

			// 2) 按分数从高到低排（分数相同按订单号，保证结果稳定可复现）
			scored.sort((a, b) -> {
				int cmp = Double.compare(b[1], a[1]);
				return cmp != 0 ? cmp : Double.compare(a[0], b[0]);
			});

			// 3) 逐单转正，座位扣不动就停
			con.setAutoCommit(false);
			PreparedStatement dec = con.prepareStatement("update flight set " + col + "=" + col
					+ "-1 where flightId=? and " + col + ">0");
			PreparedStatement upd = con.prepareStatement("update orders set status='待支付' where orderId=?");
			for (double[] item : scored) {
				dec.setInt(1, flightId);
				if (dec.executeUpdate() == 0) break;
				upd.setInt(1, (int) item[0]);
				upd.executeUpdate();
				promotedIds.add((int) item[0]);
				promoted++;
			}
			dec.close();
			upd.close();
			con.commit();
			FlightDao.clearCache();
		} catch (SQLException e) {
			try {
				con.rollback();
			} catch (SQLException ignored) {
			}
			e.printStackTrace();
			promoted = 0;
			promotedIds.clear();
		} finally {
			try {
				con.setAutoCommit(true);
			} catch (SQLException ignored) {
			}
			close(rs, ps, con);
		}
		// 转正记录进操作日志，便于事后核对「这单为什么会突然变成待支付」
		for (Integer id : promotedIds) {
			com.air.util.OpLog.write("system", null, "系统", "waitlist_promote", "order", id,
					"航班 " + flightId + " " + grade + " 放出座位，候补单 #" + id + " 按优先级转正", null);
		}
		return promoted;
	}

	/** 超售改签：目标航班扣一个座 + 生成新订单 + 原候补订单标记已改签，同一事务 */
	public int changeBooking(int oldOrderId, Orders newOrder, String grade) {
		String col = "头等舱".equals(grade) ? "highSeat" : ("商务舱".equals(grade) ? "midSeat" : "lowSeat");
		if (newOrder.getOrderNo() == null) {
			newOrder.setOrderNo("OD" + new SimpleDateFormat("yyyyMMddHHmmss").format(new Date()));
		}
		if (newOrder.getOrderDate() == null) {
			newOrder.setOrderDate(new SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new Date()));
		}
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		if (con == null) return -1;
		try {
			con.setAutoCommit(false);
			ps = con.prepareStatement("update flight set " + col + "=" + col + "-1 where flightId=? and " + col + ">0");
			ps.setInt(1, newOrder.getFlightId());
			int changed = ps.executeUpdate();
			ps.close();
			if (changed == 0) {
				con.rollback();
				return 0;
			}

			ps = con.prepareStatement("insert into orders(orderNo,userId,flightId,passengerName,idCard,grade,price,contactPhone,orderDate,status)" +
					" values(?,?,?,?,?,?,?,?,?,?)");
			ps.setString(1, newOrder.getOrderNo());
			ps.setInt(2, newOrder.getUserId());
			ps.setInt(3, newOrder.getFlightId());
			ps.setString(4, newOrder.getPassengerName());
			ps.setString(5, newOrder.getIdCard());
			ps.setString(6, newOrder.getGrade());
			ps.setDouble(7, newOrder.getPrice());
			ps.setString(8, newOrder.getContactPhone());
			ps.setString(9, newOrder.getOrderDate());
			ps.setString(10, "待支付");
			int rows = ps.executeUpdate();
			ps.close();
			if (rows == 0) {
				con.rollback();
				return -1;
			}
			if (oldOrderId > 0) {
				ps = con.prepareStatement("update orders set status='已改签' where orderId=?");
				ps.setInt(1, oldOrderId);
				ps.executeUpdate();
				ps.close();
			}
			con.commit();
			FlightDao.clearCache();
			return 1;
		} catch (SQLException e) {
			try {
				con.rollback();
			} catch (SQLException ignored) {
			}
			e.printStackTrace();
			return -1;
		} finally {
			try {
				con.setAutoCommit(true);
			} catch (SQLException ignored) {
			}
			close(null, ps, con);
		}
	}

	/** 将当前乘客的待支付机票订单标记为已支付 */
	public boolean markPaidByUser(int userId) {
		String sql = "update orders set status='已支付' where userId=? and status='待支付'";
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

	/** 同一航班是否已有该证件号的有效订单（防止同一身份证重复购票） */
	public boolean existsPassengerOnFlight(int flightId, String idCard) {
		String sql = "select count(*) c from orders where flightId=? and idCard=? and status<>'已退票'";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, flightId);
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

	/** 按订单号查单条 */
	public Orders findById(int orderId) {
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement("select o.*, f.flightNumber, f.startCity, f.endCity, u.username from orders o " +
					"left join flight f on o.flightId=f.flightId " +
					"left join user u on o.userId=u.id where o.orderId=?");
			ps.setInt(1, orderId);
			rs = ps.executeQuery();
			if (rs.next()) return mapRow(rs);
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return null;
	}

	/** 退票：订单置为已退票，已占用的座位还给航班，同事务 */
	public int refund(int orderId, double rate) {
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			con.setAutoCommit(false);
			ps = con.prepareStatement("select flightId, grade, status, price from orders where orderId=?");
			ps.setInt(1, orderId);
			rs = ps.executeQuery();
			if (!rs.next()) {
				con.rollback();
				return 0;
			}
			int flightId = rs.getInt("flightId");
			String grade = rs.getString("grade");
			String status = rs.getString("status");
			double price = rs.getDouble("price");
			if (status == null || status.trim().isEmpty()) status = "待支付";
			rs.close();
			ps.close();
			boolean seatHeld = "已支付".equals(status) || "待支付".equals(status);
			if (!seatHeld && !"超售候补".equals(status)) {
				con.rollback();
				return 0;
			}
			// 手续费和实退金额随订单一起落库，退票单才能事后对账（原来只在提示语里出现一次）
			double fee = Math.round(price * rate * 100) / 100.0;
			double back = Math.round(price * (1 - rate) * 100) / 100.0;
			ps = con.prepareStatement("update orders set status='已退票', refundFee=?, refundAmount=?, refundTime=now() "
					+ "where orderId=? and status<>'已退票'");
			ps.setDouble(1, fee);
			ps.setDouble(2, back);
			ps.setInt(3, orderId);
			int rows = ps.executeUpdate();
			ps.close();
			if (rows == 0) {
				con.rollback();
				return 0;
			}
			if (seatHeld) {
				String col = new FlightDao().seatColumn(grade);
				ps = con.prepareStatement("update flight set " + col + "=" + col + "+1 where flightId=?");
				ps.setInt(1, flightId);
				ps.executeUpdate();
				ps.close();
			}
			con.commit();
			FlightDao.clearCache();
			// 座位刚还回去，立刻看有没有候补在等（原来只有管理员改航班才会补位，退票后座位会空着）
			if (seatHeld) promoteWaitlist(flightId, grade);
			return 1;
		} catch (SQLException e) {
			try {
				con.rollback();
			} catch (SQLException ex) {
				ex.printStackTrace();
			}
			e.printStackTrace();
		} finally {
			try {
				con.setAutoCommit(true);
			} catch (SQLException ex) {
				ex.printStackTrace();
			}
			close(null, ps, con);
		}
		return -1;
	}

	/** 后台订单书签分页：只取 orderId 小于上一页最后一条的记录，避开大偏移量 */
	public List<Orders> pageDesc(int lastId, int size) {
		List<Orders> list = new ArrayList<>();
		StringBuilder sql = new StringBuilder("select o.*, f.flightNumber, f.startCity, f.endCity, u.username from orders o " +
				"left join flight f on o.flightId=f.flightId " +
				"left join user u on o.userId=u.id where 1=1");
		if (lastId > 0) sql.append(" and o.orderId < ?");
		sql.append(" order by o.orderId desc limit ?");
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql.toString());
			int idx = 1;
			if (lastId > 0) ps.setInt(idx++, lastId);
			ps.setInt(idx, size);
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
	 * 乘客取消自己的「待支付 / 超售候补」订单：删单并把占用的座位还回航班（同一事务）。
	 * 返回：1 成功；0 订单不存在或不属于该用户；-1 已支付的单不允许直接删（要走退票）。
	 */
	public int cancel(int orderId, int userId) {
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			con.setAutoCommit(false);
			ps = con.prepareStatement("select flightId, grade, status from orders where orderId=? and userId=?");
			ps.setInt(1, orderId);
			ps.setInt(2, userId);
			rs = ps.executeQuery();
			if (!rs.next()) {
				con.rollback();
				return 0;
			}
			int flightId = rs.getInt("flightId");
			String grade = rs.getString("grade");
			String status = rs.getString("status") == null ? "" : rs.getString("status");
			rs.close();
			ps.close();
			if ("已支付".equals(status)) {
				con.rollback();
				return -1;               // 已支付必须走退票，不能直接删，否则库存和积分对不上
			}
			if (!"待支付".equals(status) && !"超售候补".equals(status)) {
				con.rollback();
				return 0;
			}
			ps = con.prepareStatement("delete from orders where orderId=? and userId=?");
			ps.setInt(1, orderId);
			ps.setInt(2, userId);
			int rows = ps.executeUpdate();
			ps.close();
			if (rows != 1) {
				con.rollback();
				return 0;
			}
			if ("待支付".equals(status)) {   // 候补单没占座，不用还
				String col = new FlightDao().seatColumn(grade);
				ps = con.prepareStatement("update flight set " + col + "=" + col + "+1 where flightId=?");
				ps.setInt(1, flightId);
				ps.executeUpdate();
				ps.close();
			}
			con.commit();
			FlightDao.clearCache();
			// 取消订单同样会放出座位，顺手把候补补上
			if ("待支付".equals(status)) promoteWaitlist(flightId, grade);
			return 1;
		} catch (SQLException e) {
			e.printStackTrace();
			try {
				con.rollback();
			} catch (SQLException ignored) {
			}
			return 0;
		} finally {
			close(rs, ps, con);
		}
	}

	/**
	 * 退票汇总：返回 {退票单数, 手续费合计, 实退合计, 无手续费记录的旧单数}，后台对账用。
	 */
	public double[] refundSummary() {
		String sql = "select count(*), coalesce(sum(refundFee),0), coalesce(sum(refundAmount),0), "
				+ "coalesce(sum(case when refundFee is null then 1 else 0 end),0) "
				+ "from orders where status='已退票'";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		ResultSet rs = null;
		try {
			ps = con.prepareStatement(sql);
			rs = ps.executeQuery();
			if (rs.next()) {
				return new double[]{rs.getDouble(1), rs.getDouble(2), rs.getDouble(3), rs.getDouble(4)};
			}
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(rs, ps, con);
		}
		return new double[]{0, 0, 0, 0};
	}

	/** 删除订单（后台管理用，不做库存处理） */
	public boolean delete(int orderId) {
		String sql = "delete from orders where orderId=?";
		Connection con = DbConn.getConn();
		PreparedStatement ps = null;
		try {
			ps = con.prepareStatement(sql);
			ps.setInt(1, orderId);
			return ps.executeUpdate() > 0;
		} catch (SQLException e) {
			e.printStackTrace();
		} finally {
			close(null, ps, con);
		}
		return false;
	}

	private Orders mapRow(ResultSet rs) throws SQLException {
		Orders o = new Orders();
		o.setOrderId(rs.getInt("orderId"));
		o.setOrderNo(rs.getString("orderNo"));
		o.setUserId(rs.getInt("userId"));
		o.setFlightId(rs.getInt("flightId"));
		o.setPassengerName(rs.getString("passengerName"));
		o.setIdCard(rs.getString("idCard"));
		o.setGrade(rs.getString("grade"));
		o.setPrice(rs.getDouble("price"));
		o.setContactPhone(rs.getString("contactPhone"));
		o.setOrderDate(rs.getString("orderDate"));
		o.setStatus(rs.getString("status"));
		try {
			o.setFlightNumber(rs.getString("flightNumber"));
			o.setStartCity(rs.getString("startCity"));
			o.setEndCity(rs.getString("endCity"));
			o.setUsername(rs.getString("username"));
		} catch (SQLException ignored) {
		}
		try {
			o.setRefundFee(rs.getDouble("refundFee"));
			o.setRefundAmount(rs.getDouble("refundAmount"));
			o.setRefundTime(rs.getString("refundTime"));
		} catch (SQLException ignored) {
		}
		return o;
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
