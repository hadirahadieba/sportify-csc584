/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.File;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;

@WebServlet("/event-image")
public class EventImageServlet extends HttpServlet {

    public static final String UPLOAD_DIR =
            System.getProperty("user.home") + File.separator + "sportify-uploads" + File.separator + "events";

    @Override
    protected void doGet(HttpServletRequest req, HttpServletResponse resp) throws IOException {
        String file = req.getParameter("file");
        if (file == null || file.trim().isEmpty()) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String safeName = Paths.get(file).getFileName().toString();
        Path target = Paths.get(UPLOAD_DIR, safeName).normalize();
        if (!target.startsWith(Paths.get(UPLOAD_DIR).normalize()) || !Files.exists(target)) {
            resp.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String mime = getServletContext().getMimeType(safeName);
        resp.setContentType(mime != null ? mime : "application/octet-stream");
        Files.copy(target, resp.getOutputStream());
    }
}
