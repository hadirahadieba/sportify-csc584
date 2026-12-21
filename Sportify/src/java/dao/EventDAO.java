package dao;

import model.Event;
import util.DBConnection;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.List;

public class EventDAO {

    public List<String> getAllCategoryNames() {
        List<String> categories = new ArrayList<>();
        String sql = "SELECT CATEGORY_NAME FROM CATEGORY ORDER BY CATEGORY_NAME";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            while (rs.next()) {
                categories.add(rs.getString("CATEGORY_NAME"));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return categories;
    }

    public List<Event> getEvents(String search, String category) {
        List<Event> list = new ArrayList<>();
        StringBuilder sql = new StringBuilder(
            "SELECT e.*, c.CATEGORY_NAME, " +
            "(SELECT COUNT(*) FROM REGISTRATION r WHERE r.EVENT_ID = e.EVENT_ID AND r.REGISTRATION_STATUS = 'CONFIRMED') AS REG_COUNT " +
            "FROM EVENT e JOIN CATEGORY c ON e.CATEGORY_ID = c.CATEGORY_ID WHERE 1=1 "
        );

        List<String> params = new ArrayList<>();
        if (search != null && !search.trim().isEmpty()) {
            sql.append("AND (LOWER(e.EVENT_NAME) LIKE ? OR LOWER(e.EVENT_VENUE) LIKE ?) ");
            String kw = "%" + search.trim().toLowerCase() + "%";
            params.add(kw);
            params.add(kw);
        }
        if (category != null && !category.trim().isEmpty() && !"ALL".equalsIgnoreCase(category)) {
            sql.append("AND c.CATEGORY_NAME = ? ");
            params.add(category.trim());
        }
        sql.append("ORDER BY e.EVENT_DATE ASC, e.EVENT_TIME ASC");

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql.toString())) {
            for (int i = 0; i < params.size(); i++) {
                ps.setString(i + 1, params.get(i));
            }
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapEvent(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public Event getEventById(int eventId) {
        String sql =
            "SELECT e.*, c.CATEGORY_NAME, " +
            "(SELECT COUNT(*) FROM REGISTRATION r WHERE r.EVENT_ID = e.EVENT_ID AND r.REGISTRATION_STATUS = 'CONFIRMED') AS REG_COUNT " +
            "FROM EVENT e JOIN CATEGORY c ON e.CATEGORY_ID = c.CATEGORY_ID " +
            "WHERE e.EVENT_ID = ?";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) {
                    return mapEvent(rs);
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return null;
    }

    public List<Event> getAllEvents(String search, String category) {
        return getEvents(search, category);
    }

    public List<String> getAllCategories() {
        return getAllCategoryNames();
    }

    public List<Event> getUserRecentRegistrations(int userId) {
        List<Event> list = new ArrayList<>();
        String sql =
            "SELECT e.*, c.CATEGORY_NAME, " +
            "(SELECT COUNT(*) FROM REGISTRATION r2 WHERE r2.EVENT_ID = e.EVENT_ID AND r2.REGISTRATION_STATUS = 'CONFIRMED') AS REG_COUNT " +
            "FROM REGISTRATION r " +
            "JOIN EVENT e ON r.EVENT_ID = e.EVENT_ID " +
            "JOIN CATEGORY c ON e.CATEGORY_ID = c.CATEGORY_ID " +
            "WHERE r.USER_ID = ? " +
            "ORDER BY r.REGISTRATION_DATE DESC";

        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                while (rs.next()) {
                    list.add(mapEvent(rs));
                }
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public int countOpenEvents() {
        return countSingle("SELECT COUNT(*) FROM EVENT WHERE EVENT_STATUS = 'OPEN'");
    }

    public int countTotalEvents() {
        return countSingle("SELECT COUNT(*) FROM EVENT");
    }

    public int countUserRegistrations(int userId) {
        String sql = "SELECT COUNT(*) FROM REGISTRATION WHERE USER_ID = ? AND REGISTRATION_STATUS = 'CONFIRMED'";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, userId);
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private int countSingle(String sql) {
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql);
             ResultSet rs = ps.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 0;
    }

    private Event mapEvent(ResultSet rs) throws SQLException {
        Event e = new Event();
        e.setEventId(rs.getInt("EVENT_ID"));
        e.setCategoryId(rs.getInt("CATEGORY_ID"));
        e.setCategoryName(rs.getString("CATEGORY_NAME"));
        e.setCreatedBy(rs.getInt("CREATED_BY"));
        e.setEventName(rs.getString("EVENT_NAME"));
        e.setEventDescription(rs.getString("EVENT_DESCRIPTION"));
        e.setEventDate(rs.getDate("EVENT_DATE"));
        e.setEventTime(rs.getTime("EVENT_TIME"));
        e.setEventVenue(rs.getString("EVENT_VENUE"));
        e.setMaxParticipants(rs.getInt("MAX_PARTICIPANTS"));
        e.setRegisteredCount(rs.getInt("REG_COUNT"));
        e.setEventStatus(rs.getString("EVENT_STATUS"));
        e.setEventImageUrl(rs.getString("EVENT_IMAGE_URL"));
        return e;
    }
}