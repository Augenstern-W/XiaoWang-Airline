package com.air.model;

/**
 * 航班实体
 */
public class Flight {
	private int flightId;
	private String flightNumber;
	private String startCity;
	private String endCity;
	private String startAir;
	private String endAir;
	private String startTime;
	private String endTime;
	private double highPrice;
	private int highSeat;
	private double midPrice;
	private int midSeat;
	private double lowPrice;
	private int lowSeat;
	private String delay;

	public int getFlightId() {
		return flightId;
	}

	public void setFlightId(int flightId) {
		this.flightId = flightId;
	}

	public String getFlightNumber() {
		return flightNumber;
	}

	public void setFlightNumber(String flightNumber) {
		this.flightNumber = flightNumber;
	}

	public String getStartCity() {
		return startCity;
	}

	public void setStartCity(String startCity) {
		this.startCity = startCity;
	}

	public String getEndCity() {
		return endCity;
	}

	public void setEndCity(String endCity) {
		this.endCity = endCity;
	}

	public String getStartAir() {
		return startAir;
	}

	public void setStartAir(String startAir) {
		this.startAir = startAir;
	}

	public String getEndAir() {
		return endAir;
	}

	public void setEndAir(String endAir) {
		this.endAir = endAir;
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

	public double getHighPrice() {
		return highPrice;
	}

	public void setHighPrice(double highPrice) {
		this.highPrice = highPrice;
	}

	public int getHighSeat() {
		return highSeat;
	}

	public void setHighSeat(int highSeat) {
		this.highSeat = highSeat;
	}

	public double getMidPrice() {
		return midPrice;
	}

	public void setMidPrice(double midPrice) {
		this.midPrice = midPrice;
	}

	public int getMidSeat() {
		return midSeat;
	}

	public void setMidSeat(int midSeat) {
		this.midSeat = midSeat;
	}

	public double getLowPrice() {
		return lowPrice;
	}

	public void setLowPrice(double lowPrice) {
		this.lowPrice = lowPrice;
	}

	public int getLowSeat() {
		return lowSeat;
	}

	public void setLowSeat(int lowSeat) {
		this.lowSeat = lowSeat;
	}

	public String getDelay() {
		return delay;
	}

	public void setDelay(String delay) {
		this.delay = delay;
	}
}
