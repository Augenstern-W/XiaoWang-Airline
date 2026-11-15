package com.air.util;

import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.Part;
import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.Locale;
import java.util.UUID;

/**
 * 图片上传工具：将表单中的图片 Part 保存到 web 应用 /upload/intro 目录，
 * 返回相对于应用上下文的访问路径；未选择文件时保留原路径。
 */
public class UploadUtil {

	private static final String SAVE_DIR = "upload/intro";

	/**
	 * 保存指定字段的图片。
	 * @param request     请求对象（multipart/form-data）
	 * @param fieldName   表单图片字段名
	 * @param existingPath 原图片路径，未上传新图时原样返回
	 * @return 可在页面访问的相对路径，如 upload/intro/xxx.jpg
	 */
	public static String saveImage(HttpServletRequest request, String fieldName, String existingPath) {
		try {
			Part part = request.getPart(fieldName);
			if (part == null) return existingPath;

			String fileName = resolveFileName(part);
			if (fileName == null || fileName.isEmpty()) return existingPath;

			String suffix = getSuffix(fileName);
			if (!isImage(suffix)) return existingPath;

			String realDir = request.getServletContext().getRealPath("/" + SAVE_DIR);
			File dir = new File(realDir);
			if (!dir.exists()) dir.mkdirs();

			String newName = System.currentTimeMillis() + "_" + UUID.randomUUID().toString().substring(0, 8) + suffix;
			File file = new File(dir, newName);

			try (InputStream in = part.getInputStream(); OutputStream out = new FileOutputStream(file)) {
				byte[] buffer = new byte[4096];
				int len;
				while ((len = in.read(buffer)) != -1) {
					out.write(buffer, 0, len);
				}
			}
			return SAVE_DIR + "/" + newName;
		} catch (Exception e) {
			e.printStackTrace();
			return existingPath;
		}
	}

	/** 从 content-disposition 头解析文件名（兼容 Servlet 3.0，不使用 getSubmittedFileName） */
	private static String resolveFileName(Part part) {
		String cd = part.getHeader("content-disposition");
		if (cd == null) return null;
		for (String token : cd.split(";")) {
			token = token.trim();
			if (token.startsWith("filename=")) {
				String name = token.substring(token.indexOf('=') + 1).replace("\"", "").trim();
				// 兼容浏览器传入的完整路径
				int slash = Math.max(name.lastIndexOf('/'), name.lastIndexOf('\\'));
				if (slash >= 0) name = name.substring(slash + 1);
				return name;
			}
		}
		return null;
	}

	private static String getSuffix(String fileName) {
		int dot = fileName.lastIndexOf('.');
		return dot >= 0 ? fileName.substring(dot).toLowerCase(Locale.ROOT) : "";
	}

	private static boolean isImage(String suffix) {
		return ".jpg".equals(suffix) || ".jpeg".equals(suffix) || ".png".equals(suffix)
				|| ".gif".equals(suffix) || ".bmp".equals(suffix);
	}
}
