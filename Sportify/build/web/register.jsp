<%-- 
    Document   : register
    Created on : Dec 20, 2026, 6:39:51 PM
    Author     : irdin
--%>

<%@ page contentType="text/html;charset=UTF-8" %>
<%
    String flash = (String) session.getAttribute("flash");
    session.removeAttribute("flash");
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <title>Register | Sportify</title>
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

            <p class="subtitle">Create a member account to join community sports events</p>

            <% if (flash != null) { %>
                <div class="error-banner" role="alert">
                    <i class="fa-solid fa-circle-exclamation" aria-hidden="true"></i>
                    <span><%= flash %></span>
                </div>
            <% } %>

            <form method="post" action="<%= request.getContextPath() %>/app" onsubmit="return checkPasswords()">
                <input type="hidden" name="action" value="register">

                <div class="form-group">
                    <label for="fullName">Full Name</label>
                    <input id="fullName" type="text" name="fullName" required maxlength="100" placeholder="e.g. Siti Aminah">
                </div>

                <div class="form-group">
                    <label for="email">Email Address</label>
                    <input id="email" type="email" name="email" required placeholder="e.g. siti@sportify.com">
                </div>

                <div class="form-group">
                    <label for="phone">Phone Number</label>
                    <input id="phone" type="tel" name="phone" maxlength="20" placeholder="e.g. 012-3456789">
                </div>

                <div class="form-group">
                    <label for="password">Password</label>
                    <input id="password" type="password" name="password" minlength="4" required placeholder="Minimum 4 characters" aria-describedby="pwmsg">
                </div>

                <div class="form-group">
                    <label for="confirmPassword">Confirm Password</label>
                    <input id="confirmPassword" type="password" name="confirmPassword" minlength="4" required placeholder="Re enter your password" aria-describedby="pwmsg">
                </div>

                <p id="pwmsg" class="error-banner" style="display:none;" role="status" aria-live="polite"></p>

                <button type="submit" class="btn-primary">Create Account</button>
            </form>

            <p class="auth-footer">
                Already have an account?
                <a href="<%= request.getContextPath() %>/login.jsp">Login here</a>
            </p>
        </section>
    </main>

    <script>
        function checkPasswords() {
            var pw = document.getElementById("password").value;
            var cpw = document.getElementById("confirmPassword").value;
            var msg = document.getElementById("pwmsg");
            if (pw !== cpw) {
                msg.textContent = "Passwords do not match";
                msg.style.display = "flex";
                return false;
            }
            msg.textContent = "";
            msg.style.display = "none";
            return true;
        }
    </script>
</body>
</html>