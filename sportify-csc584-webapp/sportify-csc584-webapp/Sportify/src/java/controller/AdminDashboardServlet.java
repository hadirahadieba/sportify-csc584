package controller;

import dao.CategoryDAO;
import dao.EventDAO;
import dao.RegistrationDAO;
import model.Category;
import model.Event;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.ArrayList;
import java.util.List;

@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private final EventDAO eventDAO = new EventDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user == null || !user.isAdmin()) {
            response.sendRedirect(request.getContextPath() + (user == null ? "/login.jsp" : "/dashboard"));
            return;
        }

        // Only chart categories that still have events
        List<Category> usedCategories = new ArrayList<>();
        for (Category c : categoryDAO.getAll()) {
            if (c.getEventCount() > 0) {
                usedCategories.add(c);
            }
        }

        List<Event> events = eventDAO.getEvents(null, "ALL");
        request.setAttribute("displayName", user.getFullName());
        request.setAttribute("totalEvents", eventDAO.countTotalEvents());
        request.setAttribute("openEvents", eventDAO.countOpenEvents());
        request.setAttribute("closedEvents", eventDAO.countClosedEvents());
        request.setAttribute("totalRegistrations", registrationDAO.countAllRegistrations());
        request.setAttribute("totalUsers", eventDAO.countUsers());
        request.setAttribute("categories", usedCategories);
        request.setAttribute("recentEvents", events.size() > 8 ? events.subList(0, 8) : events);

        request.getRequestDispatcher("/admin-dashboard.jsp").forward(request, response);
    }
}