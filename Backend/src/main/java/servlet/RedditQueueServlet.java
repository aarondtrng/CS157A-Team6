package servlet;

import dao.DataAccessException;
import dao.ItemDao;
import dao.RedditItemDao;
import dao.UserDao;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.User;
import service.RedditScrapeService;
import util.AuthUtil;
import util.CsrfUtil;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.logging.Level;
import java.util.logging.Logger;

/**
 * The admin "Pending Reddit posts" page: the review queue, the counts per approval status, and the result
 * of the last Fetch (passed back in the redirect from RedditAdminServlet).
 */
@WebServlet("/admin/reddit")
public class RedditQueueServlet extends HttpServlet {
    private static final Logger LOG = Logger.getLogger(RedditQueueServlet.class.getName());

    private final RedditScrapeService redditService =
            new RedditScrapeService(new RedditItemDao(), new ItemDao(), new UserDao());

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {

        if (!User.ROLE_ADMINISTRATOR.equals(AuthUtil.currentRole(request))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        try {
            request.setAttribute("redditPending", redditService.getPending());
            request.setAttribute("redditCounts", redditService.getCounts());
        } catch (DataAccessException e) {
            LOG.log(Level.WARNING, "Could not load the Reddit review queue", e);
            request.setAttribute("redditPending", List.of());
            request.setAttribute("redditCounts", Map.of());
            request.setAttribute("redditError",
                    RedditScrapeService.ERROR_MESSAGES.get("database"));
        }

        String errorKey = request.getParameter("redditError");
        if (errorKey != null && RedditScrapeService.ERROR_MESSAGES.containsKey(errorKey)) {
            request.setAttribute("redditError", RedditScrapeService.ERROR_MESSAGES.get(errorKey));
        }
        Integer added = parseCount(request.getParameter("added"));
        if (added != null) {
            request.setAttribute("redditAdded", added);
            request.setAttribute("redditDupes", parseCount(request.getParameter("dupes")));
            request.setAttribute("redditFailed", parseCount(request.getParameter("failed")));
        }

        request.setAttribute("csrfToken", CsrfUtil.token(request));
        request.getRequestDispatcher("/WEB-INF/views/admin-reddit.jsp").forward(request, response);
    }

    private static Integer parseCount(String value) {
        if (value == null || !value.matches("\\d{1,4}")) {
            return null;
        }
        return Integer.parseInt(value);
    }
}
