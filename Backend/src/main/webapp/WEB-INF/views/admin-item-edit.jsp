<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%-- Rendering only: AdminItemServlet supplies item (ItemDetail), categories, csrfToken, the form values
     (formTitle, formDescription, formType, formCategoryId), errors (field -> message), titleMax, descriptionMax,
     returnTo ("reports", "reddit" or ""), reportStatus and backUrl. Every value is escaped with c:out. --%>
<c:set var="ctx" value="${pageContext.request.contextPath}"/>
<!doctype html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />
  <link rel="icon" type="image/svg+xml" href="${ctx}/images/sjsuLogo.svg" />
  <title>Edit Item | SpartanFinds Admin</title>
  <link rel="preconnect" href="https://fonts.googleapis.com" />
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin />
  <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Geist:wght@400;500;600;700&amp;display=swap" />
  <link rel="stylesheet" href="${ctx}/css/catalog.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${ctx}/css/post.css?v=${assetVersion}" />
  <link rel="stylesheet" href="${ctx}/css/admin-edit.css?v=${assetVersion}" />
  <script src="${ctx}/js/admin-item-edit.js?v=${assetVersion}" defer></script>
</head>
<body>
  <header class="topbar">
    <div class="container topbar-inner">
      <a class="brand" href="${ctx}/">
        <img class="brand-logo" src="${ctx}/images/sjsuLogo.svg" alt="SJSU Spartan logo" />
        SpartanFinds
      </a>
      <%@ include file="/WEB-INF/views/fragments/topbar-auth.jspf" %>
    </div>
  </header>

  <main class="container narrow">
    <a class="back-link" href="<c:out value='${backUrl}'/>">&larr;
      <c:choose>
        <c:when test="${returnTo == 'reports'}">Back to reports</c:when>
        <c:when test="${returnTo == 'reddit'}">Back to Reddit queue</c:when>
        <c:otherwise>Back to <c:out value="${item.posterName}"/>&rsquo;s account</c:otherwise>
      </c:choose>
    </a>
    <h1>Edit item</h1>
    <p class="subtitle">Changes are saved to the post right away and are visible to everyone who can see it.</p>

    <%-- What is being edited: cover photo, current title, poster and status, so the admin knows they have the right post. --%>
    <section class="edit-summary" aria-label="Item being edited">
      <c:choose>
        <c:when test="${not empty item.imageUrls}">
          <c:set var="coverUrl" value="${item.imageUrls[0]}"/>
          <c:choose>
            <c:when test="${coverUrl.startsWith('uploads/')}"><c:set var="coverSrc" value="${ctx}/${coverUrl}"/></c:when>
            <c:otherwise><c:set var="coverSrc" value="${coverUrl}"/></c:otherwise>
          </c:choose>
          <img class="edit-summary-photo" src="<c:out value='${coverSrc}'/>" alt="" />
        </c:when>
        <c:otherwise>
          <span class="edit-summary-photo edit-summary-nophoto" aria-hidden="true">No photo</span>
        </c:otherwise>
      </c:choose>
      <div class="edit-summary-body">
        <p class="edit-summary-title"><c:out value="${item.title}"/></p>
        <p class="edit-summary-meta">
          <span class="badge ${item.type == 'FOUND' ? 'badge-found' : 'badge-lost'}"><c:out value="${item.type}"/></span>
          <span class="tag"><c:out value="${item.status}"/></span>
          <span>Item #${item.itemId}</span>
          <span>&middot;</span>
          <span>Posted <c:out value="${item.createdDateText}"/></span>
          <span>&middot;</span>
          <span>by <a href="${ctx}/admin/users?id=${item.posterUserId}"><c:out value="${item.posterName}"/></a></span>
        </p>
        <p class="edit-summary-links">
          <c:if test="${returnTo != 'reddit' and item.status != 'REMOVED'}">
            <a href="${ctx}/item?id=${item.itemId}" target="_blank" rel="noopener">View public post &#8599;</a>
          </c:if>
          <c:if test="${not empty item.redditUrl}">
            <a href="<c:out value='${item.redditUrl}'/>" target="_blank" rel="noopener noreferrer">View original on Reddit &#8599;</a>
          </c:if>
        </p>
      </div>
    </section>

    <c:if test="${not empty errors}">
      <div class="form-error" role="alert">Please fix the problems below and save again.</div>
    </c:if>

    <form class="post-form" method="post" action="${ctx}/admin/items/edit">
      <input type="hidden" name="csrfToken" value="<c:out value='${csrfToken}'/>" />
      <input type="hidden" name="itemId" value="${item.itemId}" />
      <c:if test="${returnTo == 'reports'}">
        <input type="hidden" name="returnTo" value="reports" />
        <input type="hidden" name="status" value="<c:out value='${reportStatus}'/>" />
      </c:if>
      <c:if test="${returnTo == 'reddit'}">
        <input type="hidden" name="returnTo" value="reddit" />
      </c:if>

      <fieldset class="form-section">
        <legend>TYPE</legend>
        <div class="type-grid" role="radiogroup" aria-label="Post type">
          <label class="type-card">
            <input type="radio" name="type" value="LOST" required ${formType == 'LOST' ? 'checked' : ''} />
            <span><strong>Lost</strong><small>Someone is looking for this item</small></span>
          </label>
          <label class="type-card">
            <input type="radio" name="type" value="FOUND" ${formType == 'FOUND' ? 'checked' : ''} />
            <span><strong>Found</strong><small>Someone has this item and wants to return it</small></span>
          </label>
        </div>
        <c:if test="${not empty errors.type}"><p class="field-error" role="alert"><c:out value="${errors.type}"/></p></c:if>
      </fieldset>

      <fieldset class="form-section">
        <legend>DETAILS</legend>
        <div class="field">
          <label for="title">Title *</label>
          <input id="title" name="title" type="text" required maxlength="${titleMax}"
                 aria-describedby="title-count" ${not empty errors.title ? 'aria-invalid="true"' : ''}
                 value="<c:out value='${formTitle}'/>" />
          <div class="field-foot">
            <c:if test="${not empty errors.title}"><p class="field-error" role="alert"><c:out value="${errors.title}"/></p></c:if>
            <span class="char-count" id="title-count" data-count-for="title">${titleMax} max</span>
          </div>
        </div>

        <div class="field">
          <label for="categoryId">Category *</label>
          <select id="categoryId" name="categoryId" required ${not empty errors.category ? 'aria-invalid="true"' : ''}>
            <option value="">Choose a category</option>
            <c:forEach var="category" items="${categories}">
              <option value="${category.categoryId}" ${category.categoryId == formCategoryId ? 'selected' : ''}>
                <c:out value="${category.categoryName}"/>
              </option>
            </c:forEach>
          </select>
          <c:if test="${not empty errors.category}"><p class="field-error" role="alert"><c:out value="${errors.category}"/></p></c:if>
        </div>

        <div class="field">
          <label for="description">Description *</label>
          <textarea id="description" name="description" rows="8" required maxlength="${descriptionMax}"
                    aria-describedby="description-hint description-count"
                    ${not empty errors.description ? 'aria-invalid="true"' : ''}><c:out value="${formDescription}"/></textarea>
          <div class="field-foot">
            <span id="description-hint" class="hint">Remove private details such as ID numbers, phone numbers or addresses.</span>
            <span class="char-count" id="description-count" data-count-for="description">${descriptionMax} max</span>
          </div>
          <c:if test="${not empty errors.description}"><p class="field-error" role="alert"><c:out value="${errors.description}"/></p></c:if>
        </div>
      </fieldset>

      <div class="form-actions">
        <span class="unsaved-note" id="unsaved-note" hidden>You have unsaved changes</span>
        <a class="btn btn-outline btn-lg" href="<c:out value='${backUrl}'/>">Cancel</a>
        <button type="submit" class="btn btn-lg">Save changes</button>
      </div>
    </form>
  </main>
  <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>
