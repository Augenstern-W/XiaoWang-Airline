package com.air.util;

import java.io.ByteArrayOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.net.HttpURLConnection;
import java.net.URL;

/**
 * 算法服务客户端：JavaWeb 通过 HTTP 调 Python 服务，业务与算法解耦
 */
public class AlgoClient {

	private static final String BASE = "http://127.0.0.1:5000";

	/** 发 POST，正常返回响应体，服务没起来返回 null */
	public static String post(String path, String json) {
		return post(path, json, 3000);
	}

	/** 图片识别这类慢接口单独给长超时 */
	public static String post(String path, String json, int readTimeout) {
		HttpURLConnection con = null;
		try {
			con = (HttpURLConnection) new URL(BASE + path).openConnection();
			con.setRequestMethod("POST");
			con.setConnectTimeout(2000);
			con.setReadTimeout(readTimeout);
			con.setDoOutput(true);
			con.setRequestProperty("Content-Type", "application/json; charset=utf-8");
			byte[] body = json.getBytes("UTF-8");
			con.setRequestProperty("Content-Length", String.valueOf(body.length));
			OutputStream os = con.getOutputStream();
			os.write(body);
			os.flush();
			os.close();
			if (con.getResponseCode() != 200) return null;
			InputStream in = con.getInputStream();
			ByteArrayOutputStream bos = new ByteArrayOutputStream();
			byte[] buf = new byte[4096];
			int n;
			while ((n = in.read(buf)) > 0) bos.write(buf, 0, n);
			in.close();
			return new String(bos.toByteArray(), "UTF-8");
		} catch (Exception e) {
			return null;
		} finally {
			if (con != null) con.disconnect();
		}
	}
}
