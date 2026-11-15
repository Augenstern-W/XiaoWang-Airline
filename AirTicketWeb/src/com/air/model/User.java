package com.air.model;

/**
 * 注册乘客实体
 */
public class User {
	private int id;
	private String username;
	private String password;
	private String realName;
	private String idCard;
	private String phone;
	/** 是否管理员：1 是，0 普通乘客 */
	private int isAdmin;
	private String email;
	private int points;
	/** 头像：裁剪后的 JPEG base64，没有设置时为 null */
	private String avatar;

	public User() {
	}

	public User(String username, String password, String realName, String idCard, String phone) {
		this.username = username;
		this.password = password;
		this.realName = realName;
		this.idCard = idCard;
		this.phone = phone;
	}

	public int getId() {
		return id;
	}

	public void setId(int id) {
		this.id = id;
	}

	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getPassword() {
		return password;
	}

	public void setPassword(String password) {
		this.password = password;
	}

	public String getRealName() {
		return realName;
	}

	public void setRealName(String realName) {
		this.realName = realName;
	}

	public String getIdCard() {
		return idCard;
	}

	public void setIdCard(String idCard) {
		this.idCard = idCard;
	}

	public String getPhone() {
		return phone;
	}

	public void setPhone(String phone) {
		this.phone = phone;
	}

	public int getIsAdmin() {
		return isAdmin;
	}

	public void setIsAdmin(int isAdmin) {
		this.isAdmin = isAdmin;
	}

	public String getEmail() {
		return email;
	}

	public void setEmail(String email) {
		this.email = email;
	}

	public int getPoints() {
		return points;
	}

	public void setPoints(int points) {
		this.points = points;
	}

	/** 会员等级（由里程积分决定），前台积分页和后台用户列表共用 */
	public String getMemberLevel() {
		return com.air.util.MemberLevel.level(points);
	}

	/** 等级样式类，页面用它上色 */
	public String getMemberLevelClass() {
		return com.air.util.MemberLevel.cssClass(points);
	}

	/** 例如「普通会员（还差 300 分升银卡）」 */
	public String getMemberDesc() {
		return com.air.util.MemberLevel.describe(points);
	}

	public String getAvatar() {
		return avatar;
	}

	public void setAvatar(String avatar) {
		this.avatar = avatar;
	}
}
