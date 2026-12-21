package controller;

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
            response.sendRedirect(request.getContextPath() + "/dashboard");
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
        String action = request.getParameter("action");

        if ("register".equalsIgnoreCase(action)) {
            handleRegister(request, response);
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
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        User user = userDAO.login(email, password);
        if (user == null) {
            session.setAttribute("flash", "Invalid email or password.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        if ("ADMIN".equalsIgnoreCase(user.getRole())) {
            session.setAttribute("flash", "Admin dashboard is not available yet.");
            response.sendRedirect(request.getContextPath() + "/login.jsp");
            return;
        }

        session.setAttribute("user", user);
        response.sendRedirect(request.getContextPath() + "/dashboard");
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
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        if (confirmPassword != null && !password.equals(confirmPassword)) {
            session.setAttribute("flash", "Passwords do not match.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        if (userDAO.emailExists(email)) {
            session.setAttribute("flash", "That email is already registered.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        boolean created = userDAO.register(fullName, email, phone, password);
        if (!created) {
            session.setAttribute("flash", "Registration failed. Check the GlassFish Output tab for database errors.");
            response.sendRedirect(request.getContextPath() + "/register.jsp");
            return;
        }

        session.setAttribute("flash", "Account created! Please sign in.");
        response.sendRedirect(request.getContextPath() + "/login.jsp");
    }
}