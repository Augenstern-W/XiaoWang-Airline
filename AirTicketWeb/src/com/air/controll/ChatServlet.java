package com.air.controll;

import com.air.util.AlgoClient;

import javax.servlet.ServletException;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

/**
 * 在线客服接口：前端聊天框 → 这里 → Python 规则问答
 */
public class ChatServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		PrintWriter out = response.getWriter();
		String text = request.getParameter("text");
		if (text == null || text.trim().isEmpty()) {
			out.print("{\"answer\":\"想咨询什么？退票、改签、行李、值机都能问我\"}");
			return;
		}
		// 客服可能走大模型兜底，响应要好几秒，超时给足 20 秒（原来默认 3 秒会误报"服务未启动"）
		String json = AlgoClient.post("/chat", "{\"text\":\"" + escape(text.trim()) + "\"}", 20000);
		out.print(json == null
				? "{\"answer\":\"客服暂时没响应（算法服务可能没启动，或这次回答超时）。请稍后再试；如果一直这样，确认 AirAlgo/algo_server.py 在运行。\"}"
				: json);
	}

	private String escape(String s) {
		return s.replace("\\", "\\\\").replace("\"", "\\\"");
	}
}
