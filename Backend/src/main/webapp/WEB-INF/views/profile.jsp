<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Rendering only: UserProfileServlet supplies profile, loggedIn, isOwner. Every value is escaped with c:out,
     because names and descriptions are typed by users. Email and phone are shown only to logged-in students. --%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <link rel="icon" type="image/svg+xml" href="${pageContext.request.contextPath}/images/sjsuLogo.svg" />
  <title><c:out value="${profile.name}"/> | SpartanFinds</title>
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Geist:wght@400;500;600;700&amp;display=swap" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/catalog.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${pageContext.request.contextPath}/css/profile.css?v=${assetVersion}" />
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
  <c:set var="ctx" value="${pageContext.request.contextPath}"/>
  <div class="profile-main">
    <c:if test="${updated}">
      <div class="profile-flash" role="status">
        <strong>Profile updated successfully!</strong>
        <span>Your changes have been saved.</span>
      </div>
    </c:if>
    <section class="profile-card panel" aria-labelledby="profile-name">
      <div class="profile-banner" aria-hidden="true"><span class="profile-ring"></span></div>
      <div class="profile-head">
        <c:choose>
          <c:when test="${profile.profileImage.startsWith('uploads/')}">
            <img class="profile-avatar" src="<c:out value='${ctx}/${profile.profileImage}'/>" alt="" />
          </c:when>
          <c:when test="${not empty profile.profileImage}">
            <img class="profile-avatar" src="<c:out value='${profile.profileImage}'/>" alt="" />
          </c:when>
          <c:otherwise>
            <span class="profile-avatar" aria-hidden="true"><c:out value="${profile.initial}"/></span>
          </c:otherwise>
        </c:choose>
        <div class="profile-title">
          <h1 id="profile-name"><c:out value="${profile.name}"/></h1>
          <p>Student</p>
        </div>
        <c:if test="${not isOwner}">
          <c:url var="reportUrl" value="/report/new"><c:param name="type" value="profile"/><c:param name="id" value="${profile.userId}"/></c:url>
          <c:if test="${empty sessionScope.userId}">
            <c:url var="reportUrl" value="/login"><c:param name="next" value="/report/new?type=profile&id=${profile.userId}"/></c:url>
          </c:if>
          <a class="btn btn-outline" href="<c:out value='${reportUrl}'/>">Report profile</a>
        </c:if>
        <c:if test="${isOwner}">
          <a class="btn" href="${ctx}/profile/edit?id=${profile.userId}">Edit profile</a>
        </c:if>
        <%-- Opens (or creates) the conversation with this student. Students only, and not with yourself. --%>
        <c:if test="${canMessage}">
          <form class="inline-form" method="post" action="${ctx}/messages/start">
            <input type="hidden" name="csrfToken" value="<c:out value='${sessionScope.csrfToken}'/>" />
            <input type="hidden" name="userId" value="${profile.userId}" />
            <button type="submit" class="btn btn-outline">Message</button>
          </form>
        </c:if>
      </div>
      <%-- All on one line: the description keeps its line breaks (pre-line), so no stray whitespace inside. --%>
      <p class="profile-bio"><c:choose><c:when test="${empty profile.profileDescription}">No description provided.</c:when><c:otherwise><c:out value="${profile.profileDescription}"/></c:otherwise></c:choose></p>
    </section>

    <section class="profile-posts panel" aria-labelledby="posts-title">
      <h2 id="posts-title">POSTS</h2>
      <c:choose>
        <c:when test="${empty posts}">
          <p class="profile-posts-empty"><c:choose><c:when test="${isOwner}">You haven&rsquo;t posted anything yet.</c:when><c:otherwise>No posts yet.</c:otherwise></c:choose></p>
        </c:when>
        <c:otherwise>
          <ul class="post-list">
            <c:forEach var="item" items="${posts}">
              <c:url var="postUrl" value="/item"><c:param name="id" value="${item.itemId}"/></c:url>
              <li class="post-row">
                <article class="post-card">
                  <div class="post-card-main">
                    <div class="post-card-body">
                      <h3><a class="card-link" href="${postUrl}"><c:out value="${item.title}"/></a></h3>
                      <div class="post-card-tags">
                        <span class="badge badge-${item.type == 'FOUND' ? 'found' : 'lost'}"><c:out value="${item.type}"/></span>
                        <span class="tag"><c:out value="${item.categoryName}"/></span>
                        <c:if test="${item.status == 'RETURNED'}"><span class="tag">Returned</span></c:if>
                      </div>
                      <p><c:out value="${item.briefDescription}"/></p>
                      <div class="post-card-meta">Posted <c:out value="${item.createdDateText}"/></div>
                    </div>
                    <c:if test="${not empty item.thumbnailUrl}">
                      <c:choose>
                        <c:when test="${item.thumbnailUrl.startsWith('uploads/')}"><c:set var="thumbSrc" value="${ctx}/${item.thumbnailUrl}"/></c:when>
                        <c:otherwise><c:set var="thumbSrc" value="${item.thumbnailUrl}"/></c:otherwise>
                      </c:choose>
                      <img class="post-card-thumb" src="<c:out value='${thumbSrc}'/>" alt="" loading="lazy" />
                    </c:if>
                  </div>
                </article>
              </li>
            </c:forEach>
          </ul>
        </c:otherwise>
      </c:choose>
    </section>
    </div>

    <aside class="contact-card panel" aria-label="Contact">
      <h2>CONTACT</h2>
      <c:choose>
        <c:when test="${loggedIn}">
          <dl>
            <div>
              <dt>SJSU email</dt>
              <dd><c:out value="${profile.email}"/></dd>
            </div>
            <div>
              <dt>Phone</dt>
              <dd>
                <c:choose>
                  <c:when test="${empty profile.phoneNumber}">Not provided</c:when>
                  <c:otherwise><c:out value="${profile.phoneNumber}"/></c:otherwise>
                </c:choose>
              </dd>
            </div>
          </dl>
        </c:when>
        <c:otherwise>
          <p class="contact-note">Log in to see this student&rsquo;s contact details.</p>
        </c:otherwise>
      </c:choose>
    </aside>
  </main>
  <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
