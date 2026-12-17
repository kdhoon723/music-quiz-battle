<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- 세트 목록. 신고 화면과 같은 표에 검색을 더했다. --%>
<c:set var="csrf"><input type="hidden" name="csrf" value="${sessionScope.csrf}"></c:set>
<a:layout title="세트" menu="sets">
    <form class="bar" method="get">
        <input class="grow" type="search" name="q" value="<c:out value="${param.q}" />" placeholder="세트 이름, 만든 사람으로 찾기" aria-label="세트 이름, 만든 사람으로 찾기">
        <select name="status" aria-label="상태">
            <option value="">상태: 전체</option>
            <option value="ACTIVE" ${param.status == 'ACTIVE' ? 'selected' : ''}>사용</option>
            <option value="HIDDEN" ${param.status == 'HIDDEN' ? 'selected' : ''}>숨김</option>
        </select>
        <button class="btn small" type="submit">찾기</button>
    </form>
    <p class="sm count">${total}개</p>
    <c:choose>
    <c:when test="${empty sets}"><p class="tip">찾는 세트가 없습니다.</p></c:when>
    <c:otherwise>
    <div class="wide"><table>
        <thead><tr><th></th><th>세트</th><th class="n">곡</th><th class="n">한 판</th><th class="n">좋아요</th><th class="n">새 신고</th><th>상태</th><th></th></tr></thead>
        <tbody>
        <c:forEach var="item" items="${sets}">
            <tr>
                <td class="pic"><a:covers urls="${item.covers()}" /></td>
                <td><c:choose><c:when test="${item.status() == 'ACTIVE' and item.isPublic()}"><a href="${root}/sets/${item.code()}" target="_blank"><b><c:out value="${item.title()}" /></b></a></c:when><c:otherwise><b><c:out value="${item.title()}" /></b></c:otherwise></c:choose><span class="sub"><a href="${root}/admin/users/${item.ownerId()}"><c:out value="${item.owner()}" /></a> 만듦</span></td>
                <td class="n">${item.songs()}</td>
                <td class="n">${item.plays()}</td>
                <td class="n">${item.likes()}</td>
                <td class="n">${item.openReports()}</td>
                <td><c:choose>
                    <c:when test="${item.status() == 'HIDDEN'}"><span class="tag r">숨김</span></c:when>
                    <c:when test="${not item.isPublic()}"><span class="tag n">비공개</span></c:when>
                    <c:otherwise><span class="tag g">공개</span></c:otherwise>
                </c:choose></td>
                <td><form class="acts" method="post">${csrf}<input type="hidden" name="setId" value="${item.id()}">
                    <c:choose>
                    <c:when test="${item.status() == 'HIDDEN'}"><button class="btn small" type="submit" name="action" value="restore">되돌리기</button></c:when>
                    <c:otherwise><button class="btn small red" type="submit" name="action" value="hide">숨기기</button></c:otherwise>
                    </c:choose>
                </form></td>
            </tr>
        </c:forEach>
        </tbody>
    </table></div>
    <a:pager />
    </c:otherwise>
    </c:choose>
</a:layout>
