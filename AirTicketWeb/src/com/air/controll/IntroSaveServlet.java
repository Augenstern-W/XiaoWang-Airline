package com.air.controll;

import com.air.dao.IntroDao;
import com.air.model.Intro;
import com.air.util.UploadUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;

/**
 * 后台简介保存：新增 / 编辑，含三张图片本地上传
 */
@MultipartConfig(maxFileSize = 5 * 1024 * 1024, maxRequestSize = 15 * 1024 * 1024)
@WebServlet("/admin/introSave")
public class IntroSaveServlet extends HttpServlet {

	@Override
	protected void doPost(HttpServletRequest request, HttpServletResponse response)
			throws ServletException, IOException {
		request.setCharacterEncoding("UTF-8");

		String idParam = request.getParameter("id");
		String title = request.getParameter("title");
		String subtitle = request.getParameter("subtitle");

		IntroDao dao = new IntroDao();
		Intro intro;

		if (idParam != null && !idParam.trim().isEmpty()) {
			// 编辑：先取原图，未上传新图时保留
			int id = Integer.parseInt(idParam.trim());
			intro = dao.findById(id);
			if (intro == null) {
				response.sendRedirect(request.getContextPath() + "/admin/intros");
				return;
			}
			intro.setTitle(title);
			intro.setSubtitle(subtitle);
			intro.setImg1(UploadUtil.saveImage(request, "img1", intro.getImg1()));
			intro.setImg2(UploadUtil.saveImage(request, "img2", intro.getImg2()));
			intro.setImg3(UploadUtil.saveImage(request, "img3", intro.getImg3()));
			dao.update(intro);
		} else {
			intro = new Intro();
			intro.setTitle(title);
			intro.setSubtitle(subtitle);
			intro.setImg1(UploadUtil.saveImage(request, "img1", null));
			intro.setImg2(UploadUtil.saveImage(request, "img2", null));
			intro.setImg3(UploadUtil.saveImage(request, "img3", null));
			dao.add(intro);
		}

		response.sendRedirect(request.getContextPath() + "/admin/intros");
	}
}
