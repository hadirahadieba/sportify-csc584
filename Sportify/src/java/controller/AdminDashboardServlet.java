/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.EventDAO;
import dao.RegistrationDAO;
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

@WebServlet("/admin-dashboard")
public class AdminDashboardServlet extends HttpServlet {
    private final EventDAO eventDAO = new EventDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        User currentUser = (session != null) ? (User) session.getAttribute("user") : null;
        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!currentUser.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        List<Event> allEvents = eventDAO.getEvents(null, "ALL");
        request.setAttribute("displayName", currentUser.getFullName());
        request.setAttribute("totalEvents", eventDAO.countTotalEvents());
        request.setAttribute("openEvents", eventDAO.countOpenEvents());
        request.setAttribute("closedEvents", eventDAO.countClosedEvents());
        request.setAttribute("totalRegistrations", registrationDAO.countAllRegistrations());
        request.setAttribute("totalUsers", eventDAO.countUsers());
        request.setAttribute("recentEvents", allEvents.size() > 8 ? allEvents.subList(0, 8) : allEvents);

        request.getRequestDispatcher("/admin-dashboard.jsp").forward(request, response);
    }
}