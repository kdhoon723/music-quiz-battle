<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A5 곡 고치기 --%>
<c:set var="song" value="${row.song()}" />
<c:set var="csrf"><input type="hidden" name="csrf" value="${sessionScope.csrf}"></c:set>
<a:layout title="${song.displayTitle()}" menu="songs">
    <jsp:attribute name="actions">
        <a class="btn small" href="${root}/admin/songs">곡 목록</a>
        <form method="post">${csrf}<button class="btn small" type="submit" name="action" value="${song.active() ? 'off' : 'on'}">${song.active() ? '끄기' : '다시 켜기'}</button></form>
        <button class="btn blue small" type="submit" form="info" name="action" value="save">저장</button>
    </jsp:attribute>
    <jsp:body>
    <c:if test="${not song.active()}"><p class="msg off">꺼진 곡입니다. 세트에 있어도 문제로 나오지 않습니다.</p></c:if>
    <div class="cols">
        <section>
            <div class="song">
                <img src="<c:out value="${song.artworkUrl()}" />" alt="">
                <div>
                    <b><c:out value="${song.title()}" /></b>
                    <p class="sub"><c:out value="${song.artist()}" /> · ${song.releaseYear()} · <c:out value="${song.genre()}" /><br><c:out value="${song.album()}" /><br>iTunes ${song.trackId()}</p>
                    <button class="btn small yellow" type="button" data-play="<c:out value="${song.previewUrl()}" />">미리듣기</button>
                </div>
            </div>
            <form class="form" id="info" method="post">${csrf}
                <label for="title">화면에 보일 제목</label>
                <input id="title" name="title" value="<c:out value="${song.displayTitle()}" />" maxlength="100" required>
                <label for="artist">화면에 보일 가수</label>
                <input id="artist" name="artist" value="<c:out value="${song.displayArtist()}" />" maxlength="100" required>
                <label for="category">분류(봇 취향에 씀)</label>
                <select id="category" name="category"><c:forEach var="category" items="${categories}"><option value="${category}" ${category == song.category() ? 'selected' : ''}>${category.label}</option></c:forEach></select>
            </form>
            <h2 class="after">기록</h2>
            <p class="facts"><span>들은 사람 <b>${row.plays()}</b></span><span>1초 정답률 <b>${empty row.percent() ? '아직 없음' : row.percent()}${empty row.percent() ? '' : '%'}</b></span><span>난이도 <b>${row.difficulty().label}</b></span></p>
        </section>
        <section>
            <h2>정답으로 인정할 제목</h2>
            <div class="alias">
            <c:forEach var="alias" items="${aliases}">
                <c:choose>
                <c:when test="${alias.normalized() == shownTitle}"><span><c:out value="${alias.text()}" /> <small>보일 제목</small></span></c:when>
                <c:otherwise>
                <form method="post">${csrf}<input type="hidden" name="aliasId" value="${alias.id()}"><c:out value="${alias.text()}" /><button type="submit" name="action" value="deleteAlias" aria-label="<c:out value="${alias.text()}" /> 빼기">×</button></form>
                </c:otherwise>
                </c:choose>
            </c:forEach>
            </div>
            <form class="bar" method="post">${csrf}
                <input class="grow" name="alias" placeholder="새 정답" aria-label="새 정답" maxlength="100" required>
                <button class="btn small" type="submit" name="action" value="addAlias">추가</button>
            </form>
            <p class="tip">띄어쓰기, 대소문자, 특수문자는 지우고 비교하므로 “밤 편지”와 “밤편지”는 같은 답입니다.</p>

            <h2 class="after">시험해 보기</h2>
            <form class="bar" method="get">
                <input class="grow" name="try" value="<c:out value="${param['try']}" />" placeholder="답을 써 보세요" aria-label="시험할 답" maxlength="100">
                <button class="btn small" type="submit">채점</button>
                <c:if test="${not empty verdict}"><span role="status" class="tag ${verdict.name() == 'CORRECT' ? 'g' : verdict.name() == 'NEAR' ? 'y' : 'r'}">${verdict.name() == 'CORRECT' ? '정답' : verdict.name() == 'NEAR' ? '거의 맞음' : '틀림'}</span></c:if>
            </form>

            <h2 class="after">사람들이 쓴 틀린 답</h2>
            <c:choose>
            <c:when test="${empty wrong}"><p class="tip">아직 없습니다. 판이 끝나면 여기에 모입니다.</p></c:when>
            <c:otherwise>
            <table>
                <thead><tr><th>입력</th><th class="n">횟수</th><th></th></tr></thead>
                <tbody>
                <c:forEach var="input" items="${wrong}">
                    <tr>
                        <td><b><c:out value="${input.text()}" /></b></td>
                        <td class="n">${input.count()}</td>
                        <td><c:choose>
                            <c:when test="${input.correct()}"><span class="sub">이제는 정답</span></c:when>
                            <c:when test="${input.otherTitle()}"><span class="sub">다른 곡 제목</span></c:when>
                            <c:otherwise><form method="post">${csrf}<input type="hidden" name="alias" value="<c:out value="${input.text()}" />"><button class="link" type="submit" name="action" value="addAlias">정답에 추가</button></form></c:otherwise>
                        </c:choose></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>
            </c:otherwise>
            </c:choose>
        </section>
    </div>
    </jsp:body>
</a:layout>
