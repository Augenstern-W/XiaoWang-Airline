package com.air.model;

/**
 * 一个可比较的行程方案：直达（leg2 为空）或一次中转
 */
public class TripOption {

	private String type;
	private String number;
	private String startTime;
	private String endTime;
	private int durationMinutes;
	private double price;
	private int leg1Id;
	private int leg2Id;
	private int waitMinutes;
	private String transferCity;
	private double score;
	private String reason;

	public TripOption(String type, String number, String startTime, String endTime,
			int durationMinutes, double price, int leg1Id, int leg2Id, int waitMinutes, String transferCity) {
		this.type = type;
		this.number = number;
		this.startTime = startTime;
		this.endTime = endTime;
		this.durationMinutes = durationMinutes;
		this.price = price;
		this.leg1Id = leg1Id;
		this.leg2Id = leg2Id;
		this.waitMinutes = waitMinutes;
		this.transferCity = transferCity;
	}

	public String getType() {
		return type;
	}

	public void setType(String type) {
		this.type = type;
	}

	public String getNumber() {
		return number;
	}

	public void setNumber(String number) {
		this.number = number;
	}

	public String getStartTime() {
		return startTime;
	}

	public void setStartTime(String startTime) {
		this.startTime = startTime;
	}

	public String getEndTime() {
		return endTime;
	}

	public void setEndTime(String endTime) {
		this.endTime = endTime;
	}

	public int getDurationMinutes() {
		return durationMinutes;
	}

	public void setDurationMinutes(int durationMinutes) {
		this.durationMinutes = durationMinutes;
	}

	public double getPrice() {
		return price;
	}

	public void setPrice(double price) {
		this.price = price;
	}

	public int getLeg1Id() {
		return leg1Id;
	}

	public void setLeg1Id(int leg1Id) {
		this.leg1Id = leg1Id;
	}

	public int getLeg2Id() {
		return leg2Id;
	}

	public void setLeg2Id(int leg2Id) {
		this.leg2Id = leg2Id;
	}

	public int getWaitMinutes() {
		return waitMinutes;
	}

	public void setWaitMinutes(int waitMinutes) {
		this.waitMinutes = waitMinutes;
	}

	public String getTransferCity() {
		return transferCity;
	}

	public void setTransferCity(String transferCity) {
		this.transferCity = transferCity;
	}

	public double getScore() {
		return score;
	}

	public void setScore(double score) {
		this.score = score;
	}

	public String getReason() {
		return reason;
	}

	public String getDurationText() {
		int h = durationMinutes / 60;
		int m = durationMinutes % 60;
		if (h == 0) return m + " 分钟";
		return m == 0 ? h + " 小时" : h + " 小时 " + m + " 分";
	}

	public void setReason(String reason) {
		this.reason = reason;
	}
}
