package controller;

import dao.EventDAO;
import model.Event;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.List;

@WebServlet("/explore")
public class ExploreEventsServlet extends HttpServlet {
    private final EventDAO eventDAO = new EventDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        // Check if viewing a single event's details (?id=...)
        String idParam = request.getParameter("id");
        if (idParam != null && !idParam.trim().isEmpty()) {
            try {
                int eventId = Integer.parseInt(idParam.trim());
                Event event = eventDAO.getEventById(eventId);
                if (event != null) {
                    request.setAttribute("event", event);
                    request.getRequestDispatcher("/event-details.jsp").forward(request, response);
                    return;
                }
            } catch (NumberFormatException ignored) {
                // Fall through to the event list if the ID is invalid
            }
        }

        // Otherwise, load the filtered list for explore-events.jsp
        String search = request.getParameter("search");
        String category = request.getParameter("category");

        List<Event> events = eventDAO.getAllEvents(search, category);
        List<String> categories = eventDAO.getAllCategories();

        request.setAttribute("events", events);
        request.setAttribute("categories", categories);
        request.setAttribute("selectedCategory", category != null ? category : "");
        request.setAttribute("searchQuery", search != null ? search : "");

        request.getRequestDispatcher("/explore-events.jsp").forward(request, response);
    }
}