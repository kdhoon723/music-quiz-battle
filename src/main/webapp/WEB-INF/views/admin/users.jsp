<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A8 회원 --%>
<c:set var="csrf"><input type="hidden" name="csrf" value="${sessionScope.csrf}"></c:set>
<a:layout title="회원" menu="users">
    <form class="bar" method="get">
        <input class="grow" type="search" name="q" value="<c:out value="${param.q}" />" placeholder="닉네임, 아이디로 찾기" aria-label="닉네임, 아이디로 찾기">
        <select name="status" aria-label="상태">
            <option value="">상태: 전체</option>
            <option value="ACTIVE" ${param.status == 'ACTIVE' ? 'selected' : ''}>정상</option>
            <option value="SUSPENDED" ${param.status == 'SUSPENDED' ? 'selected' : ''}>정지</option>
        </select>
        <button class="btn small" type="submit">찾기</button>
    </form>
    <p class="sm count">${total}명</p>
    <c:choose>
    <c:when test="${empty users}"><p class="tip">찾는 회원이 없습니다.</p></c:when>
    <c:otherwise>
    <div class="wide"><table>
        <thead><tr><th></th><th>회원</th><th class="n">실력 점수</th><th class="n">판</th><th class="n">만든 세트</th><th>마지막 로그인</th><th>상태</th><th></th></tr></thead>
        <tbody>
        <c:forEach var="user" items="${users}">
            <tr>
                <td class="pic"><img class="av" src="${root}/assets/characters/<c:out value="${user.characterCode()}" />.webp" alt=""></td>
                <td><a href="${root}/admin/users/${user.id()}"><b><c:out value="${user.nickname()}" /></b></a><span class="sub"><c:out value="${user.loginId()}" /></span></td>
                <td class="n"><fmt:formatNumber value="${user.skillScore()}" /></td>
                <td class="n">${user.games()}</td>
                <td class="n">${user.sets()}</td>
                <td><c:choose><c:when test="${empty user.lastLoginAt()}"><span class="sub">없음</span></c:when><c:otherwise><fmt:formatDate value="${user.lastLoginAt()}" pattern="M월 d일 HH:mm" /></c:otherwise></c:choose></td>
                <td><span class="tag ${user.suspended() ? 'r' : 'g'}">${user.suspended() ? '정지' : '정상'}</span><c:if test="${user.admin()}"> <span class="tag y">관리자</span></c:if></td>
                <td><c:choose>
                    <c:when test="${user.locked()}"><span class="sub">${user.admin() ? '' : '기본 세트 계정'}</span></c:when>
                    <c:otherwise><form class="acts" method="post">${csrf}<input type="hidden" name="userId" value="${user.id()}"><button class="link" type="submit" name="action" value="${user.suspended() ? 'resume' : 'suspend'}">${user.suspended() ? '풀기' : '정지'}</button><a class="link" href="${root}/admin/users/${user.id()}">비밀번호</a></form></c:otherwise>
                </c:choose></td>
            </tr>
        </c:forEach>
        </tbody>
    </table></div>
    <a:pager />
    </c:otherwise>
    </c:choose>
</a:layout>
