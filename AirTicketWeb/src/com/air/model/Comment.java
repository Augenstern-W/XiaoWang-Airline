package com.air.model;

/**
 * 航班评价：提交前先过敏感词 + 情感分析，标签随评论一起存库
 */
public class Comment {

	private int id;
	private int userId;
	private int flightId;
	private int orderId;
	private String content;
	private String sentiment;
	private String createTime;

	/** 后台报表用的展示字段 */
	private String username;
	private String flightNumber;
	private String startCity;
	private String endCity;

	public int getId() { return id; }
	public void setId(int id) { this.id = id; }
	public int getUserId() { return userId; }
	public void setUserId(int userId) { this.userId = userId; }
	public int getFlightId() { return flightId; }
	public void setFlightId(int flightId) { this.flightId = flightId; }
	public int getOrderId() { return orderId; }
	public void setOrderId(int orderId) { this.orderId = orderId; }
	public String getContent() { return content; }
	public void setContent(String content) { this.content = content; }
	public String getSentiment() { return sentiment; }
	public void setSentiment(String sentiment) { this.sentiment = sentiment; }
	public String getCreateTime() { return createTime; }
	public void setCreateTime(String createTime) { this.createTime = createTime; }
	public String getUsername() { return username; }
	public void setUsername(String username) { this.username = username; }
	public String getFlightNumber() { return flightNumber; }
	public void setFlightNumber(String flightNumber) { this.flightNumber = flightNumber; }
	public String getStartCity() { return startCity; }
	public void setStartCity(String startCity) { this.startCity = startCity; }
	public String getEndCity() { return endCity; }
	public void setEndCity(String endCity) { this.endCity = endCity; }
}
