<%-- General error page for every error that has no page of its own (403 has forbidden.jsp). web.xml sends
     sendError(...) responses and uncaught exceptions here, so users never see Tomcat's default error page.
     The status code comes from the error dispatch; the response keeps that status. No exception details are
     shown to the user. --%>
<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="status" value="${requestScope['jakarta.servlet.error.status_code']}"/>
<c:choose>
  <c:when test="${status == 404}">
    <c:set var="errorTitle" value="Page not found"/>
    <c:set var="errorText" value="The page or item you are looking for does not exist, or it was removed."/>
  </c:when>
  <c:when test="${status == 400}">
    <c:set var="errorTitle" value="Bad request"/>
    <c:set var="errorText" value="Something in the request was not valid. Go back, check what you entered and try again."/>
  </c:when>
  <c:when test="${status == 405}">
    <c:set var="errorTitle" value="Action not allowed"/>
    <c:set var="errorText" value="This page cannot be used that way. Go back and try again from the page's own buttons."/>
  </c:when>
  <c:when test="${status == 409}">
    <c:set var="errorTitle" value="Action could not be completed"/>
    <c:set var="errorText" value="This change conflicts with the current state of the data. Reload the page and try again."/>
  </c:when>
  <c:when test="${status == 413}">
    <c:set var="errorTitle" value="Upload too large"/>
    <c:set var="errorText" value="The file you sent is too large. Choose a smaller file and try again."/>
  </c:when>
  <c:otherwise>
    <c:set var="errorTitle" value="Something went wrong"/>
    <c:set var="errorText" value="An unexpected error happened on our side. Please try again in a moment."/>
  </c:otherwise>
</c:choose>
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <title><c:out value="${errorTitle}"/> | SpartanFinds</title>
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/sjsuLogo.svg" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/catalog.css?v=${assetVersion}" />
</head>
<body>
  <header class="topbar">
    <div class="container topbar-inner">
      <a class="brand" href="${pageContext.request.contextPath}/">
        <img class="brand-logo" src="${pageContext.request.contextPath}/images/sjsuLogo.svg" alt="SJSU Spartan logo" />
        SpartanFinds
      </a>
      <%@ include file="/WEB-INF/views/fragments/topbar-auth.jspf" %>
    </div>
  </header>
  <main class="container">
    <h1><c:out value="${errorTitle}"/></h1>
    <p><c:out value="${errorText}"/></p>
    <c:if test="${not empty status}"><p>Error code: <c:out value="${status}"/></p></c:if>
    <p><a class="btn" href="${pageContext.request.contextPath}/items">Browse items</a></p>
  </main>
  <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
