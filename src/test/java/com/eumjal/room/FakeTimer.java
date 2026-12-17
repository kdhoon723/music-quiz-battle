//20241476-김도훈-(2026-12-17)
package com.eumjal.room;

import java.util.Comparator;
import java.util.PriorityQueue;

/** 기다리지 않고 시간을 앞당기는 시계. */
final class FakeTimer implements Timer {

    private record Task(long at, long order, Runnable work) {
    }

    private final PriorityQueue<Task> tasks = new PriorityQueue<>(
            Comparator.comparingLong(Task::at).thenComparingLong(Task::order));
    private long now = 1_000_000;
    private long order;

    @Override
    public long now() {
        return now;
    }

    @Override
    public void after(long delayMs, Runnable task) {
        tasks.add(new Task(now + delayMs, order++, task));
    }

    void advance(long ms) {
        long until = now + ms;
        while (!tasks.isEmpty() && tasks.peek().at() <= until) {
            Task task = tasks.poll();
            now = task.at();
            task.work().run();
        }
        now = until;
    }
}
