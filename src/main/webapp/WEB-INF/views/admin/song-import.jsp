<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A4 iTunes에서 불러오기 --%>
<a:layout title="iTunes에서 불러오기" menu="songs">
    <jsp:attribute name="actions"><a class="btn small" href="${root}/admin/songs">곡 목록</a></jsp:attribute>
    <jsp:body>
    <form class="bar" method="get">
        <select name="country" aria-label="스토어">
            <option value="">미국, 없으면 일본 스토어</option>
            <option value="US" ${param.country == 'US' ? 'selected' : ''}>미국 스토어</option>
            <option value="JP" ${param.country == 'JP' ? 'selected' : ''}>일본 스토어</option>
        </select>
        <input class="grow" type="search" name="q" value="<c:out value="${param.q}" />" placeholder="제목이나 가수. 영어로 쓰면 더 잘 찾습니다" aria-label="제목이나 가수" required maxlength="100">
        <button class="btn small" type="submit">찾기</button>
    </form>
    <c:choose>
    <c:when test="${not empty found}">
    <form method="post" data-import>
        <input type="hidden" name="csrf" value="${sessionScope.csrf}">
        <div class="wide"><table>
            <thead><tr><th></th><th></th><th>곡</th><th></th><th>한글 정답</th></tr></thead>
            <tbody>
            <c:forEach var="item" items="${found}">
                <c:set var="song" value="${item.song()}" />
                <tr>
                    <td class="check"><c:if test="${not item.saved()}"><input type="checkbox" name="trackId" value="${song.trackId()}" id="t${song.trackId()}"></c:if></td>
                    <td class="pic"><img src="<c:out value="${song.artworkUrl()}" />" alt="" loading="lazy"></td>
                    <td><label for="t${song.trackId()}"><b><c:out value="${song.title()}" /></b><span class="sub"><c:out value="${song.artist()}" /> · ${song.releaseYear()} · <c:out value="${song.genre()}" /></span></label></td>
                    <td><button class="link" type="button" data-play="<c:out value="${song.previewUrl()}" />">듣기</button></td>
                    <td><c:choose>
                        <c:when test="${item.saved()}"><span class="sub">이미 있는 곡</span></c:when>
                        <c:otherwise><input name="title${song.trackId()}" maxlength="100" placeholder="없으면 원래 제목만" aria-label="<c:out value="${song.title()}" /> 한글 정답"></c:otherwise>
                    </c:choose></td>
                </tr>
            </c:forEach>
            </tbody>
        </table></div>
        <div class="bar end"><span class="sm" data-count>고른 곡 없음</span><button class="btn blue small" type="submit" name="action" value="import">고른 곡 저장</button></div>
    </form>
    </c:when>
    <c:when test="${not empty param.q and empty failed}"><p class="tip">찾은 곡이 없습니다. 영어 제목이나 가수 이름으로 다시 찾아 보세요.</p></c:when>
    <c:otherwise><p class="tip">한국 스토어는 검색 결과를 주지 않아서 미국과 일본 스토어에서 찾습니다. 한국 노래도 대부분 있습니다.</p></c:otherwise>
    </c:choose>
    </jsp:body>
</a:layout>
