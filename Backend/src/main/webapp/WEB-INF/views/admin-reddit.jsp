<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Rendering only: RedditQueueServlet supplies redditPending, redditCounts, redditError, redditAdded,
     redditDupes, redditFailed and csrfToken. Laid out like reports.jsp and styled by reports.css. --%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title>Reddit Imports | SpartanFinds</title>
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/sjsuLogo.svg" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/catalog.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/post.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/reports.css?v=${assetVersion}" />
</head>
<body>
  <c:set var="ctx" value="${pageContext.request.contextPath}"/>
  <header class="topbar"><div class="container topbar-inner">
    <a class="brand" href="${ctx}/"><img class="brand-logo" src="${ctx}/images/sjsuLogo.svg" alt="SJSU Spartan logo" />SpartanFinds</a>
    <%@ include file="/WEB-INF/views/fragments/topbar-auth.jspf" %>
  </div></header>
  <main class="container reports-main">
    <a class="back-link" href="${ctx}/admin">&larr; Back to dashboard</a>
    <h1>Reddit imports</h1>
    <p class="subtitle">Lost-and-found posts imported from r/SJSU stay hidden until an administrator approves them.</p>

    <div class="report-filter">
      <span class="tag tag-open"><c:out value="${empty redditCounts['PENDING'] ? 0 : redditCounts['PENDING']}"/> pending</span>
      <span class="tag"><c:out value="${empty redditCounts['APPROVED'] ? 0 : redditCounts['APPROVED']}"/> approved</span>
      <span class="tag"><c:out value="${empty redditCounts['REJECTED'] ? 0 : redditCounts['REJECTED']}"/> rejected</span>
      <form method="post" action="${ctx}/admin/reddit/action" class="reddit-fetch">
        <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
        <input type="hidden" name="action" value="fetch" />
        <button class="btn" type="submit">Fetch from Reddit</button>
      </form>
    </div>

    <c:if test="${not empty redditAdded}">
      <p class="notice" role="status">
        Imported <c:out value="${redditAdded}"/> new post${redditAdded == 1 ? '' : 's'}.
        <c:if test="${redditDupes > 0}"><c:out value="${redditDupes}"/> already imported.</c:if>
        <c:if test="${redditFailed > 0}"><c:out value="${redditFailed}"/> could not be saved.</c:if>
      </p>
    </c:if>
    <%-- A failed fetch still shows the queue below, so the error is not part of the choose. --%>
    <c:if test="${not empty redditError}"><p class="form-error" role="alert"><c:out value="${redditError}"/></p></c:if>
    <c:choose>
      <c:when test="${empty redditPending}"><p class="notice">No Reddit posts are waiting for review.</p></c:when>
      <c:otherwise>
        <p>Showing pending posts, newest first.</p>
        <ul class="report-list">
          <c:forEach var="post" items="${redditPending}">
            <li class="panel report-card reddit-card">
              <c:if test="${not empty post.thumbnailUrl}">
                <img class="reddit-thumb" src="${ctx}/<c:out value='${post.thumbnailUrl}'/>" alt="" />
              </c:if>
              <div class="reddit-body">
                <div class="report-heading">
                  <h2><c:out value="${post.title}"/></h2>
                  <span class="badge ${post.type == 'FOUND' ? 'badge-found' : 'badge-lost'}"><c:out value="${post.type}"/></span>
                </div>
                <p><c:out value="${post.categoryName}"/> &middot; Posted <c:out value="${post.createdDateText}"/> &middot;
                  <a href="<c:out value='${post.postUrl}'/>" target="_blank" rel="noopener noreferrer">View on Reddit &#8599;</a></p>
                <h3>Description</h3><p class="report-reason"><c:out value="${post.snippet}"/></p>
                <form method="post" action="${ctx}/admin/reddit/action" class="report-actions">
                  <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
                  <input type="hidden" name="itemId" value="${post.itemId}" />
                  <a class="btn btn-outline" href="${ctx}/admin/items/edit?itemId=${post.itemId}&amp;from=reddit">Edit Item</a>
                  <button type="submit" class="btn" name="action" value="approve">Approve</button>
                  <button type="submit" class="btn btn-outline" name="action" value="reject">Reject</button>
                </form>
              </div>
            </li>
          </c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </main>
  <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
