<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<% pageContext.setAttribute("ctx", request.getContextPath()); %>
<style>
	.site-footer{background:#16324f;color:#cfd9e8;margin-top:40px;}
	.footer-cols{display:flex;flex-wrap:wrap;gap:30px;padding:36px 0 26px;}
	.footer-col{flex:1;min-width:180px;}
	.footer-col h5{color:#fff;font-size:16px;font-weight:700;margin:0 0 14px;}
	.footer-col ul{list-style:none;margin:0;padding:0;}
	.footer-col li{padding:6px 0;}
	.footer-col a{color:#cfd9e8;text-decoration:none;font-size:13px;}
	.footer-col a:hover{color:#fff;text-decoration:underline;}
	.footer-about{border-top:1px solid rgba(255,255,255,.12);padding:18px 0 4px;color:#9fb2c8;font-size:12px;line-height:1.9;}
	.footer-about b{color:#cfd9e8;font-size:13px;margin-right:8px;}
	.footer-about p{display:inline;margin:0;}
	.footer-copy{padding:12px 0 18px;text-align:center;color:#9fb2c8;font-size:12px;line-height:1.9;}
</style>
<footer class="site-footer">
	<div class="container">
		<div class="footer-cols">
			<div class="footer-col">
				<h5>关于小汪航空</h5>
				<ul>
					<li><a href="${ctx}/index.jsp">走进小汪航空</a></li>
					<li><a href="javascript:void(0)">客运运输总条件</a></li>
					<li><a href="javascript:void(0)">货物运输总条件</a></li>
					<li><a href="javascript:void(0)">隐私政策</a></li>
					<li><a href="javascript:void(0)">Cookie政策</a></li>
					<li><a href="javascript:void(0)">儿童个人信息保护规则</a></li>
					<li><a href="javascript:void(0)">营业执照</a></li>
				</ul>
			</div>
			<div class="footer-col">
				<h5>联系我们</h5>
				<ul>
					<li><a href="javascript:void(0)">服务网点</a></li>
					<li><a href="javascript:void(0)">意见反馈</a></li>
					<li><a href="javascript:void(0)">开放平台</a></li>
					<li><a href="javascript:void(0)">服务承诺</a></li>
				</ul>
			</div>
			<div class="footer-col">
				<h5>友情链接</h5>
				<ul>
					<li><a href="javascript:void(0)">中国民航局</a></li>
					<li><a href="javascript:void(0)">国内各大航司</a></li>
					<li><a href="javascript:void(0)">机场集团</a></li>
					<li><a href="javascript:void(0)">民航招聘平台</a></li>
				</ul>
			</div>
			<div class="footer-col">
				<h5>关注我们</h5>
				<ul>
					<li><a href="javascript:void(0)">服务号</a></li>
					<li><a href="javascript:void(0)">订阅号</a></li>
					<li><a href="javascript:void(0)">小程序</a></li>
					<li><a href="javascript:void(0)">官方APP</a></li>
					<li><a href="javascript:void(0)">微博</a></li>
				</ul>
			</div>
		</div>
		<div class="footer-about">
			<b>走进小汪航空</b>
			<p>小汪航空是面向课程设计的模拟航空订票平台，围绕机票查询、在线预订、预选座位、接送机与出行服务、订单管理提供完整业务闭环。平台区分普通旅客与管理员两种角色：旅客可查询航班、购买机票、预选座位、预约出行服务，并在个人中心统一结算支付；管理员可在后台维护航班、用户与订单数据。本站的航班时刻、票价、服务价格、备案号与联系方式均为课设模拟，不代表真实航空公司。</p>
		</div>
		<div class="footer-copy">© 2026 小汪航空 版权所有　|　备案号：琼ICP备00000000号-1（模拟）　|　琼公网安备 46000000000000号（模拟）<br>统一社会信用代码：91460000MOCK00001X（课设模拟，不代表真实航空公司）</div>
	</div>
</footer>
