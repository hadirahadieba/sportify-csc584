/*
 * To change this license header, choose License Headers in Project Properties.
 * To change this template file, choose Tools | Templates
 * and open the template in the editor.
 */
package dao;

import model.Registration;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class RegistrationDAO {

    public int countAllRegistrations() {
        String sql = "SELECT COUNT(*) FROM REGISTRATION";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    public List<Registration> getRegistrationsForAdmin(String search, String eventId, String status) {
        List<Registration> rows = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT r.REGISTRATION_ID, r.USER_ID, r.EVENT_ID, r.REGISTRATION_DATE, r.REGISTRATION_STATUS, " +
            "u.USER_FULLNAME, u.USER_EMAIL, e.EVENT_NAME " +
            "FROM REGISTRATION r " +
            "JOIN \"USER\" u ON r.USER_ID = u.USER_ID " +
            "JOIN EVENT e ON r.EVENT_ID = e.EVENT_ID WHERE 1=1 "
        );

        List<Object> params = new ArrayList<>();
        if (search != null && !search.trim().isEmpty()) {
            sql.append("AND (LOWER(u.USER_FULLNAME) LIKE ? OR LOWER(u.USER_EMAIL) LIKE ?) ");
            String kw = "%" + search.trim().toLowerCase() + "%";
            params.add(kw);
            params.add(kw);
        }
        if (eventId != null && !eventId.trim().isEmpty() && !"ALL".equalsIgnoreCase(eventId.trim())) {
            try {
                int parsedEventId = Integer.parseInt(eventId.trim());
                sql.append("AND r.EVENT_ID = ? ");
                params.add(parsedEventId);
            } catch (NumberFormatException ignored) {
                // Ignore non-numeric eventId filter
            }
        }
        if (status != null && !status.trim().isEmpty() && !"ALL".equalsIgnoreCase(status.trim())) {
            sql.append("AND UPPER(r.REGISTRATION_STATUS) = ? ");
            params.add(status.trim().toUpperCase());
        }
        sql.append("ORDER BY r.REGISTRATION_DATE DESC, r.REGISTRATION_ID DESC");

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setObject(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    Registration r = new Registration();
                    r.setRegistrationId(rs.getInt("REGISTRATION_ID"));
                    r.setUserId(rs.getInt("USER_ID"));
                    r.setEventId(rs.getInt("EVENT_ID"));
                    r.setParticipantName(rs.getString("USER_FULLNAME"));
                    r.setEmail(rs.getString("USER_EMAIL"));
                    r.setEventName(rs.getString("EVENT_NAME"));
                    r.setRegistrationDate(rs.getTimestamp("REGISTRATION_DATE"));
                    r.setStatus(rs.getString("REGISTRATION_STATUS"));
                    rows.add(r);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return rows;
    }

    public boolean updateStatus(int registrationId, String status) {
        String sql = "UPDATE REGISTRATION SET REGISTRATION_STATUS = ? WHERE REGISTRATION_ID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, registrationId);
            return ps.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return false;
    }

    public Registration findById(int registrationId) {
        String sql = "SELECT REGISTRATION_ID, USER_ID, EVENT_ID, REGISTRATION_DATE, REGISTRATION_STATUS " +
                     "FROM REGISTRATION WHERE REGISTRATION_ID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, registrationId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    Registration r = new Registration();
                    r.setRegistrationId(rs.getInt("REGISTRATION_ID"));
                    r.setUserId(rs.getInt("USER_ID"));
                    r.setEventId(rs.getInt("EVENT_ID"));
                    r.setRegistrationDate(rs.getTimestamp("REGISTRATION_DATE"));
                    r.setStatus(rs.getString("REGISTRATION_STATUS"));
                    return r;
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }
}