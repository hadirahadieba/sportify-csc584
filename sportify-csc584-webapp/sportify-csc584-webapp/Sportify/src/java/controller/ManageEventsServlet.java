/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.EventDAO;
import model.Event;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import javax.servlet.http.Part;
import java.io.File;
import java.io.IOException;
import java.io.InputStream;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.Paths;
import java.nio.file.StandardCopyOption;
import java.sql.Date;
import java.sql.Time;
import java.util.Locale;
import java.util.UUID;

@WebServlet("/manage-events")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024,      // 1 MB
    maxFileSize = 5 * 1024 * 1024,         // 5 MB
    maxRequestSize = 10 * 1024 * 1024     // 10 MB
)
public class ManageEventsServlet extends HttpServlet {
    private final EventDAO eventDAO = new EventDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        User currentUser = requireAdmin(request, response);
        if (currentUser == null) return;

        setNoCacheHeaders(response);

        String editIdParam = request.getParameter("editId");
        if (editIdParam != null && !editIdParam.trim().isEmpty()) {
            try {
                request.setAttribute("editingEvent", eventDAO.getEventById(Integer.parseInt(editIdParam.trim())));
            } catch (NumberFormatException ignored) {
            }
        }

        String search = request.getParameter("search");
        String category = request.getParameter("category");
        String status = request.getParameter("status");

        request.setAttribute("events", eventDAO.getEventsFiltered(search, category, status));
        request.setAttribute("categories", eventDAO.getAllCategories());
        request.setAttribute("searchQuery", search != null ? search : "");
        request.setAttribute("selectedCategory", category != null ? category : "ALL");
        request.setAttribute("selectedStatus", status != null ? status : "ALL");

        request.getRequestDispatcher("/manage-events.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        User currentUser = requireAdmin(request, response);
        if (currentUser == null) return;

        HttpSession session = request.getSession(true);
        String action = request.getParameter("action");

        if ("createEvent".equals(action) || "updateEvent".equals(action)) {
            Event e = new Event();
            boolean isUpdate = "updateEvent".equals(action);
            if (isUpdate) {
                e.setEventId(parseIntSafe(request.getParameter("eventId"), 0));
            }
            e.setCreatedBy(currentUser.getUserId());
            e.setCategoryId(eventDAO.resolveCategoryId(request.getParameter("categoryName")));
            e.setEventName(trimOrEmpty(request.getParameter("eventName")));
            e.setEventDescription(trimOrEmpty(request.getParameter("eventDescription")));
            e.setEventVenue(trimOrEmpty(request.getParameter("eventVenue")));
            e.setMaxParticipants(Math.max(1, parseIntSafe(request.getParameter("maxParticipants"), 50)));
            e.setEventStatus("CLOSED".equalsIgnoreCase(request.getParameter("eventStatus")) ? "CLOSED" : "OPEN");
            e.setEventDate(parseDateSafe(request.getParameter("eventDate")));
            e.setEventTime(parseTimeSafe(request.getParameter("eventTime")));

            String existingImageUrl = trimOrEmpty(request.getParameter("existingImageUrl"));
            String uploadedImageUrl = saveUploadedImage(request);
            e.setEventImageUrl(uploadedImageUrl != null ? uploadedImageUrl : existingImageUrl);

            boolean ok = isUpdate ? eventDAO.updateEvent(e) : eventDAO.createEvent(e);
            session.setAttribute("flash", ok ? "Event saved." : "Unable to save event.");
            session.setAttribute("flashType", ok ? "success" : "error");
        } else if ("toggleEventStatus".equals(action)) {
            int eventId = parseIntSafe(request.getParameter("eventId"), -1);
            String nextStatus = "CLOSED".equalsIgnoreCase(request.getParameter("nextStatus")) ? "CLOSED" : "OPEN";
            boolean ok = eventId > 0 && eventDAO.updateEventStatus(eventId, nextStatus);
            session.setAttribute("flash", ok ? "Event marked " + nextStatus + "." : "Failed to update event status.");
            session.setAttribute("flashType", ok ? "success" : "error");
        } else if ("deleteEvent".equals(action)) {
            int eventId = parseIntSafe(request.getParameter("eventId"), -1);
            boolean ok = eventId > 0 && eventDAO.deleteEvent(eventId);
            session.setAttribute("flash", ok ? "Event deleted." : "Failed to delete event.");
            session.setAttribute("flashType", ok ? "success" : "error");
        }

        setNoCacheHeaders(response);
        response.sendRedirect(request.getContextPath() + "/manage-events");
    }

    private void setNoCacheHeaders(HttpServletResponse response) {
        response.setHeader("Cache-Control", "no-cache, no-store, must-revalidate");
        response.setHeader("Pragma", "no-cache");
        response.setDateHeader("Expires", 0);
    }

    private String saveUploadedImage(HttpServletRequest request) throws IOException, ServletException {
        Part filePart = request.getPart("eventImageFile");
        if (filePart == null || filePart.getSize() <= 0) {
            return null;
        }

        String contentType = filePart.getContentType();
        if (contentType == null || !contentType.toLowerCase(Locale.ROOT).startsWith("image/")) {
            return null;
        }

        String submittedName = Paths.get(filePart.getSubmittedFileName()).getFileName().toString();
        String ext = ".jpg";
        int dot = submittedName.lastIndexOf('.');
        if (dot >= 0) {
            String candidate = submittedName.substring(dot).toLowerCase(Locale.ROOT);
            if (candidate.matches("\\.(jpg|jpeg|png|gif|webp)")) {
                ext = candidate;
            }
        }

        File uploadDir = new File(EventImageServlet.UPLOAD_DIR);
        if (!uploadDir.exists() && !uploadDir.mkdirs()) {
            return null;
        }

        String fileName = UUID.randomUUID().toString() + ext;
        Path target = new File(uploadDir, fileName).toPath();

        try (InputStream in = filePart.getInputStream()) {
            Files.copy(in, target, StandardCopyOption.REPLACE_EXISTING);
        }

        return "event-image?file=" + fileName;
    }

    private User requireAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return null;
        }
        if (!currentUser.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return null;
        }
        return currentUser;
    }

    private Date parseDateSafe(String val) {
        try {
            return (val != null && !val.trim().isEmpty()) ? Date.valueOf(val.trim()) : new Date(System.currentTimeMillis());
        } catch (IllegalArgumentException e) {
            return new Date(System.currentTimeMillis());
        }
    }

    private Time parseTimeSafe(String val) {
        if (val == null || val.trim().isEmpty()) return Time.valueOf("08:00:00");
        String t = val.trim();
        if (t.matches("\\d{2}:\\d{2}")) t = t + ":00";
        try {
            return Time.valueOf(t);
        } catch (IllegalArgumentException e) {
            return Time.valueOf("08:00:00");
        }
    }

    private int parseIntSafe(String val, int fallback) {
        try {
            return Integer.parseInt(val.trim());
        } catch (Exception e) {
            return fallback;
        }
    }

    private String trimOrEmpty(String s) {
        return s != null ? s.trim() : "";
    }
}