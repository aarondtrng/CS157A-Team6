<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!doctype html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Dashboard | SpartanFinds</title>

    <link rel="icon"
          type="image/svg+xml"
          href="${pageContext.request.contextPath}/images/sjsuLogo.svg">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/catalog.css?v=${assetVersion}">
</head>

<body>
    <c:set var="ctx" value="${pageContext.request.contextPath}"/>

    <header class="topbar">
        <div class="container topbar-inner">
            <a class="brand" href="${ctx}/items">
                <img class="brand-logo"
                     src="${ctx}/images/sjsuLogo.svg"
                     alt="SJSU Spartan logo">
                SpartanFinds
            </a>

            <%@ include file="/WEB-INF/views/fragments/topbar-auth.jspf" %>
        </div>
    </header>

    <main class="container">
        <h1>Administrator Dashboard</h1>
        <p>Manage users, reports, and reported content.</p>

        <section class="panel">
            <h2>User Management</h2>
            <p>Search users, view profiles, and manage their item posts.</p>
            <a class="btn" href="${ctx}/admin/users">
                Search Users
            </a>
        </section>

        <section class="panel">
            <h2>Reddit Imports</h2>
            <p>Fetch lost-and-found posts from r/SJSU and approve or reject them before they go public.</p>
            <a class="btn" href="${ctx}/admin/reddit">
                Pending Reddit Posts
            </a>
        </section>

        <section class="panel">
            <h2>Report Management</h2>
            <p>Review reports, edit reported items, remove content, or dismiss reports.</p>
            <a class="btn" href="${ctx}/admin/reports">
                Review Reports
            </a>
        </section>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>