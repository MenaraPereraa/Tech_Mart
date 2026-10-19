package lk.menara.techmart.servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;

import java.io.File;
import java.io.IOException;
import java.nio.file.Files;

@WebServlet("/uploads/products/*")
public class ImageServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {

        String fileName = req.getPathInfo();
        if (fileName == null || fileName.equals("/")) {
            serveDefault(req, resp);
            return;
        }

        fileName = fileName.substring(1);

        String deployedPath = getServletContext().getRealPath("/uploads/products");
        File file = new File(deployedPath, fileName);

        if (!file.exists() || !file.isFile()) {
            serveDefault(req, resp);
            return;
        }

        String mimeType = getServletContext().getMimeType(file.getName());
        if (mimeType == null) mimeType = "image/jpeg";

        resp.setContentType(mimeType);
        resp.setContentLengthLong(file.length());
        Files.copy(file.toPath(), resp.getOutputStream());
    }

    private void serveDefault(HttpServletRequest req, HttpServletResponse resp)
            throws ServletException, IOException {
        String deployedPath = getServletContext().getRealPath("/uploads/products");
        File defaultImg = new File(deployedPath, "default.png");

        if (defaultImg.exists()) {
            resp.setContentType("image/png");
            resp.setContentLengthLong(defaultImg.length());
            Files.copy(defaultImg.toPath(), resp.getOutputStream());
        } else {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
        }
    }
}