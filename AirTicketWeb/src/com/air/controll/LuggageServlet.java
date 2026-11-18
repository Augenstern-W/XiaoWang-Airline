package com.air.controll;

import com.air.util.AlgoClient;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.io.PrintWriter;

/**
 * 行李图像识别：前端把图片转成 base64，这里原样转给 Python 的 YOLO 服务
 */
@WebServlet("/luggage")
public class LuggageServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");
		response.setContentType("application/json; charset=UTF-8");
		PrintWriter out = response.getWriter();
		String body = readBody(request);
		if (body == null || body.trim().isEmpty()) {
			out.print("{\"ok\":false,\"error\":\"没有收到图片\"}");
			return;
		}
		String json = AlgoClient.post("/luggage", body, 60000);
		out.print(json == null
				? "{\"ok\":false,\"error\":\"识别服务不可用：算法服务没启动，或当前环境没装 YOLO 依赖。行李件数可以手动填写。\"}"
				: json);
	}

	@Override
	protected void doGet(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		response.setContentType("application/json; charset=UTF-8");
		response.getWriter().print("{\"ok\":false,\"error\":\"请用 POST 提交图片\"}");
	}

	private String readBody(HttpServletRequest request) throws IOException {
		InputStream in = request.getInputStream();
		ByteArrayOutputStream bos = new ByteArrayOutputStream();
		byte[] buf = new byte[4096];
		int n;
		while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
		in.close();
		return new String(bos.toByteArray(), "UTF-8");
	}
}
