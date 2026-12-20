<%-- 
    Document   : login
    Created on : Dec 20, 2026, 6:34:56 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" %>
<%@ page import="model.User" %>
<%
    if (session.getAttribute("user") != null) {
        response.sendRedirect(request.getContextPath() + "/app?action=dashboard");
        return;
    }
    String flash = (String) session.getAttribute("flash");
    session.removeAttribute("flash");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Sportify | Login</title>
    <link rel="stylesheet" href="<%= request.getContextPath() %>/style.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.1/css/all.min.css">
</head>
<body>
    <main class="auth-wrapper">
        <section class="auth-card">
            <header class="brand-header">
                <span aria-hidden="true">🏃</span>
                <span>Sportify Community</span>
            </header>

            <h2>Welcome Back</h2>
            <p class="subtitle">Sign in to manage or join community sports events</p>

            <% if (flash != null) { %>
                <div class="error-banner" role="alert">
                    <i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
                    <span><%= flash %></span>
                </div>
            <% } %>

            <form method="post" action="<%= request.getContextPath() %>/app">
                <input type="hidden" name="action" value="login">

                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input id="email" type="email" name="email" required autocomplete="username" placeholder="Enter your email">
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input id="password" type="password" name="password" required autocomplete="current-password" placeholder="Enter your password">
                </div>

                <button type="submit" class="btn-primary">Login</button>
            </form>

            <p class="auth-footer">
                Don't have an account?
                <a href="<%= request.getContextPath() %>/register.jsp">Register here</a>
            </p>

            <aside class="auth-footer">
                <p><strong>Storyboard Test Credentials:</strong></p>
                <p>Admin: admin@sportify.com / admin123</p>
            </aside>
        </section>
    </main>
</body>
</html>