package dao;

import config.DatabaseConfig;
import model.Notification;

import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.sql.Types;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

public class NotificationDao {
    private static final String CREATE_SQL =
            "INSERT INTO Notification " +
            "(user_id, request_id, message, notification_type) " +
            "VALUES (?, ?, ?, ?)";

    private static final String FIND_BY_USER_SQL =
            "SELECT notification_id, user_id, request_id, message, " +
            "notification_type, is_read, created_at " +
            "FROM Notification " +
            "WHERE user_id = ? " +
            "ORDER BY created_at DESC, notification_id DESC";

    private static final String MARK_READ_SQL =
            "UPDATE Notification SET is_read = 1 " +
            "WHERE notification_id = ? AND user_id = ?";

    private static final String MARK_ALL_READ_SQL =
        "UPDATE Notification SET is_read = 1 " +
        "WHERE user_id = ? AND is_read = 0";

    private static final String COUNT_UNREAD_SQL =
        "SELECT COUNT(*) AS unread_count " +
        "FROM Notification " +
        "WHERE user_id = ? AND is_read = 0";

    public boolean create(int userId, Integer requestId,
                          String message, String notificationType) {
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(CREATE_SQL)) {

            statement.setInt(1, userId);

            if (requestId == null) {
                statement.setNull(2, Types.INTEGER);
            } else {
                statement.setInt(2, requestId);
            }

            statement.setString(3, message);
            statement.setString(4, notificationType);

            return statement.executeUpdate() == 1;

        } catch (SQLException | IllegalStateException e) {
            throw new DataAccessException("NotificationDao.create failed", e);
        }
    }

    public List<Notification> findByUser(int userId) {
        List<Notification> notifications = new ArrayList<>();

        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(FIND_BY_USER_SQL)) {

            statement.setInt(1, userId);
            statement.setMaxRows(50);

            try (ResultSet rows = statement.executeQuery()) {
                while (rows.next()) {
                    notifications.add(new Notification(
                            rows.getInt("notification_id"),
                            rows.getInt("user_id"),
                            rows.getObject("request_id", Integer.class),
                            rows.getString("message"),
                            rows.getString("notification_type"),
                            rows.getBoolean("is_read"),
                            rows.getObject("created_at", LocalDateTime.class)
                    ));
                }
            }

            return notifications;

        } catch (SQLException | IllegalStateException e) {
            throw new DataAccessException(
                    "NotificationDao.findByUser failed", e);
        }
    }

    public int countUnread(int userId) {
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(COUNT_UNREAD_SQL)) {

            statement.setInt(1, userId);

            try (ResultSet rows = statement.executeQuery()) {
                return rows.next()
                        ? rows.getInt("unread_count")
                        : 0;
            }

        } catch (SQLException | IllegalStateException e) {
            throw new DataAccessException(
                "NotificationDao.countUnread failed", e);
        }
    }

    public void markAllRead(int userId) {
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(MARK_ALL_READ_SQL)) {

            statement.setInt(1, userId);
            statement.executeUpdate();

        } catch (SQLException | IllegalStateException e) {
            throw new DataAccessException(
                    "NotificationDao.markAllRead failed", e);
        }
    }

    public boolean markRead(int notificationId, int userId) {
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement statement =
                     connection.prepareStatement(MARK_READ_SQL)) {

            statement.setInt(1, notificationId);
            statement.setInt(2, userId);

            return statement.executeUpdate() == 1;

        } catch (SQLException | IllegalStateException e) {
            throw new DataAccessException(
                    "NotificationDao.markRead failed", e);
        }
    }
}