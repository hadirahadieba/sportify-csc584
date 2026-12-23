/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package controller;

import dao.CategoryDAO;
import model.User;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;

@WebServlet("/manage-categories")
public class ManageCategoriesServlet extends HttpServlet {
    private final CategoryDAO categoryDAO = new CategoryDAO();

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        if (!isAdmin(request, response)) return;

        request.setAttribute("categories", categoryDAO.getAll());
        request.getRequestDispatcher("/manage-categories.jsp").forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (!isAdmin(request, response)) return;

        String action = request.getParameter("action");
        String name = trim(request.getParameter("categoryName"));
        String description = trim(request.getParameter("categoryDescription"));
        int id = parseId(request.getParameter("categoryId"));
        boolean valid = !name.isEmpty() && name.length() <= 50 && description.length() <= 255;
        boolean ok = false;
        String success = "";
        String failure = "";

        if ("create".equals(action)) {
            ok = valid && categoryDAO.create(name, description);
            success = "Category added.";
            failure = "Could not add category. The name is required and must be unique.";
        } else if ("update".equals(action)) {
            ok = valid && categoryDAO.update(id, name, description);
            success = "Category updated.";
            failure = "Could not update category. The name is required and must be unique.";
        } else if ("delete".equals(action)) {
            ok = categoryDAO.delete(id);
            success = "Category deleted.";
            failure = "Could not delete. Move or delete the events in this category first.";
        }

        HttpSession session = request.getSession();
        session.setAttribute("flash", ok ? success : failure);
        session.setAttribute("flashType", ok ? "success" : "error");
        response.sendRedirect(request.getContextPath() + "/manage-categories");
    }

    private boolean isAdmin(HttpServletRequest request, HttpServletResponse response) throws IOException {
        HttpSession session = request.getSession(false);
        User user = (session != null) ? (User) session.getAttribute("user") : null;
        if (user != null && user.isAdmin()) return true;
        response.sendRedirect(request.getContextPath() + (user == null ? "/login.jsp" : "/dashboard"));
        return false;
    }

    private String trim(String s) {
        return s == null ? "" : s.trim();
    }

    private int parseId(String s) {
        try {
            return Integer.parseInt(s);
        } catch (NumberFormatException e) {
            return -1;
        }
    }
}