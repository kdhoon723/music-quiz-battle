<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- 세트 표지. 곡이 네 개보다 적으면 빈 칸으로 둔다. --%>
<%@ tag language="java" pageEncoding="UTF-8" %>
<%@ attribute name="urls" type="java.util.List" required="true" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<span class="mos"><c:forEach var="url" items="${urls}"><img src="<c:out value="${url}" />" alt="" loading="lazy"></c:forEach></span>
