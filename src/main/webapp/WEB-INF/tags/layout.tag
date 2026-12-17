<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- 관리자 화면의 틀. 왼쪽 메뉴와 방금 한 일을 알리는 줄을 그리고, 본문은 각 JSP 가 채운다. --%>
<%@ tag language="java" pageEncoding="UTF-8" %>
<%@ attribute name="title" required="true" %>
<%@ attribute name="menu" required="true" %>
<%@ attribute name="actions" fragment="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title><c:out value="${title}" /> · 음잘알 관리자</title>
<link rel="icon" type="image/svg+xml" href="${root}/app/favicon.svg">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Do+Hyeon&display=swap">
<link rel="stylesheet" href="${root}/assets/admin.css?v=${assetVersion}">
<script defer src="${root}/assets/admin.js?v=${assetVersion}"></script>
</head>
<body class="adm">
<nav class="side" aria-label="관리자 메뉴">
    <a class="logo" href="${root}/admin">음잘알</a>
    <a href="${root}/admin" class="${menu == 'home' ? 'on' : ''}">현황</a>
    <a href="${root}/admin/songs" class="${menu == 'songs' ? 'on' : ''}">곡</a>
    <a href="${root}/admin/sets" class="${menu == 'sets' ? 'on' : ''}">세트</a>
    <a href="${root}/admin/reports" class="${menu == 'reports' ? 'on' : ''}">신고<c:if test="${openReports > 0}"><em>${openReports}</em></c:if></a>
    <a href="${root}/admin/bots" class="${menu == 'bots' ? 'on' : ''}">봇</a>
    <a href="${root}/admin/users" class="${menu == 'users' ? 'on' : ''}">회원</a>
    <form class="who" method="post" action="${root}/admin/logout">
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <span><c:out value="${admin.nickname()}" /> · 관리자</span>
        <button type="submit">로그아웃</button>
        <a href="${root}/">게임 화면</a>
    </form>
</nav>
<main class="main">
    <div class="mh"><h1><c:out value="${title}" /></h1><jsp:invoke fragment="actions" /></div>
    <c:if test="${not empty done}"><p class="msg" role="status"><c:out value="${done}" /></p></c:if>
    <c:if test="${not empty failed}"><p class="msg bad" role="alert"><c:out value="${failed}" /></p></c:if>
    <jsp:doBody />
</main>
</body>
</html>
