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
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/admin-dashboard.css?v=${assetVersion}">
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

    <main class="container admin-dashboard">
        <header class="admin-dashboard-head">
            <h1>Administrator Dashboard</h1>
            <p class="subtitle">Manage users, reports, and reported content.</p>
        </header>

        <div class="admin-cards">
            <section class="panel admin-card">
                <span class="admin-card-icon" aria-hidden="true">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><circle cx="9" cy="8" r="4"></circle><path d="M2 21v-1a6 6 0 0 1 6-6h2a6 6 0 0 1 6 6v1"></path><path d="M17 4a4 4 0 0 1 0 8M22 21v-1a6 6 0 0 0-4-5.6"></path></svg>
                </span>
                <h2>User Management</h2>
                <p>Search users, view profiles, and manage their item posts.</p>
                <a class="btn" href="${ctx}/admin/users">Search Users</a>
            </section>

            <section class="panel admin-card">
                <span class="admin-card-icon" aria-hidden="true">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M12 3v12M7 10l5 5 5-5"></path><path d="M4 17v2a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-2"></path></svg>
                </span>
                <h2>Reddit Imports</h2>
                <p>Fetch lost-and-found posts from r/SJSU and approve or reject them before they go public.</p>
                <a class="btn" href="${ctx}/admin/reddit">Pending Reddit Posts</a>
            </section>

            <section class="panel admin-card">
                <span class="admin-card-icon" aria-hidden="true">
                    <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 21V4M5 4h11l-2 4 2 4H5"></path></svg>
                </span>
                <h2>Report Management</h2>
                <p>Review reports, edit reported items, remove content, or dismiss reports.</p>
                <a class="btn" href="${ctx}/admin/reports">Review Reports</a>
            </section>
        </div>
    </main>

    <%@ include file="/WEB-INF/views/fragments/footer.jspf" %>
</body>
</html>