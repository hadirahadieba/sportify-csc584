/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Category;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class CategoryDAO {

    public List<Category> getAll() {
        List<Category> list = new ArrayList<>();
        String sql = "SELECT c.CATEGORY_ID, c.CATEGORY_NAME, c.CATEGORY_DESCRIPTION, "
                + "(SELECT COUNT(*) FROM EVENT e WHERE e.CATEGORY_ID = c.CATEGORY_ID) AS EVENT_COUNT "
                + "FROM CATEGORY c ORDER BY c.CATEGORY_NAME";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                Category c = new Category();
                c.setCategoryId(rs.getInt("CATEGORY_ID"));
                c.setCategoryName(rs.getString("CATEGORY_NAME"));
                c.setCategoryDescription(rs.getString("CATEGORY_DESCRIPTION"));
                c.setEventCount(rs.getInt("EVENT_COUNT"));
                list.add(c);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean create(String name, String description) {
        return execute("INSERT INTO CATEGORY (CATEGORY_NAME, CATEGORY_DESCRIPTION) VALUES (?, ?)",
                name, description);
    }

    public boolean update(int id, String name, String description) {
        return execute("UPDATE CATEGORY SET CATEGORY_NAME = ?, CATEGORY_DESCRIPTION = ? WHERE CATEGORY_ID = ?",
                name, description, id);
    }

    public boolean delete(int id) {
        return execute("DELETE FROM CATEGORY WHERE CATEGORY_ID = ?", id);
    }

    private boolean execute(String sql, Object... params) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            for (int i = 0; i < params.length; i++) {
                ps.setObject(i + 1, params[i]);
            }
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
