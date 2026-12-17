<%-- 20241476-김도훈-(2026-12-17) --%>
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<%@ taglib prefix="a" tagdir="/WEB-INF/tags" %>
<c:set var="root" value="${pageContext.request.contextPath}" />
<%-- A7 신고 --%>
<c:set var="csrf"><input type="hidden" name="csrf" value="${sessionScope.csrf}"></c:set>
<a:layout title="신고" menu="reports">
    <div class="tabs"><a href="?" class="${open ? 'on' : ''}">새 신고 ${openReports}</a><a href="?tab=done" class="${open ? '' : 'on'}">처리한 신고</a><a href="${root}/admin/sets?status=HIDDEN">숨긴 세트</a></div>
    <c:choose>
    <c:when test="${empty reports}"><p class="tip">${open ? '새 신고가 없습니다.' : '아직 처리한 신고가 없습니다.'}</p></c:when>
    <c:otherwise>
    <div class="wide"><table>
        <thead><tr><th></th><th>세트</th><th>이유</th><th>언제</th><th>상태</th><th></th></tr></thead>
        <tbody>
        <c:forEach var="report" items="${reports}">
            <tr>
                <td class="pic"><a:covers urls="${report.covers()}" /></td>
                <td><c:choose><c:when test="${report.setStatus() == 'ACTIVE'}"><a href="${root}/sets/${report.code()}" target="_blank"><b><c:out value="${report.title()}" /></b></a></c:when><c:otherwise><b><c:out value="${report.title()}" /></b></c:otherwise></c:choose><span class="sub"><c:out value="${report.owner()}" /> 만듦</span></td>
                <td>${report.reason()}<c:if test="${not empty report.detail()}"><span class="sub"><c:out value="${report.detail()}" /></span></c:if></td>
                <td><fmt:formatDate value="${report.createdAt()}" pattern="M월 d일 HH:mm" /><span class="sub"><c:out value="${report.reporter()}" /></span></td>
                <td><c:choose>
                    <c:when test="${report.status() == 'OPEN'}"><span class="tag r">새 신고</span></c:when>
                    <c:when test="${report.status() == 'HIDDEN'}"><span class="tag n">숨김</span></c:when>
                    <c:otherwise><span class="tag g">문제 없음</span></c:otherwise>
                </c:choose><c:if test="${not empty report.handledBy()}"><span class="sub"><c:out value="${report.handledBy()}" /> 처리</span></c:if></td>
                <td><form class="acts" method="post">${csrf}<input type="hidden" name="setId" value="${report.setId()}">
                    <c:if test="${report.status() == 'OPEN'}">
                        <c:if test="${report.setStatus() == 'ACTIVE'}"><button class="btn small red" type="submit" name="action" value="hide">숨기기</button></c:if>
                        <button class="btn small" type="submit" name="action" value="reject">${report.setStatus() == 'DELETED' ? '이미 지워짐, 닫기' : '문제 없음'}</button>
                    </c:if>
                    <c:if test="${report.status() == 'HIDDEN' and report.setStatus() == 'HIDDEN'}"><button class="btn small" type="submit" name="action" value="restore">되돌리기</button></c:if>
                </form></td>
            </tr>
        </c:forEach>
        </tbody>
    </table></div>
    <a:pager />
    </c:otherwise>
    </c:choose>
</a:layout>
