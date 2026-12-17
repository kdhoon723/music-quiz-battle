<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- A1 관리자 로그인 --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>관리자 로그인 · 음잘알</title>
<link rel="icon" type="image/svg+xml" href="${root}/app/favicon.svg">
<link rel="stylesheet" href="https://cdn.jsdelivr.net/gh/orioncactus/pretendard@v1.3.9/dist/web/variable/pretendardvariable-dynamic-subset.min.css">
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Do+Hyeon&display=swap">
<link rel="stylesheet" href="${root}/assets/admin.css?v=${assetVersion}">
</head>
<body class="door">
<form class="form" method="post" action="${root}/admin/login">
    <span class="logo">음잘알</span>
    <h1>관리자 로그인</h1>
    <c:if test="${not empty failed}"><p class="msg bad" role="alert"><c:out value="${failed}" /></p></c:if>
    <label for="loginId">아이디</label>
    <input id="loginId" name="loginId" value="<c:out value="${param.loginId}" />" autocomplete="username" autocapitalize="none" required autofocus>
    <label for="password">비밀번호</label>
    <input id="password" name="password" type="password" autocomplete="current-password" required>
    <button class="btn blue" type="submit">로그인</button>
    <p class="tip">관리자 권한이 있는 계정만 들어올 수 있습니다.</p>
</form>
</body>
</html>
