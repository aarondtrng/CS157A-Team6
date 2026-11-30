<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Rendering only: AdminServlet supplies profiles, searchName, searchId, selectedUserId, items and csrfToken.
     Laid out like reports.jsp (reports.css) with a few extra rules in admin-users.css. --%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>User Management | SpartanFinds</title>
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/sjsuLogo.svg" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/catalog.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/post.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/reports.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/admin-users.css?v=${assetVersion}" />
</head>
<body>
  <c:set var="ctx" value="${pageContext.request.contextPath}"/>
  <header class="topbar"><div class="container topbar-inner">
    <a class="brand" href="${ctx}/"><img class="brand-logo" src="${ctx}/images/sjsuLogo.svg" alt="SJSU Spartan logo" />SpartanFinds</a>
    <%@ include file="/WEB-INF/views/fragments/topbar-auth.jspf" %>
  </div></header>
  <main class="container reports-main">
    <a class="back-link" href="${ctx}/admin">&larr; Back to dashboard</a>
    <h1>User management</h1>
    <p class="subtitle">Search registered users by name or ID, then manage their profile and item posts.</p>

    <c:if test="${param.deleted == '1'}"><p class="notice" role="status">Profile deactivated successfully.</p></c:if>
    <c:if test="${param.blocked == '1'}">
      <p class="form-error" role="alert">This account can&rsquo;t be deactivated. Only student accounts can be deleted.</p>
    </c:if>

    <form method="get" action="${ctx}/admin/users" class="panel user-search" role="search">
      <div class="field">
        <label for="name">Name</label>
        <input type="text" id="name" name="name" value="<c:out value='${searchName}'/>" placeholder="e.g. Jane Doe" />
      </div>
      <span class="user-search-or" aria-hidden="true">or</span>
      <div class="field user-search-id">
        <label for="id">User ID</label>
        <input type="number" id="id" name="id" min="1" value="<c:out value='${searchId}'/>" placeholder="e.g. 42" />
      </div>
      <div class="user-search-actions">
        <button type="submit" class="btn">Search</button>
        <c:if test="${not empty searchName or not empty searchId}">
          <a class="btn btn-outline" href="${ctx}/admin/users">Clear</a>
        </c:if>
      </div>
      <p class="hint user-search-hint">If you fill in a user ID, the name is ignored.</p>
    </form>

    <c:if test="${not empty searchName or not empty searchId}">
      <c:choose>
        <c:when test="${empty profiles}"><p class="notice">No users were found.</p></c:when>
        <c:when test="${empty selectedUserId}">
          <p>${profiles.size()} user${profiles.size() == 1 ? '' : 's'} found.</p>
          <ul class="report-list">
            <c:forEach var="profile" items="${profiles}">
              <li class="panel report-card user-card">
                <%@ include file="/WEB-INF/views/fragments/admin-user-summary.jspf" %>
                <div class="report-actions">
                  <c:url var="manageUrl" value="/admin/users">
                    <c:param name="id" value="${profile.userId}"/>
                    <c:param name="back" value="${searchName}"/>
                  </c:url>
                  <a class="btn" href="<c:out value='${manageUrl}'/>">Manage</a>
                  <a class="btn btn-outline" href="${ctx}/profile?id=${profile.userId}">View profile</a>
                </div>
              </li>
            </c:forEach>
          </ul>
        </c:when>
        <c:otherwise>
          <%-- One user selected by ID: their details, account actions, then their posts. "back" is the name
               search the admin came from (set by the Manage link), so they can return to those results. --%>
          <c:set var="profile" value="${profiles[0]}"/>
          <div class="user-nav">
            <c:if test="${not empty param.back}">
              <c:url var="backToResults" value="/admin/users"><c:param name="name" value="${param.back}"/></c:url>
              <a class="btn btn-outline" href="<c:out value='${backToResults}'/>">&larr; Back to results for &ldquo;<c:out value="${param.back}"/>&rdquo;</a>
            </c:if>
            <a class="btn btn-outline" href="${ctx}/admin/users">New search</a>
          </div>
          <section class="panel report-card user-card" aria-label="Selected user">
            <%@ include file="/WEB-INF/views/fragments/admin-user-summary.jspf" %>
            <div class="report-actions">
              <a class="btn btn-outline" href="${ctx}/profile?id=${profile.userId}">View profile</a>
              <c:choose>
                <c:when test="${profile.role == 'STUDENT'}">
                  <form method="post" action="${ctx}/admin/users">
                    <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
                    <input type="hidden" name="action" value="deleteProfile" />
                    <input type="hidden" name="userId" value="${selectedUserId}" />
                    <button type="submit" class="btn btn-danger"
                            onclick="return confirm('Deactivate this profile? Their posts will be removed and they will no longer be able to log in. This cannot be undone.');">
                      Delete profile</button>
                  </form>
                </c:when>
                <c:when test="${profile.role == 'ADMINISTRATOR' or profile.role == 'SYSTEM'}">
                  <span class="hint">Administrator and system accounts (such as the Reddit import account) can&rsquo;t be deleted.</span>
                </c:when>
              </c:choose>
            </div>
          </section>

          <h2 class="user-posts-heading">Item posts <span class="tag">${items.size()}</span></h2>
          <c:choose>
            <c:when test="${empty items}"><p class="notice">This user has no public item posts.</p></c:when>
            <c:otherwise>
              <ul class="report-list">
                <c:forEach var="item" items="${items}">
                  <li class="panel report-card reddit-card">
                    <c:choose>
                      <c:when test="${empty item.thumbnailUrl}"><span class="reddit-thumb user-thumb-empty" aria-hidden="true">No photo</span></c:when>
                      <c:when test="${item.thumbnailUrl.startsWith('uploads/')}"><img class="reddit-thumb" src="<c:out value='${ctx}/${item.thumbnailUrl}'/>" alt="" /></c:when>
                      <c:otherwise><img class="reddit-thumb" src="<c:out value='${item.thumbnailUrl}'/>" alt="" /></c:otherwise>
                    </c:choose>
                    <div class="reddit-body">
                      <div class="report-heading">
                        <h2><c:out value="${item.title}"/></h2>
                        <span class="badge ${item.type == 'FOUND' ? 'badge-found' : 'badge-lost'}"><c:out value="${item.type}"/></span>
                      </div>
                      <p>Item #${item.itemId} &middot; <c:out value="${item.categoryName}"/> &middot;
                        Posted <c:out value="${item.createdDateText}"/> &middot; <span class="tag"><c:out value="${item.status}"/></span></p>
                      <form method="post" action="${ctx}/admin/users" class="report-actions">
                        <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
                        <input type="hidden" name="itemId" value="${item.itemId}" />
                        <input type="hidden" name="userId" value="${selectedUserId}" />
                        <input type="hidden" name="back" value="<c:out value='${param.back}'/>" />
                        <a class="btn btn-outline" href="${ctx}/item?id=${item.itemId}">View item</a>
                        <a class="btn btn-outline" href="${ctx}/admin/items/edit?itemId=${item.itemId}">Edit item</a>
                        <button type="submit" class="btn"
                                onclick="return confirm('Remove this post? It will no longer be visible to anyone.');">Remove item</button>
                      </form>
                    </div>
                  </li>
                </c:forEach>
              </ul>
            </c:otherwise>
          </c:choose>
        </c:otherwise>
      </c:choose>
    </c:if>
  </main>
  <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
