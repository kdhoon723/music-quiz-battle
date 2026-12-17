<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A8 회원 한 명. 비밀번호를 잊었다고 하면 여기서 새로 정해 준다. --%>
<c:set var="csrf"><input type="hidden" name="csrf" value="${sessionScope.csrf}"></c:set>
<jsp:useBean id="when" class="java.util.Date" />
<a:layout title="${user.nickname()}" menu="users">
    <jsp:attribute name="actions">
        <a class="btn small" href="${root}/admin/users">회원 목록</a>
        <c:if test="${not user.locked()}"><form method="post">${csrf}<button class="btn small ${user.suspended() ? '' : 'red'}" type="submit" name="action" value="${user.suspended() ? 'resume' : 'suspend'}">${user.suspended() ? '정지 풀기' : '정지'}</button></form></c:if>
    </jsp:attribute>
    <jsp:body>
    <c:if test="${user.suspended()}"><p class="msg off">정지된 계정입니다. 로그인과 세트 만들기가 막혀 있습니다.</p></c:if>
    <div class="cols">
        <section>
            <div class="song">
                <img class="av big" src="${root}/assets/characters/<c:out value="${user.characterCode()}" />.webp" alt="">
                <div><b><c:out value="${user.loginId()}" /></b><p class="sub">가입 <fmt:formatDate value="${user.createdAt()}" pattern="yyyy년 M월 d일" /><br>마지막 로그인 <c:choose><c:when test="${empty user.lastLoginAt()}">없음</c:when><c:otherwise><fmt:formatDate value="${user.lastLoginAt()}" pattern="M월 d일 HH:mm" /></c:otherwise></c:choose></p></div>
            </div>
            <p class="facts"><span>실력 점수 <b><fmt:formatNumber value="${user.skillScore()}" /></b></span><span>판 <b>${stats.games()}</b></span><span>1등 <b>${stats.wins()}</b></span><span>맞힌 곡 <b>${stats.correct()}/${stats.songs()}</b></span></p>
            <h2 class="after">비밀번호 새로 정하기</h2>
            <c:choose>
            <c:when test="${user.locked()}"><p class="tip">이 계정은 여기서 바꿀 수 없습니다.</p></c:when>
            <c:otherwise>
            <form class="form" method="post">${csrf}
                <label for="password">새 비밀번호(8자 이상)</label>
                <div class="bar"><input class="grow" id="password" name="password" type="text" minlength="8" maxlength="72" autocomplete="off" autocapitalize="none" spellcheck="false" required><button class="btn small" type="button" data-suggest="password">아무거나 만들기</button></div>
                <button class="btn blue small" type="submit" name="action" value="password" data-confirm="이 회원의 비밀번호를 바꿀까요? 지금 비밀번호로는 로그인할 수 없게 됩니다.">이 비밀번호로 정하기</button>
                <p class="tip">지금 비밀번호는 암호화되어 있어 관리자도 볼 수 없습니다. 정한 비밀번호는 저장한 뒤 다시 보이지 않으니 먼저 적어 두세요.</p>
            </form>
            </c:otherwise>
            </c:choose>
        </section>
        <section>
            <h2>최근 한 판</h2>
            <c:choose>
            <c:when test="${empty games}"><p class="tip">아직 한 판도 하지 않았습니다.</p></c:when>
            <c:otherwise><table>
                <thead><tr><th>세트</th><th>언제</th><th class="n">맞힌 곡</th><th class="n">점수</th></tr></thead>
                <tbody><c:forEach var="game" items="${games}"><c:set target="${when}" property="time" value="${game.endedAt()}" />
                    <tr><td><b><c:out value="${game.setTitle()}" /></b><span class="sub">${game.solo() ? '혼자 연습' : ''}${game.solo() ? '' : game.rank()}${game.solo() ? '' : '등'}</span></td><td><fmt:formatDate value="${when}" pattern="M월 d일 HH:mm" /></td><td class="n">${game.correctCount()}/${game.songCount()}</td><td class="n"><fmt:formatNumber value="${game.score()}" /></td></tr>
                </c:forEach></tbody>
            </table></c:otherwise>
            </c:choose>
            <h2 class="after">만든 세트</h2>
            <c:choose>
            <c:when test="${empty sets}"><p class="tip">만든 세트가 없습니다.</p></c:when>
            <c:otherwise><table>
                <tbody><c:forEach var="item" items="${sets}">
                    <tr><td class="pic"><a:covers urls="${item.covers()}" /></td><td><b><c:out value="${item.title()}" /></b><span class="sub">${item.songs()}곡 · ${item.plays()}판</span></td><td><span class="tag ${item.status() == 'HIDDEN' ? 'r' : item.isPublic() ? 'g' : 'n'}">${item.status() == 'HIDDEN' ? '숨김' : item.isPublic() ? '공개' : '비공개'}</span></td></tr>
                </c:forEach></tbody>
            </table></c:otherwise>
            </c:choose>
        </section>
    </div>
    </jsp:body>
</a:layout>
