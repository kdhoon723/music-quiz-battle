<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- 쪽 번호 줄. 지금 쪽 앞뒤로 네 쪽씩 보이고, 찾던 말과 거르기는 주소에 그대로 남긴다. --%>
<%@ tag language="java" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:if test="${pages > 1}">
<nav class="pager" aria-label="쪽">
    <c:forEach var="index" begin="${pageNumber > 4 ? pageNumber - 4 : 0}" end="${pageNumber + 4 < pages ? pageNumber + 4 : pages - 1}">
        <c:url var="link" value="">
            <c:forEach var="entry" items="${param}"><c:if test="${entry.key != 'page'}"><c:param name="${entry.key}" value="${entry.value}" /></c:if></c:forEach>
            <c:param name="page" value="${index}" />
        </c:url>
        <a href="<c:out value="${link}" />" class="${index == pageNumber ? 'on' : ''}">${index + 1}</a>
    </c:forEach>
</nav>
</c:if>
