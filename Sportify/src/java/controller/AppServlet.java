package controller;

import dao.RegistrationDAO;
import dao.UserDAO;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/app")
public class AppServlet extends HttpServlet {
    private final UserDAO userDAO = new UserDAO();
    private final RegistrationDAO registrationDAO = new RegistrationDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String action = request.getParameter("action");

        if ("logout".equalsIgnoreCase(action)) {
            HttpSession session = request.getSession(false);
            if (session != null) {
                session.invalidate();
            }
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if ("dashboard".equalsIgnoreCase(action)) {
            HttpSession session = request.getSession(false);
            User currentUser = (session != null) ? (User) session.getAttribute("user") : null;
            if (currentUser == null) {
                response.sendRedirect(request.getContextPath() + "/login.jsp");
                return;
            }
            String target = currentUser.isAdmin() ? "/admin-dashboard" : "/dashboard";
            response.sendRedirect(request.getContextPath() + target);
            return;
        }

        if ("explore".equalsIgnoreCase(action)) {
            response.sendRedirect(request.getContextPath() + "/explore");
            return;
        }

        if ("register".equalsIgnoreCase(action)) {
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        String action = request.getParameter("action");

        if ("register".equalsIgnoreCase(action)) {
            handleRegister(request, response);
        } else if ("updateRegistrationStatus".equalsIgnoreCase(action)) {
            handleUpdateRegistrationStatus(request, response);
        } else if ("createEvent".equalsIgnoreCase(action)
                || "updateEvent".equalsIgnoreCase(action)
                || "toggleEventStatus".equalsIgnoreCase(action)
                || "deleteEvent".equalsIgnoreCase(action)) {
            request.getRequestDispatcher("/manage-events").forward(request, response);
        } else {
            handleLogin(request, response);
        }
    }

    private void handleLogin(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String email = request.getParameter("email");
        String password = request.getParameter("password");
        HttpSession session = request.getSession(true);

        if (email == null || password == null || email.trim().isEmpty() || password.isEmpty()) {
            session.setAttribute("flash", "Please enter both email and password.");
            session.setAttribute("flashType", "error");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = userDAO.login(email.trim(), password);
        if (user == null) {
            session.setAttribute("flash", "Invalid email or password.");
            session.setAttribute("flashType", "error");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        session.setAttribute("user", user);

        if (user.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/admin-dashboard");
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    private void handleUpdateRegistrationStatus(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        HttpSession session = request.getSession(true);
        User currentUser = (User) session.getAttribute("user");

        if (currentUser == null) {
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }
        if (!currentUser.isAdmin()) {
            response.sendRedirect(request.getContextPath() + "/dashboard");
            return;
        }

        String regIdParam = request.getParameter("registrationId");
        String status = request.getParameter("status");
        boolean ok = false;

        if (regIdParam != null && status != null) {
            try {
                int regId = Integer.parseInt(regIdParam.trim());
                String normalizedStatus = status.trim().toUpperCase();
                if ("CONFIRMED".equals(normalizedStatus)
                        || "PENDING".equals(normalizedStatus)
                        || "CANCELLED".equals(normalizedStatus)) {
                    ok = registrationDAO.updateStatus(regId, normalizedStatus);
                    status = normalizedStatus;
                }
            } catch (NumberFormatException ignored) {
                ok = false;
            }
        }

        session.setAttribute("flash", ok
                ? "Registration marked as " + status + "."
                : "Failed to update registration status.");
        session.setAttribute("flashType", ok ? "success" : "error");
        response.sendRedirect(request.getContextPath() + "/manage-registrations");
    }

    private void handleRegister(HttpServletRequest request, HttpServletResponse response)
            throws IOException {
        String fullName = request.getParameter("fullName");
        String email = request.getParameter("email");
        String phone = request.getParameter("phone");
        String password = request.getParameter("password");
        String confirmPassword = request.getParameter("confirmPassword");
        HttpSession session = request.getSession(true);

        if (fullName == null || fullName.trim().isEmpty()
                || email == null || email.trim().isEmpty()
                || password == null || password.isEmpty()) {
            session.setAttribute("flash", "Please fill in all required fields.");
            session.setAttribute("flashType", "error");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        if (confirmPassword != null && !password.equals(confirmPassword)) {
            session.setAttribute("flash", "Passwords do not match.");
            session.setAttribute("flashType", "error");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        if (userDAO.emailExists(email.trim())) {
            session.setAttribute("flash", "That email is already registered.");
            session.setAttribute("flashType", "error");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        boolean created = userDAO.register(fullName.trim(), email.trim(), phone != null ? phone.trim() : "", password);
        if (!created) {
            session.setAttribute("flash", "Registration failed. Check the GlassFish Output tab for database errors.");
            session.setAttribute("flashType", "error");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        session.setAttribute("flash", "Account created! Please sign in.");
        session.setAttribute("flashType", "success");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}
