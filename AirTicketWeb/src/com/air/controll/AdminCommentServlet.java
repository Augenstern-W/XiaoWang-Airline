package com.air.controll;

import com.air.dao.CommentDao;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.List;

import com.air.model.Comment;

/**
 * 后台 · 舆情报表：评价列表 + 好评率
 */
public class AdminCommentServlet extends HttpServlet {

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
				throws ServletException, IOException {
		List<Comment> list = new CommentDao().findAll();
		int positive = 0, negative = 0, neutral = 0;
		for (Comment c : list) {
			if ("正面".equals(c.getSentiment())) positive++;
			else if ("负面".equals(c.getSentiment())) negative++;
			else neutral++;
		}
		int total = list.size();
		request.setAttribute("comments", list);
		request.setAttribute("total", total);
		request.setAttribute("positive", positive);
		request.setAttribute("negative", negative);
		request.setAttribute("neutral", neutral);
		// 好评率按百分比四舍五入（整数除法会截断：2/3 会显示 66 而不是 67）
		request.setAttribute("positiveRate", total == 0 ? 0 : (int) Math.round(positive * 100.0 / total));
		request.getRequestDispatcher("/admin/comments.jsp").forward(request, response);
	}
}
