package com.air.model;

/**
 * 一次中转的航班组合
 */
public class TransferRoute {

	private Flight leg1;
	private Flight leg2;
	private int waitMinutes;
	private int totalMinutes;
	private double price;

	public TransferRoute(Flight leg1, Flight leg2, int waitMinutes, int totalMinutes) {
		this.leg1 = leg1;
		this.leg2 = leg2;
		this.waitMinutes = waitMinutes;
		this.totalMinutes = totalMinutes;
		this.price = leg1.getLowPrice() + leg2.getLowPrice();
	}

	public Flight getLeg1() {
		return leg1;
	}

	public void setLeg1(Flight leg1) {
		this.leg1 = leg1;
	}

	public Flight getLeg2() {
		return leg2;
	}

	public void setLeg2(Flight leg2) {
		this.leg2 = leg2;
	}

	public int getWaitMinutes() {
		return waitMinutes;
	}

	public void setWaitMinutes(int waitMinutes) {
		this.waitMinutes = waitMinutes;
	}

	public int getTotalMinutes() {
		return totalMinutes;
	}

	public void setTotalMinutes(int totalMinutes) {
		this.totalMinutes = totalMinutes;
	}

	public double getPrice() {
		return price;
	}

	public void setPrice(double price) {
		this.price = price;
	}
}
