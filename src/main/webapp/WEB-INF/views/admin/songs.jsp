<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A3 곡 목록 --%>
<a:layout title="곡" menu="songs">
    <jsp:attribute name="actions"><a class="btn blue small" href="${root}/admin/songs/import">iTunes에서 불러오기</a></jsp:attribute>
    <jsp:body>
    <form class="bar" method="get">
        <input class="grow" type="search" name="q" value="<c:out value="${param.q}" />" placeholder="제목, 가수, 정답으로 찾기" aria-label="제목, 가수, 정답으로 찾기">
        <select name="state" aria-label="상태">
            <option value="">상태: 전체</option>
            <option value="on" ${param.state == 'on' ? 'selected' : ''}>사용</option>
            <option value="off" ${param.state == 'off' ? 'selected' : ''}>꺼짐</option>
            <option value="nokorean" ${param.state == 'nokorean' ? 'selected' : ''}>한글 정답 없음</option>
        </select>
        <select name="difficulty" aria-label="난이도">
            <option value="">난이도: 전체</option>
            <c:forEach var="level" items="${difficulties}"><option value="${level}" ${param.difficulty == level.name() ? 'selected' : ''}>${level.label}</option></c:forEach>
        </select>
        <button class="btn small" type="submit">찾기</button>
    </form>
    <p class="sm count">${total}곡</p>
    <c:choose>
    <c:when test="${empty songs}"><p class="tip">찾는 곡이 없습니다. iTunes에서 불러오면 여기에 나옵니다.</p></c:when>
    <c:otherwise>
    <div class="wide"><table>
        <thead><tr><th></th><th>곡</th><th>가수</th><th class="n">정답 수</th><th class="n">1초 정답률</th><th>난이도</th><th>상태</th><th></th></tr></thead>
        <tbody>
        <c:forEach var="row" items="${songs}">
            <c:set var="song" value="${row.song()}" />
            <tr>
                <td class="pic"><img src="<c:out value="${song.artworkUrl()}" />" alt="" loading="lazy"></td>
                <td><b><c:out value="${song.displayTitle()}" /></b><c:if test="${song.title() != song.displayTitle()}"><span class="sub"><c:out value="${song.title()}" /></span></c:if></td>
                <td><c:out value="${song.displayArtist()}" /><span class="sub">${song.releaseYear()}</span></td>
                <td class="n">${row.aliases()}</td>
                <td class="n"><a:percent value="${row.percent()}" /></td>
                <td>${row.difficulty().label}</td>
                <td><c:choose>
                    <c:when test="${not song.active()}"><span class="tag n">꺼짐</span></c:when>
                    <c:when test="${not row.korean()}"><span class="tag y">한글 정답 없음</span></c:when>
                    <c:otherwise><span class="tag g">사용</span></c:otherwise>
                </c:choose></td>
                <td><a class="link" href="${root}/admin/songs/${song.id()}">고치기</a></td>
            </tr>
        </c:forEach>
        </tbody>
    </table></div>
    <a:pager />
    </c:otherwise>
    </c:choose>
    </jsp:body>
</a:layout>
