//20241476-김도훈-(2026-12-17)
package com.eumjal.model;

import java.util.List;
import java.util.Map;

/**
 * 내 정보에 보이는 기록. wins 는 방에서 1등 한 횟수, stages 는 몇 초에 맞혔는지,
 * skillDeltas 는 최근 판에서 바뀐 실력 점수(새 것부터)다.
 */
public record MyStats(int games, int wins, int correct, int songs, Integer fastestMs, Map<Integer, Integer> stages,
        List<Integer> skillDeltas) {
}
