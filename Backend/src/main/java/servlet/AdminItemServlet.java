package servlet;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Category;
import model.ItemDetail;
import model.User;
import service.AdminService;
import service.ReportService;
import util.AuthUtil;
import util.CsrfUtil;

import java.io.IOException;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Optional;

/**
 * Admin edit of an item's title, description, type and category. GET shows the form filled from the item;
 * POST checks the fields and either saves and goes back to where the admin came from, or shows the form
 * again with the entered values and a message under each field that needs fixing.
 */
@WebServlet("/admin/items/edit")
public class AdminItemServlet extends HttpServlet {
    private static final int TITLE_MAX = 255;
    private static final int DESCRIPTION_MAX = 5000;

    private final AdminService adminService =
            new AdminService(new dao.ItemDao());

    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!User.ROLE_ADMINISTRATOR.equals(AuthUtil.currentRole(request))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        int itemId;
        try {
            itemId = Integer.parseInt(request.getParameter("itemId"));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<ItemDetail> item = adminService.getItem(itemId);
        if (item.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        ItemDetail detail = item.get();
        setReturnTo(request, request.getParameter("from"));
        render(request, response, detail, detail.getTitle(), detail.getDescription(),
                detail.getType(), detail.getCategoryId(), Map.of());
    }

    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response)
            throws ServletException, IOException {

        if (!User.ROLE_ADMINISTRATOR.equals(AuthUtil.currentRole(request))) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        if (!CsrfUtil.isValid(request)) {
            response.sendError(HttpServletResponse.SC_FORBIDDEN);
            return;
        }

        int itemId;
        try {
            itemId = Integer.parseInt(request.getParameter("itemId"));
        } catch (NumberFormatException e) {
            response.sendError(HttpServletResponse.SC_BAD_REQUEST);
            return;
        }

        Optional<ItemDetail> item = adminService.getItem(itemId);
        if (item.isEmpty()) {
            response.sendError(HttpServletResponse.SC_NOT_FOUND);
            return;
        }

        String title = trim(request.getParameter("title"));
        String description = trim(request.getParameter("description"));
        String type = trim(request.getParameter("type"));
        Integer categoryId = parseIntOrNull(request.getParameter("categoryId"));
        List<Category> categories = adminService.getCategories();

        Map<String, String> errors = new LinkedHashMap<>();
        if (title.isEmpty()) {
            errors.put("title", "Enter a title.");
        } else if (title.length() > TITLE_MAX) {
            errors.put("title", "Keep the title to " + TITLE_MAX + " characters or fewer.");
        }
        if (description.isEmpty()) {
            errors.put("description", "Enter a description.");
        } else if (description.length() > DESCRIPTION_MAX) {
            errors.put("description", "Keep the description to " + DESCRIPTION_MAX + " characters or fewer.");
        }
        if (!"LOST".equals(type) && !"FOUND".equals(type)) {
            errors.put("type", "Choose Lost or Found.");
        }
        if (categoryId == null || categories.stream().noneMatch(c -> c.getCategoryId() == categoryId)) {
            errors.put("category", "Choose a category.");
        }

        String returnTo = request.getParameter("returnTo");
        if (!errors.isEmpty()) {
            setReturnTo(request, returnTo);
            render(request, response, item.get(), title, description, type,
                    categoryId == null ? 0 : categoryId, errors);
            return;
        }

        adminService.updateItem(itemId, title, description, type, categoryId);

        response.sendRedirect(backUrl(request, returnTo, request.getParameter("status"), item.get().getPosterUserId()));
    }

    /** Fills the request with what admin-item-edit.jsp shows and forwards to it. */
    private void render(HttpServletRequest request, HttpServletResponse response, ItemDetail item,
                        String title, String description, String type, int categoryId,
                        Map<String, String> errors) throws ServletException, IOException {
        request.setAttribute("item", item);
        request.setAttribute("categories", adminService.getCategories());
        request.setAttribute("csrfToken", CsrfUtil.token(request));
        request.setAttribute("formTitle", title);
        request.setAttribute("formDescription", description);
        request.setAttribute("formType", type);
        request.setAttribute("formCategoryId", categoryId);
        request.setAttribute("errors", errors);
        request.setAttribute("titleMax", TITLE_MAX);
        request.setAttribute("descriptionMax", DESCRIPTION_MAX);
        request.setAttribute("backUrl", backUrl(request, (String) request.getAttribute("returnTo"),
                (String) request.getAttribute("reportStatus"), item.getPosterUserId()));
        request.getRequestDispatcher("/WEB-INF/views/admin-item-edit.jsp").forward(request, response);
    }

    /** Remembers which admin page opened the editor (reports, reddit, or the poster's user page). */
    private static void setReturnTo(HttpServletRequest request, String from) {
        if ("reports".equals(from)) {
            request.setAttribute("returnTo", "reports");
            request.setAttribute("reportStatus", ReportService.filter(request.getParameter("status")));
        } else {
            request.setAttribute("returnTo", "reddit".equals(from) ? "reddit" : "");
        }
    }

    /** Where Cancel, the back link and a successful save go. */
    private static String backUrl(HttpServletRequest request, String returnTo, String status, int posterUserId) {
        String base = request.getContextPath();
        if ("reports".equals(returnTo)) {
            return base + "/admin/reports?status=" + ReportService.filter(status);
        }
        if ("reddit".equals(returnTo)) {
            return base + "/admin/reddit";
        }
        return base + "/admin/users?id=" + posterUserId;
    }

    private static String trim(String value) {
        return value == null ? "" : value.trim();
    }

    private static Integer parseIntOrNull(String value) {
        try {
            return value == null ? null : Integer.valueOf(value.trim());
        } catch (NumberFormatException e) {
            return null;
        }
    }
}
