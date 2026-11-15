package com.air.util;

/**
 * 退票手续费阶梯规则：离起飞越近，手续费越高
 */
public class RefundRule {

	public static double feeRate(java.util.Date depart, java.util.Date now) {
		if (depart == null) return 1.0;
		long hours = (depart.getTime() - now.getTime()) / 3600000L;
		if (hours >= 7 * 24) return 0.05;
		if (hours >= 3 * 24) return 0.15;
		if (hours >= 24) return 0.30;
		return 1.0;
	}

	public static String feeText(double rate) {
		if (rate >= 1.0) return "起飞前 24 小时内不支持退票";
		return "手续费 " + Math.round(rate * 100) + "%";
	}
}
