package com.air.model;

/**
 * 常用乘机人
 */
public class Passenger {
	private int id;
	private int userId;
	private String name;
	private String idCard;
	private String phone;

	public int getId() { return id; }
	public void setId(int id) { this.id = id; }
	public int getUserId() { return userId; }
	public void setUserId(int userId) { this.userId = userId; }
	public String getName() { return name; }
	public void setName(String name) { this.name = name; }
	public String getIdCard() { return idCard; }
	public void setIdCard(String idCard) { this.idCard = idCard; }
	public String getPhone() { return phone; }
	public void setPhone(String phone) { this.phone = phone; }
}
