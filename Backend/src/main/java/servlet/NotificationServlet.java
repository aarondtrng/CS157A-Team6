package servlet;

import dao.DataAccessException;
import dao.NotificationDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Notification;
import model.User;
import util.AuthUtil;

import java.io.IOException;
import java.util.List;
import util.CsrfUtil;
import java.util.logging.Level;
import java.util.logging.Logger;

@WebServlet("/notifications")
public class NotificationServlet extends HttpServlet {
    private static final Logger LOG =
            Logger.getLogger(NotificationServlet.class.getName());

    private static final String VIEW =
            "/WEB-INF/views/notifications.jsp";

    private final NotificationDao notificationDao =
            new NotificationDao();

    @Override
    protected void doGet(HttpServletRequest request,
                         HttpServletResponse response)
            throws ServletException, IOException {

        Integer userId = AuthUtil.currentUserId(request);

        if (userId == null) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        if (!User.ROLE_STUDENT.equals(AuthUtil.currentRole(request))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            List<Notification> notifications =
                    notificationDao.findByUser(userId);

            request.setAttribute("notifications", notifications);
        } catch (DataAccessException e) {
            LOG.log(Level.SEVERE,
                    "Notifications could not be loaded", e);
            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            return;
        }
        request.setAttribute("csrfToken", CsrfUtil.token(request));
        
        request.getRequestDispatcher(VIEW)
                .forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request,
                          HttpServletResponse response)
            throws IOException {

        Integer userId = AuthUtil.currentUserId(request);

        if (userId == null
                || !User.ROLE_STUDENT.equals(
                        AuthUtil.currentRole(request))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        if (!CsrfUtil.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            String action = request.getParameter("action");
   
            if ("markAll".equals(action)) {
                notificationDao.markAllRead(userId);

                response.sendRedirect(
                        request.getContextPath() + "/notifications");
                return;
            }

            int notificationId = Integer.parseInt(
                    request.getParameter("notificationId"));

            if (notificationId <= 0) {
                response.sendError(
                        HttpServletResponse.SC_BAD_REQUEST);
                return;
            }

            notificationDao.markRead(notificationId, userId);

            response.sendRedirect(
                    request.getContextPath() + "/notifications");

        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
        } catch (DataAccessException e) {
            LOG.log(Level.SEVERE,
                    "Notification could not be updated", e);
            response.sendError(
                    HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
        }
    }   
}