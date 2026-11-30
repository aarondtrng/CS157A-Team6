<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <link rel="icon" type="image/svg+xml"
        href="${pageContext.request.contextPath}/images/sjsuLogo.svg" />
  <title>Notifications | SpartanFinds</title>

  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link rel="stylesheet"
        href="https://fonts.googleapis.com/css2?family=Geist:wght@400;500;600;700&amp;display=swap" />
  <link rel="stylesheet"
        href="${pageContext.request.contextPath}/css/catalog.css?v=${assetVersion}" />
  <link rel="stylesheet"
        href="${pageContext.request.contextPath}/css/requests.css?v=${assetVersion}" />
</head>

<body>
  <header class="topbar">
    <div class="container topbar-inner">
      <a class="brand" href="${pageContext.request.contextPath}/">
        <img class="brand-logo"
             src="${pageContext.request.contextPath}/images/sjsuLogo.svg"
             alt="SJSU Spartan logo" />
        SpartanFinds
      </a>

      <%@ include file="/WEB-INF/views/fragments/topbar-auth.jspf" %>
    </div>
  </header>

  <main class="container">
    <a class="back-link"
       href="${pageContext.request.contextPath}/items">
      &larr; Back to all items
    </a>

    <h1>Notifications</h1>
    <p class="subtitle">
      Updates about your requests and messages.
    </p>
    <c:if test="${unreadNotificationCount > 0}">
      <form method="post"
            action="${pageContext.request.contextPath}/notifications"
            class="notification-toolbar">

        <input type="hidden"
               name="csrfToken"
               value="<c:out value='${csrfToken}'/>" />

        <input type="hidden"
               name="action"
               value="markAll" />

        <button type="submit" class="btn btn-small">
          Mark all as read
        </button>
      </form>
    </c:if>
    
    <c:choose>
      <c:when test="${empty notifications}">
        <p class="empty">You do not have any notifications yet.</p>
      </c:when>

      <c:otherwise>
        <ul class="request-list notification-list">
          <c:forEach var="notification" items="${notifications}">
            <li class="request-card notification-card">
              <div class="request-head">
                <strong>
                  <c:out value="${notification.notificationType}" />
                </strong>

                <c:choose>
                <c:when test="${notification.read}">
                    <span class="status">Read</span>
                </c:when>

                <c:otherwise>
                    <span class="status status-pending">New</span>

                    <form method="post"
                        action="${pageContext.request.contextPath}/notifications">
                    <input type="hidden"
                            name="csrfToken"
                            value="<c:out value='${csrfToken}'/>" />

                    <input type="hidden"
                            name="notificationId"
                            value="${notification.notificationId}" />

                    <button type="submit" class="btn btn-small">
                      Mark as read
                    </button>
                   </form>
               </c:otherwise>
              </c:choose>
              </div>

              <p class="request-evidence">
                <c:out value="${notification.message}" />
              </p>

              <p class="request-meta">
                <c:out value="${notification.createdAtText}" />
              </p>
            </li>
          </c:forEach>
        </ul>
      </c:otherwise>
    </c:choose>
  </main>
</body>
</html>