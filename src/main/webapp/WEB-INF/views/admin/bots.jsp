<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A6 봇 --%>
<c:set var="csrf"><input type="hidden" name="csrf" value="${sessionScope.csrf}"></c:set>
<a:layout title="봇" menu="bots">
    <jsp:attribute name="actions"><button class="btn blue small" type="submit" form="skill" name="action" value="save">실력 저장</button></jsp:attribute>
    <jsp:body>
    <div class="bots">
        <nav class="pick" aria-label="봇 고르기">
            <c:forEach var="other" items="${bots}">
                <a href="?id=${other.id()}" class="${other.id() == bot.id() ? 'on' : ''}"><img class="av" src="${root}/assets/characters/<c:out value="${other.characterCode()}" />.webp" alt=""><b><c:out value="${other.name()}" /></b></a>
            </c:forEach>
        </nav>
        <form class="form" id="skill" method="post" action="?id=${bot.id()}&amp;trigger=${trigger}">${csrf}
            <h2><c:out value="${bot.name()}" /></h2>
            <p class="tip"><c:out value="${bot.persona()}" /></p>
            <label>1초에 맞힐 확률<output>${bot.skill1s()}%</output><input type="range" name="skill1s" min="0" max="100" value="${bot.skill1s()}"></label>
            <label>2초에 맞힐 확률<output>${bot.skill2s()}%</output><input type="range" name="skill2s" min="0" max="100" value="${bot.skill2s()}"></label>
            <label>4초에 맞힐 확률<output>${bot.skill4s()}%</output><input type="range" name="skill4s" min="0" max="100" value="${bot.skill4s()}"></label>
            <label>모를 때 틀린 답을 칠 확률<output>${bot.wrongRate()}%</output><input type="range" name="wrongRate" min="0" max="100" value="${bot.wrongRate()}"></label>
            <label>대사를 말할 확률<output>${bot.chattiness()}%</output><input type="range" name="chattiness" min="0" max="100" value="${bot.chattiness()}"></label>
            <fieldset><legend>떠올리는 시간(1000 = 1초)</legend>
                <input type="number" name="speedMinMs" min="0" max="10000" step="100" value="${bot.speedMinMs()}" aria-label="짧으면" required> ~
                <input type="number" name="speedMaxMs" min="0" max="10000" step="100" value="${bot.speedMaxMs()}" aria-label="길면" required></fieldset>
            <label for="fav">좋아하는 분류</label>
            <select id="fav" name="favCategory"><option value="">없음</option><c:forEach var="category" items="${categories}"><option value="${category}" ${category == bot.favCategory() ? 'selected' : ''}>${category.label}</option></c:forEach></select>
            <label>좋아하는 분류면 더할 확률<output>${bot.favBonus()}%</output><input type="range" name="favBonus" min="0" max="100" value="${bot.favBonus()}"></label>
        </form>
        <section>
            <h2>대사</h2>
            <div class="chips">
                <c:forEach var="item" items="${triggers}"><a href="?id=${bot.id()}&amp;trigger=${item}" class="${item == trigger ? 'on' : ''}">${item.label}</a></c:forEach>
            </div>
            <c:forEach var="line" items="${lines}">
                <form class="bar line" method="post">${csrf}<input type="hidden" name="lineId" value="${line.id()}">
                    <input class="grow" name="content" value="<c:out value="${line.content()}" />" maxlength="100" aria-label="대사" required>
                    <button class="link" type="submit" name="action" value="saveLine">고치기</button>
                    <button class="link del" type="submit" name="action" value="deleteLine" formnovalidate data-confirm="이 대사를 지울까요?">지우기</button>
                </form>
            </c:forEach>
            <form class="bar" method="post" action="?id=${bot.id()}&amp;trigger=${trigger}">${csrf}
                <input class="grow" name="content" placeholder="“${trigger.label}”에 할 새 대사" maxlength="100" aria-label="새 대사" required>
                <button class="btn small" type="submit" name="action" value="addLine">추가</button>
            </form>
            <p class="tip">{nickname}은 상대 이름, {artist}는 봇이 틀리게 쓴 곡의 가수, {stage}는 들은 초로 바뀝니다. 정답 힌트는 쓰지 마세요.</p>

            <h2 class="after">틀린 답 미리 보기</h2>
            <form class="bar" method="get">
                <input type="hidden" name="id" value="${bot.id()}"><input type="hidden" name="trigger" value="${trigger}">
                <select class="grow" name="song" aria-label="곡"><c:forEach var="song" items="${songs}"><option value="${song.id()}" ${param.song == song.id() ? 'selected' : ''}><c:out value="${song.displayTitle()} · ${song.displayArtist()}" /></option></c:forEach></select>
                <button class="btn small" type="submit">뽑기</button>
            </form>
            <c:if test="${not empty previews}"><div class="alias"><c:forEach var="item" items="${previews}"><span><c:out value="${item.title()}" /> <small>${item.reason()}</small></span></c:forEach></div>
            <p class="tip">뽑을 때마다 조금씩 다릅니다. 실제 판에서는 세트에 든 곡이 더 잘 나옵니다.</p></c:if>
        </section>
    </div>
    </jsp:body>
</a:layout>
