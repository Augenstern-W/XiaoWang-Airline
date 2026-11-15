package com.air.util;

import java.io.IOException;
import java.io.InputStream;
import java.lang.reflect.InvocationHandler;
import java.lang.reflect.InvocationTargetException;
import java.lang.reflect.Method;
import java.lang.reflect.Proxy;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.LinkedList;
import java.util.Properties;

/**
 * 数据库连接工具类
 * 内置一个轻量连接池：复用物理连接，避免每次查询都走一遍 TCP 握手 + 账号认证
 * DAO 里的 con.close() 会把连接归还到池里，不会真正关闭
 */
public class DbConn {

	private static String username = null;
	private static String password = null;
	private static String driver = null;
	private static String url = null;

	private static final int MAX_POOL = 20;
	private static final long WAIT_MILLIS = 8000;

	private static final LinkedList<Connection> idle = new LinkedList<>();
	private static final Object lock = new Object();
	private static int created = 0;

	static {
		Properties ps = new Properties();
		try {
			InputStream in = DbConn.class.getResourceAsStream("/db.properties");
			if (in != null) {
				try {
					ps.load(in);
				} finally {
					in.close();
				}
			} else {
				System.err.println("[db] 找不到 /db.properties，将只用环境变量配置");
			}
		} catch (IOException e) {
			e.printStackTrace();
		}
		// 环境变量 / -D 启动参数优先：仓库里的 db.properties 不保存任何密码
		driver = pick("AIRDB_DRIVER", ps.getProperty("driver", "com.mysql.cj.jdbc.Driver"));
		url = pick("AIRDB_URL", ps.getProperty("url",
				"jdbc:mysql://localhost:3306/airticket?useUnicode=true&characterEncoding=UTF-8&serverTimezone=Asia/Shanghai"));
		username = pick("AIRDB_USER", ps.getProperty("username", "root"));
		password = pick("AIRDB_PASSWORD", ps.getProperty("password", ""));
		if (password == null || password.isEmpty()) {
			System.err.println("[db] 未配置数据库密码：请设置环境变量 AIRDB_PASSWORD，"
					+ "或在本机的 WEB-INF/classes/db.properties 里填 password（不要提交）");
		}
		try {
			Class.forName(driver);
		} catch (ClassNotFoundException e) {
			e.printStackTrace();
		}
	}

	/** 依次取 -D 系统属性、环境变量；都没有就用配置文件里的值 */
	private static String pick(String key, String fromFile) {
		String v = System.getProperty(key);
		if (v == null || v.trim().isEmpty()) {
			v = System.getenv(key);
		}
		return (v == null || v.trim().isEmpty()) ? fromFile : v.trim();
	}

	public static Connection getConn() {
		Connection real = borrow();
		if (real == null) return null;
		return wrap(real);
	}

	private static Connection borrow() {
		synchronized (lock) {
			long deadline = System.currentTimeMillis() + WAIT_MILLIS;
			while (true) {
				while (!idle.isEmpty()) {
					Connection c = idle.removeFirst();
					if (alive(c)) return c;
					created--;
				}
				if (created < MAX_POOL) {
					created++;
					break;
				}
				long left = deadline - System.currentTimeMillis();
				if (left <= 0) {
					// 池满且等待超时：退化成单独连接，至少不让请求卡死
					return open();
				}
				try {
					lock.wait(left);
				} catch (InterruptedException e) {
					Thread.currentThread().interrupt();
					created--;
					return null;
				}
			}
		}
		Connection c = open();
		if (c == null) {
			synchronized (lock) {
				created--;
			}
		}
		return c;
	}

	private static Connection open() {
		try {
			Connection c = DriverManager.getConnection(url, username, password);
			c.setAutoCommit(true);
			return c;
		} catch (SQLException e) {
			e.printStackTrace();
			return null;
		}
	}

	private static boolean alive(Connection c) {
		try {
			return c != null && !c.isClosed();
		} catch (SQLException e) {
			return false;
		}
	}

	private static void giveBack(Connection real) {
		try {
			if (!real.getAutoCommit()) {
				real.rollback();
				real.setAutoCommit(true);
			}
		} catch (SQLException ignored) {
		}
		if (!alive(real)) {
			synchronized (lock) {
				created--;
			}
			return;
		}
		synchronized (lock) {
			if (idle.size() < MAX_POOL) {
				idle.addFirst(real);
			} else {
				created--;
			}
			lock.notify();
		}
	}

	/** 代理一层，让 DAO 里的 con.close() 变成“归还连接” */
	private static Connection wrap(final Connection real) {
		return (Connection) Proxy.newProxyInstance(DbConn.class.getClassLoader(),
				new Class<?>[]{Connection.class}, new InvocationHandler() {
					public Object invoke(Object proxy, Method method, Object[] args) throws Throwable {
						String name = method.getName();
						if ("close".equals(name)) {
							giveBack(real);
							return null;
						}
						if ("isClosed".equals(name)) {
							return !alive(real);
						}
						try {
							return method.invoke(real, args);
						} catch (InvocationTargetException e) {
							throw e.getTargetException();
						}
					}
				});
	}

	/** 当前池内情况，便于测试和答辩时展示 */
	public static String poolInfo() {
		synchronized (lock) {
			return "已建连接=" + created + "，空闲=" + idle.size() + "，上限=" + MAX_POOL;
		}
	}

	public void closeCon(Connection con) {
		if (con != null) {
			try {
				con.close();
			} catch (SQLException e) {
				e.printStackTrace();
			}
		}
	}
}
