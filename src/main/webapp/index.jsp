<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- 서버가 켜졌는지 보는 임시 페이지. React 화면을 붙이면 바뀐다. --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="ko">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>음잘알</title>
</head>
<body>
<h1>음잘알 서버가 켜졌습니다</h1>
<p><a href="${pageContext.request.contextPath}/api/health">서버와 DB 상태 보기</a></p>
</body>
</html>
