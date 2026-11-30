package model;

import java.time.LocalDateTime;

public class Notification {
    private final int notificationId;
    private final int userId;
    private final Integer requestId;
    private final String message;
    private final String notificationType;
    private final boolean read;
    private final LocalDateTime createdAt;

    public Notification(int notificationId, int userId, Integer requestId,
                        String message, String notificationType,
                        boolean read, LocalDateTime createdAt) {
        this.notificationId = notificationId;
        this.userId = userId;
        this.requestId = requestId;
        this.message = message;
        this.notificationType = notificationType;
        this.read = read;
        this.createdAt = createdAt;
    }

    public int getNotificationId() {
        return notificationId;
    }

    public int getUserId() {
        return userId;
    }

    public Integer getRequestId() {
        return requestId;
    }

    public String getMessage() {
        return message;
    }

    public String getNotificationType() {
        return notificationType;
    }

    public boolean isRead() {
        return read;
    }

    public String getCreatedAtText() {
        return createdAt == null
                ? ""
                : createdAt.toString().replace('T', ' ');
    }
}