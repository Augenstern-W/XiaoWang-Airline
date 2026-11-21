package com.air.filter;

import com.air.dao.OrderDao;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import java.util.concurrent.Executors;
import java.util.concurrent.ScheduledExecutorService;
import java.util.concurrent.TimeUnit;

/**
 * 待支付订单超时释放的定时任务。
 *
 * 为什么要有：下单即扣座，一直不付款就把座位占死了。真实航司一般 15 分钟回收，
 * 这里默认 30 分钟（可用 -Dorder.timeout.minutes 改），每 5 分钟扫一次。
 *
 * 用 ServletContextListener 起一个守护线程，Tomcat 停了任务也跟着停，
 * 不需要额外部署定时任务框架。
 */
public class ExpiredOrderSweeper implements ServletContextListener {

	/** 超时阈值（分钟）：默认 30，可用 JVM 参数 -Dorder.timeout.minutes=15 覆盖 */
	private static final int TIMEOUT_MINUTES = Integer.getInteger("order.timeout.minutes", 30);

	/** 扫描间隔（分钟） */
	private static final int SCAN_MINUTES = Integer.getInteger("order.sweep.minutes", 5);

	private ScheduledExecutorService scheduler;

	@Override
	public void contextInitialized(ServletContextEvent sce) {
		scheduler = Executors.newSingleThreadScheduledExecutor(r -> {
			Thread t = new Thread(r, "expired-order-sweeper");
			t.setDaemon(true);          // Tomcat 停止时自动结束，不会挂住进程
			return t;
		});
		scheduler.scheduleWithFixedDelay(() -> {
			try {
				int n = new OrderDao().releaseExpired(TIMEOUT_MINUTES);
				if (n > 0) {
					System.out.println("[sweeper] 释放超时未支付订单 " + n + " 单（阈值 "
							+ TIMEOUT_MINUTES + " 分钟）");
				}
			} catch (Throwable e) {
				// 定时任务里必须吞异常，否则一次失败会让后续调度停止
				System.err.println("[sweeper] 扫描失败：" + e.getMessage());
			}
		}, 1, SCAN_MINUTES, TimeUnit.MINUTES);
		sce.getServletContext().log("待支付订单超时释放任务已启动：阈值 " + TIMEOUT_MINUTES
				+ " 分钟，每 " + SCAN_MINUTES + " 分钟扫描一次");
	}

	@Override
	public void contextDestroyed(ServletContextEvent sce) {
		if (scheduler != null) {
			scheduler.shutdownNow();
		}
	}
}
