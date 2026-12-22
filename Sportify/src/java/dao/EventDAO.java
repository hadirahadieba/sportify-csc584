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
    
    public int countClosedEvents() {
    return countSingle("SELECT COUNT(*) FROM EVENT WHERE EVENT_STATUS = 'CLOSED'");
    }

    public int countUsers() {
        return countSingle("SELECT COUNT(*) FROM \"USER\"");
    }

    public int resolveCategoryId(String categoryName) {
        if (categoryName == null || categoryName.trim().isEmpty()) return 1;
        String selectSql = "SELECT CATEGORY_ID FROM CATEGORY WHERE LOWER(CATEGORY_NAME) = LOWER(?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(selectSql)) {
            ps.setString(1, categoryName.trim());
            try (ResultSet rs = ps.executeQuery()) {
                if (rs.next()) return rs.getInt("CATEGORY_ID");
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }

        String insertSql = "INSERT INTO CATEGORY (CATEGORY_NAME) VALUES (?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(insertSql, PreparedStatement.RETURN_GENERATED_KEYS)) {
            ps.setString(1, categoryName.trim());
            ps.executeUpdate();
            try (ResultSet keys = ps.getGeneratedKeys()) {
                if (keys.next()) return keys.getInt(1);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return 1;
    }

    public List<Event> getEventsFiltered(String search, String category, String status) {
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
        if (status != null && !status.trim().isEmpty() && !"ALL".equalsIgnoreCase(status)) {
            sql.append("AND UPPER(e.EVENT_STATUS) = ? ");
            params.add(status.trim().toUpperCase());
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

    public boolean createEvent(Event e) {
        String sql = "INSERT INTO EVENT (CATEGORY_ID, CREATED_BY, EVENT_NAME, EVENT_DESCRIPTION, " +
                     "EVENT_DATE, EVENT_TIME, EVENT_VENUE, MAX_PARTICIPANTS, EVENT_STATUS, EVENT_IMAGE_URL) " +
                     "VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, e.getCategoryId());
            ps.setInt(2, e.getCreatedBy());
            ps.setString(3, e.getEventName());
            ps.setString(4, e.getEventDescription());
            ps.setDate(5, e.getEventDate());
            ps.setTime(6, e.getEventTime());
            ps.setString(7, e.getEventVenue());
            ps.setInt(8, e.getMaxParticipants());
            ps.setString(9, e.getEventStatus());
            ps.setString(10, e.getEventImageUrl());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }

    public boolean updateEvent(Event e) {
        String sql = "UPDATE EVENT SET CATEGORY_ID=?, EVENT_NAME=?, EVENT_DESCRIPTION=?, " +
                     "EVENT_DATE=?, EVENT_TIME=?, EVENT_VENUE=?, MAX_PARTICIPANTS=?, EVENT_STATUS=?, EVENT_IMAGE_URL=? " +
                     "WHERE EVENT_ID=?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, e.getCategoryId());
            ps.setString(2, e.getEventName());
            ps.setString(3, e.getEventDescription());
            ps.setDate(4, e.getEventDate());
            ps.setTime(5, e.getEventTime());
            ps.setString(6, e.getEventVenue());
            ps.setInt(7, e.getMaxParticipants());
            ps.setString(8, e.getEventStatus());
            ps.setString(9, e.getEventImageUrl());
            ps.setInt(10, e.getEventId());
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }

    public boolean updateEventStatus(int eventId, String status) {
        String sql = "UPDATE EVENT SET EVENT_STATUS = ? WHERE EVENT_ID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setString(1, status);
            ps.setInt(2, eventId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }

    public boolean deleteEvent(int eventId) {
        String sql = "DELETE FROM EVENT WHERE EVENT_ID = ?";
        try (Connection con = DBConnection.getConnection();
             PreparedStatement ps = con.prepareStatement(sql)) {
            ps.setInt(1, eventId);
            return ps.executeUpdate() > 0;
        } catch (SQLException ex) {
            ex.printStackTrace();
        }
        return false;
    }
}
