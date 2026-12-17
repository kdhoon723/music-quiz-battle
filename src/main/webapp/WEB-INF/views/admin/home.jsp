<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A2 현황 --%>
<jsp:useBean id="now" class="java.util.Date" />
<c:set var="n" value="${numbers}" />
<a:layout title="현황" menu="home">
    <jsp:attribute name="actions"><span class="sm"><fmt:formatDate value="${now}" pattern="M월 d일 HH:mm" /> 기준</span></jsp:attribute>
    <jsp:body>
    <div class="kp">
        <div><span>오늘 열린 방</span><b>${n.roomsToday()}</b><small>어제 ${n.roomsYesterday()}</small></div>
        <div><span>오늘 한 판</span><b>${n.gamesToday()}</b><small>혼자 연습 ${n.soloToday()} 포함</small></div>
        <a href="${root}/admin/reports"><span>처리할 신고</span><b>${n.openReports()}</b><small><c:choose>
            <c:when test="${empty n.oldestReportDays()}">모두 처리함</c:when>
            <c:when test="${n.oldestReportDays() == 0}">가장 오래된 것 오늘</c:when>
            <c:otherwise>가장 오래된 것 ${n.oldestReportDays()}일 전</c:otherwise>
        </c:choose></small></a>
        <a href="${root}/admin/songs?state=nokorean"><span>한글 정답 없는 곡</span><b>${n.songsWithoutKorean()}</b><small>전체 ${n.songs()}곡 중</small></a>
    </div>
    <div class="cols">
        <c:forEach var="part" begin="0" end="1">
            <section>
                <h2>${part == 0 ? '1초에 잘 못 맞히는 곡' : '1초면 다 맞히는 곡'}</h2>
                <c:set var="rows" value="${part == 0 ? hardest : easiest}" />
                <c:choose>
                <c:when test="${empty rows}"><p class="tip">${minPlays}명 이상 들은 곡 중 정답률이 ${part == 0 ? "50%보다 낮은" : "70% 이상인"} 곡이 나옵니다. 아직 없습니다.</p></c:when>
                <c:otherwise>
                <table>
                    <thead><tr><th></th><th>곡</th><th class="n">들은 사람</th><th class="n">1초 정답률</th></tr></thead>
                    <tbody>
                    <c:forEach var="row" items="${rows}">
                        <tr>
                            <td class="pic"><img src="<c:out value="${row.song().artworkUrl()}" />" alt=""></td>
                            <td><a href="${root}/admin/songs/${row.song().id()}"><b><c:out value="${row.song().displayTitle()}" /></b></a><span class="sub"><c:out value="${row.song().displayArtist()}" /></span></td>
                            <td class="n">${row.plays()}</td>
                            <td class="n"><a:percent value="${row.percent()}" /></td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
                </c:otherwise>
                </c:choose>
            </section>
        </c:forEach>
    </div>
    </jsp:body>
</a:layout>
