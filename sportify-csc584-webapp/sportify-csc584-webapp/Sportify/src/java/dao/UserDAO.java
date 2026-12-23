package dao;

import model.User;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;

public class UserDAO {

    public User login(String email, String password) {
        String sql = "SELECT USER_ID, USER_FULLNAME, USER_EMAIL, USER_PHONE, USER_ROLE "
                   + "FROM \"USER\" WHERE LOWER(USER_EMAIL) = ? AND USER_PASSWORD = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            ps.setString(2, password);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return new User(
                        rs.getInt("USER_ID"),
                        rs.getString("USER_FULLNAME"),
                        rs.getString("USER_EMAIL"),
                        rs.getString("USER_PHONE"),
                        rs.getString("USER_ROLE")
                    );
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public boolean emailExists(String email) {
        String sql = "SELECT 1 FROM \"USER\" WHERE LOWER(USER_EMAIL) = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            try (ResultSet rs = ps.executeQuery()) {
                return rs.next();
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public boolean register(String fullName, String email, String phone, String password) {
        String sql = "INSERT INTO \"USER\" (USER_EMAIL, USER_FULLNAME, USER_PASSWORD, USER_PHONE, USER_ROLE) "
                   + "VALUES (?, ?, ?, ?, 'MEMBER')";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, email.trim().toLowerCase());
            ps.setString(2, fullName.trim());
            ps.setString(3, password);
            ps.setString(4, phone != null ? phone.trim() : "");
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }
}
