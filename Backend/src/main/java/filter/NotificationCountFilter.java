package filter;

import dao.DataAccessException;
import dao.NotificationDao;
import jakarta.servlet.Filter;
import jakarta.servlet.FilterChain;
import jakarta.servlet.ServletException;
import jakarta.servlet.ServletRequest;
import jakarta.servlet.ServletResponse;
import jakarta.servlet.annotation.WebFilter;
import jakarta.servlet.http.HttpServletRequest;
import model.User;
import util.AuthUtil;

import java.io.IOException;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebFilter("/*")
public class NotificationCountFilter implements Filter {
    private static final Logger LOG =
            Logger.getLogger(NotificationCountFilter.class.getName());

    private final NotificationDao notificationDao =
            new NotificationDao();

    @Override
    public void doFilter(ServletRequest request,
                         ServletResponse response,
                         FilterChain chain)
            throws IOException, ServletException {

        HttpServletRequest httpRequest =
                (HttpServletRequest) request;

        Integer userId = AuthUtil.currentUserId(httpRequest);

        if (userId != null
                && User.ROLE_STUDENT.equals(
                        AuthUtil.currentRole(httpRequest))) {
            try {
                request.setAttribute(
                        "unreadNotificationCount",
                        notificationDao.countUnread(userId));
            } catch (DataAccessException e) {
                LOG.log(Level.WARNING,
                        "Unread notifications could not be loaded", e);
                request.setAttribute(
                        "unreadNotificationCount", 0);
            }
        }

        chain.doFilter(request, response);
    }
}