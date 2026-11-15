package com.air.util;

/**
 * 会员等级规则（按里程积分）：
 *   普通会员 &lt; 1000 分　·　银卡会员 1000–4999 分　·　金卡会员 ≥ 5000 分
 * 前台「里程积分」页和后台「用户信息列表」共用这一份规则，避免两边阈值写串。
 */
public class MemberLevel {

	public static final int SILVER = 1000;
	public static final int GOLD = 5000;

	/** 当前等级名 */
	public static String level(int points) {
		if (points >= GOLD) return "金卡会员";
		if (points >= SILVER) return "银卡会员";
		return "普通会员";
	}

	/** 下一等级名（已是最高级返回空串） */
	public static String nextLevel(int points) {
		if (points >= GOLD) return "";
		if (points >= SILVER) return "金卡会员";
		return "银卡会员";
	}

	/** 距离下一等级还差多少分（已是最高级返回 0） */
	public static int gap(int points) {
		if (points >= GOLD) return 0;
		if (points >= SILVER) return GOLD - points;
		return SILVER - points;
	}

	/** 等级对应的样式类，页面按这个上色 */
	public static String cssClass(int points) {
		if (points >= GOLD) return "lv-gold";
		if (points >= SILVER) return "lv-silver";
		return "lv-normal";
	}

	/** 便于在一行里展示进度：普通会员（还差 300 分升银卡） */
	public static String describe(int points) {
		String next = nextLevel(points);
		if (next == null || next.isEmpty()) return level(points) + "（已是最高等级）";
		return level(points) + "（还差 " + gap(points) + " 分升" + next.replace("会员", "") + "）";
	}
}
