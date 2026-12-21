package controller;

import dao.EventDAO;
import model.Event;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/dashboard")
public class CustomerDashboardServlet extends HttpServlet {
    private final EventDAO eventDAO = new EventDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;

        // If login isn't wired up yet, use Ali (userId = 2) for testing
        int userId = (currentUser != null) ? currentUser.getUserId() : 2;
        String displayName = (currentUser != null) ? currentUser.getFullName() : "Ali bin Abu";

        int totalEvents = eventDAO.countTotalEvents();
        int openEvents = eventDAO.countOpenEvents();
        int myRegistrations = eventDAO.countUserRegistrations(userId);
        List<Event> recentRegistrations = eventDAO.getUserRecentRegistrations(userId);
        List<Event> recommendedEvents = eventDAO.getEvents(null, "ALL");

        request.setAttribute("displayName", displayName);
        request.setAttribute("totalEvents", totalEvents);
        request.setAttribute("openEvents", openEvents);
        request.setAttribute("myRegistrations", myRegistrations);
        request.setAttribute("recentRegistrations", recentRegistrations);
        request.setAttribute("recommendedEvents", recommendedEvents);

        request.getRequestDispatcher("/user-dashboard.jsp").forward(request, response);
    }
}