package com.air.controll;

import com.air.dao.FlightDao;
import com.air.dao.OrderDao;
import com.air.dao.PassengerDao;
import com.air.model.Flight;
import com.air.model.Orders;
import com.air.model.Passenger;
import com.air.model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

/**
 * 订票：GET 打开预订页，POST 提交订单
 */
@WebServlet("/book")
public class BookServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		if (session.getAttribute("user") == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}
		int flightId = Integer.parseInt(request.getParameter("flightId"));
		Flight flight = new FlightDao().findById(flightId);
		User loginUser = (User) session.getAttribute("user");
		request.setAttribute("flight", flight);
		request.setAttribute("passengers", new PassengerDao().listByUser(loginUser.getId()));
		request.getRequestDispatcher("/book.jsp").forward(request, response);
	}

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		HttpSession session = request.getSession();
		User user = (User) session.getAttribute("user");
		if (user == null) {
			response.sendRedirect(request.getContextPath() + "/login.jsp");
			return;
		}

		String action = request.getParameter("action");
		int flightId = Integer.parseInt(request.getParameter("flightId"));
		String grade = request.getParameter("grade");
		String passengerName = request.getParameter("passengerName");
		String idCard = request.getParameter("idCard");
		String contactPhone = request.getParameter("contactPhone");

		FlightDao flightDao = new FlightDao();
		OrderDao orderDao = new OrderDao();

		// 超售候补登记：座位已满时先排队，航班放出座位后按登记顺序转正
		if ("waitlist".equals(action)) {
			Flight flight = flightDao.findById(flightId);
			if (flight == null) {
				response.sendRedirect(request.getContextPath() + "/flights");
				return;
			}
			Orders wait = new Orders();
			wait.setUserId(user.getId());
			wait.setFlightId(flightId);
			wait.setPassengerName(passengerName);
			wait.setIdCard(idCard);
			wait.setGrade(grade);
			wait.setPrice(priceOf(flight, grade));
			wait.setContactPhone(contactPhone);
			wait.setOrderDate(new java.text.SimpleDateFormat("yyyy-MM-dd HH:mm:ss").format(new java.util.Date()));
			orderDao.addWaitlist(wait);
			response.sendRedirect(request.getContextPath() + "/myorders");
			return;
		}

		// 超售改签：改到同航线其他航班，新订单落地后原候补单标记已改签
		if ("change".equals(action)) {
			Flight target = flightDao.findById(flightId);
			if (target == null) {
				response.sendRedirect(request.getContextPath() + "/flights");
				return;
			}
			int oldFlightId = Integer.parseInt(request.getParameter("oldFlightId"));
			Orders old = orderDao.findWaitlist(user.getId(), oldFlightId, grade);
			Orders changed = new Orders();
			changed.setUserId(user.getId());
			changed.setFlightId(flightId);
			changed.setPassengerName(passengerName);
			changed.setIdCard(idCard);
			changed.setGrade(grade);
			changed.setPrice(priceOf(target, grade));
			changed.setContactPhone(contactPhone);
			int r = orderDao.changeBooking(old == null ? 0 : old.getOrderId(), changed, grade);
			if (r == 1) {
				response.sendRedirect(request.getContextPath() + "/myorders");
				return;
			}
			showSoldOut(request, response, target, grade);
			return;
		}

		Flight flight = flightDao.findById(flightId);
		if (flight == null) {
			request.setAttribute("msg", "航班不存在！");
			request.getRequestDispatcher("/flights").forward(request, response);
			return;
		}

		double price = priceOf(flight, grade);
		int seat = seatOf(flight, grade);

		if (idCard != null && !idCard.trim().isEmpty()
				&& orderDao.existsPassengerOnFlight(flightId, idCard.trim())) {
			request.setAttribute("msg", "该证件号已购买过此航班的机票，同一航班同一证件只能购买一张！");
			request.setAttribute("flight", flight);
			request.setAttribute("passengers", new PassengerDao().listByUser(user.getId()));
			request.getRequestDispatcher("/book.jsp").forward(request, response);
			return;
		}

		PassengerDao passengerDao = new PassengerDao();
		if (idCard != null && !idCard.trim().isEmpty()
				&& passengerName != null && !passengerName.trim().isEmpty()
				&& !passengerDao.existsIdCard(user.getId(), idCard.trim())) {
			Passenger np = new Passenger();
			np.setUserId(user.getId());
			np.setName(passengerName.trim());
			np.setIdCard(idCard.trim());
			np.setPhone(contactPhone == null ? "" : contactPhone.trim());
			passengerDao.add(np);
		}

		if (seat <= 0) {
			showSoldOut(request, response, flight, grade);
			return;
		}

		Orders order = new Orders();
		order.setUserId(user.getId());
		order.setFlightId(flightId);
		order.setPassengerName(passengerName);
		order.setIdCard(idCard);
		order.setGrade(grade);
		order.setPrice(price);
		order.setContactPhone(contactPhone);
		order.setStatus("待支付");

		// 扣座位与写订单在同一个事务里，余票被抢光时整笔回滚
		int result = orderDao.book(order, grade);
		if (result == 1) {
			response.sendRedirect(request.getContextPath() + "/myorders");
			return;
		}

		if (result == 0) {
			Flight latest = flightDao.findById(flightId);
			showSoldOut(request, response, latest == null ? flight : latest, grade);
			return;
		}

		request.setAttribute("msg", "订单提交失败，请重试！");
		request.setAttribute("flight", flight);
		request.setAttribute("passengers", new PassengerDao().listByUser(user.getId()));
		request.getRequestDispatcher("/book.jsp").forward(request, response);
	}

	/** 座位已售完：给出候补入口 + 按评分排序的改签航班 */
	private void showSoldOut(HttpServletRequest request, HttpServletResponse response, Flight flight, String grade)
			throws ServletException, IOException {
		User user = (User) request.getSession().getAttribute("user");
		List<Flight> recommends = new FlightDao().recommendAlternative(flight, grade, 3);
		request.setAttribute("flight", flight);
		request.setAttribute("grade", grade);
		request.setAttribute("soldOut", true);
		request.setAttribute("recommends", recommends);
		request.setAttribute("passengers", new PassengerDao().listByUser(user.getId()));
		request.setAttribute("msg", "很抱歉，" + flight.getFlightNumber() + " 的" + grade + "已经售完。"
				+ (recommends.isEmpty() ? "同航线暂时没有其他有票航班，可以登记候补，等这班放出座位后按登记顺序转正。"
						: "已按起飞时间、票价、准点度综合排序，为你筛出可改签的航班。"));
		request.getRequestDispatcher("/book.jsp").forward(request, response);
	}

	private double priceOf(Flight f, String grade) {
		if ("头等舱".equals(grade)) return f.getHighPrice();
		if ("商务舱".equals(grade)) return f.getMidPrice();
		return f.getLowPrice();
	}

	private int seatOf(Flight f, String grade) {
		if ("头等舱".equals(grade)) return f.getHighSeat();
		if ("商务舱".equals(grade)) return f.getMidSeat();
		return f.getLowSeat();
	}
}
