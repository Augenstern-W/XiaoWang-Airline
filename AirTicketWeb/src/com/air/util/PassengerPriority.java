package com.air.util;

/**
 * 超售溢出时的乘客优先级打分：分数越高越优先保留座位
 * 票价 40%、提前购票 25%、特殊旅客 20%、联程 15%
 */
public class PassengerPriority {

	public static double score(double price, double maxPrice, int daysBefore, boolean special, boolean connecting) {
		double priceScore = maxPrice <= 0 ? 0 : Math.min(price / maxPrice, 1.0);
		double early = Math.min(Math.max(daysBefore, 0) / 30.0, 1.0);
		double specialScore = special ? 1.0 : 0.0;
		double connectScore = connecting ? 1.0 : 0.0;
		return 0.40 * priceScore + 0.25 * early + 0.20 * specialScore + 0.15 * connectScore;
	}

	public static String level(double score) {
		if (score >= 0.75) return "高";
		if (score >= 0.50) return "中";
		return "低";
	}
}
