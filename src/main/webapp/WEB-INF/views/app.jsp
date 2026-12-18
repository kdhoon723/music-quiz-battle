<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- React 시작 페이지. 화면은 app/app.js 가 그리고, 여기서는 링크 미리보기와 주소만 채운다. --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover, interactive-widget=resizes-content">
<meta name="theme-color" content="#fffdf6">
<meta name="app-root" content="<c:out value="${root}" />">
<meta property="og:site_name" content="음잘알">
<meta property="og:url" content="<c:out value="${ogUrl}" />">
<meta property="og:title" content="<c:out value="${empty ogTitle ? '음잘알' : ogTitle}" />">
<meta property="og:description" content="<c:out value="${empty ogDescription ? '1초 듣고 노래 제목 맞히기' : ogDescription}" />">
<c:if test="${not empty ogImage}"><meta property="og:image" content="<c:out value="${ogImage}" />"></c:if>
<title>음잘알</title>
<link rel="icon" type="image/svg+xml" href="${root}/app/favicon.svg">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Do+Hyeon&display=swap">
<link rel="stylesheet" href="${root}/app/app.css?v=${version}">
<script type="module" src="${root}/app/app.js?v=${version}"></script>
</head>
<body>
<div id="root"></div>
<noscript>음잘알은 JavaScript 를 켜야 할 수 있어요.</noscript>
</body>
</html>
