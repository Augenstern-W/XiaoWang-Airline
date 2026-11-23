<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
	// 服务大厅统一为左侧分组侧边栏布局，默认进入航班时刻表
	response.sendRedirect(request.getContextPath() + "/service.jsp?code=timetable");
%>
