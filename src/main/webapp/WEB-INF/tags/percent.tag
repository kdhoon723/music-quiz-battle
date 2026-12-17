<%-- 20241476-김도훈-(2026-12-17) --%>
<%-- 1초 정답률 막대. 아무도 안 들은 곡은 줄표만 보인다. --%>
<%@ tag language="java" pageEncoding="UTF-8" %>
<%@ attribute name="value" type="java.lang.Integer" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<c:choose>
    <c:when test="${empty value}"><span class="sub">아직 없음</span></c:when>
    <c:otherwise><span class="pct ${value >= 70 ? 'g' : ''}"><i style="width:${value}px"></i>${value}%</span></c:otherwise>
</c:choose>
